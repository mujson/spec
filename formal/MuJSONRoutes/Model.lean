/-!
# The routes of a MuJSON score: definitions

The route part of the MuJSON Score Format (`../spec/core.md`, Section 11, and
`../spec/choices.md`) as definitions. The docstrings name these documents, and
`../spec/canonical.md`, by `core`, `choices` and `canonical`.

The model holds the measures and the route records. It leaves out the music, the
printed texts and signs, omissions and ossias: none of them changes a route.
Records are in canonical order (canonical, Section 3); jumps at the same cut are in
author order.
-/

namespace MuJSON.Routes

/-! ## Written positions -/

/-- A cut (core, Sections 3.6 and 3.9.2): a measure, counted from 0, and an offset from
its start. Offsets and lengths are whole multiples of one unit of time, which exists
because a file has finitely many rational offsets: take one over their common
denominator. -/
structure Cut where
  measure : Nat
  offset : Nat
  deriving DecidableEq, Repr

/-- Written order: `"m1@end"` comes before `"m2"` (core, Section 3.9.2). -/
instance : LT Cut where
  lt a b := a.measure < b.measure ∨ a.measure = b.measure ∧ a.offset < b.offset

instance : LE Cut where
  le a b := a.measure < b.measure ∨ a.measure = b.measure ∧ a.offset ≤ b.offset

instance (a b : Cut) : Decidable (a < b) :=
  inferInstanceAs (Decidable (_ ∨ _))

instance (a b : Cut) : Decidable (a ≤ b) :=
  inferInstanceAs (Decidable (_ ∨ _))

/-! ## Route records (core, Section 11) -/

/-- The passes on which an ending is taken: a pass list `times`, or `when: "again"`
and `when: "exit"` in an open repeat (core, Section 11.2). -/
inductive Selector where
  | times (passes : List Nat)
  | again
  | exit
  deriving DecidableEq, Repr

/-- An ending (core, Section 11.2). -/
structure Ending where
  first : Nat
  last : Nat
  selector : Selector
  deriving DecidableEq, Repr

/-- The field `rounds` of a repeat (core, Section 11.2): a written or omitted number,
`"optional"` or `"open"`. -/
inductive Rounds where
  | fixed (written : Option Nat)
  | optional
  | «open»
  deriving DecidableEq, Repr

/-- A repeat (core, Section 11.2). -/
structure Repeat where
  first : Nat
  last : Nat
  rounds : Rounds
  endings : List Ending
  deriving DecidableEq, Repr

/-- The destination `to` of a jump (core, Section 11.3). -/
inductive Dest where
  | start
  | «end»
  | target (name : String)
  deriving DecidableEq, Repr

/-- A target (core, Section 11.3). -/
structure Target where
  id : Option String
  cut : Cut
  deriving DecidableEq, Repr

/-- A jump (core, Section 11.3). `leaves` is the field `at`; `con` stands for
`replica: "con"`. -/
structure Jump where
  leaves : Cut
  to : Dest
  times : List Nat
  optional : Bool
  con : Bool
  deriving DecidableEq, Repr

/-- The measures, given by their lengths, and the route records of a score. -/
structure Score where
  measures : List Nat
  repeats : List Repeat
  targets : List Target
  jumps : List Jump
  deriving Repr

/-! ## Derived notions -/

/-- The measure `m` lies in the repeat. -/
def Repeat.Contains (r : Repeat) (m : Nat) : Prop := r.first ≤ m ∧ m ≤ r.last

instance (r : Repeat) (m : Nat) : Decidable (r.Contains m) :=
  inferInstanceAs (Decidable (_ ∧ _))

/-- `r` is nested in `q` (or has the same range). -/
def Repeat.Inside (r q : Repeat) : Prop := q.first ≤ r.first ∧ r.last ≤ q.last

instance (r q : Repeat) : Decidable (r.Inside q) :=
  inferInstanceAs (Decidable (_ ∧ _))

/-- The pass numbers in the `times` of an ending. -/
def Ending.passes (e : Ending) : List Nat :=
  match e.selector with
  | .times ps => ps
  | _ => []

