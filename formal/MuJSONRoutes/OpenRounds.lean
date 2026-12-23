import MuJSONRoutes.OpenRepeat

/-!
# The number of rounds of an open repeat (choices, Section 4)

The proof of `open_repeat`: the way to the repeat, its rounds and the way after it.
-/

namespace MuJSON.Routes

variable {S : Score} {c c' : Choices} {s s' s₀ : State} {o : Repeat} {n k m : Nat} {g : Nat → Nat}

/-! ## The rounds -/

/-- An open repeat returns at one measure, on every pass. -/
theorem Score.Valid.open_returnsAt (hS : S.Valid) (ho : o ∈ S.repeats) (hk : o.rounds = .open)
    (p x : Nat) : o.ReturnsAt p x ↔ x = o.returnMeasure := by
  rcases hS.open_form ho hk with h | ⟨a, b, h, ha, hb, _⟩
  · simp [Repeat.ReturnsAt, Repeat.returnMeasure, h]
  · simp [Repeat.ReturnsAt, Repeat.returnMeasure, h, ha, hb]

theorem Score.Valid.open_returnMeasure (hS : S.Valid) (ho : o ∈ S.repeats)
    (hk : o.rounds = .open) : o.first ≤ o.returnMeasure ∧ o.returnMeasure ≤ o.last := by
  have := (hS.repeats o ho).1
  rcases hS.open_form ho hk with h | ⟨a, b, h, _⟩
  · simp only [Repeat.returnMeasure, h]; omega
  · simp only [Repeat.returnMeasure, h]; omega

/-- A round that is not the last one. -/
theorem InRound.round (hS : S.Valid) (hc : c.Valid S) (ho : o ∈ S.repeats)
    (hk : o.rounds = .open) (hg : s.Good S c) (h : InRound c o n s₀ k g o.first s) (hn : k < n)
    (h1 : ∀ x, o.first ≤ x → x ≤ o.returnMeasure → g x + 1 = k) :
    ∃ s', Path S c (Within o) s (roundTrace S o s₀.navigationRound k false) s' ∧
      InRound c o n s₀ (k + 1) (fun x => if x ≤ o.returnMeasure then g x + 1 else g x)
        o.first s' := by
  have hq := hS.open_returnMeasure ho hk
  have ht : ∀ x, x ≤ o.returnMeasure → ∀ e ∈ o.endings, e.first = x → TakenIn k n e := by
    intro x hx e he hex
    rcases hS.open_form ho hk with h | ⟨a, b, h, ha, hb, h2⟩
    · simp [h] at he
    · simp only [Repeat.returnMeasure, h] at hx
      simp only [h, List.mem_cons, List.not_mem_nil, or_false] at he
      rcases he with rfl | rfl
      · exact .inl ⟨ha, hn⟩
      · omega
  obtain ⟨s₁, hs₁, h₁⟩ := h.pass_over hS hc ho hk (ord := k) (o.returnMeasure - o.first) hg
    (Nat.le_refl _) (by omega) fun x hx1 hx2 =>
      ⟨ht x (by omega), fun h' => by
        have := (hS.open_returnsAt ho hk k x).1 h'.2; omega, h1 x hx1 (by omega)⟩
  rw [show o.first + (o.returnMeasure - o.first) = o.returnMeasure by omega] at h₁
  have hg₁ := hs₁.good hS hc hg
  obtain ⟨s₂, hs₂, hp⟩ := h₁.play hS ho hk hq (ht _ (Nat.le_refl _))
  have hg₂ := step_good hS hc hg₁ hs₂
  obtain ⟨s₃, hs₃, h₃⟩ := hp.go_back hS ho hk hg₂ hq hn ((hS.open_returnsAt ho hk k _).2 rfl)
  have hb : bump g o.first (o.returnMeasure - o.first) o.returnMeasure = g o.returnMeasure := by
    have : ¬(o.first ≤ o.returnMeasure ∧
      o.returnMeasure < o.first + (o.returnMeasure - o.first)) := by omega
    simp only [bump, this, ite_false]
  rw [hb, h1 _ hq.1 (Nat.le_refl _)] at hs₃
  have hw₁ : Within o s₁ := by simp only [Within, h₁.here]; exact hq
  have hw₂ : Within o s₂ := by simp only [Within, hp.here]; exact hq
  refine ⟨s₃, ?_, h₃.congr fun x hx => ?_⟩
  · have := hs₁.append (.cons hw₁ hs₂ (.cons hw₂ hs₃ (.nil _)))
    simpa only [roundTrace, Bool.false_eq_true, ite_false] using this
  · simp only [Repeat.Contains] at hx
    simp only [bump]
    by_cases hx1 : x = o.returnMeasure
    · subst hx1
      have : ¬(o.first ≤ o.returnMeasure ∧
        o.returnMeasure < o.first + (o.returnMeasure - o.first)) := by omega
      simp only [ite_true, this, ite_false, Nat.le_refl]
    · by_cases hx2 : x ≤ o.returnMeasure
      · have : o.first ≤ x ∧ x < o.first + (o.returnMeasure - o.first) := by omega
        simp only [hx1, hx2, this, and_self, ite_true, ite_false]
      · have : ¬(o.first ≤ x ∧ x < o.first + (o.returnMeasure - o.first)) := by omega
        simp only [hx1, hx2, this, ite_false]

