# The MuJSON score format

A [Chinese translation](zh/README.md) is informative.

Format version 0, a draft ([core, Section 4.1](core.md#41-top-level-fields)), and rule set `standard/1`. The specification has four parts. They were written to be read separately: most programs need only the first.

| Document | Content | Read it when |
| --- | --- | --- |
| [core.md](core.md) | The file, its fields, musical time, notes, marks, directions, spans, routes, lyrics; what sounds, when and in which order. | always, and first |
| [presentation.md](presentation.md) | The object `appearance` and the rules that give stems, beams, accidentals, sides and the like. | you draw a score |
| [canonical.md](canonical.md) | The one exact form in which a writer writes a file, and what a checker reports about an accepted file. | you write files |
| [choices.md](choices.md) | Alternative readings (ossias, cuts, optional and open repeats) and the checks over all of them. | you offer choices to a player, or check files |

The file `smufl-names.txt` belongs to the specification: it is the registry of glyph names. The directory `examples` holds the worked examples of core.md as complete files, each with the values a content reader finds in it (`*.expected.json`).

## Beside the text

| | What it is for |
| --- | --- |
| [JSON Schema](../schema/README.md) | Completion and a first check in editors, and the list of all fields for a program to read. |
| [Conformance tests](../tests/README.md) | Small files that break one rule each, and accepted files with the values a program should find. |
| [Formal model](../formal/README.md) | The rules on repeats and jumps as definitions in Lean, with proofs that every accepted score has exactly one play order for each reading (the player decides the rounds of a `live` repeat). |

None of them is normative. Where one of them and the text disagree, the text holds.

## Conformance

A program conforms to this specification as one or more of these. The key words MUST, SHOULD and MAY are used as [core, Section 1.3](core.md#13-conventions) says.

| Class | What it does | It MUST follow |
| --- | --- | --- |
| **Content reader** | Gives the content of a score: what sounds, when, in which order, with which words and signs. | core.md |
| **Presentation reader** | Also gives everything needed to draw the score. | core.md and presentation.md, and from choices.md the list of readings ([choices, Section 1](choices.md#1-readings)), which some rules of the page use |
| **Writer** | Produces the bytes of a file from a score. | core.md and canonical.md. The scores it writes MUST satisfy the whole specification. |
| **Checker** | Decides whether a file is a valid score. | all four documents |

A **checker** MUST accept every file that satisfies the specification and MUST refuse every file that breaks a rule of it ([core, Section 2.1](core.md#21-what-a-content-reader-does)). It reports at least one reason for a refusal ([core, Section 2.4](core.md#24-refusals)), and says what [canonical, Section 5](canonical.md#5-findings-about-an-accepted-file) requires about an accepted file: whether it is canonical, and what in its content looks like a mistake. It can produce the canonical bytes of an accepted file. It need not evaluate a derivation that no check reads.

Only a checker decides validity. The other readers rely on it: they give the right result for every valid score, and need not find every error ([core, Section 2.3](core.md#23-what-it-does-not-check)). A program that changes scores is a reader and a writer; how it changes a score is not part of the format.

## Open questions

These points are settled in the text as it stands, but another rule may be better. Scores that speak for one or the other are welcome.

- **Dynamics of different scopes.** How a dynamic for a staff and one for the whole score act together is left to the program ([core, Section 9.2](core.md#92-dynamics)).
- **Lyrics after a jump.** Outside repeats, lines of lyrics are compared measure by measure ([core, Section 13.3](core.md#133-passes-of-lines)). When a passage with two verses is played twice through a *D.C.*, a syllable that stands alone in its measure is therefore sung both times, also when it ends a melisma of the other verse.
- **Words divided by the page.** A choice must not divide a word, but the printed reading itself may, where a word runs into a repeat ([choices, Section 3.4](choices.md#34-lyrics)). Such a word may be intended or a mistake in the source; a checker does not report it.
- **Sides of a few marks.** The marks `scoop`, `plop`, `doit`, `falloff`, `stress` and `unstress` follow the voice side and the stem ([presentation, Section 8.2](presentation.md#82-the-rules)). The first four are usually drawn beside the head.
- **Two writings of a sign.** A variant of the Segno or Coda can be written in the text or in `appearance` ([canonical, Section 2.5](canonical.md#25-printed-texts)), so one printed result has two canonical files.
- **Brackets and names.** Brackets around a text move to `appearance` only when the direction has a name ([canonical, Section 2.7](canonical.md#27-brackets-written-as-text)).

## Licence

The specification is licensed under the [Creative Commons Attribution 4.0 International License](LICENSE). The author to name is "The MuJSON authors". Two parts have terms of their own: `smufl-names.txt` keeps the notice at its beginning, and the files in `examples` are dedicated to the public domain ([CC0 1.0](examples/LICENSE)).