/-- All pass numbers in the endings of a repeat. -/
def Repeat.endingPasses (r : Repeat) : List Nat := r.endings.flatMap Ending.passes

/-- The highest number of a list. -/
def highest (ps : List Nat) : Nat := ps.foldr max 0

/-- The printed rounds of a repeat (core, Section 11.2): the written number; without one,
the highest ending number, or 2 without endings. An optional repeat has 2. An open
repeat has no printed rounds, and nothing below uses this value for one. -/
def Repeat.printedRounds (r : Repeat) : Nat :=
  match r.rounds with
  | .fixed (some n) => n
  | .fixed none => if r.endings = [] then 2 else highest r.endingPasses
  | _ => 2

namespace Score

/-- The number of measures. -/
def count (S : Score) : Nat := S.measures.length

/-- The length of measure `m`. -/
def length (S : Score) (m : Nat) : Nat := S.measures.getD m 0

/-- Beyond the last measure, where the traversal ends (step 1). -/
def finish (S : Score) : Cut := ⟨S.count, 0⟩

/-- A cut that exists in the score: it does not lie beyond the end of its measure. -/
def HasCut (S : Score) (c : Cut) : Prop := c.measure < S.count ∧ c.offset ≤ S.length c.measure

instance (S : Score) (c : Cut) : Decidable (S.HasCut c) :=
  inferInstanceAs (Decidable (_ ∧ _))

/-- The cut to which a destination leads, if its target exists. -/
def resolve (S : Score) : Dest → Option Cut
  | .start => some ⟨0, 0⟩
  | .end => some S.finish
  | .target name => (S.targets.find? (fun t => t.id = some name)).map (·.cut)

/-- The cut at which measure `m` ends. -/
def endOf (S : Score) (m : Nat) : Cut := ⟨m, S.length m⟩

/-- Where the traversal goes on after a jump. In a valid score every target exists. A jump
to `"end"` leads beyond the last measure. -/
def lands (S : Score) (j : Jump) : Cut := (S.resolve j.to).getD S.finish

/-- The destination of a jump as a written position (core, Section 11.3): for `"end"` the end of
the last measure. -/
def dest (S : Score) (j : Jump) : Cut :=
  if j.to = .end then S.endOf (S.count - 1) else S.lands j

/-- A **return** is a jump to `"start"` or to a target whose destination is at or before its
cut (core, Section 11.3). A jump to `"end"` is never one. -/
def IsReturn (S : Score) (j : Jump) : Prop := j.to ≠ .end ∧ S.dest j ≤ j.leaves

instance (S : Score) (j : Jump) : Decidable (S.IsReturn j) :=
  inferInstanceAs (Decidable (_ ∧ _))

/-- The moment of a cut: `"m1@end"` and `"m2"` are one moment (core, Section 3.6). -/
def moment (S : Score) (c : Cut) : Cut :=
  if c.offset = S.length c.measure then ⟨c.measure + 1, 0⟩ else c

/-- The offsets of the route cuts of measure `m` (core, Section 11.4): its start, its end,
the cuts at which jumps leave and the cuts to which jumps go. -/
def routeCuts (S : Score) (m : Nat) : List Nat :=
  0 :: S.length m ::
    ((S.jumps.map (·.leaves) ++ S.jumps.map S.lands).filter (·.measure = m)).map (·.offset)

end Score

/-! ## The static rules -/

/-- A pass list (core, Section 3.8): not empty, distinct, positive. -/
def PassList (ps : List Nat) : Prop := ps ≠ [] ∧ ps.Nodup ∧ ∀ p ∈ ps, 0 < p

instance (ps : List Nat) : Decidable (PassList ps) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _))

/-- The endings follow one another without a gap, from measure `m` to the measure
before `stop`. -/
def Contiguous (m stop : Nat) : List Ending → Prop
  | [] => m = stop
  | e :: es => e.first = m ∧ e.first ≤ e.last ∧ Contiguous (e.last + 1) stop es

