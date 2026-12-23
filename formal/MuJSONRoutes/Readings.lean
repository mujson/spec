import MuJSONRoutes.OpenRounds

/-!
# The checked readings and the decision (choices, Section 1.2), as far as they concern routes

`Score.readings` lists the combinations of route choices, with a largest number of rounds for
each open repeat. `readings_complete` shows that the list leaves out no combination, and
`accepted_iff` that checking the clash rule on it is enough for every reading, also for
those with more rounds. `Score.accepted` decides acceptance.
-/

namespace MuJSON.Routes

/-- Every way to take or leave the optional cuts of a list of jumps. -/
def takings : List Jump → List (Jump → Bool)
  | [] => [fun _ => false]
  | j :: js =>
    if j.optional then
      (takings js).flatMap fun f => [false, true].map fun b i => if i = j then b else f i
    else takings js

/-- The numbers of passes tried for an optional or open repeat: 2 and 1, or every number
from 1 to `most` (choices, Section 1.1: *M* + 3). -/
def tried (most : Repeat → Nat) (r : Repeat) : List Nat :=
  if r.rounds = .optional then [2, 1] else (List.range (most r)).map (· + 1)

/-- Every way to give the optional and open repeats of a list one of the tried numbers of
passes. -/
def roundings (most : Repeat → Nat) : List Repeat → List (Repeat → Nat)
  | [] => [fun _ => 2]
  | r :: rs =>
    if r.IsChoice then
      (tried most r).flatMap fun n => (roundings most rs).map fun f q => if q = r then n else f q
    else roundings most rs

/-- Every combination of the route choices, with at most `most r` rounds for an open
repeat `r`. -/
def Score.readings (S : Score) (most : Repeat → Nat) : List Choices :=
  (takings S.jumps).flatMap fun f => (roundings most S.repeats).map fun g => ⟨f, g⟩

instance (S : Score) (c : Choices) : Decidable (c.Valid S) :=
  inferInstanceAs (Decidable (∀ r ∈ S.repeats, (_ → _) ∧ (_ → _)))

