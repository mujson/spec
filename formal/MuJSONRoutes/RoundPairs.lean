/-!
# How many rounds of an open repeat stand for every number (choices, Section 4)

A check that looks at one round, or at one round and the next, sees of each round only which
of the pass lists written in the repeat contain its number, and whether it is the last round
(`open_repeat` and `roundTrace_visits` show that a round depends on nothing else). `RoundView` is this.

* `pairs_covered`: the numbers of rounds up to *M* + 3 show every pair of consecutive rounds
  that any number of rounds shows.
* `pairs_need_three_more`: *M* + 2 does not do, for any *M*.
* `rounds_covered`: for checks of single rounds *M* + 2 is enough; `rounds_need_two_more`:
  *M* + 1 is not.

These theorems say nothing about a check that compares three rounds, or two rounds that do
not follow each other.
-/

namespace MuJSON.Routes

/-- What a check sees of round `k` of `n`: for each pass list `ps` written in the repeat,
whether it contains `k`; and whether the round is the last. -/
def roundView (lists : List (List Nat)) (n k : Nat) : List Bool × Bool :=
  (lists.map fun ps => decide (k ∈ ps), decide (k = n))

/-- The pair of round `k` of `n` and the round after it occurs with `n'` rounds. -/
def PairOccurs (lists : List (List Nat)) (n k n' : Nat) : Prop :=
  ∃ k', 1 ≤ k' ∧ k' < n' ∧ roundView lists n k = roundView lists n' k' ∧
    roundView lists n (k + 1) = roundView lists n' (k' + 1)

/-- Round `k` of `n` occurs with `n'` rounds. -/
def RoundOccurs (lists : List (List Nat)) (n k n' : Nat) : Prop :=
  ∃ k', 1 ≤ k' ∧ k' ≤ n' ∧ roundView lists n k = roundView lists n' k'

variable {lists : List (List Nat)} {M : Nat}

/-- Rounds after the largest written pass number look alike. -/
theorem roundView_eq (hM : ∀ ps ∈ lists, ∀ p ∈ ps, p ≤ M) {n k n' k' : Nat}
    (h : k = k' ∨ M < k ∧ M < k') (hlast : k = n ↔ k' = n') :
    roundView lists n k = roundView lists n' k' := by
  simp only [roundView, hlast, Prod.mk.injEq, and_true]
  refine List.map_congr_left fun ps hps => ?_
  rcases h with rfl | ⟨h1, h2⟩
  · rfl
  · have h3 : k ∉ ps := fun h => absurd (hM ps hps k h) (by omega)
    have h4 : k' ∉ ps := fun h => absurd (hM ps hps k' h) (by omega)
    simp only [h3, h4]

/-- **T4, consecutive rounds.** Let `M` be at least every pass number written in the repeat.
For every number `n` of rounds there is a number `n' ≤ M + 3` with which every pair of
consecutive rounds of `n` occurs. -/
theorem pairs_covered (hM : ∀ ps ∈ lists, ∀ p ∈ ps, p ≤ M) (n : Nat) (hn : 1 ≤ n) :
    ∃ n', 1 ≤ n' ∧ n' ≤ M + 3 ∧ ∀ k, 1 ≤ k → k < n → PairOccurs lists n k n' := by
  by_cases h : n ≤ M + 3
  · exact ⟨n, hn, h, fun k h1 h2 => ⟨k, h1, h2, rfl, rfl⟩⟩
  · refine ⟨M + 3, by omega, Nat.le_refl _, fun k h1 h2 => ?_⟩
    by_cases h3 : k ≤ M
    · exact ⟨k, h1, by omega, roundView_eq hM (.inl rfl) (by omega),
        roundView_eq hM (.inl rfl) (by omega)⟩
    · by_cases h4 : k + 1 = n
      · exact ⟨M + 2, by omega, by omega, roundView_eq hM (by omega) (by omega),
          roundView_eq hM (by omega) (by omega)⟩
      · exact ⟨M + 1, by omega, by omega, roundView_eq hM (by omega) (by omega),
          roundView_eq hM (by omega) (by omega)⟩

/-- **`M + 3` is the least bound.** For every `M` there is a repeat whose largest written
pass number is `M` (one record on the passes 1 to `M`; none when `M = 0`) and in which a pair
of consecutive rounds of `M + 3` occurs with no smaller number of rounds: the rounds `M + 1`
and `M + 2`, neither of which is the last. -/
theorem pairs_need_three_more (M : Nat) :
    ∀ n', n' ≤ M + 2 → ¬ PairOccurs [(List.range M).map (· + 1)] (M + 3) (M + 1) n' := by
  rintro n' hn' ⟨k', h1, h2, h3, h4⟩
  simp only [roundView, List.map_cons, List.map_nil, Prod.mk.injEq, List.cons.injEq, and_true,
    decide_eq_decide, List.mem_map, List.mem_range] at h3 h4
  have h5 : ¬ ∃ a, a < M ∧ a + 1 = k' := fun h => by
    obtain ⟨a, h6, h7⟩ := h3.1.2 h; omega
  have h6 : ¬(k' - 1 < M) := fun h => h5 ⟨k' - 1, h, by omega⟩
  omega

/-- For checks of single rounds, `M + 2` rounds are enough. -/
theorem rounds_covered (hM : ∀ ps ∈ lists, ∀ p ∈ ps, p ≤ M) (n : Nat) (hn : 1 ≤ n) :
    ∃ n', 1 ≤ n' ∧ n' ≤ M + 2 ∧ ∀ k, 1 ≤ k → k ≤ n → RoundOccurs lists n k n' := by
  by_cases h : n ≤ M + 2
  · exact ⟨n, hn, h, fun k h1 h2 => ⟨k, h1, h2, rfl⟩⟩
  · refine ⟨M + 2, by omega, Nat.le_refl _, fun k h1 h2 => ?_⟩
    by_cases h3 : k ≤ M
    · exact ⟨k, h1, by omega, roundView_eq hM (.inl rfl) (by omega)⟩
    · by_cases h4 : k = n
      · exact ⟨M + 2, by omega, by omega, roundView_eq hM (by omega) (by omega)⟩
      · exact ⟨M + 1, by omega, by omega, roundView_eq hM (by omega) (by omega)⟩

/-- And `M + 1` rounds are not: a round after `M` that is not the last is missing. -/
theorem rounds_need_two_more (M : Nat) :
    ∀ n', n' ≤ M + 1 → ¬ RoundOccurs [(List.range M).map (· + 1)] (M + 2) (M + 1) n' := by
  rintro n' hn' ⟨k', h1, h2, h3⟩
  simp only [roundView, List.map_cons, List.map_nil, Prod.mk.injEq, List.cons.injEq, and_true,
    decide_eq_decide, List.mem_map, List.mem_range] at h3
  have h5 : ¬ ∃ a, a < M ∧ a + 1 = k' := fun h => by
    obtain ⟨a, h6, h7⟩ := h3.1.2 h; omega
  have h6 : ¬(k' - 1 < M) := fun h => h5 ⟨k' - 1, h, by omega⟩
  omega

end MuJSON.Routes