instance decidableContiguous (m stop : Nat) :
    (es : List Ending) → Decidable (Contiguous m stop es)
  | [] => inferInstanceAs (Decidable (_ = _))
  | e :: es =>
    have := decidableContiguous (e.last + 1) stop es
    inferInstanceAs (Decidable (_ ∧ _ ∧ _))

namespace Repeat

/-- Core, Section 11.2: the endings are contiguous and inside the repeat, and the last one
ends where the repeat ends. -/
def EndingsPlaced (r : Repeat) : Prop :=
  match r.endings with
  | [] => True
  | e :: _ => r.first ≤ e.first ∧ Contiguous e.first (r.last + 1) r.endings

instance (r : Repeat) : Decidable r.EndingsPlaced := by
  unfold EndingsPlaced; split <;> infer_instance

/-- Core, Section 11.2: numbered endings have pass lists that do not overlap and cover 1 to
the highest number. -/
def EndingsNumbered (r : Repeat) : Prop :=
  (∀ e ∈ r.endings, e.selector = .times e.passes ∧ PassList e.passes) ∧
  r.endingPasses.Nodup ∧
  ∀ p, p < highest r.endingPasses → p + 1 ∈ r.endingPasses

instance (r : Repeat) : Decidable r.EndingsNumbered :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _))

/-- Core, Section 11.2 and choices, Section 2.5: the rounds and the endings agree.
* A written number is positive and equal to the highest ending number, if any.
* The endings of an optional repeat have exactly the passes 1 and 2.
* An open repeat has no endings, or `again` and then `exit`, and in this case a
  common body before them. -/
def RoundsAgree (r : Repeat) : Prop :=
  match r.rounds with
  | .fixed none => r.EndingsNumbered
  | .fixed (some n) =>
    0 < n ∧ r.EndingsNumbered ∧ (r.endings ≠ [] → n = highest r.endingPasses)
  | .optional => r.EndingsNumbered ∧ (r.endings ≠ [] → highest r.endingPasses = 2)
  | .open =>
    match r.endings with
    | [] => True
    | [a, b] => a.selector = .again ∧ b.selector = .exit ∧ r.first < a.first
    | _ => False

instance (r : Repeat) : Decidable r.RoundsAgree := by
  unfold RoundsAgree; split <;> try infer_instance
  split <;> infer_instance

/-- An optional or open repeat, a choice point (core, Section 12). -/
def IsChoice (r : Repeat) : Prop := r.rounds = .optional ∨ r.rounds = .open

instance (r : Repeat) : Decidable r.IsChoice :=
  inferInstanceAs (Decidable (_ ∨ _))

/-- The cut at which the repeat starts. -/
def start (r : Repeat) : Cut := ⟨r.first, 0⟩

end Repeat

namespace Score

/-- The start and the end of the repeat and of its endings. -/
def boundaries (S : Score) (r : Repeat) : List Cut :=
  r.start :: S.endOf r.last :: r.endings.flatMap (fun e => [⟨e.first, 0⟩, S.endOf e.last])

/-- Core, Section 6.1: there is a measure, and every measure has a positive length. -/
def MeasuresOk (S : Score) : Prop := S.measures ≠ [] ∧ ∀ l ∈ S.measures, 0 < l

/-- Core, Section 11.2, for each repeat. -/
def RepeatsOk (S : Score) : Prop :=
  ∀ r ∈ S.repeats, r.first ≤ r.last ∧ r.last < S.count ∧ r.EndingsPlaced ∧ r.RoundsAgree

/-- Core, Section 11.2, *Repeats inside a repeat*: repeats do not cross or duplicate each other. Two
repeats are apart, or one lies inside the other and is shorter. -/
def NestingOk (S : Score) : Prop :=
  S.repeats.Pairwise fun r q =>
    r.last < q.first ∨ q.last < r.first ∨
    (r.Inside q ∨ q.Inside r) ∧ ¬(r.first = q.first ∧ r.last = q.last)

