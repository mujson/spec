import Lean
import MuJSONRoutes

/-!
# The axioms behind the main theorems

`lake build` prints them. The guard makes the build fail if a theorem uses anything but
Lean's three standard axioms.
-/

open Lean Elab Command in
/-- `#standard_axioms t` prints the axioms of `t` and fails if one is not standard. -/
elab "#standard_axioms " names:ident+ : command => do
  for name in names do
    let t ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo name
    let used ← collectAxioms t
    for a in used do
      unless a ∈ [``propext, ``Classical.choice, ``Quot.sound] do
        throwErrorAt name "{t} uses the axiom {a}"
    logInfoAt name m!"{t}: {used.toList}"

open MuJSON.Routes

-- T1 totality and exclusiveness
#standard_axioms Score.check_iff accepted_correct accepted_iff step_exactly_one step_good
  active_contains skip_whole
-- T2 termination
#standard_axioms step_rank traverse traverse_run no_infinite_traversal
-- T3 uniqueness
#standard_axioms step_iff_next run_iff visits_unique visits_good readings_complete play_order
-- T4 open repeats
#standard_axioms open_repeat roundTrace_visits clashFree_withRounds pairs_covered pairs_need_three_more
  rounds_covered rounds_need_two_more
-- T5 optional cuts
#standard_axioms optional_cut_order optional_cut_order_accepted movesCuts_one
-- counterexamples
#standard_axioms pass_above_passes order_matters_without_clash_rule