variable {S : Score} {c c' : Choices} {most : Repeat → Nat}

/-! ## The list is complete -/

theorem takings_complete (f : Jump → Bool) (js : List Jump) :
    ∃ g ∈ takings js, ∀ j ∈ js, j.optional → g j = f j := by
  induction js with
  | nil => exact ⟨fun _ => false, by simp [takings], by simp⟩
  | cons j js ih =>
    obtain ⟨g, hg, h⟩ := ih
    unfold takings
    by_cases ho : j.optional = true
    · refine ⟨fun i => if i = j then f j else g i, ?_, ?_⟩
      · simp only [ho, ite_true, List.mem_flatMap]
        exact ⟨g, hg, List.mem_map.2 ⟨f j, by cases f j <;> simp, rfl⟩⟩
      · intro i hi hio
        by_cases hij : i = j
        · simp [hij]
        · simp only [hij, ite_false]
          exact h i ((List.mem_cons.1 hi).resolve_left hij) hio
    · refine ⟨g, by simpa [ho] using hg, fun i hi hio => ?_⟩
      rcases List.mem_cons.1 hi with rfl | hi
      · exact absurd hio ho
      · exact h i hi hio

theorem roundings_complete (f : Repeat → Nat) (rs : List Repeat)
    (hf : ∀ r ∈ rs, r.IsChoice → f r ∈ tried most r) :
    ∃ g ∈ roundings most rs, ∀ r ∈ rs, r.IsChoice → g r = f r := by
  induction rs with
  | nil => exact ⟨fun _ => 2, by simp [roundings], by simp⟩
  | cons r rs ih =>
    obtain ⟨g, hg, h⟩ := ih fun q hq => hf q (by simp [hq])
    unfold roundings
    by_cases hr : r.IsChoice
    · refine ⟨fun q => if q = r then f r else g q, ?_, ?_⟩
      · simp only [hr, ite_true, List.mem_flatMap, List.mem_map]
        exact ⟨f r, hf r (by simp) hr, g, hg, rfl⟩
      · intro q hq hqc
        by_cases hqr : q = r
        · simp [hqr]
        · simp only [hqr, ite_false]
          exact h q ((List.mem_cons.1 hq).resolve_left hqr) hqc
    · refine ⟨g, by simpa [hr] using hg, fun q hq hqc => ?_⟩
      rcases List.mem_cons.1 hq with rfl | hq
      · exact absurd hqc hr
      · exact h q hq hqc

theorem roundings_tried (rs : List Repeat) :
    ∀ g ∈ roundings most rs, ∀ r ∈ rs, r.IsChoice → g r ∈ tried most r := by
  induction rs with
  | nil => simp
  | cons r rs ih =>
    intro g hg q hq hqc
    unfold roundings at hg
    split at hg
    · simp only [List.mem_flatMap, List.mem_map] at hg
      obtain ⟨n, hn, g', hg', rfl⟩ := hg
      by_cases hqr : q = r
      · subst hqr; simpa using hn
      · simp only [hqr, ite_false]
        exact ih g' hg' q ((List.mem_cons.1 hq).resolve_left hqr) hqc
    · rename_i hr
      rcases List.mem_cons.1 hq with rfl | hq
      · exact absurd hqc hr
      · exact ih g hg q hq hqc

/-- Every listed combination consists of choices that the choice points offer. -/
theorem readings_valid : ∀ c ∈ S.readings most, c.Valid S := by
  intro c hc r hr
  simp only [Score.readings, List.mem_flatMap, List.mem_map] at hc
  obtain ⟨f, _, g, hg, rfl⟩ := hc
  have h := roundings_tried S.repeats g hg r hr
  constructor
  · intro hk
    have := h (.inl hk)
    simp only [tried, hk, ite_true, List.mem_cons, List.not_mem_nil, or_false] at this
    exact this.symm
  · intro hk
    have := h (.inr hk)
    simp only [tried, hk, reduceCtorEq, ite_false, List.mem_map] at this
    obtain ⟨n, _, hn⟩ := this
    show 1 ≤ g r
    omega

/-- Two readings of a score with the same choices at its choice points. -/
def Choices.AgreeOn (S : Score) (c c' : Choices) : Prop :=
  (∀ j ∈ S.jumps, j.optional → c.takes j = c'.takes j) ∧
  ∀ r ∈ S.repeats, r.IsChoice → c.passes r = c'.passes r

theorem Choices.AgreeOn.at (h : c.AgreeOn S c') (m : Nat) : c.AgreeAt S c' m where
  takes := h.1
  given r hr _ := by
    unfold Choices.given
    cases hk : r.rounds with
    | fixed w => rfl
    | optional => exact h.2 r hr (.inl hk)
    | «open» => exact h.2 r hr (.inr hk)

theorem Choices.AgreeOn.symm (h : c.AgreeOn S c') : c'.AgreeOn S c :=
  ⟨fun j hj ho => (h.1 j hj ho).symm, fun r hr hk => (h.2 r hr hk).symm⟩

/-- **Every reading is in the list**, if it gives no open repeat more rounds than the list
does. -/
theorem readings_complete (hc : c.Valid S)
    (hm : ∀ r ∈ S.repeats, r.rounds = .open → c.passes r ≤ most r) :
    ∃ c' ∈ S.readings most, c.AgreeOn S c' := by
  obtain ⟨f, hf, h1⟩ := takings_complete c.takes S.jumps
  obtain ⟨g, hg, h2⟩ := roundings_complete (most := most) c.passes S.repeats (by
    intro r hr hk
    have h := hc r hr
    rcases hk with hk | hk
    · have := h.1 hk
      simp only [tried, hk, ite_true, List.mem_cons, List.not_mem_nil, or_false]; omega
    · have := h.2 hk
      simp only [tried, hk, reduceCtorEq, ite_false, List.mem_map, List.mem_range]
      exact ⟨c.passes r - 1, by have := hm r hr hk; omega, by omega⟩)
  refine ⟨⟨f, g⟩, ?_, fun j hj ho => (h1 j hj ho).symm, fun r hr hk => (h2 r hr hk).symm⟩
  simp only [Score.readings, List.mem_flatMap, List.mem_map]
  exact ⟨f, hf, g, hg, rfl⟩

theorem run_agreeOn (h : c.AgreeOn S c') {s : State} {t : Trace} (hr : Run S c s t) :
    Run S c' s t := by
  induction hr with
  | ended hE => exact .ended hE
  | step hs _ ih => exact .step (step_congr (h.at _) hs) ih

/-- Readings with the same choices at the choice points have the same trace. -/
theorem trace_agreeOn (hS : S.Valid) (hc : c.Valid S) (hc' : c'.Valid S)
    (h : c.AgreeOn S c') : S.trace c hS hc = S.trace c' hS hc' :=
  (run_iff hS hc' _).1 (run_agreeOn h ((run_iff hS hc _).2 rfl))

theorem clashFree_agreeOn (h : c.AgreeOn S c') : ClashFree S c ↔ ClashFree S c' := by
  have reach {c c' : Choices} (h : c.AgreeOn S c') {s : State} (hr : Reaches S c .initial s) :
      Reaches S c' .initial s := by
    induction hr with
    | refl => exact .refl _
    | step _ hs ih => exact .step ih (step_congr (h.at _) hs)
  constructor
  · exact fun hf s hr hx => hf s (reach h.symm hr) ((clash_congr (h.at _)).2 hx)
  · exact fun hf s hr hx => hf s (reach h hr) ((clash_congr (h.at _)).1 hx)

/-! ## Acceptance -/

/-- The choices with one round for the open repeats of a list. -/
def Choices.oneRound (c : Choices) : List Repeat → Choices
  | [] => c
  | r :: rs => if r.rounds = .open then (c.oneRound rs).withRounds r 1 else c.oneRound rs

theorem oneRound_spec (hS : S.Valid) (hc : c.Valid S) (rs : List Repeat)
    (h : ∀ r ∈ rs, r ∈ S.repeats) :
    (c.oneRound rs).Valid S ∧ (ClashFree S (c.oneRound rs) ↔ ClashFree S c) ∧
      ∀ r ∈ rs, r.rounds = .open → (c.oneRound rs).passes r = 1 := by
  induction rs with
  | nil => exact ⟨hc, Iff.rfl, by simp⟩
  | cons r rs ih =>
    obtain ⟨h1, h2, h3⟩ := ih fun q hq => h q (by simp [hq])
    unfold Choices.oneRound
    split
    · rename_i hk
      have hr := h r (by simp)
      refine ⟨withRounds_valid h1 hk (Nat.le_refl _), ?_, ?_⟩
      · rw [← h2, clashFree_withRounds (n' := (c.oneRound rs).passes r) hS h1 hr hk
          (Nat.le_refl _) ((h1 r hr).2 hk)]
        have : (c.oneRound rs).withRounds r ((c.oneRound rs).passes r) = c.oneRound rs := by
          have : (fun q => if q = r then (c.oneRound rs).passes r else (c.oneRound rs).passes q) =
              (c.oneRound rs).passes := by
            funext q; split
            · rename_i hq; rw [hq]
            · rfl
          simp only [Choices.withRounds, this]
        rw [this]
      · intro q hq hqk
        by_cases hqr : q = r
        · simp [Choices.withRounds, hqr]
        · simp only [Choices.withRounds, hqr, ite_false]
          exact h3 q ((List.mem_cons.1 hq).resolve_left hqr) hqk
    · rename_i hk
      refine ⟨h1, h2, fun q hq hqk => ?_⟩
      rcases List.mem_cons.1 hq with rfl | hq
      · exact absurd hqk hk
      · exact h3 q hq hqk

/-- **The clash rule has to be checked on the listed readings only**, whatever largest number
of rounds they give the open repeats (at least one). -/
theorem accepted_iff (hm : ∀ r, 1 ≤ most r) :
    Accepted S ↔ S.Valid ∧ ∀ c ∈ S.readings most, ClashFree S c := by
  constructor
  · rintro ⟨hS, h⟩
    exact ⟨hS, fun c hc => h c (readings_valid c hc)⟩
  · rintro ⟨hS, h⟩
    refine ⟨hS, fun c hc => ?_⟩
    obtain ⟨h1, h2, h3⟩ := oneRound_spec hS hc S.repeats fun _ h => h
    obtain ⟨c', hc', h4⟩ := readings_complete (most := most) h1 fun r hr hk => by
      rw [h3 r hr hk]; exact hm r
    exact h2.1 ((clashFree_agreeOn h4).2 (h c' hc'))

/-- The decision whether the routes of a score are accepted. -/
def Score.accepted (S : Score) : Bool :=
  if hS : S.Valid then
    (S.readings fun _ => 1).all fun c =>
      if hc : c.Valid S then clashFreeFrom S c hS hc .initial (initial_good hS) else false
  else false

/-- **T1. Every score is accepted or refused**: `Score.accepted` computes the answer. -/
theorem accepted_correct (S : Score) : S.accepted = true ↔ Accepted S := by
  rw [accepted_iff (most := fun _ => 1) fun _ => Nat.le_refl _]
  unfold Score.accepted
  split
  · rename_i hS
    simp only [hS, true_and, List.all_eq_true]
    refine forall_congr' fun c => forall_congr' fun hc => ?_
    have hv := readings_valid c hc
    simp only [hv, dite_true]
    exact clashFreeFrom_iff hS hv .initial (initial_good hS)
  · rename_i hS
    simp [hS]

instance (S : Score) : Decidable (Accepted S) := decidable_of_iff _ (accepted_correct S)

/-- **The play-order guarantee for routes (choices, Section 5).** Every accepted score has exactly one
sequence of visits for every reading: for every combination of its route choices, with any
number of rounds of its open repeats. The clash rule holds in all of them. -/
theorem play_order (h : Accepted S) (hc : c.Valid S) :
    ClashFree S c ∧ ∃ vs, (∃ t, Run S c .initial t ∧ t.visits = vs) ∧
      ∀ vs', (∃ t, Run S c .initial t ∧ t.visits = vs') → vs' = vs :=
  ⟨h.2 c hc, visits_unique h.1 hc⟩

end MuJSON.Routes