/-- Core, Section 11.2, *Repeats inside a repeat*: a repeat inside another lies completely in its
common body or completely in one of its endings. The endings reach to the end of the outer
repeat, so this says of each ending that the inner repeat is apart from it or inside it. -/
def InnerRepeatsOk (S : Score) : Prop :=
  ∀ q ∈ S.repeats, ∀ r ∈ S.repeats, r ≠ q → r.Inside q →
    ∀ e ∈ q.endings,
      r.last < e.first ∨ e.last < r.first ∨ e.first ≤ r.first ∧ r.last ≤ e.last

/-- Core, Section 11.3: targets lie in the score and have distinct names. -/
def TargetsOk (S : Score) : Prop :=
  (∀ t ∈ S.targets, S.HasCut t.cut) ∧ (S.targets.filterMap (·.id)).Nodup

/-- Core, Section 11.3, for each jump: its cut exists, its destination exists, `times` is a
pass list, and only a return replays repeats. -/
def JumpsOk (S : Score) : Prop :=
  ∀ j ∈ S.jumps, S.HasCut j.leaves ∧ (S.resolve j.to).isSome ∧ PassList j.times ∧
    (j.con → S.IsReturn j)

/-- Choices, Section 2.4: an optional cut skips a passage of positive length, and no boundary
of a repeat or an ending and no cut of another jump lies strictly inside it. (The jump
itself leaves at the edge of the passage, not inside.) -/
def OptionalCutsOk (S : Score) : Prop :=
  ∀ j ∈ S.jumps, j.optional →
    S.moment j.leaves < S.moment (S.dest j) ∧
    (∀ r ∈ S.repeats, ∀ b ∈ S.boundaries r, ¬(j.leaves < b ∧ b < S.dest j)) ∧
    ∀ i ∈ S.jumps, ¬(j.leaves < i.leaves ∧ i.leaves < S.dest j)

/-- Choices, Section 2.5: an open repeat shares no measure with another repeat, and no jump
leaves from, arrives at or passes over a cut of it. -/
def OpenRepeatsOk (S : Score) : Prop :=
  ∀ o ∈ S.repeats, o.rounds = .open →
    (∀ r ∈ S.repeats, r = o ∨ r.last < o.first ∨ o.last < r.first) ∧
    ∀ j ∈ S.jumps,
      (j.leaves < o.start ∧ S.dest j < o.start) ∨
      (S.endOf o.last < j.leaves ∧ S.endOf o.last < S.dest j)

/-- The written ranges of the route choices (choices, Section 2.1). -/
def choiceRanges (S : Score) : List (Cut × Cut) :=
  (S.jumps.filter (·.optional)).map (fun j => (j.leaves, S.dest j)) ++
  (S.repeats.filter (·.IsChoice)).map (fun r => (r.start, S.endOf r.last))

/-- Choices, Section 2.1: the ranges of two choice points do not overlap; they may touch. -/
def ChoicesOk (S : Score) : Prop :=
  S.choiceRanges.Pairwise fun a b =>
    S.moment a.2 ≤ S.moment b.1 ∨ S.moment b.2 ≤ S.moment a.1

/-- The static rules on routes. The one rule of choices, Section 2.4 that is not static, the
clash rule, is `Clash` below. -/
structure Valid (S : Score) : Prop where
  measures : S.MeasuresOk
  repeats : S.RepeatsOk
  nesting : S.NestingOk
  innerRepeats : S.InnerRepeatsOk
  targets : S.TargetsOk
  jumps : S.JumpsOk
  optionalCuts : S.OptionalCutsOk
  openRepeats : S.OpenRepeatsOk
  choices : S.ChoicesOk

instance (S : Score) : Decidable S.MeasuresOk := inferInstanceAs (Decidable (_ ∧ _))
instance (S : Score) : Decidable S.RepeatsOk :=
  inferInstanceAs (Decidable (∀ r ∈ S.repeats, _ ∧ _ ∧ _ ∧ _))
instance (S : Score) : Decidable S.NestingOk := inferInstanceAs (Decidable (List.Pairwise _ _))
instance (S : Score) : Decidable S.InnerRepeatsOk :=
  inferInstanceAs (Decidable (∀ q ∈ S.repeats, ∀ r ∈ S.repeats, _ → _ → ∀ e ∈ q.endings, _))
