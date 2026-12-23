import MuJSONRoutes.Agree

/-!
# Open repeats (choices, Sections 2.5 and 4)

`open_repeat` says what the number of rounds of an open repeat changes: every reading enters
the repeat exactly once, its rounds follow one another, and the number of rounds changes no
step and no visit before or after them. `roundTrace` gives each round explicitly; it depends
only on its number and on whether it is the last one.
-/

namespace MuJSON.Routes

/-! ## Statement -/

/-- The same choices with `n` rounds of the open repeat `o`. -/
def Choices.withRounds (c : Choices) (o : Repeat) (n : Nat) : Choices :=
  { c with passes := fun r => if r = o then n else c.passes r }

/-- The visit of measure `m` in round `k` of the open repeat `o`: the whole measure, on the
printed and the counted pass `k`. `nav` is the navigation round in which the traversal
entered `o`, and `ordinal` the ordinal of the visit. -/
def roundVisit (S : Score) (o : Repeat) (nav k ordinal m : Nat) : Visit where
  measure := m
  start := 0
  stop := S.length m
  ordinal := ordinal
  navigationRound := nav
  passes := [(o, k, k)]

/-- Playing `n` measures from `m` on, one after the other. -/
def passOver (S : Score) (o : Repeat) (nav k ordinal m n : Nat) : Trace :=
  (List.range' m n).flatMap fun x =>
    [(.play, none), (.nextMeasure, some (roundVisit S o nav k ordinal x))]

/-- The measure at whose end an open repeat returns (step 5). -/
def Repeat.returnMeasure (o : Repeat) : Nat :=
  match o.endings with
  | [again, _] => again.last
  | _ => o.last

/-- Round `k` of the open repeat `o`, and whether it is the last round. A round that is not
the last plays from the start of `o` to the measure at which it returns, and returns. The
last round plays to the end of `o`, and skips the `again` ending if there is one. The visits
of the common body and of the `again` ending have the ordinal `k`, those of the `exit` ending
the ordinal 1. -/
def roundTrace (S : Score) (o : Repeat) (nav k : Nat) (isLast : Bool) : Trace :=
  if isLast then
    match o.endings with
    | [again, exit] =>
      passOver S o nav k k o.first (again.first - o.first) ++
        (.skip o again, none) :: passOver S o nav k 1 exit.first (o.last + 1 - exit.first)
    | _ => passOver S o nav k k o.first (o.last + 1 - o.first)
  else
    passOver S o nav k k o.first (o.returnMeasure - o.first) ++
      [(.play, none), (.back o, some (roundVisit S o nav k k o.returnMeasure))]

/-- The rounds 1 to `n` of an open repeat. -/
def roundsTrace (S : Score) (o : Repeat) (nav n : Nat) : Trace :=
  (List.range' 1 n).flatMap fun k => roundTrace S o nav k (k == n)

/-! ## Paths -/

variable {S : Score} {c c' : Choices} {s s' s₀ : State} {o : Repeat}

/-- A sequence of steps from `s` to `s'` with its trace. `Q` holds in every state from which
a step is made. -/
inductive Path (S : Score) (c : Choices) (Q : State → Prop) : State → Trace → State → Prop
  | nil (s : State) : Path S c Q s [] s
  | cons {s s' s'' : State} {move : Move} {out : Option Visit} {t : Trace} :
      Q s → Step S c s move out s' → Path S c Q s' t s'' → Path S c Q s ((move, out) :: t) s''

theorem Path.append {Q : State → Prop} {t t' : Trace} {s'' : State} (h : Path S c Q s t s')
    (h' : Path S c Q s' t' s'') : Path S c Q s (t ++ t') s'' := by
  induction h with
  | nil => exact h'
  | cons hq hs _ ih => exact .cons hq hs (ih h')

theorem Path.run {Q : State → Prop} {t t' : Trace} (h : Path S c Q s t s') (h' : Run S c s' t') :
    Run S c s (t ++ t') := by
  induction h with
  | nil => exact h'
  | cons _ hs _ ih => exact .step hs (ih h')

theorem Path.good {Q : State → Prop} {t : Trace} (hS : S.Valid) (hc : c.Valid S)
    (h : Path S c Q s t s') (hs : s.Good S c) : s'.Good S c := by
  induction h with
  | nil => exact hs
  | cons _ h _ ih => exact ih (step_good hS hc hs h)

/-! ## Facts about an open repeat of a valid score -/

/-- The two forms of an open repeat. -/
theorem Score.Valid.open_form (hS : S.Valid) (ho : o ∈ S.repeats) (hk : o.rounds = .open) :
    o.endings = [] ∨ ∃ again exit, o.endings = [again, exit] ∧ again.selector = .again ∧
      exit.selector = .exit ∧ o.first < again.first ∧ again.first ≤ again.last ∧
      exit.first = again.last + 1 ∧ exit.first ≤ exit.last ∧ exit.last = o.last := by
  obtain ⟨_, _, h1, h2⟩ := hS.repeats o ho
  unfold Repeat.RoundsAgree at h2
  simp only [hk] at h2
  unfold Repeat.EndingsPlaced at h1
  split at h2
  · rename_i h; exact .inl h
  · rename_i a b h
    simp only [h, Contiguous] at h1
    exact .inr ⟨a, b, h, h2.1, h2.2.1, h2.2.2, h1.2.2.1, h1.2.2.2.1, h1.2.2.2.2.1, by omega⟩
  · exact h2.elim

/-- A repeat that contains a measure of an open repeat is that repeat. -/
theorem Score.Valid.open_alone (hS : S.Valid) (ho : o ∈ S.repeats) (hk : o.rounds = .open)
    {r : Repeat} {m : Nat} (hr : r ∈ S.repeats) (hm : r.Contains m) (hm' : o.Contains m) :
    r = o := by
  rcases (hS.openRepeats o ho hk).1 r hr with h | h | h
  · exact h
  · simp only [Repeat.Contains] at *; omega
  · simp only [Repeat.Contains] at *; omega

/-- A jump lies wholly before or wholly after an open repeat. -/
theorem Score.Valid.open_jump (hS : S.Valid) (ho : o ∈ S.repeats) (hk : o.rounds = .open)
    {j : Jump} (hj : j ∈ S.jumps) :
    (j.leaves.measure < o.first ∧ (S.lands j).measure < o.first) ∨
    (o.last < j.leaves.measure ∧ o.last < (S.lands j).measure) := by
  have h1 := (hS.openRepeats o ho hk).2 j hj
  have h2 := (hS.repeats o ho).2.1
  have h3 := (hS.repeats o ho).1
  have h4 := (hS.jumps j hj).1.2
  have h5 := hS.lands_cases j
  unfold Score.dest at h1
  simp only [Repeat.start, Score.endOf, LT.lt, Score.HasCut] at h1 h5
  split at h1
  · rename_i hto
    have h6 : S.lands j = S.finish := by simp [Score.lands, hto, Score.resolve]
    simp only [h6, Score.finish] at *
    simp only [Nat.lt_eq] at *
    rcases h1 with h1 | ⟨h1 | ⟨h, h'⟩, _⟩
    · omega
    · omega
    · rw [← h] at h4; omega
  · simp only [Nat.lt_eq] at *
    rcases h1 with h1 | ⟨h1, h1'⟩
    · left; omega
    · right
      constructor
      · rcases h1 with h | ⟨h, h'⟩
        · exact h
        · rw [← h] at h4; omega
      · rcases h1' with h | ⟨h, h'⟩
        · exact h
        · rcases h5 with h5 | h5
          · have := h5.2; rw [← h] at this; omega
          · rw [h5] at h; simp only [Score.finish] at h; omega

theorem Score.Valid.nodup (hS : S.Valid) : S.repeats.Nodup := by
  refine List.Pairwise.imp_of_mem ?_ hS.nesting
  rintro r q hr hq h rfl
  have := (hS.repeats r hr).1
  omega

/-- The only repeat that contains a measure of an open repeat, as a list. -/
theorem Score.Valid.open_filter (hS : S.Valid) (ho : o ∈ S.repeats) (hk : o.rounds = .open)
    {m : Nat} (hm : o.Contains m) : S.repeats.filter (·.Contains m) = [o] := by
  have h1 : (S.repeats.filter (·.Contains m)).Nodup := hS.nodup.filter _
  have h2 : ∀ r, r ∈ S.repeats.filter (·.Contains m) ↔ r = o := by
    intro r
    simp only [List.mem_filter, decide_eq_true_eq]
    exact ⟨fun h => hS.open_alone ho hk h.1 h.2 hm, by rintro rfl; exact ⟨ho, hm⟩⟩
  match h : S.repeats.filter (·.Contains m) with
  | [] => have := (h2 o).2 rfl; rw [h] at this; cases this
  | [r] => have := (h2 r).1 (by simp [h]); rw [h, this]
  | a :: b :: l =>
    have ha := (h2 a).1 (by simp [h])
    have hb := (h2 b).1 (by simp [h])
    rw [h, ha, hb] at h1
    simp at h1

/-- A measure of an open repeat has only two route cuts. -/
theorem Score.Valid.open_routeCuts (hS : S.Valid) (ho : o ∈ S.repeats) (hk : o.rounds = .open)
    {m x : Nat} (hm : o.Contains m) (hx : x ∈ S.routeCuts m) : x = 0 ∨ x = S.length m := by
  simp only [Score.routeCuts, List.mem_cons, List.mem_map, List.mem_filter, List.mem_append,
    decide_eq_true_eq] at hx
  simp only [Repeat.Contains] at hm
  rcases hx with h | h | ⟨a, ⟨⟨j, hj, rfl⟩ | ⟨j, hj, rfl⟩, h⟩, _⟩
  · exact .inl h
  · exact .inr h
  · have := hS.open_jump ho hk hj; omega
  · have := hS.open_jump ho hk hj; omega

/-- No jump leaves from a measure of an open repeat. -/
theorem Score.Valid.open_no_match (hS : S.Valid) (ho : o ∈ S.repeats) (hk : o.rounds = .open)
    (hm : o.Contains s.here.measure) {j : Jump} (hj : j ∈ S.jumps) : ¬ s.Matches j := by
  intro h
  have h1 := hS.open_jump ho hk hj
  simp only [Repeat.Contains] at hm
  rw [h.1] at h1
  omega

theorem open_no_clash (hS : S.Valid) (ho : o ∈ S.repeats) (hk : o.rounds = .open)
    (hm : o.Contains s.here.measure) : ¬ Clash S c s := by
  rintro ⟨_, _, before, j, after, h, _, h', _⟩
  exact hS.open_no_match ho hk hm (by simp [h]) h'

/-! ## Inside a round -/

/-- The state at the start of measure `m` in round `k` of `n`. `s₀` is the state in which the
traversal entered `o`, and `g` gives the visits already made to the measures of `o`. -/
structure InRound (c : Choices) (o : Repeat) (n : Nat) (s₀ : State) (k : Nat) (g : Nat → Nat)
    (m : Nat) (s : State) : Prop where
  here : s.here = ⟨m, 0⟩
  visit : s.visit = none
  same : Same o s₀ s
  passes : s.entryPasses c o = n
  pass : s.entryPass c o = k
  counted : s.counted o + (if s.active o then 0 else 1) = k
  begun : ∀ x, o.Contains x → s.begun x = g x

theorem InRound.congr {n k m : Nat} {g g' : Nat → Nat} (h : InRound c o n s₀ k g m s)
    (hg : ∀ x, o.Contains x → g x = g' x) : InRound c o n s₀ k g' m s :=
  { h with begun := fun x hx => (h.begun x hx).trans (hg x hx) }

/-- The state at the end of measure `m` in round `k` of `n`. -/
structure Played (S : Score) (o : Repeat) (n : Nat) (s₀ : State) (k : Nat) (g : Nat → Nat)
    (m : Nat) (s : State) : Prop where
  here : s.here = ⟨m, S.length m⟩
  visit : s.visit = some (roundVisit S o s₀.navigationRound k (g m + 1) m)
  same : Same o s₀ s
  active : s.active o = true
  passes : s.passes o = n
  pass : s.pass o = k
  counted : s.counted o = k
  begun : ∀ x, o.Contains x → s.begun x = if x = m then g x + 1 else g x

variable {n k m : Nat} {g : Nat → Nat}

/-- An open repeat takes the ending in round `k` of `n`. -/
def TakenIn (k n : Nat) (e : Ending) : Prop :=
  e.selector = .again ∧ k < n ∨ e.selector = .exit ∧ ¬ k < n

theorem InRound.play (hS : S.Valid) (ho : o ∈ S.repeats) (hk : o.rounds = .open)
    (h : InRound c o n s₀ k g m s) (hm : o.Contains m)
    (ht : ∀ e ∈ o.endings, e.first = m → TakenIn k n e) :
    ∃ s₁, Step S c s .play none s₁ ∧ Played S o n s₀ k g m s₁ := by
  have hl := (hS.repeats o ho).2.1
  have hcount : m < S.count := by simp only [Repeat.Contains] at hm; omega
  have hpos := hS.length_pos hcount
  have hh : s.here.measure = m := by rw [h.here]
  have hho : s.here.offset = 0 := by rw [h.here]
  have hoth : ∀ r, r ∈ S.repeats ∧ r.Contains s.here.measure → r = o :=
    fun r hr => hS.open_alone ho hk hr.1 (hh ▸ hr.2) hm
  have hno : ∀ r, r ≠ o → decide (r ∈ S.repeats ∧ r.Contains s.here.measure) = false :=
    fun r hr => decide_eq_false fun h' => hr (hoth r h')
  have hyes : decide (o ∈ S.repeats ∧ o.Contains s.here.measure) = true :=
    decide_eq_true ⟨ho, hh ▸ hm⟩
  refine ⟨s.play S c (S.length m), .play _ ?_ ?_ ?_ ?_ ?_ ?_ ?_ ?_, ?_⟩
  · simp only [State.Ended, hh]; omega
  · rintro r e ⟨h1, h2, _, h4, h5, h6⟩
    obtain rfl := hoth r ⟨h1, h2⟩
    refine h6 ?_
    rcases ht e h4 (h5.trans hh) with ⟨h7, h8⟩ | ⟨h7, h8⟩ <;>
      simp only [State.Taken, h7, h.passes, h.pass] <;> exact h8
  · exact fun j hj hf => hS.open_no_match ho hk (hh ▸ hm) hj hf.1
  · rintro r ⟨_, _, h', _⟩; rw [hh, hho] at h'; omega
  · rw [hh, hho]; omega
  · simp [Score.routeCuts, hh]
  · rw [hho]; exact hpos
  · intro y hy hlt
    rw [hh] at hy
    rw [hho] at hlt
    rcases hS.open_routeCuts ho hk hm hy with h' | h' <;> omega
  · have hs := h.same
    have hp := h.passes
    have hq := h.pass
    have hct := h.counted
    refine ⟨by simp only [State.play, hh], ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · simp only [State.play, h.visit, hh, hho, hS.open_filter ho hk hm, List.map_cons,
        List.map_nil, h.begun m hm, ← hs.round, roundVisit, Option.some.injEq, Visit.mk.injEq,
        true_and, List.cons.injEq, Prod.mk.injEq, and_true]
      rw [hh] at hyes
      cases ha : s.active o with
      | true =>
        simp only [State.entryPass, ha, ite_true] at hq hct
        simp only [Bool.not_true, Bool.and_false, Bool.false_eq_true, ite_false]
        omega
      | false =>
        simp only [ha, Bool.false_eq_true, ite_false] at hct
        simp only [hyes, Bool.not_false, Bool.and_true, ite_true]
        omega
    · refine hs.trans ⟨?_, rfl, ?_, ?_, ?_, ?_, ?_, fun _ _ => rfl, ?_⟩
      · intro a ha
        have : a ≠ s.here := by rintro rfl; exact ha (hh ▸ hm)
        simp only [State.play, State.arrive, this, ite_false]
      · intro r hr; simp only [State.play, hno r hr, Bool.false_and, Bool.or_false]
      · intro r hr
        simp only [State.play, State.arrive, hno r hr, Bool.false_and, Bool.false_eq_true,
          ite_false]
      · intro r hr; simp only [State.play, hno r hr, Bool.false_and, Bool.false_eq_true, ite_false]
      · intro r hr; simp only [State.play, hno r hr, Bool.false_and, Bool.false_eq_true, ite_false]
      · intro r hr; simp only [State.play, hno r hr, Bool.or_false]
      · intro x hx
        have : x ≠ s.here.measure := by rintro rfl; exact hx (hh ▸ hm)
        simp only [State.play, this, false_and, ite_false]
    · simp only [State.play, hyes, Bool.true_and]; cases s.active o <;> rfl
    · cases ha : s.active o with
      | true =>
        simp only [State.entryPasses, ha, ite_true] at hp
        simp only [State.play, State.arrive, ha, Bool.not_true, Bool.and_false,
          Bool.false_eq_true, ite_false, hp]
      | false =>
        simp only [State.play, State.arrive, ha, hyes, Bool.not_false, Bool.and_true, ite_true, hp]
    · cases ha : s.active o with
      | true =>
        simp only [State.entryPass, ha, ite_true] at hq
        simp only [State.play, ha, Bool.not_true, Bool.and_false, Bool.false_eq_true, ite_false, hq]
      | false => simp only [State.play, ha, hyes, Bool.not_false, Bool.and_true, ite_true, hq]
    · cases ha : s.active o with
      | true =>
        simp only [ha, ite_true] at hct
        simp only [State.play, ha, Bool.not_true, Bool.and_false, Bool.false_eq_true, ite_false]
        omega
      | false =>
        simp only [ha, Bool.false_eq_true, ite_false] at hct
        simp only [State.play, ha, hyes, Bool.not_false, Bool.and_true, ite_true]
        omega
    · intro x hx
      simp only [State.play, h.visit, hh, and_true, h.begun x hx]

/-- The traversal has left the repeat at its end. -/
structure Left (o : Repeat) (s₀ s : State) : Prop where
  here : s.here = ⟨o.last + 1, 0⟩
  visit : s.visit = none
  same : Same o s₀ s

theorem Played.no_skip (hS : S.Valid) (ho : o ∈ S.repeats) (hm : o.Contains m)
    (h : Played S o n s₀ k g m s) (r : Repeat) (e : Ending) : ¬ s.Skips S c r e := by
  rintro ⟨_, _, h', _⟩
  have hl := (hS.repeats o ho).2.1
  have hcount : m < S.count := by simp only [Repeat.Contains] at hm; omega
  have := hS.length_pos hcount
  rw [h.here] at h'
  simp only at h'
  omega

/-- At the end of a measure at which `o` does not return, the traversal goes on. -/
theorem Played.go_on (hS : S.Valid) (ho : o ∈ S.repeats) (hk : o.rounds = .open)
    (hg : s.Good S c) (hm : o.Contains m) (h : Played S o n s₀ k g m s) (hr : ¬(k < n ∧ o.ReturnsAt k m)) :
    ∃ s₁, Step S c s .nextMeasure (some (roundVisit S o s₀.navigationRound k (g m + 1) m)) s₁ ∧
      (m = o.last → Left o s₀ s₁) ∧
      (m ≠ o.last → InRound c o n s₀ k (fun x => if x = m then g x + 1 else g x) (m + 1) s₁) := by
  have hh : s.here.measure = m := by rw [h.here]
  have hl := (hS.repeats o ho).2.1
  have hs : Same o s₀ s.nextMeasure := by
    refine h.same.trans ⟨?_, rfl, ?_, fun _ _ => rfl, fun _ _ => rfl, fun _ _ => rfl,
      fun _ _ => rfl, fun _ _ => rfl, fun _ _ => rfl⟩
    · intro a ha
      have : a ≠ s.here := by rintro rfl; exact ha (hh ▸ hm)
      simp only [State.nextMeasure, State.arrive, this, ite_false]
    · intro r hr'
      simp only [State.nextMeasure, hh]
      cases ha : s.active r with
      | false => rfl
      | true =>
        have hr'' := (hg.repeats r ha).mem
        have hne : r.last ≠ m := fun he => hr' <| hS.open_alone ho hk (m := m) hr''
          ⟨by have := (hS.repeats r hr'').1; omega, by omega⟩ hm
        simp [hne]
  refine ⟨s.nextMeasure, h.visit ▸ .nextMeasure ?_ (h.no_skip hS ho hm) ?_ ?_ ?_, ?_, ?_⟩
  · simp only [State.Ended, hh]; simp only [Repeat.Contains] at hm; omega
  · exact fun j hj hf => hS.open_no_match ho hk (hh ▸ hm) hj hf.1
  · rintro r ⟨h1, h2, _, h4, h5, h6⟩
    obtain rfl := hS.open_alone ho hk h1 (hh ▸ h2) hm
    rw [h.passes, h.pass] at h5
    rw [h.pass, hh] at h6
    exact hr ⟨h5, h6⟩
  · rw [h.here]
  · intro hlast
    exact ⟨by simp only [State.nextMeasure, hh, hlast], rfl, hs⟩
  · intro hlast
    have ha : s.nextMeasure.active o = true := by
      simp only [State.nextMeasure, h.active, Bool.true_and, decide_eq_true_eq, hh]
      exact fun h => hlast h.symm
    exact {
      here := by simp only [State.nextMeasure, hh]
      visit := rfl
      same := hs
      passes := by simp only [State.entryPasses, ha, ite_true]; exact h.passes
      pass := by simp only [State.entryPass, ha, ite_true]; exact h.pass
      counted := by simp only [ha, ite_true]; exact h.counted
      begun := h.begun }

/-- At the end of the measure at which `o` returns, the traversal goes back to its start. -/
theorem Played.go_back (hS : S.Valid) (ho : o ∈ S.repeats) (hk : o.rounds = .open)
    (hg : s.Good S c) (hm : o.Contains m) (h : Played S o n s₀ k g m s) (hr : k < n)
    (hr' : o.ReturnsAt k m) :
    ∃ s₁, Step S c s (.back o) (some (roundVisit S o s₀.navigationRound k (g m + 1) m)) s₁ ∧
      InRound c o n s₀ (k + 1) (fun x => if x = m then g x + 1 else g x) o.first s₁ := by
  have hh : s.here.measure = m := by rw [h.here]
  have hl := (hS.repeats o ho).2.1
  have ha : (s.back o).active o = true := by simp [State.back, h.active]
  refine ⟨s.back o, h.visit ▸ .back o ?_ (h.no_skip hS ho hm) ?_ ?_ ?_, ?_⟩
  · simp only [State.Ended, hh]; simp only [Repeat.Contains] at hm; omega
  · exact fun j hj hf => hS.open_no_match ho hk (hh ▸ hm) hj hf.1
  · exact ⟨ho, hh ▸ hm, by rw [h.here], h.active, by rw [h.pass, h.passes]; exact hr,
      by rw [h.pass, hh]; exact hr'⟩
  · rintro r ⟨h1, h2, _⟩
    obtain rfl := hS.open_alone ho hk h1 (hh ▸ h2) hm
    exact ⟨Nat.le_refl _, Nat.le_refl _⟩
  · exact {
      here := rfl
      visit := rfl
      same := by
        refine h.same.trans ⟨?_, rfl, ?_, fun _ _ => rfl, ?_, ?_, fun _ _ => rfl,
          fun _ _ => rfl, fun _ _ => rfl⟩
        · intro a ha
          have : a ≠ s.here := by rintro rfl; exact ha (hh ▸ hm)
          simp only [State.back, State.arrive, this, ite_false]
        · intro r hr'
          simp only [State.back]
          cases ha : s.active r with
          | false => rfl
          | true =>
            have hr'' := (hg.repeats r ha).mem
            have hne : ¬ r.Inside o := fun he => hr' <| hS.open_alone ho hk (m := r.first) hr''
              ⟨Nat.le_refl _, (hS.repeats r hr'').1⟩
              ⟨he.1, by have := (hS.repeats r hr'').1; have := he.2; omega⟩
            simp [hne]
        · intro r hr'; simp only [State.back, hr', ite_false]
        · intro r hr'; simp only [State.back, hr', ite_false]
      passes := by simp only [State.entryPasses, ha, ite_true]; exact h.passes
      pass := by
        simp only [State.entryPass, ha, ite_true]; simp only [State.back, ite_true, h.pass]
      counted := by simp only [ha, ite_true]; simp only [State.back, ite_true, h.counted]
      begun := h.begun }

/-! ## Rounds -/

/-- `g` after `n` more measures from `m` on have been visited. -/
def bump (g : Nat → Nat) (m n : Nat) : Nat → Nat :=
  fun x => if m ≤ x ∧ x < m + n then g x + 1 else g x

/-- The condition of every state inside `o`. -/
abbrev Within (o : Repeat) (s : State) : Prop := o.Contains s.here.measure

/-- Some measures of a round, none of which is the last of `o` or one where it returns. -/
theorem InRound.pass_over (hS : S.Valid) (hc : c.Valid S) (ho : o ∈ S.repeats)
    (hk : o.rounds = .open) {ord : Nat} (l : Nat) :
    ∀ {m : Nat} {g : Nat → Nat} {s : State}, s.Good S c → InRound c o n s₀ k g m s →
      o.first ≤ m → m + l ≤ o.last →
      (∀ x, m ≤ x → x < m + l → (∀ e ∈ o.endings, e.first = x → TakenIn k n e) ∧
        ¬(k < n ∧ o.ReturnsAt k x) ∧ g x + 1 = ord) →
      ∃ s', Path S c (Within o) s (passOver S o s₀.navigationRound k ord m l) s' ∧
        InRound c o n s₀ k (bump g m l) (m + l) s' := by
  induction l with
  | zero =>
    intro m g s hg h _ _ _
    refine ⟨s, .nil s, h.congr fun x _ => ?_⟩
    have : ¬(m ≤ x ∧ x < m + 0) := by omega
    simp only [bump, this, ite_false]
  | succ l ih =>
    intro m g s hg h hm1 hm2 hall
    have hm : o.Contains m := ⟨hm1, by omega⟩
    obtain ⟨h1, h2, h3⟩ := hall m (Nat.le_refl _) (by omega)
    obtain ⟨s₁, hs₁, hp⟩ := h.play hS ho hk hm h1
    have hg₁ := step_good hS hc hg hs₁
    obtain ⟨s₂, hs₂, _, hi⟩ := hp.go_on hS ho hk hg₁ hm h2
    have hg₂ := step_good hS hc hg₁ hs₂
    obtain ⟨s₃, hs₃, hi₃⟩ := ih hg₂ (hi (by omega)) (by omega) (by omega) (by
      intro x hx1 hx2
      obtain ⟨h4, h5, h6⟩ := hall x (by omega) (by omega)
      refine ⟨h4, h5, ?_⟩
      have : x ≠ m := by omega
      simp only [this, ite_false, h6])
    rw [h3] at hs₂
    refine ⟨s₃, ?_, ?_⟩
    · have hw : Within o s := by simp only [Within, h.here]; exact hm
      have hw₁ : Within o s₁ := by simp only [Within, hp.here]; exact hm
      have := Path.cons (Q := Within o) hw hs₁ (.cons hw₁ hs₂ hs₃)
      simpa [passOver, List.range'_succ] using this
    · rw [show m + (l + 1) = m + 1 + l by omega]
      refine hi₃.congr fun x _ => ?_
      simp only [bump]
      by_cases hx : x = m
      · subst hx
        have h7 : ¬(x + 1 ≤ x ∧ x < x + 1 + l) := by omega
        have h8 : x ≤ x ∧ x < x + (l + 1) := by omega
        rw [ite_eq_right h7, ite_eq_left h8]
        simp
      · by_cases h7 : m + 1 ≤ x ∧ x < m + 1 + l
        · have h8 : m ≤ x ∧ x < m + (l + 1) := by omega
          simp only [h7, h8, and_self, ite_true, hx, ite_false]
        · have h8 : ¬(m ≤ x ∧ x < m + (l + 1)) := by omega
          rw [ite_eq_right h7, ite_eq_right h8]
          simp only [hx, ite_false]

/-- The rest of the last round, up to the end of `o`. -/
theorem InRound.leave (hS : S.Valid) (hc : c.Valid S) (ho : o ∈ S.repeats)
    (hk : o.rounds = .open) {ord : Nat} (hg : s.Good S c) (h : InRound c o n s₀ k g m s)
    (hm1 : o.first ≤ m) (hm2 : m ≤ o.last)
    (hall : ∀ x, m ≤ x → x ≤ o.last → (∀ e ∈ o.endings, e.first = x → TakenIn k n e) ∧
      ¬(k < n ∧ o.ReturnsAt k x) ∧ g x + 1 = ord) :
    ∃ s', Path S c (Within o) s
        (passOver S o s₀.navigationRound k ord m (o.last + 1 - m)) s' ∧ Left o s₀ s' := by
  obtain ⟨s₁, hs₁, h₁⟩ := h.pass_over hS hc ho hk (ord := ord) (o.last - m) hg hm1 (by omega)
    fun x hx1 hx2 => hall x hx1 (by omega)
  rw [show m + (o.last - m) = o.last by omega] at h₁
  have hg₁ := hs₁.good hS hc hg
  have hl : o.Contains o.last := ⟨by omega, Nat.le_refl _⟩
  obtain ⟨h2, h3, h4⟩ := hall o.last hm2 (Nat.le_refl _)
  obtain ⟨s₂, hs₂, hp⟩ := h₁.play hS ho hk hl h2
  have hg₂ := step_good hS hc hg₁ hs₂
  obtain ⟨s₃, hs₃, hleft, _⟩ := hp.go_on hS ho hk hg₂ hl h3
  have hb : bump g m (o.last - m) o.last = g o.last := by
    have : ¬(m ≤ o.last ∧ o.last < m + (o.last - m)) := by omega
    simp only [bump, this, ite_false]
  rw [hb, h4] at hs₃
  refine ⟨s₃, ?_, hleft rfl⟩
  have hw₁ : Within o s₁ := by simp only [Within, h₁.here]; exact hl
  have hw₂ : Within o s₂ := by simp only [Within, hp.here]; exact hl
  have := hs₁.append (.cons hw₁ hs₂ (.cons hw₂ hs₃ (.nil _)))
  rw [show o.last + 1 - m = (o.last - m) + 1 by omega]
  have hr : List.range' m (o.last - m + 1) = List.range' m (o.last - m) ++ [o.last] := by
    rw [List.range'_concat]
    simp only [List.append_cancel_left_eq, List.cons.injEq, and_true]
    omega
  simpa only [passOver, hr, List.flatMap_append, List.flatMap_cons, List.flatMap_nil,
    List.append_nil] using this

end MuJSON.Routes
