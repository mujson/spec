import MuJSONRoutes.Termination

/-!
# Deciding the clash rule for one reading (choices, Section 2.4)
-/

namespace MuJSON.Routes

variable {S : Score} {c : Choices} {s s' : State}

/-- Whether the arrival clashes. -/
def clashes (S : Score) (c : Choices) (s : State) : Bool :=
  !decide (s.Ended S) && (skipOf S c s).isNone &&
  let matching := S.jumps.filter (s.Matches ·)
  matching.any (·.optional) && (decide (2 ≤ matching.length) || (backOf S s).isSome)

theorem backOf_isSome (hS : S.Valid) : (backOf S s).isSome ↔ ∃ r, s.Returns S r := by
  cases h : backOf S s with
  | none => simpa using backOf_none h
  | some r => simpa using ⟨r, (backOf_some hS h).1⟩

theorem skipOf_isNone (hS : S.Valid) : (skipOf S c s).isNone ↔ ∀ r e, ¬ s.Skips S c r e := by
  cases h : skipOf S c s with
  | none => simpa using skipOf_none hS h
  | some p =>
    simp only [Option.isNone_some, Bool.false_eq_true, false_iff]
    intro h'
    exact h' _ _ (skipOf_some hS (r := p.1) (e := p.2) h).1

theorem clashes_iff (hS : S.Valid) : clashes S c s = true ↔ Clash S c s := by
  simp only [clashes, Clash, Bool.and_eq_true, Bool.not_eq_true', decide_eq_false_iff_not,
    skipOf_isNone hS, Bool.or_eq_true, decide_eq_true_eq, backOf_isSome hS, and_assoc]
  refine and_congr_right fun _ => and_congr_right fun _ => ?_
  constructor
  · rintro ⟨ha, hb⟩
    obtain ⟨j, hj, ho⟩ := List.any_eq_true.1 ha
    simp only [List.mem_filter, decide_eq_true_eq] at hj
    obtain ⟨before, after, h⟩ := List.append_of_mem hj.1
    refine ⟨before, j, after, h, ho, hj.2, hb.imp_left fun hl => ?_⟩
    rw [h, List.filter_append, List.filter_cons_of_pos (by simpa using hj.2)] at hl
    have : 0 < ((before ++ after).filter (s.Matches ·)).length := by
      simp only [List.filter_append, List.length_append, List.length_cons] at *; omega
    obtain ⟨i, hi⟩ := List.exists_mem_of_length_pos this
    simp only [List.mem_filter, decide_eq_true_eq] at hi
    exact ⟨i, hi⟩
  · rintro ⟨before, j, after, h, ho, hj, hb⟩
    refine ⟨List.any_eq_true.2 ⟨j, by simp [h, hj], ho⟩, hb.imp_left fun ⟨i, hi, hm⟩ => ?_⟩
    have : 0 < ((before ++ after).filter (s.Matches ·)).length :=
      List.length_pos_of_mem (List.mem_filter.2 ⟨hi, by simpa using hm⟩)
    rw [h, List.filter_append, List.filter_cons_of_pos (by simpa using hj)]
    simp only [List.filter_append, List.length_append, List.length_cons] at *; omega

/-- Whether no arrival from the state `s` on clashes. -/
def clashFreeFrom (S : Score) (c : Choices) (hS : S.Valid) (hc : c.Valid S) (s : State)
    (hs : s.Good S c) : Bool :=
  !clashes S c s &&
  match h : next S c s with
  | none => true
  | some (_, _, s') => clashFreeFrom S c hS hc s' (step_good hS hc hs (next_sound hS h))
termination_by (jumpsLeft S s.arrivals, work S c s)
decreasing_by
  have h := step_rank hS hc hs (next_sound hS h)
  simp only [Prod.lex_def]
  omega

theorem Reaches.head {move : Move} {out : Option Visit} {s'' : State}
    (h : Step S c s move out s') (h' : Reaches S c s' s'') : Reaches S c s s'' := by
  induction h' with
  | refl => exact .step (.refl _) h
  | step _ h' ih => exact .step ih h'

/-- Either no step is made, or a first one is. -/
theorem Reaches.cases_head (h : Reaches S c s s') :
    s = s' ∨ ∃ move out s₁, Step S c s move out s₁ ∧ Reaches S c s₁ s' := by
  induction h with
  | refl => exact .inl rfl
  | step _ h ih =>
    rcases ih with rfl | ⟨m, o, s₁, h₁, h₂⟩
    · exact .inr ⟨_, _, _, h, .refl _⟩
    · exact .inr ⟨m, o, s₁, h₁, .step h₂ h⟩

theorem clashFreeFrom_iff (hS : S.Valid) (hc : c.Valid S) (s : State) (hs : s.Good S c) :
    clashFreeFrom S c hS hc s hs = true ↔ ∀ s', Reaches S c s s' → ¬ Clash S c s' := by
  induction s, hs using traverse.induct S c hS hc with
  | case1 s hs h =>
    unfold clashFreeFrom
    have hE := (next_eq_none (hs.offset_le hS)).1 h
    have : ∀ s', Reaches S c s s' → ¬ Clash S c s' := by
      intro s' h'
      rcases h'.cases_head with rfl | ⟨_, _, _, h', _⟩
      · exact fun h => h.1 hE
      · exact absurd hE h'.not_ended
    refine iff_of_true ?_ this
    have hn : clashes S c s = false := by
      rw [Bool.eq_false_iff, ne_eq, clashes_iff hS]; exact this s (.refl _)
    simp only [hn, Bool.not_false, Bool.true_and]
    split
    · rfl
    · rename_i h'; rw [h] at h'; cases h'
  | case2 s hs move out s' h ih =>
    unfold clashFreeFrom
    simp only [Bool.and_eq_true, Bool.not_eq_true', Bool.eq_false_iff, ne_eq, clashes_iff hS]
    split
    · rename_i h'; rw [h] at h'; cases h'
    · rename_i h'
      rw [h] at h'
      cases h'
      rw [ih]
      constructor
      · rintro ⟨h1, h2⟩ s'' h''
        rcases h''.cases_head with rfl | ⟨_, _, _, h3, h4⟩
        · exact h1
        · obtain ⟨rfl, rfl, rfl⟩ := step_unique hS (next_sound hS h) h3
          exact h2 _ h4
      · intro h'
        exact ⟨h' s (.refl _), fun s'' h'' => h' s'' (h''.head (next_sound hS h))⟩

/-- **The clash rule is decidable for a reading.** -/
def decidableClashFree (hS : S.Valid) (hc : c.Valid S) : Decidable (ClashFree S c) :=
  decidable_of_iff _ (clashFreeFrom_iff hS hc .initial (initial_good hS))

end MuJSON.Routes