instance (S : Score) : Decidable S.TargetsOk := inferInstanceAs (Decidable (_ ∧ _))
instance (S : Score) : Decidable S.JumpsOk :=
  inferInstanceAs (Decidable (∀ j ∈ S.jumps, _ ∧ _ ∧ _ ∧ (_ → _)))
instance (S : Score) : Decidable S.OptionalCutsOk :=
  inferInstanceAs (Decidable (∀ j ∈ S.jumps, _ → _ ∧ _ ∧ _))
instance (S : Score) : Decidable S.OpenRepeatsOk :=
  inferInstanceAs (Decidable (∀ j ∈ S.repeats, _ → _ ∧ ∀ j ∈ S.jumps, _ ∨ _))
instance (S : Score) : Decidable S.ChoicesOk := inferInstanceAs (Decidable (List.Pairwise _ _))

/-- Each static rule with the section that states it, and whether the score keeps it. -/
def rules (S : Score) : List (String × Bool) :=
  [("measures-6.1", decide S.MeasuresOk),
   ("core-11.2-repeats", decide S.RepeatsOk),
   ("core-11.2-nesting", decide S.NestingOk),
   ("core-11.2-inner-repeats", decide S.InnerRepeatsOk),
   ("core-11.3-targets", decide S.TargetsOk),
   ("core-11.3-jumps", decide S.JumpsOk),
   ("choices-2.4-optional-cuts", decide S.OptionalCutsOk),
   ("choices-2.5-open-repeats", decide S.OpenRepeatsOk),
   ("choices-2.1-ranges", decide S.ChoicesOk)]

/-- The checker of the static rules. -/
def check (S : Score) : Bool := S.rules.all (·.2)

theorem check_iff (S : Score) : S.check = true ↔ S.Valid := by
  simp only [check, rules, List.all_cons, List.all_nil, Bool.and_eq_true, decide_eq_true_eq]
  constructor
  · rintro ⟨h1, h2, h3, h4, h5, h6, h7, h8, h9, _⟩
    exact ⟨h1, h2, h3, h4, h5, h6, h7, h8, h9⟩
  · rintro ⟨h1, h2, h3, h4, h5, h6, h7, h8, h9⟩
    exact ⟨h1, h2, h3, h4, h5, h6, h7, h8, h9, trivial⟩

instance (S : Score) : Decidable S.Valid := decidable_of_iff _ S.check_iff

end Score

/-! ## Readings (choices, Section 1.1) -/

/-- The route choices of a reading: which optional cuts it takes and how many passes
it chooses for each optional and open repeat. -/
structure Choices where
  takes : Jump → Bool
  passes : Repeat → Nat

/-- The choices offered: 1 or 2 passes of an optional repeat, any positive number of an
open one. -/
def Choices.Valid (S : Score) (c : Choices) : Prop :=
  ∀ r ∈ S.repeats,
    (r.rounds = .optional → c.passes r = 1 ∨ c.passes r = 2) ∧
    (r.rounds = .open → 1 ≤ c.passes r)

/-- The printed reading: every choice point at its default. -/
def Choices.default : Choices := ⟨fun _ => false, fun _ => 2⟩

/-! ## The state of the traversal (core, Section 11.4) -/

/-- A visit: the part `[start, stop]` of one measure, its ordinal, its navigation round
and, for every repeat containing the measure, the printed and the counted pass. -/
structure Visit where
  measure : Nat
  start : Nat
  stop : Nat
  ordinal : Nat
  navigationRound : Nat
  passes : List (Repeat × Nat × Nat)
  deriving DecidableEq, Repr

/-- The state variables of core, Section 11.4, in the order of its table. `here` is the variable
`at`. `pass` is the printed pass. `visit` and `begun` serve the output only. -/
structure State where
  here : Cut
  arrivals : Cut → Nat
  navigationRound : Nat
  active : Repeat → Bool
  passes : Repeat → Nat
  pass : Repeat → Nat
  counted : Repeat → Nat
  traversed : Repeat → Bool
  once : Repeat → Bool
  visit : Option Visit
  begun : Nat → Nat

