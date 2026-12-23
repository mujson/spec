# A formal model of MuJSON routes

The route part of the MuJSON score format ([core.md](../spec/core.md), Section 11, and
[choices.md](../spec/choices.md)) as definitions in Lean 4, with proofs. It uses Lean 4.37.1 and
its core library only. In the comments, `core` and `choices` name these two documents. T1 to T5 are the
groups of theorems listed in `Axioms.lean`.

```bash
lake build            # definitions, proofs, the axiom check and the program
```

| File | Content |
| --- | --- |
| `MuJSONRoutes/Model.lean` | The definitions: route records, static rules, readings, state, steps, clash rule. Everything else rests on this file. |
| `MuJSONRoutes/Next.lean` | The step as a function, and that it agrees with the steps of core, Section 11.4. |
| `MuJSONRoutes/Invariant.lean` | What holds in every state; exactly one step applies. |
| `MuJSONRoutes/Termination.lean` | The traversal, its end and its uniqueness; the properties of visits. |
| `MuJSONRoutes/Clash.lean` | Deciding the clash rule for one reading. |
| `MuJSONRoutes/OptionalCut.lean` | The written order of optional cuts does not matter. |
| `MuJSONRoutes/Agree.lean`, `OpenRepeat.lean`, `OpenRounds.lean` | What the number of rounds of an open repeat changes. |
| `MuJSONRoutes/RoundPairs.lean` | How many rounds stand for every number. |
| `MuJSONRoutes/Readings.lean` | The list of the readings, and the decision whether a score is accepted. |
| `MuJSONRoutes/Examples.lean`, `examples/` | Counterexamples to statements that do not hold, and small files at the edge of a rule. |
| `Axioms.lean` | Fails unless the main theorems use only Lean's three standard axioms. |
| `Main.lean` | The model [as a program](#the-program). |

## What is proved

For every score that keeps the static rules and every reading, once a number of rounds is given for
each open repeat (also for one read `live`), without a bound on the number of measures, rounds or steps:

| Theorem | Statement |
| --- | --- |
| `accepted_correct` | Every score is accepted or refused; `Score.accepted` computes which. |
| `step_exactly_one` | Determinism (core, Section 11.4, *One play order*): in every state that a traversal reaches, it has ended and no step applies, or exactly one step applies, and that step leads to a good state (`State.Good`). |
| `active_contains` | An active repeat contains the cut that the traversal has reached. |
| `skip_whole` | An ending skip leaves no other repeat halfway: each is apart from the skipped ending, inside it or around it. |
| `no_infinite_traversal`, `run_iff` | Every traversal ends. The definition `traverse` recurs on a rank that every step makes smaller (`step_rank`); there is no fuel and no limit. |
| `run_iff`, `visits_unique` | The steps, stated as a relation, give exactly one trace and one visit sequence. |
| `visits_good` | Visits have a positive length, lie inside their measure and record the passes of exactly the repeats that contain it. |
| `play_order` | The play-order guarantee (choices, Section 5) for routes: an accepted score has exactly one visit sequence for every combination of route choices. |
| `open_repeat`, `roundTrace_visits` | Every reading enters an open repeat exactly once. The number of rounds changes no step and no visit before or after it. A round depends only on its number and on whether it is the last. |
| `pairs_covered`, `pairs_need_three_more` | The bound (choices, Section 4): up to *M* + 3 rounds show every pair of consecutive rounds; *M* + 2 do not, for any *M*. |
| `rounds_covered`, `rounds_need_two_more` | For checks of single rounds the bound is *M* + 2. |
| `clashFree_withRounds`, `accepted_iff` | The clash rule does not depend on the rounds of open repeats, so one number of rounds is enough to check it. |
| `optional_cut_order`, `optional_cut_order_accepted` | Writing an optional cut before or after other jumps changes neither acceptance nor any reading. |

## What the model leaves out

Notes and other content, printed texts and signs, omissions and ossias. So it does not state
that a note must not cross the cut of a jump, that a jump prints a text, that variable repeats
have signs, or that route choices do not overlap omissions and ossia choices. The theorems on
rounds cover checks that look at one round or at a round and the next, and say nothing about a
check that compares other rounds. That every check is of this kind is required of the
checks in choices, Section 4, and not proved here.

## The program

`.lake/build/bin/route-model` runs the definitions that the theorems are about. The
[reference implementation](https://github.com/mujson/mujson-rs) has a tool, `tools/route-model`,
that compares it with the reference on many small scores.

It reads descriptions of routes, one item a line; measures count from 0, offsets and lengths are
whole multiples of `1/u`:

```
case NAME
u UNIT
m LENGTH...
r FIRST LAST -|N|optional|open M FIRST:LAST:PASSES|again|exit...
t -|=NAME MEASURE OFFSET
j MEASURE OFFSET start|end|=NAME PASSES OPTIONAL CON
end
```

`M` is the largest pass number that counts in an open repeat (choices, Section 1.1); readings
with 1 to *M* + 3 rounds are printed. The answer is `NAME refused WHY`, or `NAME accepted READINGS`
and one line for each reading: its choices, then `V` visits (`Vmeasure:from-to#ordinal~navigation round`,
then `first-last:printed/counted` for each repeat), `S` ending skips, `J` jumps and `B` repeat
returns.

## Licence

[MIT](../LICENSE-MIT) or [Apache-2.0](../LICENSE-APACHE), at your option. Copyright (c) 2026 The MuJSON authors.
