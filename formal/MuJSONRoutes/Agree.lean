import MuJSONRoutes.Clash

/-!
# What a step depends on

Two lemmas on which the theorems about open repeats and about the choice of readings rest:

* `step_congr`: a step depends on the choices of a reading only through the optional cuts
  and the repeats that contain the measure.
* `Agree.step`: outside a repeat `o`, a step does not depend on what the state records about
  `o`: its own variables, the arrivals at its cuts and the visits to its measures.
-/

namespace MuJSON.Routes

variable {S : Score} {c c' : Choices} {s s' t : State} {o : Repeat}

/-! ## Choices -/

/-- Two readings agree on the optional cuts and on the repeats that contain `m`. -/
structure Choices.AgreeAt (S : Score) (c c' : Choices) (m : Nat) : Prop where
  takes : ∀ j ∈ S.jumps, j.optional → c.takes j = c'.takes j
  given : ∀ r ∈ S.repeats, r.Contains m → c.given r = c'.given r

theorem Choices.AgreeAt.symm {m : Nat} (h : c.AgreeAt S c' m) : c'.AgreeAt S c m :=
  ⟨fun j hj ho => (h.takes j hj ho).symm, fun r hr hm => (h.given r hr hm).symm⟩

theorem entry_congr {r : Repeat} (h : c.given r = c'.given r) :
    s.entryPasses c r = s.entryPasses c' r ∧ s.entryPass c r = s.entryPass c' r := by
  have h1 : s.entryPasses c r = s.entryPasses c' r := by simp only [State.entryPasses, h]
  exact ⟨h1, by simp only [State.entryPass, h1]⟩

theorem skips_congr (h : c.AgreeAt S c' s.here.measure) (r : Repeat) (e : Ending) :
    s.Skips S c r e ↔ s.Skips S c' r e := by
  simp only [State.Skips]
  refine and_congr_right fun hr => and_congr_right fun hm => ?_
  have := entry_congr (s := s) (h.given r hr hm)
  simp only [State.Taken, this.1, this.2]

theorem fires_congr (h : c.AgreeAt S c' s.here.measure) {j : Jump} (hj : j ∈ S.jumps) :
    s.Fires c j ↔ s.Fires c' j := by
  simp only [State.Fires]
  refine and_congr_right fun _ => ?_
  constructor <;> intro h' ho
  · rw [← h.takes j hj ho]; exact h' ho
  · rw [h.takes j hj ho]; exact h' ho

theorem play_congr (h : c.AgreeAt S c' s.here.measure) (x : Nat) :
    s.play S c x = s.play S c' x := by
  have h1 (r : Repeat) :
      (if (decide (r ∈ S.repeats ∧ r.Contains s.here.measure) && !s.active r) = true
        then s.entryPass c r else s.pass r) =
      (if (decide (r ∈ S.repeats ∧ r.Contains s.here.measure) && !s.active r) = true
        then s.entryPass c' r else s.pass r) := by
    split
    · rename_i h'
      simp only [Bool.and_eq_true, decide_eq_true_eq] at h'
      exact (entry_congr (h.given r h'.1.1 h'.1.2)).2
    · rfl
  have h2 (r : Repeat) :
      (if (decide (r ∈ S.repeats ∧ r.Contains s.here.measure) && !s.active r) = true
        then s.entryPasses c r else s.passes r) =
      (if (decide (r ∈ S.repeats ∧ r.Contains s.here.measure) && !s.active r) = true
        then s.entryPasses c' r else s.passes r) := by
    split
    · rename_i h'
      simp only [Bool.and_eq_true, decide_eq_true_eq] at h'
      exact (entry_congr (h.given r h'.1.1 h'.1.2)).1
    · rfl
  simp only [State.play, h1, h2]

/-- **A step is the same in two readings that agree at the measure.** -/
theorem step_congr (h : c.AgreeAt S c' s.here.measure) {move : Move} {out : Option Visit}
    (hs : Step S c s move out s') : Step S c' s move out s' := by
  have hk := skips_congr h
  have hf {j : Jump} (hj : j ∈ S.jumps) := fires_congr h hj
  cases hs with
  | skip r e hE h1 h2 =>
    exact .skip r e hE ((hk r e).1 h1) fun r' e' h' => h2 r' e' ((hk r' e').2 h')
  | jump before after j hE h1 h2 h3 h4 =>
    exact .jump before after j hE (fun r e h' => h1 r e ((hk r e).2 h')) h2
      (fun i hi h' => h3 i hi ((hf (by simp [h2, hi])).2 h')) ((hf (by simp [h2])).1 h4)
  | back r hE h1 h2 h3 h4 =>
    exact .back r hE (fun r e h' => h1 r e ((hk r e).2 h')) (fun j hj h' => h2 j hj ((hf hj).2 h'))
      h3 h4
  | nextMeasure hE h1 h2 h3 h4 =>
    exact .nextMeasure hE (fun r e h' => h1 r e ((hk r e).2 h'))
      (fun j hj h' => h2 j hj ((hf hj).2 h')) h3 h4
  | play x hE h1 h2 h3 h4 h5 h6 h7 =>
    rw [play_congr h]
    exact .play x hE (fun r e h' => h1 r e ((hk r e).2 h'))
      (fun j hj h' => h2 j hj ((hf hj).2 h')) h3 h4 h5 h6 h7

theorem clash_congr (h : c.AgreeAt S c' s.here.measure) : Clash S c s ↔ Clash S c' s := by
  simp only [Clash, skips_congr h]

/-! ## States -/

/-- Two states record the same outside the repeat `o`. -/
structure Same (o : Repeat) (s t : State) : Prop where
  arrivals : ∀ k : Cut, ¬ o.Contains k.measure → s.arrivals k = t.arrivals k
  round : s.navigationRound = t.navigationRound
  active : ∀ r, r ≠ o → s.active r = t.active r
  passes : ∀ r, r ≠ o → s.passes r = t.passes r
  pass : ∀ r, r ≠ o → s.pass r = t.pass r
  counted : ∀ r, r ≠ o → s.counted r = t.counted r
  traversed : ∀ r, r ≠ o → s.traversed r = t.traversed r
  once : ∀ r, r ≠ o → s.once r = t.once r
  begun : ∀ m, ¬ o.Contains m → s.begun m = t.begun m

theorem Same.refl (o : Repeat) (s : State) : Same o s s := by
  constructor <;> intros <;> rfl

theorem Same.trans {u : State} (h : Same o s t) (h' : Same o t u) : Same o s u where
  arrivals k hk := (h.arrivals k hk).trans (h'.arrivals k hk)
  round := h.round.trans h'.round
  active r hr := (h.active r hr).trans (h'.active r hr)
  passes r hr := (h.passes r hr).trans (h'.passes r hr)
  pass r hr := (h.pass r hr).trans (h'.pass r hr)
  counted r hr := (h.counted r hr).trans (h'.counted r hr)
  traversed r hr := (h.traversed r hr).trans (h'.traversed r hr)
  once r hr := (h.once r hr).trans (h'.once r hr)
  begun m hm := (h.begun m hm).trans (h'.begun m hm)

theorem Same.symm (h : Same o s t) : Same o t s where
  arrivals k hk := (h.arrivals k hk).symm
  round := h.round.symm
  active r hr := (h.active r hr).symm
  passes r hr := (h.passes r hr).symm
  pass r hr := (h.pass r hr).symm
  counted r hr := (h.counted r hr).symm
  traversed r hr := (h.traversed r hr).symm
  once r hr := (h.once r hr).symm
  begun m hm := (h.begun m hm).symm

/-- Two states at the same cut that record the same outside `o`. -/
structure Agree (o : Repeat) (s t : State) : Prop where
  same : Same o s t
  here : s.here = t.here
  visit : s.visit = t.visit

theorem Agree.symm (h : Agree o s t) : Agree o t s := ⟨h.same.symm, h.here.symm, h.visit.symm⟩

theorem Agree.entry (h : Agree o s t) {r : Repeat} (hr : r ≠ o) :
    s.entryPasses c r = t.entryPasses c r ∧ s.entryPass c r = t.entryPass c r := by
  have h1 : s.entryPasses c r = t.entryPasses c r := by
    simp only [State.entryPasses, h.same.active r hr, h.same.passes r hr, h.same.once r hr]
  exact ⟨h1, by simp only [State.entryPass, h1, h.same.active r hr, h.same.pass r hr]⟩

theorem Agree.skips (h : Agree o s t) (ho : ¬ o.Contains s.here.measure) (r : Repeat)
    (e : Ending) : s.Skips S c r e ↔ t.Skips S c r e := by
  simp only [State.Skips, ← h.here]
  refine and_congr_right fun _ => and_congr_right fun hm => ?_
  have := h.entry (c := c) (r := r) (by rintro rfl; exact ho hm)
  simp only [State.Taken, this.1, this.2]

theorem Agree.matches (h : Agree o s t) (ho : ¬ o.Contains s.here.measure) (j : Jump) :
    s.Matches j ↔ t.Matches j := by
  simp only [State.Matches, ← h.here, h.same.arrivals _ ho]

theorem Agree.fires (h : Agree o s t) (ho : ¬ o.Contains s.here.measure) (j : Jump) :
    s.Fires c j ↔ t.Fires c j := by
  simp only [State.Fires, h.matches ho]

theorem Agree.returns (h : Agree o s t) (ho : ¬ o.Contains s.here.measure) (r : Repeat) :
    s.Returns S r ↔ t.Returns S r := by
  simp only [State.Returns, ← h.here]
  refine and_congr_right fun _ => and_congr_right fun hm => ?_
  have hr : r ≠ o := by rintro rfl; exact ho hm
  simp only [h.same.active r hr, h.same.passes r hr, h.same.pass r hr]

theorem Agree.clash (h : Agree o s t) (ho : ¬ o.Contains s.here.measure) :
    Clash S c s ↔ Clash S c t := by
  simp only [Clash, State.Ended, h.skips ho, h.matches ho, h.returns ho]
  rw [h.here]

theorem Same.arrive (h : Same o s t) (hh : s.here = t.here) (k : Cut)
    (hk : ¬ o.Contains k.measure) : s.arrive.arrivals k = t.arrive.arrivals k := by
  simp only [State.arrive, hh, h.arrivals k hk]

/-- **Outside `o`, states that agree make the same step and agree after it.** -/
theorem Agree.step (h : Agree o s t) (ho : ¬ o.Contains s.here.measure) {move : Move}
    {out : Option Visit} (hs : Step S c s move out s') :
    ∃ t', Step S c t move out t' ∧ Agree o s' t' := by
  have hE : s.Ended S ↔ t.Ended S := by simp only [State.Ended, h.here]
  have hk := h.skips (S := S) (c := c) ho
  have hf := h.fires (c := c) ho
  have hb := h.returns (S := S) ho
  have hs' := h.same
  cases hs with
  | skip r e h0 h1 h2 =>
    refine ⟨t.skip e, .skip r e (mt hE.2 h0) ((hk r e).1 h1)
      fun r' e' h' => h2 r' e' ((hk r' e').2 h'), ⟨?_, rfl, h.visit⟩⟩
    exact { hs' with active := fun r hr => by simp only [State.skip, hs'.active r hr] }
  | jump before after j h0 h1 h2 h3 h4 =>
    refine ⟨t.jump S j, h.visit ▸ .jump before after j (mt hE.2 h0)
      (fun r e h' => h1 r e ((hk r e).2 h')) h2 (fun i hi h' => h3 i hi ((hf i).2 h'))
      ((hf j).1 h4), ⟨?_, rfl, rfl⟩⟩
    exact {
      arrivals := hs'.arrive h.here
      round := by simp only [State.jump, hs'.round]
      active := fun r hr => by simp only [State.jump, hs'.active r hr, h.here]
      passes := hs'.passes
      pass := hs'.pass
      counted := hs'.counted
      traversed := hs'.traversed
      once := fun r hr => by
        simp only [State.jump, hs'.once r hr, hs'.traversed r hr, h.here]
      begun := hs'.begun }
  | back r h0 h1 h2 h3 h4 =>
    refine ⟨t.back r, h.visit ▸ .back r (mt hE.2 h0)
      (fun r e h' => h1 r e ((hk r e).2 h')) (fun j hj h' => h2 j hj ((hf j).2 h'))
      ((hb r).1 h3) (fun r' h' => h4 r' ((hb r').2 h')), ⟨?_, rfl, rfl⟩⟩
    exact {
      arrivals := hs'.arrive h.here
      round := hs'.round
      active := fun r hr => by simp only [State.back, hs'.active r hr]
      passes := hs'.passes
      pass := fun r hr => by simp only [State.back, hs'.pass r hr]
      counted := fun r hr => by simp only [State.back, hs'.counted r hr]
      traversed := hs'.traversed
      once := hs'.once
      begun := hs'.begun }
  | nextMeasure h0 h1 h2 h3 h4 =>
    refine ⟨t.nextMeasure, h.visit ▸ .nextMeasure (mt hE.2 h0)
      (fun r e h' => h1 r e ((hk r e).2 h')) (fun j hj h' => h2 j hj ((hf j).2 h'))
      (fun r h' => h3 r ((hb r).2 h')) (h.here ▸ h4), ⟨?_, ?_, rfl⟩⟩
    · exact {
        arrivals := hs'.arrive h.here
        round := hs'.round
        active := fun r hr => by simp only [State.nextMeasure, hs'.active r hr, h.here]
        passes := hs'.passes
        pass := hs'.pass
        counted := hs'.counted
        traversed := hs'.traversed
        once := hs'.once
        begun := hs'.begun }
    · simp only [State.nextMeasure, h.here]
  | play x h0 h1 h2 h3 h4 h5 h6 h7 =>
    refine ⟨t.play S c x, .play x (mt hE.2 h0)
      (fun r e h' => h1 r e ((hk r e).2 h')) (fun j hj h' => h2 j hj ((hf j).2 h'))
      (fun r h' => h3 r ((hb r).2 h')) (h.here ▸ h4) (h.here ▸ h5) (h.here ▸ h6)
      (h.here ▸ h7), ⟨?_, ?_, ?_⟩⟩
    · exact {
        arrivals := hs'.arrive h.here
        round := hs'.round
        active := fun r hr => by simp only [State.play, hs'.active r hr, h.here]
        passes := fun r hr => by
          simp only [State.play, State.arrive, hs'.active r hr, hs'.passes r hr, h.here,
            (h.entry hr).1]
        pass := fun r hr => by
          simp only [State.play, hs'.active r hr, hs'.pass r hr, h.here, (h.entry hr).2]
        counted := fun r hr => by
          simp only [State.play, hs'.active r hr, hs'.counted r hr, h.here]
        traversed := fun r hr => by
          simp only [State.play, hs'.traversed r hr, h.here]
        once := hs'.once
        begun := fun m hm => by simp only [State.play, hs'.begun m hm, h.here, h.visit] }
    · simp only [State.play, h.here]
    · simp only [State.play, ← h.here, ← h.visit, ← hs'.begun _ ho, ← hs'.round]
      congr 1
      cases s.visit with
      | some v => rfl
      | none =>
        simp only [Visit.mk.injEq, true_and]
        refine List.map_congr_left fun r hr => ?_
        simp only [List.mem_filter, decide_eq_true_eq] at hr
        have hr' : r ≠ o := by rintro rfl; exact ho hr.2
        simp only [hs'.active r hr', hs'.pass r hr', hs'.counted r hr', (h.entry hr').2]

end MuJSON.Routes