/-- The initial values. (`passes` and `pass` are undefined until the repeat is active;
0 stands for that.) -/
def State.initial : State where
  here := ⟨0, 0⟩
  arrivals _ := 0
  navigationRound := 1
  active _ := false
  passes _ := 0
  pass _ := 0
  counted _ := 0
  traversed _ := false
  once _ := false
  visit := none
  begun _ := 0

/-- The passes the reading gives a repeat: its printed rounds when it is fixed, the
chosen number otherwise. -/
def Choices.given (c : Choices) (r : Repeat) : Nat :=
  match r.rounds with
  | .fixed _ => r.printedRounds
  | _ => c.passes r

/-- Core, Section 11.4, *Entry values*: the number of passes. -/
def State.entryPasses (s : State) (c : Choices) (r : Repeat) : Nat :=
  if s.active r then s.passes r else if s.once r then 1 else c.given r

/-- Core, Section 11.4, *Entry values*: the pass. -/
def State.entryPass (s : State) (c : Choices) (r : Repeat) : Nat :=
  if s.active r then s.pass r
  else if s.entryPasses c r = 1 ∧ (r.rounds ≠ .optional ∧ r.rounds ≠ .open ∨
      r.rounds = .optional ∧ r.endings ≠ []) then r.printedRounds
  else 1

/-- Whether the ending `e` of `r` is taken on the entry pass (step 2). -/
def State.Taken (s : State) (c : Choices) (r : Repeat) (e : Ending) : Prop :=
  match e.selector with
  | .times ps => s.entryPass c r ∈ ps
  | .again => s.entryPass c r < s.entryPasses c r
  | .exit => ¬ s.entryPass c r < s.entryPasses c r

instance (s : State) (c : Choices) (r : Repeat) (e : Ending) : Decidable (s.Taken c r e) := by
  unfold State.Taken; split <;> infer_instance

/-! ## The steps (core, Section 11.4) -/

/-- Step 1: the traversal is beyond the last measure. -/
def State.Ended (S : Score) (s : State) : Prop := S.count ≤ s.here.measure

instance (S : Score) (s : State) : Decidable (s.Ended S) :=
  inferInstanceAs (Decidable (_ ≤ _))

/-- Step 2, the condition: the traversal is at the start of a measure of `r` where the
ending `e` of `r` begins, and `e` is not taken. -/
def State.Skips (S : Score) (c : Choices) (s : State) (r : Repeat) (e : Ending) : Prop :=
  r ∈ S.repeats ∧ r.Contains s.here.measure ∧ s.here.offset = 0 ∧
  e ∈ r.endings ∧ e.first = s.here.measure ∧ ¬ s.Taken c r e

/-- Step 4, the condition on one jump: it leaves here and has the number of this arrival
(step 3) in its `times`. -/
def State.Matches (s : State) (j : Jump) : Prop :=
  j.leaves = s.here ∧ s.arrivals s.here + 1 ∈ j.times

instance (s : State) (j : Jump) : Decidable (s.Matches j) :=
  inferInstanceAs (Decidable (_ ∧ _))

/-- Step 4: the jump matches, and the reading takes it if it is optional. -/
def State.Fires (c : Choices) (s : State) (j : Jump) : Prop :=
  s.Matches j ∧ (j.optional → c.takes j)

instance (c : Choices) (s : State) (j : Jump) : Decidable (s.Fires c j) :=
  inferInstanceAs (Decidable (_ ∧ (_ → _)))

/-- Step 5: the measures at whose end `r` returns on the pass `p`. -/
def Repeat.ReturnsAt (r : Repeat) (p m : Nat) : Prop :=
  if r.endings = [] then m = r.last
  else ∃ e ∈ r.endings, m = e.last ∧
    match e.selector with
    | .times ps => p ∈ ps
    | .again => True
    | .exit => False

instance (r : Repeat) (p m : Nat) : Decidable (r.ReturnsAt p m) := by
  unfold Repeat.ReturnsAt
  have (e : Ending) : Decidable (match e.selector with
    | .times ps => p ∈ ps | .again => True | .exit => False) := by split <;> infer_instance
  split <;> infer_instance