/-- The last round. -/
theorem InRound.last_round (hS : S.Valid) (hc : c.Valid S) (ho : o ∈ S.repeats)
    (hk : o.rounds = .open) (hg : s.Good S c) (h : InRound c o n s₀ n g o.first s)
    (h1 : ∀ x, o.first ≤ x → x ≤ o.returnMeasure → g x + 1 = n)
    (h2 : ∀ x, o.returnMeasure < x → x ≤ o.last → g x = 0) :
    ∃ s', Path S c (Within o) s (roundTrace S o s₀.navigationRound n true) s' ∧
      Left o s₀ s' := by
  have hfl := (hS.repeats o ho).1
  rcases hS.open_form ho hk with he | ⟨a, b, he, ha, hb, h3, h4, h5, h6, h7⟩
  · have hq : o.returnMeasure = o.last := by simp only [Repeat.returnMeasure, he]
    obtain ⟨s₁, hs₁, h₁⟩ := h.leave hS hc ho hk (ord := n) hg (Nat.le_refl _) hfl
      fun x hx1 hx2 => ⟨by simp [he], fun h => absurd h.1 (Nat.lt_irrefl _), h1 x hx1 (hq ▸ hx2)⟩
    exact ⟨s₁, by simpa only [roundTrace, he, ite_true] using hs₁, h₁⟩
  · have hq : o.returnMeasure = a.last := by simp only [Repeat.returnMeasure, he]
    obtain ⟨s₁, hs₁, h₁⟩ := h.pass_over hS hc ho hk (ord := n) (a.first - o.first) hg
      (Nat.le_refl _) (by omega) fun x hx1 hx2 =>
        ⟨by
          intro e he' hex
          simp only [he, List.mem_cons, List.not_mem_nil, or_false] at he'
          rcases he' with rfl | rfl <;> omega,
        fun h => absurd h.1 (Nat.lt_irrefl _), h1 x hx1 (by omega)⟩
    rw [show o.first + (a.first - o.first) = a.first by omega] at h₁
    have hg₁ := hs₁.good hS hc hg
    have hin : o.Contains a.first := ⟨by omega, by omega⟩
    have hh : s₁.here.measure = a.first := by rw [h₁.here]
    have hs₂ : Step S c s₁ (.skip o a) none (s₁.skip a) := by
      refine .skip o a ?_ ?_ ?_
      · have := (hS.repeats o ho).2.1; simp only [State.Ended, hh]; omega
      · refine ⟨ho, hh ▸ hin, by rw [h₁.here], by simp [he], hh.symm, ?_⟩
        simp only [State.Taken, ha, h₁.pass, h₁.passes]; omega
      · rintro r e ⟨h8, h9, _⟩
        obtain rfl := hS.open_alone ho hk h8 (hh ▸ h9) hin
        exact ⟨Nat.le_refl _, Nat.le_refl _⟩
    have hg₂ := step_good hS hc hg₁ hs₂
    have hact : (s₁.skip a).active o = s₁.active o := by
      have : a.last < o.last := by omega
      simp [State.skip, this]
    have hp : (s₁.skip a).entryPasses c o = s₁.entryPasses c o := by
      simp only [State.entryPasses, hact]; rfl
    have h₂ : InRound c o n s₀ n (bump g o.first (a.first - o.first)) b.first (s₁.skip a) := {
      here := by simp only [State.skip, h5]
      visit := h₁.visit
      same := h₁.same.trans { Same.refl o s₁ with
        active := fun r hr => by
          simp only [State.skip]
          cases har : s₁.active r with
          | false => rfl
          | true =>
            -- no other repeat contains a measure of `o`
            have := hg₁.repeats r har
            exact absurd (hS.open_alone ho hk this.mem (hh ▸ this.contains) hin) hr }
      passes := hp.trans h₁.passes
      pass := by
        refine Eq.trans ?_ h₁.pass
        simp only [State.entryPass, hact, hp]; rfl
      counted := by rw [hact]; exact h₁.counted
      begun := h₁.begun }
    obtain ⟨s₃, hs₃, h₃⟩ := h₂.leave hS hc ho hk (ord := 1) hg₂ (by omega) (by omega)
      fun x hx1 hx2 =>
        ⟨by
          intro e he' hex
          simp only [he, List.mem_cons, List.not_mem_nil, or_false] at he'
          rcases he' with rfl | rfl
          · omega
          · exact .inr ⟨hb, Nat.lt_irrefl _⟩,
        fun h => absurd h.1 (Nat.lt_irrefl _), by
          have h8 : ¬(o.first ≤ x ∧ x < o.first + (a.first - o.first)) := by omega
          simp only [bump, h8, ite_false, h2 x (by omega) hx2]⟩
    refine ⟨s₃, ?_, h₃⟩
    have hw : Within o s₁ := by simp only [Within, h₁.here]; exact hin
    have := hs₁.append (.cons hw hs₂ hs₃)
    simpa only [roundTrace, he, ite_true] using this

