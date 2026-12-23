# Conformance tests of the MuJSON format

These files test programs that read, write or check MuJSON scores, in any language. The rules are in the [specification](../spec/README.md); the tests add none. When a test and the specification disagree, the specification holds, and the test is an error to report. *The reference* is [mujson-rs](https://github.com/mujson/mujson-rs), the implementation from which the expected values come.

| Directory | Holds | For |
| --- | --- | --- |
| [refuse](refuse/index.json) | files that break exactly one rule, each with its correction | all programs |
| [content](content/index.json) | accepted files with what sounds in them, when and with which words | content readers |
| [presentation](presentation/index.json) | accepted files with the values of one presentation rule | presentation readers |
| [canonical](canonical/index.json) | pairs of an accepted file and its canonical form | writers and checkers |
| [findings](findings/index.json) | accepted files with the findings about their content | checkers |

Every directory has an `index.json`; its list `tests` has one entry for each test, and a file name in it is relative to the directory. The files are small, and all were written for this suite or for the specification. The accepted files are canonical, except the first file of a pair in `canonical`, `content/one-head-chord.mujson`, and a few corrected files in `refuse`.

A program passes when it

- refuses the files of `refuse` that its class must find, and accepts every other file of the suite;
- gives the expected values of the directory for its class.

The specification itself lies beside this directory, as `../spec`: the worked examples are read from there.

A good start for a new reader is `content` and those files of `refuse` whose names begin with `core-5.3`, `core-10` and `core-11`: ossias, ties and routes are where programs go wrong.

Nothing is said about the words of an error message, or about how a program shows its results. The forms below are only the forms in which the expected values are written down.

## refuse

| Field | Meaning |
| --- | --- |
| `file` | the file that must be refused, named by document, section and subject |
| `document`, `section` | where the rule stands in the specification |
| `rule` | the rule in one sentence |
| `at` | the place of the breach as a JSON Pointer (RFC 6901); `""` is the whole file. See below. |
| `also_at` | other places of the same breach, where it lies between two records: a list, only in a few tests |
| `finder` | which programs must refuse the file: `content reader`, every program; `writer`, a writer and a checker; `checker`, only a checker. The others may accept it ([core, Section 2.3](../spec/core.md#23-what-it-does-not-check)). |
| `breaks_too` | a second rule that the file breaks because no file can keep it: only in a few tests |
| `correction` | a JSON Patch (RFC 6902) that makes the file valid |
| `corrected` | in place of `correction`, for a fault in the text of the file: the name of the corrected file |

**Comparing places.** A program gives the right place when its pointer and `at` (or one of `also_at`) are equal, or one of them leads to the other, and its pointer does not lead out of the record. The record is `at` up to and including its last index; without an index it is the whole file. For example, with `at` = `/music/measures/0/voices/v/1/dots`, the places `/music/measures/0/voices/v/1` and `/music/measures/0/voices/v/1/dots` are right, `/music/measures/0/voices/v` and `/music/measures/0/voices/v/1/type` are not. One of several reasons with a right place is enough.

`section` is the place where the rule is stated most plainly; some rules stand in two sections, so a program that names another section is not wrong.

Every file breaks one rule, as far as this could be checked: the correction has no step that is not needed, the reference gives one reason, and small changes that end the breach were tried, to see whether another one was hidden behind it. The corrected score is accepted. A program that accepts the file but not its correction, or refuses both, has misread the rule or lacks another one.

The list `without_a_file` names the rules that no file can show, with the reason.

## content

`expected` names a file with the values that follow. Rationals are strings in reduced form (`"3"`, `"3/2"`), and `at` is always the JSON Pointer of an object in the score. Measures are given by their index from 0, a cut as `[measure, offset]`. Visits, measures and what stands per visit are in order; other lists have no order. `sections` names the sections of the specification that the test is about, and `shows` says what to look at. The last entries of the index are the worked examples of the specification, in `../spec/examples`.

| Key | Value |
| --- | --- |
| `verdict` | `accept` |
| `measures` | per measure `{length, meter, counted, number}`; `meter` is the time signature in force as written |
| `items` | for every note, rest, chord, tuplet and space of the voices `{at, onset, duration}`; for every grace note or grace chord `{at, host}` with the pointer of its host |
| `heads` | for every head and rest `{at, staff}` with its staff, `null` when the staff has no name, and for a pitched head `midi`, its key number. The head of a chord is the entry of `chord`, also when the chord has one head. |
| `repeats` | per written repeat `{at, first, last, rounds, returns}`; `returns` lists the measures at whose end it returns. For an open repeat `rounds` and `returns` are `null`. |
| `strophic` | the repeat of a score with verses and without routes, `{first, last, rounds}`, or `null` ([core, Section 13.5](../spec/core.md#135-strophic-repeat)) |
| `passes` | for every note, chord, rest, direction, hairpin and omission `{at, of, times}`: the values of the rules `pass_set_of` (`[first, last]`, or `null` outside repeats) and `pass_set_times`. `of` is always the default, the innermost repeat, also where the file writes another one; `times` are the passes that this record can have by default, in the repeat it counts: the one the file writes in `of`, else the innermost |
| `lyrics` | for every syllable `{at, passes, extender_end}`: the passes of its line, and the end of its extender as a cut or `null` |
| `ossias` | per ossia `{at, from, to, main_voices}` |
| `visits` | the printed reading in order: `{measure, from, to, ordinal, round, passes}`; `round` is the navigation round, and `passes` lists `[first, last, pass]` for every repeat around the measure, the outermost first |
| `sounding` | per visit, the heads selected on it that sound, graces included; rests and silent cue heads are left out |
| `sung` | per visit, `{at, from, to}` for every syllable that begins on this visit, in quarter notes from the start of the reading, all visits laid end to end |

## presentation

`rule` names a rule of [presentation, Section 8.2](../spec/presentation.md#82-the-rules). The expected file has the values of this rule for the whole score, `{at, part?, value}`. A value is always what the rule gives, also where the file writes its own choice in the field that the rule supplies. `null` is a place where the rule gives nothing.

**These values come from the reference implementation. No second implementation has confirmed them yet**; the values in `content` have been confirmed by one that was written from the specification alone. An error in this suite is most likely here.

`part` tells apart several values at one pointer: `kind` says which part of the object is meant.

| `kind` | Further keys |
| --- | --- |
| `beam_hook` | `level`: the level of the partial beam, 2 for a sixteenth |
| `fingering`, `mark` | `mark`: the kind; `side`: the side, where the rule is evaluated for each side |
| `ossia_boundary` | `end`: whether it is the end of the ossia, or its start |
| `signature` | `staff`, `offset` in the measure, `after_barline`: whether it is printed after the barline |
| `tuplet` | `depth`: 1 for the outermost |
| `voice` | `staff` and `voice` |

Most values are the values of the field that the rule supplies. The others are:

| Rule | Value |
| --- | --- |
| `accidental_display` | the accidental that is printed, `null` for none |
| `beam_grouping` | the depth, 0 for no join; the first item of a run is listed too |
| `beat_grouping` | the groups, each as a number of units; the unit is the smallest one of the time signature |
| `cross_staff_membership` | the first item of the group, or `null` |
| `display_pitch`, `written_pitch` | the pitch as a string |
| `ossia_staff_context` | `clef`, `octave`, `key`, `time` and the transposition |
| `part_notation_policy` | `beam_policy` and `stem_policy` |
| `shared_notehead` | all heads that share the printed head, or an empty list |
| `signature_in_force` | `clef`, its `octave`, and `key` as a list |
| `stacking_order` | the rank on its side, 1 next to the staff or the head |
| `staff_height` | steps above the bottom line |
| `tie_start_visible`, `notehead_filled`, `tuplet_bracket` | a boolean |
| `transposition_in_force` | `steps` and `semitones` from written to concert pitch |
| `voice_rank`, `overlap_voice_rank` | `rank`, 1 for the first, of so many `voices` |
| `written_key_in_force` | the key as a list, `null` without a written key |

## canonical

`file` is accepted but not canonical, and `canonical` names its canonical form. A writer gives exactly the bytes of `canonical` for both; a checker calls the first not canonical and the second canonical. In one test, `1-canonical-file`, both are the same. `section` is the section of [canonical.md](../spec/canonical.md) that the pair is about, and `does` says what the writer does.

There is a pair for every kind of rewriting in Sections 2 to 4 and for every sorted list in the table of lists (Section 3, names that begin with `3-order`). The files whose names begin with `6-keys` together have every key of every object in the table of keys (Section 6), all in the opposite order. Their entry has `objects`, a list of `{object, at}`: a row of that table and the places of such objects in the file, which together have the keys that the file has of this row. So a program can compare the order of the keys place by place and name the rows that fail.

## findings

`findings` lists what a checker reports about the content ([canonical, Section 5.2](../spec/canonical.md#52-findings-about-the-content)): `at` is the record and `kind` one of `unreachable content`, `text against value` and `unknown rule set`. What a program calls these kinds is its own matter; it may also point at a field of the record. An empty list means that none of the three may be reported. Whether a file is canonical, and any further remark of a program, is not part of these tests.

## run.py

[run.py](run.py) tests a program in any language. It needs only Python 3.11.

```
python3 run.py [--read COMMAND] [--derive COMMAND] [--write COMMAND] [--check COMMAND] [--verbose]
```

The program must follow a small protocol, for which a few lines around it are enough: it reads paths of files from standard input, one a line, and answers each with one line of JSON, in the same order. The answer always has `verdict`: `accept`, `refuse`, or `capacity` when the file is beyond the program. With `refuse`, `reasons` may list `{at, message}`. An accepted file has further keys:

| Option | The program is | Further keys |
| --- | --- | --- |
| `--read` | a content reader | those of [content](#content) |
| `--derive` | a presentation reader | `rules`: `{rule: [{at, part?, value}]}`, as in [presentation](#presentation) |
| `--write` | a writer | `canonical`: the canonical text |
| `--check` | a checker | `canonical`: a boolean; `findings`: `[{at, kind}]` |

It prints a line for each class and directory, one more for the places that the program names in `reasons`, and every test that fails; the exit status is 1 when there is one. A reader may accept a file of `refuse` whose `finder` is `checker` or `writer`, a writer one whose `finder` is `checker`; `--verbose` names these.

For the reference, in a clone of mujson-rs:

```
cargo build --release -p mujson-core --example conformance
P=target/release/examples/conformance
python3 spec/tests/run.py --read "$P read" --derive "$P derive" --write "$P write" --check "$P check"
```

## Licence

The tests are dedicated to the public domain ([CC0 1.0](LICENSE)). The program `run.py` is licensed under [MIT](../LICENSE-MIT) or [Apache-2.0](../LICENSE-APACHE), at your option.