/-- Step 5, the condition on one repeat. -/
def State.Returns (S : Score) (s : State) (r : Repeat) : Prop :=
  r ∈ S.repeats ∧ r.Contains s.here.measure ∧ s.here.offset = S.length s.here.measure ∧
  s.active r ∧ s.pass r < s.passes r ∧ r.ReturnsAt (s.pass r) s.here.measure

/-- Step 3: the arrival. -/
def State.arrive (s : State) : State :=
  { s with arrivals := fun a => if a = s.here then s.arrivals a + 1 else s.arrivals a }

/-- Step 2, the effect. -/
def State.skip (s : State) (e : Ending) : State :=
  { s with
    here := ⟨e.last + 1, 0⟩
    active := fun r => s.active r && decide (e.last < r.last) }

/-- Steps 3 and 4, the effect. -/
def State.jump (S : Score) (s : State) (j : Jump) : State :=
  { s.arrive with
    here := S.lands j
    navigationRound := if S.IsReturn j then s.navigationRound + 1 else s.navigationRound
    once := fun r =>
      if S.IsReturn j ∧ s.traversed r ∧ r.start < s.here ∧ (S.lands j).measure ≤ r.last
      then !j.con else s.once r
    active := fun r =>
      s.active r && decide (¬S.IsReturn j ∧ r.Contains s.here.measure ∧
        r.Contains (S.lands j).measure)
    visit := none }

/-- Steps 3 and 5, the effect. -/
def State.back (s : State) (r : Repeat) : State :=
  { s.arrive with
    here := r.start
    pass := fun q => if q = r then s.pass q + 1 else s.pass q
    counted := fun q => if q = r then s.counted q + 1 else s.counted q
    active := fun q => s.active q && decide (q = r ∨ ¬ q.Inside r)
    visit := none }

/-- Steps 3 and 6 at the end of a measure, the effect. -/
def State.nextMeasure (s : State) : State :=
  { s.arrive with
    here := ⟨s.here.measure + 1, 0⟩
    active := fun r => s.active r && decide (r.last ≠ s.here.measure)
    visit := none }

/-- Steps 3 and 6 inside a measure, the effect: the traversal plays up to the offset `x`.
Every repeat around the measure is active from here on. A visit begins unless one is under
way, which then goes on. -/
def State.play (S : Score) (c : Choices) (s : State) (x : Nat) : State :=
  let m := s.here.measure
  let enters := fun r => decide (r ∈ S.repeats ∧ r.Contains m) && !s.active r
  let pass := fun r => if enters r then s.entryPass c r else s.pass r
  let counted := fun r => if enters r then s.counted r + 1 else s.counted r
  { s.arrive with
    here := ⟨m, x⟩
    passes := fun r => if enters r then s.entryPasses c r else s.passes r
    pass := pass
    counted := counted
    active := fun r => s.active r || enters r
    traversed := fun r => s.traversed r || decide (r ∈ S.repeats ∧ r.Contains m)
    visit := some <| match s.visit with
      | some v => { v with stop := x }
      | none =>
        { measure := m, start := s.here.offset, stop := x, ordinal := s.begun m + 1
          navigationRound := s.navigationRound
          passes := (S.repeats.filter (·.Contains m)).map fun r => (r, pass r, counted r) }
    begun := fun a => if a = m ∧ s.visit = none then s.begun a + 1 else s.begun a }

/-- What a step does. The first three are the route transitions. -/
inductive Move where
  | skip (r : Repeat) (e : Ending)
  | jump (j : Jump)
  | back (r : Repeat)
  | nextMeasure
  | play
  deriving DecidableEq, Repr