/-- The rounds from `k` on. -/
theorem InRound.rounds (hS : S.Valid) (hc : c.Valid S) (ho : o ∈ S.repeats)
    (hk : o.rounds = .open) (l : Nat) :
    ∀ {k : Nat} {g : Nat → Nat} {s : State}, s.Good S c → InRound c o n s₀ k g o.first s →
      k + l = n → (∀ x, o.first ≤ x → x ≤ o.returnMeasure → g x + 1 = k) →
      (∀ x, o.returnMeasure < x → x ≤ o.last → g x = 0) →
      ∃ s', Path S c (Within o) s ((List.range' k (l + 1)).flatMap fun i =>
          roundTrace S o s₀.navigationRound i (i == n)) s' ∧ Left o s₀ s' := by
  induction l with
  | zero =>
    intro k g s hg h hkn h1 h2
    obtain rfl : k = n := by omega
    obtain ⟨s', hs, hl⟩ := h.last_round hS hc ho hk hg h1 h2
    exact ⟨s', by simpa using hs, hl⟩
  | succ l ih =>
    intro k g s hg h hkn h1 h2
    obtain ⟨s₁, hs₁, h₁⟩ := h.round hS hc ho hk hg (by omega) h1
    obtain ⟨s₂, hs₂, hl⟩ := ih (hs₁.good hS hc hg) h₁ (by omega)
      (fun x hx1 hx2 => by simp only [hx2, ite_true, h1 x hx1 hx2])
      (fun x hx1 hx2 => by
        have : ¬ x ≤ o.returnMeasure := by omega
        simp only [this, ite_false, h2 x hx1 hx2])
    refine ⟨s₂, ?_, hl⟩
    have hkn' : (k == n) = false := by simp only [beq_eq_false_iff_ne]; omega
    rw [List.range'_succ, List.flatMap_cons, hkn']
    exact hs₁.append hs₂

/-! ## The way to the repeat -/

/-- Nothing has happened in `o` yet. -/
structure Untouched (o : Repeat) (s : State) : Prop where
  active : s.active o = false
  once : s.once o = false
  counted : s.counted o = 0
  begun : ∀ x, o.Contains x → s.begun x = 0

/-- The traversal enters `o`: it is at its start, with no visit under way. -/
structure Enters (o : Repeat) (s : State) : Prop extends Untouched o s where
  here : s.here = ⟨o.first, 0⟩
  visit : s.visit = none

/-- The condition of every state before `o`. -/
abbrev Ahead (o : Repeat) (s : State) : Prop := s.here.measure < o.first

