import MuJSONRoutes.Next

/-!
# The states a traversal reaches

`State.Good` lists what holds in every state that a traversal of a valid score reaches
(`step_good`, `reaches_good`).

One property that one may expect does not hold: `pass` can be greater than `passes`. A fixed
repeat of two rounds that is played once, after a return, has `passes = 1` and `pass = 2`, its
last printed round.
-/

namespace MuJSON.Routes

variable {S : Score} {c : Choices} {s s' : State}

/-! ## Facts about lists of passes and route cuts -/

theorem le_highest {ps : List Nat} {p : Nat} (h : p ∈ ps) : p ≤ highest ps := by
  induction ps with
  | nil => cases h
  | cons a ps ih =>
    simp only [List.mem_cons] at h
    simp only [highest, List.foldr_cons] at *
    rcases h with rfl | h
    · omega
    · have := ih h; omega

theorem PassList.one_le_highest {ps qs : List Nat} (h : PassList ps) (hq : ∀ p ∈ ps, p ∈ qs) :
    1 ≤ highest qs := by
  obtain ⟨h1, _, h2⟩ := h
  cases ps with
  | nil => exact absurd rfl h1
  | cons p ps =>
    have := le_highest (hq p (by simp))
    have := h2 p (by simp)
    omega

theorem Repeat.EndingsNumbered.one_le {r : Repeat} (h : r.EndingsNumbered)
    (hne : r.endings ≠ []) : 1 ≤ highest r.endingPasses := by
  obtain ⟨e, es, he⟩ := List.exists_cons_of_ne_nil hne
  have he' : e ∈ r.endings := by simp [he]
  refine (h.1 e he').2.one_le_highest fun p hp => ?_
  exact List.mem_flatMap.2 ⟨e, he', hp⟩

/-- A repeat has at least one printed round. -/
theorem Score.Valid.one_le_printedRounds (hS : S.Valid) {r : Repeat} (hr : r ∈ S.repeats) :
    1 ≤ r.printedRounds := by
  have h := (hS.repeats r hr).2.2.2
  unfold Repeat.RoundsAgree at h
  unfold Repeat.printedRounds
  cases hk : r.rounds with
  | fixed w =>
    cases w with
    | none =>
      simp only [hk] at h ⊢
      split
      · omega
      · rename_i hne; exact h.one_le hne
    | some n => simp only [hk] at h ⊢; omega
  | optional => simp
  | «open» => simp

/-- A reading gives every repeat at least one pass. -/
theorem Choices.Valid.one_le_given (hS : S.Valid) (hc : c.Valid S) {r : Repeat}
    (hr : r ∈ S.repeats) : 1 ≤ c.given r := by
  have h1 := hS.one_le_printedRounds hr
  have h2 := hc r hr
  unfold Choices.given
  cases hk : r.rounds with
  | fixed w => simpa using h1
  | optional => simp only; rcases h2.1 hk with h | h <;> omega
  | «open» => simpa using h2.2 hk

/-- The passes given to a repeat that is not open are at most its printed rounds. -/
theorem Choices.Valid.given_le (hc : c.Valid S) {r : Repeat} (hr : r ∈ S.repeats)
    (ho : r.rounds ≠ .open) : c.given r ≤ r.printedRounds := by
  unfold Choices.given Repeat.printedRounds
  cases hk : r.rounds with
  | fixed w => simp
  | optional => simp only; rcases (hc r hr).1 hk with h | h <;> omega
  | «open» => exact absurd hk ho

theorem Score.Valid.count_pos (hS : S.Valid) : 0 < S.count :=
  List.length_pos_iff.2 hS.measures.1

theorem Score.Valid.length_pos (hS : S.Valid) {m : Nat} (hm : m < S.count) : 0 < S.length m := by
  have hm' : m < S.measures.length := hm
  simp only [Score.length, List.getD_eq_getElem?_getD, List.getElem?_eq_getElem hm',
    Option.getD_some]
  exact hS.measures.2 _ (List.getElem_mem hm')

/-- A jump goes to a cut of the score or to its end. -/
theorem Score.Valid.lands_cases (hS : S.Valid) (j : Jump) :
    S.HasCut (S.lands j) ∨ S.lands j = S.finish := by
  unfold Score.lands
  cases h : j.to with
  | start => left; exact ⟨hS.count_pos, by simp [Score.resolve]⟩
  | «end» => right; rfl
  | target name =>
    simp only [Score.resolve]
    cases hf : S.targets.find? (fun t => t.id = some name) with
    | none => right; rfl
    | some t => left; exact hS.targets.1 t (List.mem_of_find?_eq_some hf)

/-- Route cuts do not lie beyond the end of their measure. -/
theorem Score.Valid.routeCuts_le (hS : S.Valid) {m x : Nat} (hm : m < S.count)
    (hx : x ∈ S.routeCuts m) : x ≤ S.length m := by
  simp only [Score.routeCuts, List.mem_cons, List.mem_map, List.mem_filter, List.mem_append,
    decide_eq_true_eq] at hx
  rcases hx with rfl | rfl | ⟨a, ⟨⟨j, hj, rfl⟩ | ⟨j, hj, rfl⟩, rfl⟩, rfl⟩
  · omega
  · omega
  · exact (hS.jumps j hj).1.2
  · rcases hS.lands_cases j with h | h
    · exact h.2
    · rw [h] at hm; simp [Score.finish] at hm

/-! ## The invariant -/

/-- What holds of an active repeat. -/
structure State.GoodRepeat (S : Score) (c : Choices) (s : State) (r : Repeat) : Prop where
  mem : r ∈ S.repeats
  /-- An active repeat contains the cut that the traversal has reached. -/
  contains : r.Contains s.here.measure
  passes_eq : s.passes r = 1 ∨ s.passes r = c.given r
  one_le_pass : 1 ≤ s.pass r
  /-- The pass is at most the number of passes, except in a repeat that is played once at
  its last printed round. -/
  pass_le : s.pass r ≤ s.passes r ∨ s.passes r = 1 ∧ s.pass r = r.printedRounds
  /-- Core, Section 11.5, *The pass of a visit*: the pass is at most the rounds; only an open
  repeat has none. -/
  printed : r.rounds ≠ .open → s.pass r ≤ r.printedRounds
  one_le_counted : 1 ≤ s.counted r

/-- What holds of the visit under way. -/
structure State.GoodVisit (S : Score) (s : State) (v : Visit) : Prop where
  measure_eq : v.measure = s.here.measure
  measure_lt : v.measure < S.count
  stop_eq : v.stop = s.here.offset
  start_lt : v.start < v.stop
  active : ∀ r ∈ S.repeats, r.Contains s.here.measure → s.active r = true
  passes_eq : v.passes =
    (S.repeats.filter (·.Contains s.here.measure)).map fun r => (r, s.pass r, s.counted r)

/-- What holds in every state that a traversal of a valid score reaches. -/
structure State.Good (S : Score) (c : Choices) (s : State) : Prop where
  /-- `here` is a route cut of the score or its end. -/
  here : s.here.measure < S.count ∧ s.here.offset ∈ S.routeCuts s.here.measure ∨
    s.here = S.finish
  round : 1 ≤ s.navigationRound
  repeats : ∀ r, s.active r = true → s.GoodRepeat S c r
  visit : ∀ v, s.visit = some v → s.GoodVisit S v

theorem State.Good.offset_le (hS : S.Valid) (h : s.Good S c) :
    s.here.offset ≤ S.length s.here.measure := by
  rcases h.here with ⟨h1, h2⟩ | h
  · exact hS.routeCuts_le h1 h2
  · simp [h, Score.finish]

theorem State.Good.measure_le (h : s.Good S c) : s.here.measure ≤ S.count := by
  rcases h.here with ⟨h1, _⟩ | h
  · omega
  · simp [h, Score.finish]

theorem initial_good (hS : S.Valid) : State.initial.Good S c where
  here := .inl ⟨hS.count_pos, by simp [State.initial, Score.routeCuts]⟩
  round := by simp [State.initial]
  repeats := by simp [State.initial]
  visit := by simp [State.initial]

/-- The start of a measure is a route cut; the start of the measure after the last one is
the end of the score. -/
theorem start_here {m : Nat} (h : m ≤ S.count) :
    m < S.count ∧ 0 ∈ S.routeCuts m ∨ (⟨m, 0⟩ : Cut) = S.finish := by
  by_cases h' : m < S.count
  · exact .inl ⟨h', by simp [Score.routeCuts]⟩
  · exact .inr (by simp [Score.finish]; omega)

theorem lands_here (hS : S.Valid) {j : Jump} (hj : j ∈ S.jumps) :
    (S.lands j).measure < S.count ∧ (S.lands j).offset ∈ S.routeCuts (S.lands j).measure ∨
    S.lands j = S.finish := by
  rcases hS.lands_cases j with h | h
  · refine .inl ⟨h.1, ?_⟩
    simp only [Score.routeCuts, List.mem_cons, List.mem_map, List.mem_filter, List.mem_append,
      decide_eq_true_eq]
    exact .inr (.inr ⟨S.lands j, ⟨.inr ⟨j, hj, rfl⟩, rfl⟩, rfl⟩)
  · exact .inr h

/-- The entry values are as good as those of an active repeat. -/
theorem entry_good (hS : S.Valid) (hc : c.Valid S) {r : Repeat} (hr : r ∈ S.repeats)
    (ha : s.active r = false) :
    (s.entryPasses c r = 1 ∨ s.entryPasses c r = c.given r) ∧ 1 ≤ s.entryPass c r ∧
    (s.entryPass c r ≤ s.entryPasses c r ∨
      s.entryPasses c r = 1 ∧ s.entryPass c r = r.printedRounds) ∧
    (r.rounds ≠ .open → s.entryPass c r ≤ r.printedRounds) := by
  have h1 := hS.one_le_printedRounds hr
  have h2 := hc.one_le_given hS hr
  have h3 : s.entryPasses c r = 1 ∨ s.entryPasses c r = c.given r := by
    simp only [State.entryPasses, ha]; cases s.once r <;> simp
  refine ⟨h3, ?_⟩
  unfold State.entryPass
  simp only [ha, Bool.false_eq_true, ite_false]
  split
  · rename_i h; exact ⟨h1, .inr ⟨h.1, rfl⟩, fun _ => Nat.le_refl _⟩
  · refine ⟨Nat.le_refl _, .inl ?_, fun _ => h1⟩
    rcases h3 with h | h <;> omega

/-- **Every step leads to a good state.** -/
theorem step_good (hS : S.Valid) (hc : c.Valid S) (hs : s.Good S c) {move : Move}
    {out : Option Visit} (h : Step S c s move out s') : s'.Good S c := by
  cases h with
  | skip r e hE hk ho =>
    have he := hS.ending hk.1 hk.2.2.2.1
    have hl := (hS.repeats r hk.1).2.1
    have hf := hk.2.2.2.2.1
    refine ⟨start_here (m := e.last + 1) (by omega), hs.round, fun q hq => ?_, fun v hv => ?_⟩
    · simp only [State.skip, Bool.and_eq_true, decide_eq_true_eq] at hq
      have := hs.repeats q hq.1
      exact { this with
        contains := ⟨by have := this.contains.1; simp only [State.skip]; omega, hq.2⟩ }
    · -- no visit is under way at the start of a measure
      have hv := hs.visit v hv
      have h1 := hv.start_lt
      have h2 := hv.stop_eq
      have h3 := hk.2.2.1
      omega
  | jump before after j hE hk hsplit hb hf =>
    refine ⟨lands_here hS (by simp [hsplit]), ?_, fun q hq => ?_, by simp [State.jump]⟩
    · have := hs.round; simp only [State.jump]; split <;> omega
    · simp only [State.jump, Bool.and_eq_true, decide_eq_true_eq] at hq
      have := hs.repeats q hq.1
      exact { this with contains := hq.2.2.2 }
  | back r hE hk hj hr ho =>
    have hl := hS.repeats r hr.1
    refine ⟨start_here (m := r.first) (by omega), hs.round, fun q hq => ?_,
      by simp [State.back]⟩
    simp only [State.back, Bool.and_eq_true, decide_eq_true_eq] at hq
    have hg := hs.repeats q hq.1
    by_cases hqr : q = r
    · subst hqr
      refine ⟨hg.mem, ⟨Nat.le_refl _, hl.1⟩, hg.passes_eq, ?_, ?_, ?_, ?_⟩ <;>
        simp only [State.back, State.arrive, ite_true]
      · omega
      · have := hr.2.2.2.2.1; omega
      · intro hno
        have h1 := hr.2.2.2.2.1
        have h2 := hc.given_le hg.mem hno
        have h3 := hS.one_le_printedRounds hg.mem
        rcases hg.passes_eq with h | h <;> omega
      · omega
    · refine ⟨hg.mem, ?_, hg.passes_eq, ?_, ?_, ?_, ?_⟩ <;>
        simp only [State.back, State.arrive, hqr, ite_false]
      · -- a repeat around the measure that is not nested in `r` contains `r`
        have h1 := hS.nested hg.mem hr.1 hqr
        have h2 := hg.contains
        have h3 := hr.2.1
        have h4 := hq.2.resolve_left hqr
        have h5 := hl.1
        simp only [Repeat.Inside, Repeat.Contains, Repeat.start] at *
        omega
      · exact hg.one_le_pass
      · exact hg.pass_le
      · exact hg.printed
      · exact hg.one_le_counted
  | nextMeasure hE hk hj hb h0 =>
    simp only [State.Ended] at hE
    refine ⟨start_here (m := s.here.measure + 1) (by omega), hs.round, fun q hq => ?_,
      by simp [State.nextMeasure]⟩
    simp only [State.nextMeasure, Bool.and_eq_true, decide_eq_true_eq] at hq
    have := hs.repeats q hq.1
    exact { this with
      contains := ⟨by have := this.contains.1; simp only [State.nextMeasure]; omega,
        by have := this.contains.2; simp only [State.nextMeasure]; omega⟩ }
  | play x hE hk hj hb h0 hx hlt hle =>
    simp only [State.Ended, Nat.not_le] at hE
    refine ⟨.inl ⟨hE, hx⟩, hs.round, fun q hq => ?_, fun v hv => ?_⟩
    · simp only [State.play, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq,
        Bool.not_eq_true'] at hq
      by_cases ha : s.active q = true
      · have hg := hs.repeats q ha
        refine ⟨hg.mem, hg.contains, ?_, ?_, ?_, ?_, ?_⟩ <;>
          simp only [State.play, State.arrive, ha, Bool.not_true, Bool.and_false,
            Bool.false_eq_true, ite_false]
        · exact hg.passes_eq
        · exact hg.one_le_pass
        · exact hg.pass_le
        · exact hg.printed
        · exact hg.one_le_counted
      · have hq := hq.resolve_left ha
        have hg := entry_good hS hc hq.1.1 hq.2
        have hd : decide (q ∈ S.repeats ∧ q.Contains s.here.measure) = true := by simp [hq.1]
        refine ⟨hq.1.1, hq.1.2, ?_, ?_, ?_, ?_, ?_⟩ <;>
          simp only [State.play, State.arrive, hq.2, hd, Bool.not_false, Bool.and_true, ite_true]
        · exact hg.1
        · exact hg.2.1
        · exact hg.2.2.1
        · exact hg.2.2.2
        · omega
    · simp only [State.play, Option.some.injEq] at hv
      have hact : ∀ r ∈ S.repeats, r.Contains s.here.measure →
          (s.play S c x).active r = true := by
        intro r hr hm
        simp only [State.play, hr, hm, and_self, decide_true, Bool.true_and]
        cases s.active r <;> rfl
      cases hv' : s.visit with
      | none =>
        simp only [hv'] at hv
        subst hv
        exact ⟨rfl, hE, rfl, hlt, hact, rfl⟩
      | some w =>
        simp only [hv'] at hv
        subst hv
        have hw := hs.visit w hv'
        refine ⟨hw.measure_eq, hw.measure_lt, rfl, ?_, hact, ?_⟩
        · have := hw.start_lt; have := hw.stop_eq; simp only; omega
        · simp only [hw.passes_eq, State.play]
          refine List.map_congr_left fun r hr => ?_
          simp only [List.mem_filter, decide_eq_true_eq] at hr
          simp [hw.active r hr.1 hr.2]

theorem reaches_good (hS : S.Valid) (hc : c.Valid S) (h : Reaches S c s s')
    (hs : s.Good S c) : s'.Good S c := by
  induction h with
  | refl => exact hs
  | step _ h ih => exact step_good hS hc ih h

/-- **An ending skip leaves no repeat halfway** (core, Section 11.2, *Repeats inside a repeat*):
every repeat is apart from a skipped ending, or inside it, or contains all of it. -/
theorem skip_whole (hS : S.Valid) {r q : Repeat} {e : Ending} (hk : s.Skips S c r e)
    (hq : q ∈ S.repeats) :
    (q.last < e.first ∨ e.last < q.first) ∨ (e.first ≤ q.first ∧ q.last ≤ e.last) ∨
      (q.first ≤ e.first ∧ e.last ≤ q.last) := by
  have he := hS.ending hk.1 hk.2.2.2.1
  by_cases hne : q = r
  · subst hne; omega
  · have h1 := hS.nested hq hk.1 hne
    have h2 := hS.innerRepeats r hk.1 q hq hne
    simp only [Repeat.Inside] at *
    by_cases h3 : r.first ≤ q.first ∧ q.last ≤ r.last
    · have := h2 h3 e hk.2.2.2.1; omega
    · omega

/-- **An active repeat contains the cut that the traversal has reached.** So `active` says
what the table of core, Section 11.4 says: whether the traversal is inside a run of its passes. -/
theorem active_contains (hS : S.Valid) (hc : c.Valid S) (h : Reaches S c .initial s)
    {r : Repeat} (ha : s.active r = true) : r ∈ S.repeats ∧ r.Contains s.here.measure :=
  have := (reaches_good hS hc h (initial_good hS)).repeats r ha
  ⟨this.mem, this.contains⟩

/-- **T1. In every state that a traversal reaches, either the traversal has ended and no
step applies, or exactly one step applies.** (Core, Section 11.4, *One play order*.) -/
theorem step_exactly_one (hS : S.Valid) (hc : c.Valid S) (h : Reaches S c .initial s) :
    (s.Ended S ∧ ∀ move out s', ¬ Step S c s move out s') ∨
    (¬ s.Ended S ∧ ∃ move out s', Step S c s move out s' ∧ s'.Good S c ∧
      ∀ move' out' s'', Step S c s move' out' s'' → move' = move ∧ out' = out ∧ s'' = s') := by
  have hg := reaches_good hS hc h (initial_good hS)
  have ho := hg.offset_le hS
  by_cases hE : s.Ended S
  · refine .inl ⟨hE, fun move out s' h => ?_⟩
    rw [step_iff_next hS ho, (next_eq_none ho).2 hE] at h
    cases h
  · obtain ⟨move, out, s', h'⟩ := next_isSome (c := c) hE ho
    have h' := next_sound hS h'
    exact .inr ⟨hE, move, out, s', h', step_good hS hc hg h',
      fun _ _ _ h'' => step_unique hS h'' h'⟩

end MuJSON.Routes