/-- One step of the traversal, as core, Section 11.4 states it: `Step S c s move out s'` says
that in the state `s` the step `move` applies, leads to `s'` and completes the visit
`out`, if there is one. Each step requires that the steps before it do not apply. -/
inductive Step (S : Score) (c : Choices) (s : State) : Move → Option Visit → State → Prop
  /-- Step 2: the outermost repeat with an ending that is not taken. -/
  | skip (r : Repeat) (e : Ending) :
      ¬ s.Ended S →
      s.Skips S c r e → (∀ r' e', s.Skips S c r' e' → r'.Inside r) →
      Step S c s (.skip r e) none (s.skip e)
  /-- Step 4: the first jump in written order that fires. -/
  | jump (before after : List Jump) (j : Jump) :
      ¬ s.Ended S → (∀ r e, ¬ s.Skips S c r e) →
      S.jumps = before ++ j :: after → (∀ i ∈ before, ¬ s.Fires c i) → s.Fires c j →
      Step S c s (.jump j) s.visit (s.jump S j)
  /-- Step 5: the innermost repeat that returns. -/
  | back (r : Repeat) :
      ¬ s.Ended S → (∀ r e, ¬ s.Skips S c r e) → (∀ j ∈ S.jumps, ¬ s.Fires c j) →
      s.Returns S r → (∀ r', s.Returns S r' → r.Inside r') →
      Step S c s (.back r) s.visit (s.back r)
  /-- Step 6 at the end of the measure. -/
  | nextMeasure :
      ¬ s.Ended S → (∀ r e, ¬ s.Skips S c r e) → (∀ j ∈ S.jumps, ¬ s.Fires c j) →
      (∀ r, ¬ s.Returns S r) →
      s.here.offset = S.length s.here.measure →
      Step S c s .nextMeasure s.visit s.nextMeasure
  /-- Step 6 inside the measure: `x` is the next route cut. -/
  | play (x : Nat) :
      ¬ s.Ended S → (∀ r e, ¬ s.Skips S c r e) → (∀ j ∈ S.jumps, ¬ s.Fires c j) →
      (∀ r, ¬ s.Returns S r) →
      s.here.offset ≠ S.length s.here.measure →
      x ∈ S.routeCuts s.here.measure → s.here.offset < x →
      (∀ y ∈ S.routeCuts s.here.measure, s.here.offset < y → x ≤ y) →
      Step S c s .play none (s.play S c x)

/-- What a traversal leaves behind: each step with the visit it completes. -/
abbrev Trace := List (Move × Option Visit)

/-- The visits of a trace, in order. -/
def Trace.visits (t : Trace) : List Visit := t.filterMap (·.2)

/-- `Run S c s t`: the traversal from `s` ends and leaves the trace `t`. -/
inductive Run (S : Score) (c : Choices) : State → Trace → Prop
  | ended {s : State} : s.Ended S → Run S c s []
  | step {s s' : State} {move : Move} {out : Option Visit} {t : Trace} :
      Step S c s move out s' → Run S c s' t → Run S c s ((move, out) :: t)

/-- `Reaches S c s s'`: some number of steps leads from `s` to `s'`. -/
inductive Reaches (S : Score) (c : Choices) : State → State → Prop
  | refl (s : State) : Reaches S c s s
  | step {s s' s'' : State} {move : Move} {out : Option Visit} :
      Reaches S c s s' → Step S c s' move out s'' → Reaches S c s s''

/-! ## The clash rule (choices, Section 2.4) -/

/-- An arrival at which an optional cut has the arrival number in its `times`, and so
has another jump at the cut, or a repeat returns there. It does not matter whether the
reading takes the cut. -/
def Clash (S : Score) (c : Choices) (s : State) : Prop :=
  ¬ s.Ended S ∧ (∀ r e, ¬ s.Skips S c r e) ∧
  ∃ before j after, S.jumps = before ++ j :: after ∧ j.optional ∧ s.Matches j ∧
    ((∃ i ∈ before ++ after, s.Matches i) ∨ ∃ r, s.Returns S r)

/-- No arrival of the reading clashes. -/
def ClashFree (S : Score) (c : Choices) : Prop :=
  ∀ s, Reaches S c .initial s → ¬ Clash S c s

/-- The routes of the score are accepted: the static rules hold, and no reading has a
clash (choices, Section 2.4). -/
def Accepted (S : Score) : Prop :=
  S.Valid ∧ ∀ c, c.Valid S → ClashFree S c

end MuJSON.Routes
