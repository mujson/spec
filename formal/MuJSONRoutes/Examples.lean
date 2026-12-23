import MuJSONRoutes.Readings

/-!
# Counterexamples

Statements that one may expect and that do not hold, each with a small score.
-/

namespace MuJSON.Routes

/-- The state after `n` steps. -/
def after (S : Score) (c : Choices) : Nat → Option State
  | 0 => some .initial
  | n + 1 => (after S c n).bind fun s => (next S c s).map (·.2.2)

theorem after_reaches {S : Score} (hS : S.Valid) {c : Choices} :
    ∀ {n : Nat} {s : State}, after S c n = some s → Reaches S c .initial s
  | 0, s, h => by cases h; exact .refl _
  | n + 1, s, h => by
    simp only [after, Option.bind_eq_some_iff, Option.map_eq_some_iff] at h
    obtain ⟨s', h1, ⟨move, out, s''⟩, h2, rfl⟩ := h
    exact .step (after_reaches hS h1) (next_sound hS h2)

/-- A repeated measure and a *D.C.* on the second arrival at its end. -/
def daCapo : Score where
  measures := [4]
  repeats := [⟨0, 0, .fixed none, []⟩]
  targets := []
  jumps := [⟨⟨0, 4⟩, .start, [2], false, false⟩]

/-- **`pass` can be greater than `passes`.** After a return without replica the repeat is
played once, on its last printed round: `passes = 1` and `pass = 2`. -/
theorem pass_above_passes : ∃ s r, Reaches daCapo .default .initial s ∧ daCapo.Valid ∧
    s.active r = true ∧ s.passes r < s.pass r := by
  have hS : daCapo.Valid := by decide
  have h : ((after daCapo .default 5).any fun s =>
      s.active (daCapo.repeats.head (by decide)) &&
      decide (s.passes (daCapo.repeats.head (by decide)) <
        s.pass (daCapo.repeats.head (by decide)))) = true := by decide
  obtain ⟨s, h1, h2⟩ := (Option.any_eq_true _ _).1 h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h2
  exact ⟨s, _, after_reaches hS h1, hS, h2.1, h2.2⟩

/-- One measure with an optional cut to the end and a jump to the start, both on the first
arrival at offset 2. -/
def clashing (cutFirst : Bool) : Score :=
  let cut : Jump := ⟨⟨0, 2⟩, .end, [1], true, false⟩
  let back : Jump := ⟨⟨0, 2⟩, .start, [1], false, false⟩
  { measures := [4], repeats := [], targets := [],
    jumps := if cutFirst then [cut, back] else [back, cut] }

/-- **T5 needs the clash rule.** Both orders of the two jumps keep every static rule, and
the reading that takes the cut differs: the first order ends, the second returns. The clash
rule refuses both. -/
theorem order_matters_without_clash_rule :
    (clashing true).Valid ∧ (clashing false).Valid ∧
    ¬ Accepted (clashing true) ∧ ¬ Accepted (clashing false) ∧
    ((after (clashing true) ⟨fun _ => true, fun _ => 2⟩ 2).map (·.here)) = some ⟨1, 0⟩ ∧
    ((after (clashing false) ⟨fun _ => true, fun _ => 2⟩ 2).map (·.here)) = some ⟨0, 0⟩ := by
  have refuse (b : Bool) (hS : (clashing b).Valid)
      (h : ((after (clashing b) .default 1).any (clashes (clashing b) .default)) = true) :
      ¬ Accepted (clashing b) := by
    intro ha
    obtain ⟨s, h1, h2⟩ := (Option.any_eq_true _ _).1 h
    refine ha.2 .default ?_ s (after_reaches hS h1) ((clashes_iff hS).1 h2)
    intro r hr; cases hr
  have h1 : (clashing true).Valid := by decide
  have h2 : (clashing false).Valid := by decide
  exact ⟨h1, h2, refuse _ h1 (by decide), refuse _ h2 (by decide), by decide, by decide⟩

end MuJSON.Routes