/-- A step from before `o` stays before `o` or enters it. -/
theorem step_ahead (hS : S.Valid) (ho : o ∈ S.repeats) (hk : o.rounds = .open)
    (hg : s.Good S c) (hs : Ahead o s) (hu : Untouched o s) {move : Move} {out : Option Visit}
    (h : Step S c s move out s') : Ahead o s' ∧ Untouched o s' ∨ Enters o s' := by
  have hal : ∀ r ∈ S.repeats, r.Contains s.here.measure → r.last < o.first ∧ r ≠ o := by
    intro r hr hm
    have h1 := (hS.openRepeats o ho hk).1 r hr
    have h2 := (hS.repeats o ho).1
    simp only [Repeat.Contains, Ahead] at *
    rcases h1 with rfl | h1 | h1
    · omega
    · exact ⟨h1, by rintro rfl; omega⟩
    · omega
  have forward (h1 : s'.here = ⟨s'.here.measure, 0⟩) (h2 : s'.here.measure ≤ o.first)
      (h3 : s'.visit = none) (hu' : Untouched o s') :
      Ahead o s' ∧ Untouched o s' ∨ Enters o s' := by
    by_cases h4 : s'.here.measure < o.first
    · exact .inl ⟨h4, hu'⟩
    · have : s'.here.measure = o.first := by omega
      exact .inr { hu' with here := by rw [h1, this], visit := h3 }
  cases h with
  | skip r e hE h1 h2 =>
    have h3 := hS.ending h1.1 h1.2.2.2.1
    have h4 := (hal r h1.1 h1.2.1).1
    refine forward rfl (by simp only [State.skip]; omega) ?_
      { hu with active := by simp [State.skip, hu.active] }
    -- no visit is under way at the start of a measure
    show s.visit = none
    cases hv : s.visit with
    | none => rfl
    | some v =>
      have h5 := hg.visit v hv
      have := h5.start_lt
      have := h5.stop_eq
      have := h1.2.2.1
      omega
  | jump before after j hE h1 h2 h3 h4 =>
    have h5 := hS.open_jump ho hk (j := j) (by simp [h2])
    rw [h4.1.1] at h5
    have h7 := (hS.repeats o ho).1
    simp only [Ahead] at hs
    refine .inl ⟨by simp only [Ahead, State.jump]; omega, ?_⟩
    refine ⟨by simp [State.jump, hu.active], ?_, hu.counted, hu.begun⟩
    have h6 : ¬ o.start < s.here := by
      rintro (h | ⟨h, _⟩) <;> simp only [Repeat.start] at h <;> omega
    simp only [State.jump, h6, false_and, and_false, ite_false, hu.once]
  | back r hE h1 h2 h3 h4 =>
    have h5 := hal r h3.1 h3.2.1
    have h6 := (hS.repeats r h3.1).1
    refine .inl ⟨by simp only [Ahead, State.back, Repeat.start]; omega, ?_⟩
    exact ⟨by simp [State.back, hu.active], hu.once,
      by simp only [State.back, Ne.symm h5.2, ite_false, hu.counted], hu.begun⟩
  | nextMeasure hE h1 h2 h3 h4 =>
    exact forward rfl (by simp only [State.nextMeasure]; omega) rfl
      { hu with active := by simp [State.nextMeasure, hu.active] }
  | play x hE h1 h2 h3 h4 h5 h6 h7 =>
    have h8 : ¬ o.Contains s.here.measure := by simp only [Repeat.Contains]; omega
    refine .inl ⟨hs, ?_, hu.once, ?_, ?_⟩
    · simp [State.play, hu.active, h8]
    · simp [State.play, hu.counted, h8]
    · intro x hx
      have : x ≠ s.here.measure := by rintro rfl; exact h8 hx
      simp only [State.play, this, false_and, ite_false, hu.begun x hx]

/-- **Every traversal enters `o`.** The way there is the same for every number of rounds. -/
theorem enters (hS : S.Valid) (hc : c.Valid S) (ho : o ∈ S.repeats) (hk : o.rounds = .open)
    {t : Trace} (h : Run S c s t) (hg : s.Good S c) (hs : Ahead o s ∧ Untouched o s ∨ Enters o s) :
    ∃ t' s₀, Path S c (Ahead o) s t' s₀ ∧ Enters o s₀ := by
  have hE : ∀ s, Enters o s → ∃ t' s₀, Path S c (Ahead o) s t' s₀ ∧ Enters o s₀ :=
    fun s hs => ⟨[], s, .nil s, hs⟩
  induction h with
  | @ended s hend =>
    rcases hs with hs | hs
    · have := hS.repeats o ho
      simp only [State.Ended, Ahead] at *
      omega
    · exact hE s hs
  | step h _ ih =>
    rcases hs with hs | hs
    · obtain ⟨t', s₀, h1, h2⟩ := ih (step_good hS hc hg h)
        (step_ahead hS ho hk hg hs.1 hs.2 h)
      exact ⟨_, s₀, .cons hs.1 h h1, h2⟩
    · exact hE _ hs

/-- Entering `o`, the traversal is at the start of round 1. -/
theorem Enters.inRound (hk : o.rounds = .open) (h : Enters o s) :
    InRound (c.withRounds o n) o n s 1 (fun _ => 0) o.first s where
  here := h.here
  visit := h.visit
  same := .refl o s
  passes := by
    simp [State.entryPasses, h.active, h.once, Choices.given, hk, Choices.withRounds]
  pass := by simp [State.entryPass, h.active, hk]
  counted := by simp [h.active, h.counted]
  begun := h.begun

/-! ## The way after the repeat -/

/-- The condition of every state after `o`. -/
abbrev Behind (o : Repeat) (s : State) : Prop := o.last < s.here.measure

/-- **After `o` no step leads back to it.** -/
theorem step_behind (hS : S.Valid) (ho : o ∈ S.repeats) (hk : o.rounds = .open)
    (hs : Behind o s) {move : Move} {out : Option Visit} (h : Step S c s move out s') :
    Behind o s' := by
  simp only [Behind] at *
  cases h with
  | skip r e hE h1 h2 =>
    have := hS.ending h1.1 h1.2.2.2.1
    have := h1.2.2.2.2.1
    simp only [State.skip]; omega
  | jump before after j hE h1 h2 h3 h4 =>
    have h5 := hS.open_jump ho hk (j := j) (by simp [h2])
    rw [h4.1.1] at h5
    have := (hS.repeats o ho).1
    simp only [State.jump]; omega
  | back r hE h1 h2 h3 h4 =>
    have h5 := (hS.openRepeats o ho hk).1 r h3.1
    have h6 := h3.2.1
    simp only [Repeat.Contains] at h6
    simp only [State.back, Repeat.start]
    rcases h5 with rfl | h5 | h5
    · omega
    · have := (hS.repeats o ho).1; omega
    · exact h5
  | nextMeasure => simp only [State.nextMeasure]; omega
  | play => exact hs

theorem withRounds_agree (c : Choices) (o : Repeat) (n n' m : Nat) (hm : ¬ o.Contains m) :
    (c.withRounds o n).AgreeAt S (c.withRounds o n') m where
  takes _ _ _ := rfl
  given r _ hr := by
    have : r ≠ o := by rintro rfl; exact hm hr
    simp [Choices.given, Choices.withRounds, this]

/-- After `o`, a traversal does not depend on the number of rounds. -/
theorem run_behind (hS : S.Valid) (ho : o ∈ S.repeats) (hk : o.rounds = .open) {n' : Nat}
    {t : Trace} (h : Run S (c.withRounds o n) s t) :
    ∀ {s' : State}, Behind o s → Agree o s s' → Run S (c.withRounds o n') s' t := by
  induction h with
  | ended hE => exact fun _ ha => .ended (by simpa only [State.Ended, ha.here] using hE)
  | step h _ ih =>
    intro s' hb ha
    have hno : ¬ o.Contains _ := fun hx => absurd hx.2 (Nat.not_le.2 hb)
    obtain ⟨t', h1, h2⟩ := ha.step hno (step_congr (withRounds_agree c o n n' _ hno) h)
    exact .step h1 (ih (step_behind hS ho hk hb h) h2)

/-! ## The theorem -/

theorem withRounds_valid (hc : c.Valid S) (hk : o.rounds = .open) (hn : 1 ≤ n) :
    (c.withRounds o n).Valid S := by
  intro r hr
  by_cases h : r = o
  · subst h; simp [hk, Choices.withRounds, hn]
  · simpa [Choices.withRounds, h] using hc r hr

/-- A path before `o` is a path for every number of rounds. -/
theorem path_ahead {n' : Nat} {t : Trace}
    (h : Path S (c.withRounds o n) (Ahead o) s t s') :
    Path S (c.withRounds o n') (Ahead o) s t s' := by
  induction h with
  | nil => exact .nil _
  | cons hq h _ ih =>
    refine .cons hq (step_congr (withRounds_agree c o n n' _ fun hx => ?_) h) ih
    exact absurd hx.1 (Nat.not_le.2 hq)

/-- The parts of every reading around an open repeat: the way to it, and an end that is the
same for every number of rounds. -/
theorem open_repeat_parts (hS : S.Valid) (hc : c.Valid S) (ho : o ∈ S.repeats)
    (hk : o.rounds = .open) :
    ∃ before s₀ after, s₀.Good S (c.withRounds o 1) ∧ Enters o s₀ ∧
      ∀ n, 1 ≤ n → Path S (c.withRounds o n) (Ahead o) .initial before s₀ ∧
        ∃ s₁, Path S (c.withRounds o n) (Within o) s₀ (roundsTrace S o s₀.navigationRound n) s₁ ∧
          Left o s₀ s₁ ∧ Run S (c.withRounds o n) s₁ after := by
  have hv := fun n (hn : 1 ≤ n) => withRounds_valid (n := n) hc hk hn
  have hu : Untouched o .initial := ⟨rfl, rfl, rfl, fun _ _ => rfl⟩
  have hi : Ahead o .initial ∧ Untouched o .initial ∨ Enters o .initial := by
    by_cases h : 0 < o.first
    · exact .inl ⟨h, hu⟩
    · refine .inr { hu with here := ?_, visit := rfl }
      simp only [State.initial, Cut.mk.injEq, and_true]; omega
  have hv₁ := hv 1 (Nat.le_refl _)
  obtain ⟨before, s₀, hb, he⟩ := enters hS hv₁ ho hk
    (traverse_run hS hv₁ .initial (initial_good hS)) (initial_good hS) hi
  have rounds : ∀ n, 1 ≤ n →
      ∃ s₁, Path S (c.withRounds o n) (Within o) s₀ (roundsTrace S o s₀.navigationRound n) s₁ ∧
        Left o s₀ s₁ := by
    intro n hn
    have hg₀ := (path_ahead (n' := n) hb).good hS (hv n hn) (initial_good hS)
    obtain ⟨s₁, h1, h2⟩ := he.inRound (c := c) (n := n) hk |>.rounds hS (hv n hn) ho hk (n - 1) hg₀
      (by omega) (fun _ _ _ => rfl) (fun _ _ _ => rfl)
    rw [show n - 1 + 1 = n by omega] at h1
    exact ⟨s₁, h1, h2⟩
  have hg₀ := hb.good hS hv₁ (initial_good hS)
  obtain ⟨s₁, h1, h2⟩ := rounds 1 (Nat.le_refl _)
  have hg₁ := h1.good hS hv₁ hg₀
  refine ⟨before, s₀, traverse S _ hS hv₁ s₁ hg₁, hg₀, he, fun n hn => ⟨path_ahead hb, ?_⟩⟩
  obtain ⟨s₂, h3, h4⟩ := rounds n hn
  refine ⟨s₂, h3, h4, run_behind hS ho hk (traverse_run hS hv₁ s₁ hg₁) ?_ ?_⟩
  · simp only [Behind, h2.here]; omega
  · exact ⟨h2.same.symm.trans h4.same, h2.here.trans h4.here.symm, h2.visit.trans h4.visit.symm⟩

/-- A visit is completed in the measure where it was made. -/
theorem Path.visits_in {Q : State → Prop} (hS : S.Valid) (hc : c.Valid S) {t : Trace}
    (h : Path S c Q s t s') (hs : s.Good S c) :
    ∀ v ∈ t.visits, ∃ s, Q s ∧ v.measure = s.here.measure := by
  induction h with
  | nil => simp [Trace.visits]
  | @cons s s' s'' move out t hq h _ ih =>
    intro v hv
    have hs' := step_good hS hc hs h
    simp only [Trace.visits, List.filterMap_cons] at hv
    cases out with
    | none => exact ih hs' v hv
    | some w =>
      simp only [List.mem_cons] at hv
      rcases hv with rfl | hv
      · rcases h.out_eq with h | h
        · exact ⟨s, hq, (hs.visit _ h.symm).measure_eq⟩
        · cases h
      · exact ih hs' v hv

theorem run_visits_behind (hS : S.Valid) (hc : c.Valid S) (ho : o ∈ S.repeats)
    (hk : o.rounds = .open) {t : Trace} (h : Run S c s t) (hs : s.Good S c) (hb : Behind o s) :
    ∀ v ∈ t.visits, o.last < v.measure := by
  induction h with
  | ended => simp [Trace.visits]
  | @step s s' move out t h _ ih =>
    intro v hv
    have hs' := step_good hS hc hs h
    have hb' := step_behind hS ho hk hb h
    simp only [Trace.visits, List.filterMap_cons] at hv
    cases out with
    | none => exact ih hs' hb' v hv
    | some w =>
      simp only [List.mem_cons] at hv
      rcases hv with rfl | hv
      · rcases h.out_eq with h | h
        · rw [(hs.visit _ h.symm).measure_eq]; exact hb
        · cases h
      · exact ih hs' hb' v hv

/-- **T4. What the number of rounds of an open repeat changes.** In every valid score and
for every choice of the other choice points there are a trace `before`, a navigation round
`nav` and a trace `after` such that, for every number `n` of rounds, the trace of the reading
is `before`, then the rounds 1 to `n`, then `after`. `before` visits only measures before the
repeat, `after` only measures behind it.

So every reading enters the repeat exactly once, its rounds follow one another, and `n`
changes no step, no visit, no visit ordinal and no pass outside it. Round `k` depends on `n`
only by being the last one or not (`roundTrace`). -/
theorem open_repeat (hS : S.Valid) (hc : c.Valid S) (ho : o ∈ S.repeats)
    (hk : o.rounds = .open) :
    ∃ (before : Trace) (nav : Nat) (after : Trace),
      (∀ (n : Nat) (hn : 1 ≤ n),
        S.trace (c.withRounds o n) hS (withRounds_valid hc hk hn) =
          before ++ roundsTrace S o nav n ++ after) ∧
      (∀ v ∈ before.visits, v.measure < o.first) ∧
      (∀ v ∈ after.visits, o.last < v.measure) := by
  obtain ⟨before, s₀, after, hg₀, _, h⟩ := open_repeat_parts hS hc ho hk
  refine ⟨before, s₀.navigationRound, after, fun n hn => ?_, ?_, ?_⟩
  · obtain ⟨h1, s₁, h2, _, h4⟩ := h n hn
    refine ((run_iff hS _ _).1 ?_).symm
    rw [List.append_assoc]
    exact h1.run (h2.run h4)
  · obtain ⟨h1, _⟩ := h 1 (Nat.le_refl _)
    intro v hv
    obtain ⟨s, h2, h3⟩ := h1.visits_in hS (withRounds_valid hc hk (Nat.le_refl _))
      (initial_good hS) v hv
    rw [h3]; exact h2
  · obtain ⟨_, s₁, h2, h3, h4⟩ := h 1 (Nat.le_refl _)
    have hv := withRounds_valid (n := 1) hc hk (Nat.le_refl _)
    refine run_visits_behind hS hv ho hk h4 (h2.good hS hv hg₀) ?_
    simp only [Behind, h3.here]; omega

theorem mem_passOver {nav k ord m l : Nat} {v : Visit} :
    v ∈ (passOver S o nav k ord m l).visits ↔
      ∃ x, m ≤ x ∧ x < m + l ∧ v = roundVisit S o nav k ord x := by
  simp only [passOver, Trace.visits, List.mem_filterMap, List.mem_flatMap, List.mem_range'_1]
  constructor
  · rintro ⟨p, ⟨x, ⟨h1, h2⟩, hp⟩, hv⟩
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hp
    rcases hp with rfl | rfl
    · cases hv
    · exact ⟨x, h1, h2, by simpa using hv.symm⟩
  · rintro ⟨x, h1, h2, rfl⟩
    exact ⟨_, ⟨x, ⟨h1, h2⟩, .tail _ (.head _)⟩, rfl⟩

/-- Every visit of round `k` is a whole measure of the repeat, on the pass `k`. So the round
selects a record of the repeat with the pass list `times` exactly when `times` contains `k`. -/
theorem roundTrace_visits (hS : S.Valid) (ho : o ∈ S.repeats) (hk : o.rounds = .open)
    (nav k : Nat) (isLast : Bool) :
    ∀ v ∈ (roundTrace S o nav k isLast).visits, o.Contains v.measure ∧ v.start = 0 ∧
      v.stop = S.length v.measure ∧ v.navigationRound = nav ∧ v.passes = [(o, k, k)] := by
  have hq := hS.open_returnMeasure ho hk
  have hfl := (hS.repeats o ho).1
  have pass (ord m l : Nat) (h1 : o.first ≤ m) (h2 : m + l ≤ o.last + 1) :
      ∀ v ∈ (passOver S o nav k ord m l).visits, o.Contains v.measure ∧ v.start = 0 ∧
        v.stop = S.length v.measure ∧ v.navigationRound = nav ∧ v.passes = [(o, k, k)] := by
    intro v hv
    obtain ⟨x, h3, h4, rfl⟩ := mem_passOver.1 hv
    exact ⟨⟨Nat.le_trans h1 h3, by simp only [roundVisit]; omega⟩, rfl, rfl, rfl, rfl⟩
  have split (t t' : Trace) (v : Visit) : v ∈ (t ++ t').visits ↔ v ∈ t.visits ∨ v ∈ t'.visits := by
    simp only [Trace.visits, List.filterMap_append, List.mem_append]
  intro v hv
  unfold roundTrace at hv
  cases isLast with
  | true =>
    simp only [ite_true] at hv
    rcases hS.open_form ho hk with h | ⟨a, b, h, _, _, h3, h4, h5, h6, h7⟩
    · simp only [h] at hv
      exact pass _ _ _ (Nat.le_refl _) (by omega) v hv
    · simp only [h] at hv
      rcases (split _ _ v).1 hv with hv | hv
      · exact pass _ _ _ (Nat.le_refl _) (by omega) v hv
      · exact pass _ _ _ (by omega) (by omega) v hv
  | false =>
    simp only [Bool.false_eq_true, ite_false] at hv
    rcases (split _ _ v).1 hv with hv | hv
    · exact pass _ _ _ (Nat.le_refl _) (by omega) v hv
    · obtain rfl : v = roundVisit S o nav k k o.returnMeasure := by
        simpa [Trace.visits] using hv
      exact ⟨hq, rfl, rfl, rfl, rfl⟩

/-! ## The clash rule and the number of rounds -/

/-- No arrival from the state `s` on clashes. -/
def Free (S : Score) (c : Choices) (s : State) : Prop :=
  ∀ s', Reaches S c s s' → ¬ Clash S c s'

theorem free_step (hS : S.Valid) {move : Move} {out : Option Visit}
    (h : Step S c s move out s') : Free S c s ↔ ¬ Clash S c s ∧ Free S c s' := by
  constructor
  · exact fun hf => ⟨hf s (.refl _), fun s'' h' => hf s'' (h'.head h)⟩
  · rintro ⟨h1, h2⟩ s'' h'
    rcases h'.cases_head with rfl | ⟨_, _, _, h3, h4⟩
    · exact h1
    · obtain ⟨rfl, rfl, rfl⟩ := step_unique hS h h3
      exact h2 _ h4

theorem free_ended (hE : s.Ended S) : Free S c s := by
  intro s' h
  rcases h.cases_head with rfl | ⟨_, _, _, h, _⟩
  · exact fun h => h.1 hE
  · exact absurd hE h.not_ended

theorem Path.free_within (hS : S.Valid) (ho : o ∈ S.repeats) (hk : o.rounds = .open) {t : Trace}
    (h : Path S c (Within o) s t s') : Free S c s ↔ Free S c s' := by
  induction h with
  | nil => rfl
  | cons hq h _ ih =>
    rw [free_step hS h, ih]
    exact and_iff_right (open_no_clash hS ho hk hq)

theorem Path.free_ahead (hS : S.Valid) {n' : Nat} {t : Trace}
    (h : Path S (c.withRounds o n) (Ahead o) s t s')
    (hf : Free S (c.withRounds o n) s' ↔ Free S (c.withRounds o n') s') :
    Free S (c.withRounds o n) s ↔ Free S (c.withRounds o n') s := by
  induction h with
  | nil => exact hf
  | cons hq h _ ih =>
    have ha := withRounds_agree (S := S) c o n n' _ fun hx => absurd hx.1 (Nat.not_le.2 hq)
    rw [free_step hS h, free_step hS (step_congr ha h), ih hf, clash_congr ha]

theorem free_behind (hS : S.Valid) (ho : o ∈ S.repeats) (hk : o.rounds = .open) {n' : Nat}
    {t : Trace} (h : Run S (c.withRounds o n) s t) :
    ∀ {s' : State}, Behind o s → Agree o s s' →
      (Free S (c.withRounds o n) s ↔ Free S (c.withRounds o n') s') := by
  induction h with
  | ended hE =>
    exact fun _ ha => iff_of_true (free_ended hE)
      (free_ended (by simpa only [State.Ended, ha.here] using hE))
  | step h _ ih =>
    intro s' hb ha
    have hno : ¬ o.Contains _ := fun hx => absurd hx.2 (Nat.not_le.2 hb)
    have hc := withRounds_agree (S := S) c o n n' _ hno
    obtain ⟨t', h1, h2⟩ := ha.step hno (step_congr hc h)
    rw [free_step hS h, free_step hS h1, ih (step_behind hS ho hk hb h) h2, clash_congr hc,
      ha.clash hno]

/-- Whether an arrival clashes does not depend on the number of rounds of an open repeat. -/
theorem clashFree_withRounds (hS : S.Valid) (hc : c.Valid S) (ho : o ∈ S.repeats)
    (hk : o.rounds = .open) {n n' : Nat} (hn : 1 ≤ n) (hn' : 1 ≤ n') :
    ClashFree S (c.withRounds o n) ↔ ClashFree S (c.withRounds o n') := by
  obtain ⟨before, s₀, after, _, _, h⟩ := open_repeat_parts hS hc ho hk
  obtain ⟨h1, s₁, h2, h3, h4⟩ := h n hn
  obtain ⟨_, s₂, h5, h6, _⟩ := h n' hn'
  refine h1.free_ahead (n' := n') hS ?_
  rw [h2.free_within hS ho hk, h5.free_within hS ho hk]
  refine free_behind hS ho hk h4 (by simp only [Behind, h3.here]; omega) ?_
  exact ⟨h3.same.symm.trans h6.same, h3.here.trans h6.here.symm, h3.visit.trans h6.visit.symm⟩

end MuJSON.Routes
