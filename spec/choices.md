# MuJSON: alternative readings

Format version 0, a draft ([core, Section 4.1](core.md#41-top-level-fields)).

This document defines the readings a score offers beside the printed one, where choice points may stand, and what is checked over all combinations of choices. It continues [core.md](core.md), which defines the records, the default readings and the traversal. A program that reads only the printed score does not need it. A checker, and a program that offers the choices to a player, does.

## Contents

- [1. Readings](#1-readings)
  - [1.1 Alternatives](#11-alternatives)
  - [1.2 Combinations](#12-combinations)
- [2. Where choice points may stand](#2-where-choice-points-may-stand)
  - [2.1 Ranges](#21-ranges)
  - [2.2 Omissions](#22-omissions)
  - [2.3 Signs](#23-signs)
  - [2.4 Optional cuts](#24-optional-cuts)
  - [2.5 Open repeats](#25-open-repeats)
- [3. What the readings must satisfy](#3-what-the-readings-must-satisfy)
  - [3.1 Ties](#31-ties)
  - [3.2 Slurs](#32-slurs)
  - [3.3 Position lines, returns and print segments](#33-position-lines-returns-and-print-segments)
  - [3.4 Lyrics](#34-lyrics)
  - [3.5 Ossia choices](#35-ossia-choices)
  - [3.6 Unreachable content](#36-unreachable-content)
- [4. Why the checked readings are enough](#4-why-the-checked-readings-are-enough)
- [5. The play-order guarantee](#5-the-play-order-guarantee)

---

## 1. Readings

### 1.1 Alternatives

Every choice point ([core, Section 12](core.md#12-choice-points)) has a default and a list of alternatives.

| Choice point | Readings a player may choose | Default | Alternatives checked |
| --- | --- | --- | --- |
| ossia choice | `main`, `ossia` | `main` | `main`, `ossia` |
| omission | `written`, `silent` | `written` | `written`, `silent` |
| optional cut | `continue`, `skip` | `continue` | `continue`, `skip` |
| optional repeat | `1`, `2` rounds | `2` | `2`, `1` |
| open repeat | a positive number of rounds, or `live` | `2` | every number of rounds from 1 to *M* + 3 |

Choice points are derived from the records and their places; the file holds no list of them. How a reading is chosen is outside this specification.

- **Ossia choice.** With `ossia`, the ossia voices are played and the main voices the ossia replaces are not. The choice is the same in all visits.
- **Omission.** With `silent`, the omitted material keeps its duration ([Section 2.2](#22-omissions)).
- **Optional cut.** With `skip`, the jump is taken on the arrivals in its `times`.
- **Optional repeat.** With `1`, the number of passes in the entry values of the traversal ([core, Section 11.4](core.md#114-the-traversal)) is 1. The reading then takes the ending of pass 2 when the repeat has endings, and plays pass 1 when it has none.
- **Open repeat.** The number of rounds is chosen in advance, or `live` during the performance. Without endings, the decision is at the end of its last measure: the traversal returns to its start (again) or continues with the next measure (exit). With endings, the decision is at the start of the `again` ending: on again the traversal plays the `again` ending and returns at its end to the start of the repeat; on exit it skips to the `exit` ending, which begins with the measure after `again`.

*M* is the largest pass number written in the `times` of a note, chord, rest, direction, hairpin or lyric line whose cut lies within the open repeat and whose `of` is absent or names this repeat. A syllable of a lyric line without `times` counts with its passes (rule `lyric_round`), and not at all when it is sung on every pass. *M* is 0 when there is none.

### 1.2 Combinations

Optional cuts, optional repeats and open repeats change the visits of the route; they are **route choices**. Ossia choices and omissions change only what a visit plays; they are **content choices**. A combination of route choices gives every route choice one of its readings; each combination defines one route by the traversal of [core, Section 11.4](core.md#114-the-traversal).

A **checked reading** is one combination of one checked alternative for each choice point of the score, route choices and content choices together. The combination of all defaults is the printed reading. Every check that concerns a reading is made on every checked reading. No check infers the result for one combination from another.

The number of checked readings is the product of the numbers of alternatives. The format sets no bound on it; an implementation MAY refuse a file whose readings exceed its capacity ([core, Section 2.5](core.md#25-implementation-capacity)).

---

## 2. Where choice points may stand

### 2.1 Ranges

At every place of the page the player makes at most one choice. The range of a choice point is:

| Choice point | Range |
| --- | --- |
| ossia choice | its ossia range |
| omission | its covered range |
| optional cut | the passage from its cut to its destination |
| optional or open repeat | its measures |

The ranges of two choice points MUST NOT overlap; they MAY touch. The ends are compared as moments ([core, Section 3.6](core.md#36-positions-and-ranges)): a range that ends at `"m1@end"` and one that starts at `"m2"` only touch, and equally one that ends at `"m2"` and one that starts at `"m1@end"`. One exception: two ossia choices MAY overlap in time when they have no host staff in common.

### 2.2 Omissions

An omission is a range or a list of heads ([core, Section 12.1](core.md#121-omissions)).

- A **range** over several voices MUST start and end at measure boundaries (compared as moments: `"m1@end"` is the boundary before `"m2"`). It MUST have positive musical length, MUST list distinct ordinary voices, and MUST NOT split a measured item or tuplet of a selected voice: no item may have its attack and its end on both sides of either end of the range. Its heads are the sounding heads of the main items of these voices whose attack lies in the range, including items added later.
- A **head list** MUST name distinct sounding heads (not cue heads, not rests) of main items of one ordinary voice on an ordinary staff. It MAY contain some heads of a chord.
- Every omission MUST contain at least one sounding head. A two-note measured tremolo MUST be omitted with both members or neither: an omission that contains a head of one member MUST contain a head of the other, though not all its heads.
- An explicit `of` MUST name a repeat that covers the whole group.
- An omission MAY leave out `signs`. Then every head MUST have an explicit small size or brackets: its `appearance.notehead` row has `bracketed`, or its size (the `size` of its `notehead` row, else of its `event` row) is `cue` or `grace_cue` ([presentation, Section 3.1](presentation.md#31-the-tables-of-appearance)).

When heads of a chord remain after an omission, the marks, graces and lyrics of the chord are kept; a syllable is then sung on the lowest of them ([core, Section 13.4](core.md#134-what-is-sung)).

**Omissions with passes.** An omission with `times` is selected on a visit as follows. Walking the visits of the reading in order, the omission becomes *active* on a visit containing its start, taken at the right side of the cut ([core, Section 11.5](core.md#115-visits-and-what-they-play)), whose pass is in `times`, and inactive on such a visit whose pass is not. It stays as it is across forward moves and ending skips, and becomes inactive after a jump or a repeat return. It omits its heads on the visits on which it is active.

### 2.3 Signs

`signs` of a repeat or an omission name the printed objects that tell the player about the choice: text directions, or position lines of any stroke. The names MUST be distinct. When they are required is stated with the fields ([core, Section 11.2](core.md#112-repeats-and-endings), [Section 2.2](#22-omissions)).

- A sign MUST NOT begin after the end of the choice. It MUST NOT end before the start of the choice while beginning more than one measure before it.
- For an omission, the scope of the sign (the `staff` of a text, the `scope` of a line) MUST apply to a selected voice: a voice scope names one, a staff scope is the home staff of one, a part scope is its part. A line without scope always applies.

### 2.4 Optional cuts

- An optional cut MUST go forward, to a target or to the end of the score: its destination lies strictly after its cut, and the passage it skips has a positive length. It MUST NOT have `replica: "con"`.
- Neither its cut nor its destination may lie strictly inside a note, chord, rest or tuplet of any voice, or strictly inside the time that the two members of a two-note measured tremolo take together, the boundary between them included. Spaces MAY be crossed.
- The passage it skips MUST be plain music: no repeat boundary, no ending boundary, and no cut of another jump lies strictly between its cut and its destination, in written position. (A repeat or an ending that ends at the end of the last measure does not end between the cut and the destination `"end"`.)
- **Clash.** On every arrival in every combination of route choices whose number is in the `times` of the cut, no other jump at the same cut may have that number in its `times`, and no repeat may return there. This holds whether or not the reading takes the cut, and whichever of the jumps is written first. A clash is refused, because the page cannot show which of the two takes precedence.

### 2.5 Open repeats

- With endings, the first ending of an open repeat MUST NOT begin at its first measure.
- It MUST NOT share a measure with another repeat.
- No jump may leave from, arrive at or pass over any cut of it, its start and its end included: with *a* and *b* the cut and the destination of a jump in written order and *s* and *e* the start and the end of the repeat, *a* ≤ *e* and *s* ≤ *b* MUST NOT both hold.

An open repeat is therefore entered exactly once in every reading, at its start and without a jump; its rounds follow one another; and after its last round no step leads back into it.

---

## 3. What the readings must satisfy

These rules are checked on every checked reading or need a witness among them. The rules of [core, Section 13.4](core.md#134-what-is-sung) on lyrics hold in every checked reading too. Which accidentals the page prints also follows from all of them (rule `accidental_display`, [presentation, Section 8.3](presentation.md#83-accidentals)).

### 3.1 Ties

[core, Section 10.2](core.md#102-ties) defines when a tie connects in a reading.

- **Cue ties** (both ends silent cue heads) are printed only. In a reading, a selected visit of `to` continues the latest selected visit of `from` whose end is exactly the moment of its attack, on an earlier visit, or on the same visit with an earlier grace position.
- **Printed tie.** A tie MUST either be joined in written order (the end of `from` at the moment of the attack of `to`, and `from` before `to`) or connect in some checked reading.
- **Sounding tie.** A sounding tie MUST connect in some checked reading. In a reading that removes one of its ends, the other sounds alone.
- **Exemptions.** Both rules exempt a tie with an end that writes `times` and is selected in no checked reading; a sounding one is then unreachable content ([Section 3.6](#36-unreachable-content)). The second rule also exempts a tie whose ends lie on one staff in a `decoration` ossia: it is printed only.
- **Competing ends.** In one reading, two connected ties that leave from the same instance, or that arrive at the same instance, compete. Competition MUST be refused when one of the competing ties has an end whose item has `times` or lies in a voice of an ossia choice; otherwise it is allowed. Cue ties do not compete.

### 3.2 Slurs

When the `from` of a slur is not strictly before its `to` ([core, Section 10.3](core.md#103-slurs-and-lines-between-notes)), some checked reading MUST select `from` on an earlier visit than the last visit on which it selects `to`.

### 3.3 Position lines, returns and print segments

- For a position line with a positive length, some checked reading MUST reach `from` before `to`: the first time it reaches `from` (by a visit containing it, ends included, or by a jump or repeat return leaving there) is earlier than the last time it reaches `to`.
- Some checked reading MUST select the dynamic or tempo that a `return_to` names. Where that reading also selects the return, it MUST select the return on the same or a later visit than the first one that selects the record named.
- Print segments of a span that runs along the route need a checked reading as [presentation, Section 6.4](presentation.md#64-print-segments) states.

### 3.4 Lyrics

- **Whole words.** A choice MUST NOT split a word. The visits of a reading are grouped by navigation round and pass (each syllable is counted by the pass of its own anchor and by its first visit in the group). In each group the syllables of a word that are sung, in the order in which they are sung, MUST be either the whole word in written order or a piece of it that the printed reading also sings in one of its groups. The printed reading itself is not restricted: a word that runs into a repeat is divided over the passes by the page.
- **Broken extenders.** Where a choice silences the note of a syllable or a note that its extender reaches (an omission, or an ossia that replaces the voice), no later note that the extender reaches may sound in the same stretch.

### 3.5 Ossia choices

The two sides of an ossia choice MUST cover the same time. This is checked on every visit of every checked reading that lies in the measures of the ossia. Within the part of the ossia range that the visit covers, the intervals covered by the notes and rests of the main voices and those covered by the items of the ossia voices, each taken together, MUST be equal. No item of either side may extend beyond the visit. Gaps that both sides leave are allowed. The subdivisions may differ, and a rest MAY stand against a sounding note.

### 3.6 Unreachable content

Content that no checked reading reaches is kept and printed. It is a finding *unreachable content* ([canonical, Section 5.2](canonical.md#52-findings-about-the-content)), one for each of these:

- a note, chord or rest whose `times` contains a pass on which no reading selects its anchor ([core, Section 3.8](core.md#38-pass-lists));
- a direction or hairpin, and an omission, whose `times` contains such a pass;
- a lyric line, when one of its syllables has a pass, written or by default pass *k*, on which no reading sings this syllable ([core, Section 13.4](core.md#134-what-is-sung)); that other syllables are sung on the pass does not help. Syllables in a `decoration` and syllables sung on every pass are not reported;
- a jump whose `times` contains an arrival number on which it is taken in no reading, whether because the arrival does not occur or because an earlier jump at the same cut is taken on it;
- an ossia choice, when some note, chord or rest of the ossia lies in no visit, not even in part;
- a sounding tie that is exempt because an end with `times` is selected in no reading ([Section 3.1](#31-ties)).

A pass or arrival number that is written in the file is reached by a checked reading if any reading reaches it. Passes of an open repeat beyond every written number are not listed.

To find this content, the combinations of route choices suffice. A content choice changes no visit, and for each object one fixed content choice is enough: `ossia` for a syllable on a note of an ossia of kind `choice`, the defaults for every other object above. If a route reaches the object, or sings the syllable, on a pass with any choice, it does so with this one. So one walk of each route, on which every object is taken with that choice, gives the same result as all checked readings.

---

## 4. Why the checked readings are enough

The round counts of an open repeat from 1 to *M* + 3 stand for every count, and for `live`. This rests on the rules for routes and on one requirement on the checks.

**What follows from the rules.** In a score that keeps the rules on routes, for every choice at the other choice points:

1. Every reading enters the open repeat exactly once, and its rounds 1 to *N* follow one another. The number of rounds *N* changes no step and no visit before or after the repeat, visit ordinals, navigation rounds and passes included, and no result of the clash rule ([Section 2.4](#24-optional-cuts)).
2. Round *k* visits whole measures of the repeat on the pass *k*. It depends on *N* only by being the last round (it takes the `exit` ending) or not. A check of a round thus sees which of the pass lists written in the repeat contain *k*, and whether the round is the last.
3. Every pair of consecutive rounds that occurs with some number of rounds, seen in this way, occurs with at most *M* + 3 rounds. For *N* > *M* + 3 such a pair lies within rounds 1 to *M* + 1, or consists of two rounds without conditions, or of such a round and the last one; each of these occurs with *M* + 3 rounds.

*M* + 3 is the least bound that holds for every score: where each pass from 1 to *M* is written, the rounds *M* + 1 and *M* + 2 of *M* + 3, neither of which is the last, form a pair that occurs with no smaller number of rounds. A [machine-checked proof](../formal/README.md) of these statements accompanies this specification.

**What is required of the checks.** A check made on readings MUST NOT relate more than two rounds of an open repeat, and two only when they follow each other. It MAY relate one round to content outside the repeat, which does not depend on *N*. This is a requirement on every check of the format, also on one that a later version adds. The checks of this version keep it:

- a tie joins across a repeat return only at the shared boundary;
- an extender ends at a route transition;
- the syllables of a word are compared within one pass;
- an omission or an ossia choice inside an open repeat overlaps it and is refused;
- the clash rule concerns no cut of an open repeat.

---

## 5. The play-order guarantee

The number of rounds of an open repeat read `live` is fixed only when the player ends it. Once these numbers are given, whatever they are, the route records of every accepted file define exactly one sequence of visits for each reading, that is for every combination of choices, and every such reading satisfies the checks of this specification.

- **One finite sequence for each reading**, with these numbers given, follows from the rules of [core, Section 11](core.md#11-routes) and [Section 2](#2-where-choice-points-may-stand) alone, for any number of measures, jumps and rounds. Each step of the traversal is a function of its state, the route records and the choices. The written order of jumps matters only between jumps that are not optional, because the clash rule refuses every arrival at which the place of an optional cut in that order could make a difference. A machine-checked proof accompanies this specification.
- **Every reading satisfies the checks** because the reader makes them on every checked reading, and, for the round counts of an open repeat that it does not try, because of the requirement of [Section 4](#4-why-the-checked-readings-are-enough).
