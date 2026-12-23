# MuJSON: reading the content of a score

Format version 0, a draft ([Section 4.1](#41-top-level-fields)). Derivation rule set `standard/1`.

This document tells a program how to read a MuJSON score and find out what is in it: which notes sound, when, in which order, and with which words, marks and directions. It is complete by itself. The other parts of the specification (how the page looks, the exact form a writer produces, and the alternatives a score offers) are listed in [README.md](README.md). The English text is authoritative; translations are informative.

## Contents

- [1. Introduction](#1-introduction)
  - [1.1 What a MuJSON file is](#11-what-a-mujson-file-is)
  - [1.2 Scope of the format](#12-scope-of-the-format)
  - [1.3 Conventions](#13-conventions)
- [2. Reading the content](#2-reading-the-content)
  - [2.1 What a content reader does](#21-what-a-content-reader-does)
  - [2.2 What it may ignore](#22-what-it-may-ignore)
  - [2.3 What it does not check](#23-what-it-does-not-check)
  - [2.4 Refusals](#24-refusals)
  - [2.5 Implementation capacity](#25-implementation-capacity)
- [3. Values](#3-values)
  - [3.1 JSON](#31-json)
  - [3.2 Values that are left out](#32-values-that-are-left-out)
  - [3.3 Names and references](#33-names-and-references)
  - [3.4 Scalars](#34-scalars)
  - [3.5 Musical time](#35-musical-time)
  - [3.6 Positions and ranges](#36-positions-and-ranges)
  - [3.7 Scope](#37-scope)
  - [3.8 Pass lists](#38-pass-lists)
  - [3.9 Sides of a cut and written position](#39-sides-of-a-cut-and-written-position)
  - [3.10 Printed text](#310-printed-text)
  - [3.11 Other accepted writings](#311-other-accepted-writings)
  - [3.12 Size limits](#312-size-limits)
- [4. The document](#4-the-document)
  - [4.1 Top-level fields](#41-top-level-fields)
  - [4.2 Derivation rule sets](#42-derivation-rule-sets)
  - [4.3 Metadata](#43-metadata)
  - [4.4 Page texts](#44-page-texts)
  - [4.5 References from other files](#45-references-from-other-files)
- [5. Parts, staves and voices](#5-parts-staves-and-voices)
  - [5.1 Parts](#51-parts)
  - [5.2 Voices](#52-voices)
  - [5.3 Ossia](#53-ossia)
- [6. Measures](#6-measures)
  - [6.1 Measure fields](#61-measure-fields)
  - [6.2 Time signatures](#62-time-signatures)
  - [6.3 Measure numbers](#63-measure-numbers)
  - [6.4 Barlines](#64-barlines)
  - [6.5 Clefs, keys, transpositions and labels](#65-clefs-keys-transpositions-and-labels)
  - [6.6 Signs after grace notes](#66-signs-after-grace-notes)
- [7. Notes, chords, tuplets and spaces](#7-notes-chords-tuplets-and-spaces)
  - [7.1 Items and durations](#71-items-and-durations)
  - [7.2 Notes and rests](#72-notes-and-rests)
  - [7.3 Chords](#73-chords)
  - [7.4 Tuplets](#74-tuplets)
  - [7.5 Grace notes](#75-grace-notes)
  - [7.6 Spaces](#76-spaces)
  - [7.7 Fingering](#77-fingering)
- [8. Marks](#8-marks)
  - [8.1 Writing marks](#81-writing-marks)
  - [8.2 Kinds and parameters](#82-kinds-and-parameters)
- [9. Directions](#9-directions)
  - [9.1 Rows](#91-rows)
  - [9.2 Dynamics](#92-dynamics)
  - [9.3 Tempo](#93-tempo)
  - [9.4 Chord symbols](#94-chord-symbols)
  - [9.5 Figured bass](#95-figured-bass)
- [10. Spans](#10-spans)
  - [10.1 Rows](#101-rows)
  - [10.2 Ties](#102-ties)
  - [10.3 Slurs and lines between notes](#103-slurs-and-lines-between-notes)
  - [10.4 Arpeggios](#104-arpeggios)
  - [10.5 Measured tremolos](#105-measured-tremolos)
  - [10.6 Pedals](#106-pedals)
  - [10.7 Octave lines and position lines](#107-octave-lines-and-position-lines)
  - [10.8 Spans at an ossia](#108-spans-at-an-ossia)
- [11. Routes](#11-routes)
  - [11.1 Route records](#111-route-records)
  - [11.2 Repeats and endings](#112-repeats-and-endings)
  - [11.3 Targets and jumps](#113-targets-and-jumps)
  - [11.4 The traversal](#114-the-traversal)
  - [11.5 Visits and what they play](#115-visits-and-what-they-play)
- [12. Choice points](#12-choice-points)
  - [12.1 Omissions](#121-omissions)
- [13. Lyrics](#13-lyrics)
  - [13.1 Lines, words and syllables](#131-lines-words-and-syllables)
  - [13.2 Languages](#132-languages)
  - [13.3 Passes of lines](#133-passes-of-lines)
  - [13.4 What is sung](#134-what-is-sung)
  - [13.5 Strophic repeat](#135-strophic-repeat)
- [14. Values derived for the content](#14-values-derived-for-the-content)
  - [14.1 Derivation rules](#141-derivation-rules)
  - [14.2 The content rules](#142-the-content-rules)
- [15. What a score does not say](#15-what-a-score-does-not-say)
- [Appendix A. Glossary](#appendix-a-glossary)
- [Appendix B. A complete example](#appendix-b-a-complete-example)

---

## 1. Introduction

### 1.1 What a MuJSON file is

A MuJSON file holds one printed music score as JSON. It records what is printed and the structure needed to read it: parts, staves and voices; measures; notes, rests and chords with their written values; marks, directions and spans; clefs, key signatures and transpositions; repeats, endings and jumps; lyrics; and the author's explicit choices about how the score is drawn.

This is a complete score of one measure with one note:

```json
{
  "format_version": 0,
  "derivation_rules": "standard/1",
  "music": {
    "parts": [{"staves": [{"id": "s"}], "voices": [{"id": "v", "staff": "s"}]}],
    "measures": [{"time": "4/4", "voices": {"v": [{"note": "C4", "type": "1"}]}}]
  }
}
```

A longer example is in [Appendix B](#appendix-b-a-complete-example). A score file has the extension `.mujson`. Its version is the one number `format_version`.

A file does not repeat what follows from the rest of the score. Such values are derived by rules ([Section 14](#14-values-derived-for-the-content)).

### 1.2 Scope of the format

The specification covers the score layer only: the structure, fields and value syntax of a score file; the checks a file must pass; the canonical form in which it is written; the rules that give the values a file leaves out; and the play order.

Out of scope are:

- performance processing (tempo values, dynamic levels, timing) and accompaniment design. These belong to separate files that refer to a score ([Section 4.5](#45-references-from-other-files)). Their formats are not defined here;
- page layout: line and page breaks, spacing, coordinates, curve shapes and beam slopes;
- conversion from and to other formats.

### 1.3 Conventions

The key words MUST, MUST NOT, REQUIRED, SHALL, SHALL NOT, SHOULD, SHOULD NOT, RECOMMENDED, NOT RECOMMENDED, MAY and OPTIONAL in this specification are to be interpreted as described in BCP 14 (RFC 2119, RFC 8174) when, and only when, they appear in all capitals.

Field names, values and JSON text are written in `code`. `parts[]` denotes the elements of the array `parts`; `appearance.tuplet.text` is the field `text` of the rows of the table `tuplet` in the object `appearance`. A record is often given as a shape such as `{id?, staff}`: a field marked `?` may be left out. In field tables, the column **Presence** uses the terms of [Section 3.2](#32-values-that-are-left-out).

These terms are used from the start:

- A **head** is one notehead of a note or chord. Its **key** is the MIDI number of its pitch.
- A **written value** is a note value such as quarter or eighth, without its dots. The **quarter note** is the unit of musical time.
- An **item** is a note, rest, chord, tuplet or space in a voice. Grace notes are attached to an item, their **host**: **before-graces** (field `graces`) and **tail graces** (field `tail_graces`). A **main item** is an item that is not a grace ([Section 7](#7-notes-chords-tuplets-and-spaces)).
- A **cue** head is printed small and silent; every other note head is a **sounding** head.
- The music is played in **visits** to measures. A **pass** is one round of a repeat. A **reading** is one way through the score; the **printed reading** is the one without any choice of the player ([Section 11](#11-routes), [Section 12](#12-choice-points)).

Other terms follow common usage; [Appendix A](#appendix-a-glossary) lists the terms that several sections use.

---

## 2. Reading the content

### 2.1 What a content reader does

A **content reader** takes the bytes of a file and either gives the content of the score or refuses the file. It follows this document only.

A content reader:

1. MUST read every file that satisfies this specification, within its capacity ([Section 2.5](#25-implementation-capacity));
2. MUST refuse a file that breaks a rule of this document. Every restriction stated here is a rule, whether or not it uses a key word: what a field may hold, where it may stand and what it must agree with. A breach is refused unless the text says otherwise. A refused file yields no score;
3. MUST NOT repair or guess;
4. MUST read only format version 0 and MUST refuse every other version;
5. MUST accept the writings of [Section 3.11](#311-other-accepted-writings);
6. MUST implement every content rule of [Section 14](#14-values-derived-for-the-content) that it uses, together with the content rules those read;
7. MUST report at least one reason for a refusal, located as [Section 2.4](#24-refusals) says, and SHOULD report the findings of [canonical, Section 5.2](canonical.md#52-findings-about-the-content).

### 2.2 What it may ignore

A content reader MAY ignore:

- the object `appearance`, except for what holds in the whole file: the encoding and syntax of JSON, unique keys and no `null` ([Section 3.1](#31-json)), and the characters of strings ([Section 3.4](#34-scalars)). It need not look for unknown fields there. Its records have no names. Appearance never changes the performance: which notes sound, when, in which order and with which words does not depend on it;
- every rule of [presentation.md](presentation.md): written and displayed pitch, keys and clefs in force, stems, beams, accidental signs, sides, stacking, brackets and similar. Pitch is stored as concert pitch, so no content rule needs a written pitch, a key signature, a clef or a transposition;
- every rule of [canonical.md](canonical.md). The writings a reader must accept are stated here;
- every rule of [choices.md](choices.md). A content reader reads each choice point at its default ([Section 12](#12-choice-points)). It checks the records that declare choices as this document describes them, and need not evaluate them.

A program that writes a file back MUST keep what it ignored, `appearance` included.

### 2.3 What it does not check

A file is a valid score only when it keeps the rules of all parts of the specification. Deciding this is the task of a checker and is not split into levels: it may read any rule and any appearance field. A content reader gives the right content for every valid score. It does not find these errors, and so it may read a file that a checker refuses:

- anything else wrong inside `appearance`; a span written twice ([presentation, Section 6.3](presentation.md#63-spans)); and music that cannot be printed, for example a pitched note under a percussion clef ([presentation.md](presentation.md));
- an error that shows only in another reading than the default one, and a rule on where alternatives may stand ([choices.md](choices.md));
- texts longer than the size limit and numbers in a refused spelling ([canonical.md](canonical.md)).

### 2.4 Refusals

Unless this document says otherwise, these are refused wherever they occur: invalid encoding or JSON; a missing or unknown field; `null`; a value of the wrong JSON type or outside its enumeration or range; a duplicate identity; a reference to nothing; and two statements of the same fact, where a rule of this document says that there is only one. Notation that this version does not support is refused too, and never changed silently.

A reader MAY report several reasons for one refusal. Each reason MUST be located at the field of the original JSON input it concerns and, where useful, at the score object (measure, record name). A JSON Pointer (RFC 6901) is a suitable form; the empty pointer denotes the whole document. An error in the syntax of a printed text SHOULD also give the byte offset in the decoded UTF-8 text.

This specification does not define program codes, message texts or the form in which a program reports what it finds.

### 2.5 Implementation capacity

The format sets no limit on the size of a file, on the number of parts, staves, voices, measures or other records, on the length of a reading, on musical time, or on the magnitude of an integer or a tempo whose field states no range. An implementation MAY refuse an input that exceeds its capacity, for example because it cannot hold a value, a sum of durations or a reading. Its limits are implementation-defined. It MUST NOT misread such an input: it either reads it completely and correctly or refuses it, and it reports the refusal as a matter of capacity, not as a violation of the format.

This includes the numbers of the JSON text. A number that is valid JSON but beyond what the JSON parser represents (for example `1e400`, or an integer of hundreds of digits) is refused as a matter of capacity, not as invalid JSON. Whether the field admits such a value is decided only when it can be read.

---

## 3. Values

### 3.1 JSON

A file MUST be a UTF-8 encoded JSON text (RFC 8259) without a byte order mark, whose top-level value is an object.

- The keys of every object MUST be unique.
- Only the fields listed in this specification are allowed. An unknown field MUST be refused; no field has an alias.
- `null` MUST NOT appear anywhere.
- Readers MUST accept any order of object fields and any white space between tokens.

Enumerated values are written in `snake_case`. Declared names and printed texts are strings.

### 3.2 Values that are left out

Every field has one of these kinds of presence.

| Presence | Meaning when omitted | An explicit value |
| --- | --- | --- |
| **Required** | Not allowed; the file is refused. | Read as written. |
| **Fixed default** | The constant stated with the field. | A value equal to the constant is accepted wherever the record may stand, also where the field allows no other value, and means the same. |
| **Relative default** | A value that depends on the rest of the score, given by a derivation rule or by the text of the field. | Read as written. It is the author's choice, also when it equals the derived value. |
| **Absent if omitted** | The fact does not exist. | Read as written. |
| **Necessary value** | The value is determined by other content. | An equal value is accepted; a different value MUST be refused. |

Optional objects and arrays default to an empty collection. An explicit empty optional collection is accepted and means the same. A required empty object or array has its own meaning: `"key": []` states a key signature without accidentals.

### 3.3 Names and references

A record that another record refers to has a name, its field `id`:

```json
{"id": "n1", "note": "C4", "type": "4"}
```

- Every `id` field is optional. A record without `id` has no name. A reader MUST NOT derive a name for it.
- A name MUST be a non-empty string without the character `@`, Unicode white space or control characters. The full stop is allowed. It MUST NOT be the word `score`.
- Every name MUST be unique in the whole score.
- A record that is referred to MUST have a written name. A reference to a name that does not exist, or to a record of the wrong kind, MUST be refused.
- A program that writes the file back MUST keep every name, also one that nothing in the file refers to: another file may refer to it.

Handles that a program gives to unnamed records MUST NOT be written into a score or accepted as references.

### 3.4 Scalars

- An **integer** is a JSON number without fraction or exponent, within the range stated for the field. Pass numbers, repeat counts, string numbers, stacking pins, entry and line numbers and pages have no upper bound unless the field states one.
- A **boolean** is `true` or `false`.
- An **enumeration** is a string from the listed vocabulary.
- A number inside a string, such as `"3/4"` or `"C4"`, is written in ASCII decimal digits. It has a sign only where its syntax says so. Leading zeros are accepted, except where a rule excludes them.
- A **string** is a JSON string. Every string in a file MUST consist of characters that XML 1.0 allows (its production `Char`), after the escapes of JSON are resolved; `&` and `<` are ordinary characters. A field called *printed text* uses the syntax of [Section 3.10](#310-printed-text).

### 3.5 Musical time

Musical time is measured in quarter notes: a quarter note has length `1`, a dotted quarter `"3/2"`.

A **rational** `Q` is an exact rational number written as a string: an integer `"3"` or a fraction `"3/2"`. Numerator and denominator are integers, each with an optional sign `+` or `-`; the denominator is not zero. Unreduced fractions and a negative denominator are accepted; white space and decimal points are not.

Musical time is exact and has no bounds. An implementation MUST NOT round it; a value it cannot hold is a matter of capacity ([Section 2.5](#25-implementation-capacity)).

### 3.6 Positions and ranges

A position in the score is written in one of four ways. For example, `"m2@3/2"` is the point one and a half quarter notes into the measure named `m2`.

| Kind | Syntax | Meaning |
| --- | --- | --- |
| Local cut `L` | A non-negative `Q`, or `"end"` | A point in the measure that holds the record, measured from its start. Both ends of the measure are included. |
| Global cut `P` | `"m"`, `"m@Q"` or `"m@end"`, where `m` is a measure name | A point in the score: the start of measure `m`, the offset `Q` in it, or its end. |
| Note point `N` | `"n"`, or `"n@end"` where a field allows it | The attack of the head named `n`, or the end of its note. |
| Measure range `R` | `["first", "last"]` | The measures from `first` to `last`, both included, in declaration order. |

- A cut MUST NOT lie beyond the end of its measure. `"m@0"` means `"m"`; only in `appearance.clef` it names the clef after the barline, the row written `at: "0"`. An offset equal to the length of the measure means `"m@end"`.
- In a measure range, `first` MUST NOT come after `last`.
- Records inside a measure use local cuts; records outside measures use global cuts.

**Order and length.** The end of a measure and the start of the next are two written addresses (`"m1@end"` and `"m2"`) of the same moment. A rule that requires an order compares written positions ([Section 3.9.2](#392-written-position)), in which `"m1@end"` comes first. A rule that requires a positive musical length or different moments compares moments. So a hairpin from `"m1@end"` to `"m2"` is in order but has no length and is refused.

### 3.7 Scope

A record that governs a part of the score names it in the optional field `scope`: a part, a staff or a voice. Omitting `scope` means the whole score.

| Record | Accepted in `scope` |
| --- | --- |
| key signature (`context.key`), barline | part or staff |
| dynamic, hairpin, position line (`line`) | part, staff or voice |

A level the record does not accept, the value `"score"`, and a name that does not exist MUST be refused, located at `scope`. For `"score"` the reader suggests omitting the field.

A field that says where something is, rather than how far it reaches, is not a scope and has its own name: the `staff` of clefs, octave lines, texts, chord symbols and figured bass; the `part` of transpositions, labels and pedals; the home `staff` of a voice.

### 3.8 Pass lists

When music is repeated, some records apply only to some of the passes. They say so in `times`, for example `"times": [2]` on a note that is played the second time only.

`times` is a non-empty array of distinct positive integers, in any order. On an ending it lists passes of the repeat; on a jump it counts the arrivals at the jump's own cut ([Section 11.3](#113-targets-and-jumps)). On every other record it lists passes of the repeat that the record counts, decided at the **anchor** of the record:

| Record with `times` and `of` | Anchor |
| --- | --- |
| note, rest, chord | its attack. Graces have no `times` and use those of their host. |
| direction | its cut |
| hairpin | its `from` cut |
| omission | the start of its range, or the attack of its earliest head. A start at `"m@end"` counts as the start of the next measure. |
| lyric line | for each syllable, the attack of its note |

**The repeat counted** (rule `pass_set_of`) is the innermost repeat that contains the measure of the anchor, a strophic repeat ([Section 13.5](#135-strophic-repeat)) included. Outside repeats, `times` counts the visits to the measure. The optional field `of`, a measure range, names another repeat around the anchor instead. It MUST NOT be written without `times`, and MUST name a repeat written in `routes.repeat` whose measures contain the anchor. For example, on a note in m2, with a repeat of m2–m3 inside one of m1–m8, `"times": [2]` means the second pass of every run of the inner repeat, and `"times": [2], "of": ["m1", "m8"]` everything in the second pass of the outer one.

Without `times`, a record counts on every pass; only lyric lines have another default ([Section 13.3](#133-passes-of-lines)). [Section 11.5](#115-visits-and-what-they-play) says when a visit selects a record. An item that is not selected keeps its time in the voice.

### 3.9 Sides of a cut and written position

#### 3.9.1 The two sides of a cut

Several things can happen at one cut: a note ends, a repeat returns, a pedal is pressed, a grace note leads into the next note. A cut therefore has a **left side** and a **right side**.

- Tail graces lie at the left side of the end of their host.
- Key and clef signatures, tempo, dynamics, and the starts and ends of spans take effect at the right side. The end of a span still covers the tail graces on the left side.
- At the right side the following are read in this order: directions, context rows and the starts and ends of spans; all before-graces; clefs, octave line starts and pedal presses marked `after_graces: true`; the main items.
- Octave line ends and pedal releases always come before the before-graces, and before a press at the same cut.

Graces of different voices at the same moment are each read against their own host.

#### 3.9.2 Written position

The **written position** puts every written object in one order. Two objects are compared by, in turn:

1. the declaration order of their measures. The end of a measure comes before the start of the next;
2. the cut within the measure (`end` is the length of the measure);
3. the phase at the cut:
   1. *left*: the ends of main notes (`n@end`) and tail graces;
   2. *at*: the cut itself: directions, barlines, route cuts and, unless named below, context rows and span starts and ends written as global cuts;
   3. *after the barline*: a clef at `at: "0"`, unless marked `after_graces: true`;
   4. *before-graces*;
   5. *after graces*: clefs, octave line starts and pedal presses marked `after_graces: true`;
   6. *main*: the attacks of main items;
4. the part;
5. for a record without an item, its scope: the whole score, then the part itself, then its staves, then its voices;
6. the staff;
7. the voice;
8. the item within the voice;
9. the grace item; for a grace, its attack before its end (`n@end`);
10. the chord head.

Special cases:

- A component that an object does not have compares before every value of that component.
- Parts, staves and voices compare in declaration order (for voices, their rank, [Section 5.2](#52-voices)). Items, the graces of one host and the heads of one chord compare in the order of their lists.
- A head uses its own staff, also as a grace.
- The end of a grace has the position of the grace: after all attacks of its item and before the next grace.
- A declaration without a measure anchor has the position of its declaration. A dependent record has the position of the object it is attached to.
- Names take no part.

### 3.10 Printed text

Words on the page are strings with a little markup. For example, `"${dynamicForte} *ma dolce*"` prints a forte sign and words in italics. A content reader that only shows plain text can drop the markup, but it MUST accept it.

A printed text is what the JSON string holds after unescaping:

| Writing | Meaning |
| --- | --- |
| `*italic*`, `**bold**`, `***bold italic***` | Emphasis of one run of text. A sequence of asterisks first closes the open run; the remaining one to three asterisks open the next. Empty runs, nesting, runs that cross a glyph or placeholder, and unclosed emphasis MUST be refused. |
| `${auto}` | The object's default text, given in the table of fields below. It MAY be repeated. |
| `${name}` | The SMuFL glyph with exactly this name in the fixed registry. An unknown name MUST be refused. |
| `\*`, `$$`, `\\` | A literal asterisk, dollar sign and backslash. `$$` is recognised first, so `$${auto}` prints the literal text `${auto}`. Any other use of `\` or `$` MUST be refused. |

- Where a text is omitted, the default text of the object is printed; an object without a default prints nothing.
- A printed text MAY contain any character that XML 1.0 allows ([Section 3.4](#34-scalars)), including tab and line feed. CR LF and CR are read as LF.
- White space (space, no-break space, tab, line break and every other character with the Unicode property White_Space) is dropped at the start and end of the text. At the edge of an emphasised run, it is outside the emphasis, unless the runs on both sides have the same emphasis. A run of white space alone carries no emphasis.
- A text with only white space or characters without ink MUST be refused. It does not stand for `""`. The characters without ink are U+00AD, U+034F, U+061C, U+115F–1160, U+17B4–17B5, U+180B–180F, U+200B–200F, U+202A–202E, U+2060–206F, U+2800, U+3164, U+FE00–FE0F, U+FEFF, U+FFA0, U+FFF9–FFFB, U+1BCA0–1BCA3, U+1D173–1D17A and U+E0000–E0FFF.
- Characters of the Unicode private use areas MUST be written as glyph names.
- Glyph names consist of ASCII letters and digits and MAY begin with a digit. The registry is the file `smufl-names.txt` next to this document, one name and its code point per line: every name of the SMuFL glyph-name registry (at the commit named in that file), and the route-sign alternates `segnoJapanese`, `segnoSerpent1`, `segnoSerpent2`, `codaJapanese` and `codaSquare` of Bravura 1.482.

A **plain string** is printed without markup. It holds the characters of [Section 3.4](#34-scalars) except those for private use, white space at both ends is dropped, CR LF and CR are read as LF, and it MUST NOT be empty or hold only white space and characters without ink.

**Which fields hold text.** *Empty* says what `""` means. *`${auto}`* gives the default text it inserts, or says that the placeholder is refused; a text of only `${auto}` means the omitted text unless the table says otherwise. The texts in `appearance` are listed in [presentation, Section 2.3](presentation.md#23-texts).

| Field | Syntax | Empty | `${auto}` |
| --- | --- | --- | --- |
| `page_texts[].text`, `ossia[].text`, `rehearsal.text`, the `text` of a text direction, of a syllable, of an open ending, of an ornament and of `other_ornament` | printed text | refused | refused |
| `parts[].name.text` | printed text | The full name is not printed. | `value` |
| `measures[].text` | printed text | No measure number is printed; counting is unchanged. | the measure number |
| `octave_line.text` | printed text | No label is printed; the line and the displacement remain. | the octave sign, such as *8va* |
| `hammer_on.text`, `pull_off.text` | printed text | Only the arc is printed. | `H`, `P` |
| `context.label.name` | printed text | The full name is not printed from this point. | the part's `name.value`; refused when the part has no `name`. `${auto}` alone is a written text. |
| `parts[].name.abbreviation`, `context.label.abbreviation` | printed text | The same as omitted: no abbreviation is printed. | refused |
| `routes.target.text` | printed text | The same as omitted: no sign is printed. | refused |
| `glissando.text`, `slide.text`, `line.text` | printed text | The same as omitted: only the line is printed. | refused |
| `dynamic.text` | printed text | refused | the sign of `value`; refused on a return |
| `tempo.text` | printed text | refused | the metronome mark: `beat` = `bpm`, or `beat` = `equals`; refused without either |
| `harmony.text` | printed text | refused | the chord symbol of `value` |
| the `text` of a counted ending | printed text | refused | its pass numbers ([Section 11.2](#112-repeats-and-endings)) |
| `routes.jump.text` | printed text | refused | `D.C.` for `"start"`, `Fine` for `"end"`; refused for a target. On an optional jump, `${auto}` alone is a written text. |
| `parts[].name.value`, figured bass `prefix`, `number` and `suffix`, `other_articulation.texts[]` | plain string | refused | — |

Where `${auto}` is refused, the object has no default text.

### 3.11 Other accepted writings

Many contents can be written in more than one way. A reader MUST accept the following writings; each means the same as the plain one. [canonical.md](canonical.md) says which form a writer uses.

- Object fields in any order, and the rows and members of a list in any order, except where the order has meaning (below).
- An explicit fixed default, an empty optional collection, an empty item list of a voice, and an empty parameter object of a mark (`{"fermata": {}}` for `"fermata"`).
- The spellings of rationals and cuts of [Section 3.5](#35-musical-time) and [Section 3.6](#36-positions-and-ranges), and leading zeros ([Section 3.4](#34-scalars)).
- Consecutive spaces, and spaces at the end of a voice ([Section 7.6](#76-spaces)).
- A chord with one head ([Section 7.3](#73-chords)).
- White space at the edge of a text or of an emphasised run ([Section 3.10](#310-printed-text)), and a lyric elision written with another character ([Section 13.1](#131-lines-words-and-syllables)).
- An explicit `rounds` equal to the count given by the endings ([Section 11.2](#112-repeats-and-endings)).
- The alternative spellings of a unison transposition ([Section 6.5](#65-clefs-keys-transpositions-and-labels)), of chord symbols ([Section 9.4](#94-chord-symbols)), of figures ([Section 9.5](#95-figured-bass)), of the ends of an arpeggio ([Section 10.4](#104-arpeggios)) and of the head of a syllable ([Section 13.1](#131-lines-words-and-syllables)).

**Where order has meaning.** The order of these lists is content: parts, staves, voices, measures; the items of a voice or tuplet, graces, chord heads; the pitches of a key signature; figures; custom articulation texts; the groups of a `grouping`; page texts, creators and rights; ossia groups that start and end together on the same first host; directions of one kind at the same cut and scope; jumps at the same cut; the lyric lines of a part, the words of a line and the syllables of a word. The order of other rows, and of the entries of `times`, has no meaning.

### 3.12 Size limits

Single values have these limits. They are rules of the format; a value beyond them is invalid.

| Value | Limit |
| --- | --- |
| printed text | 4,096 bytes of UTF-8 in its canonical spelling ([canonical, Section 2.6](canonical.md#26-length-of-a-printed-text)). A content reader need not check it. |
| `fingering` | 4,096 bytes of UTF-8 |
| string in `metadata` | 4 MiB of UTF-8 |
| time signature | 16 numerators; 1,024 units of its finest denominator |
| tuplet | ratio numbers from 1 to 64; 64 items per level; 4 levels |
| number of dots | 8; 2 for a metronome beat |
| figured bass | 1 to 64 figures |

---

## 4. The document

### 4.1 Top-level fields

<!-- fields: Document -->

| Field | Type | Presence | Definition |
| --- | --- | --- | --- |
| `format_version` | integer | Required | MUST be `0`. |
| `derivation_rules` | string | Required | The rule set that gives the values the file does not write ([Section 4.2](#42-derivation-rule-sets)). |
| `metadata` | object | Fixed default `{}` | Data for lookup, never printed ([Section 4.3](#43-metadata)). |
| `page_texts` | array | Fixed default `[]` | Texts printed on the page ([Section 4.4](#44-page-texts)). |
| `music` | object | Required | The score itself, below. |
| `appearance` | object | Fixed default `{}` | Choices about how the score is drawn. Its fields are defined in [presentation.md](presentation.md). |
| `lyrics` | object | Fixed default `{}` | Lyrics by part ([Section 13](#13-lyrics)). |

**Version 0 is a draft.** It may change without a new number, and later programs need not read it. Keep the source of a score that you want to keep. Version 1 comes when a second implementation has confirmed the presentation rules and the checker, and others have used the format. Version 1 then does not change; every later change gets a new number.

<!-- fields: Music -->

| Field of `music` | Type | Presence | Definition |
| --- | --- | --- | --- |
| `parts` | array | Required, non-empty | [Section 5](#5-parts-staves-and-voices) |
| `measures` | array | Required, non-empty | [Section 6](#6-measures) |
| `spans` | object | Fixed default `{}` | Ties, slurs, hairpins, pedals and other records with two ends ([Section 10](#10-spans)). |
| `routes` | object | Fixed default `{}` | Repeats, endings and jumps ([Section 11](#11-routes)). |
| `omissions` | array | Fixed default `[]` | Passages that may be left out ([Section 12.1](#121-omissions)). |

Within a measure, a mark acts on one note or chord ([Section 8](#8-marks)); a context row (clef, key signature, transposition, part label) or a direction (dynamic, tempo, text) holds from its cut until the next change. Standard signs have named kinds. Words such as `pizz.`, `arco`, `col legno` and `sul pont.` are kept as text directions.

### 4.2 Derivation rule sets

`derivation_rules` names the rule set by which the values a file does not write are obtained, as `name/version`. The version is a positive decimal integer without leading zeros, of any length.

- `standard/N` is reserved for the standard rule sets. This specification defines `standard/1`.
- A custom rule set uses a reversed domain name, for example `com.example.house/3`: at least two labels of lower-case ASCII letters, digits and hyphens, separated by full stops, with no label starting or ending with a hyphen.
- `unspecified`, always without a version, means that the rules that define a value apply as usual, and every unwritten field with a relative default is left to the reader. It gives no warning. A program MAY treat such a file as `standard/1`; a content reader then needs no special case.
- For any other name or version, the reader MUST read the content as usual, MUST derive with `standard/1`, and MUST give a warning: the unwritten values may differ from what the author meant.
- A missing or misspelt `derivation_rules` MUST be refused.

A program that writes the file back MUST keep the declared name; a new file is written with `"standard/1"`.

### 4.3 Metadata

`metadata` is used only for lookup and for describing versions. Nothing in it is printed, and a field of it MUST NOT be referred to.

<!-- fields: Metadata -->

| Field | Type | Presence | Definition |
| --- | --- | --- | --- |
| `remarks` | string | Fixed default `""` | Remarks of the source or the author. Not the name of an imported file and not a log of repairs made by a converter. |
| `title` | string | Fixed default `""` | |
| `work_number` | string | Absent if omitted | |
| `opus` | string | Absent if omitted | |
| `movement_title` | string | Absent if omitted | |
| `movement_number` | string | Absent if omitted | |
| `source` | string | Absent if omitted | The provenance the source states about itself, for example the version or address of a MusicXML `<identification><source>`. |
| `creators` | array | Fixed default `[]` | <!-- shape: Creator -->`{role?, text}`: an optional and a required string. |
| `rights` | array | Fixed default `[]` | <!-- shape: Rights -->`{kind?, text}`: an optional and a required string. |

These strings MAY be empty. They have no markup.

### 4.4 Page texts

`page_texts` lists the texts printed on the pages, such as the title and the composer. They are independent of `metadata`.

```json
"page_texts": [{"role": "title", "text": "Two-beat exercise"}]
```

<!-- fields: PageText -->

| Field | Type | Presence | Definition |
| --- | --- | --- | --- |
| `id` | name | Absent if omitted | |
| `role` | enumeration | Required | `title`, `subtitle`, `composer`, `lyricist`, `arranger`, `rights`, `part_name` or `other`. |
| `text` | printed text | Required | |

A page text has no place in the music and cannot be a musical target of another file. It has no coordinates. Page numbers are produced by layout; they are not page texts, and a role `page_number` MUST be refused.

### 4.5 References from other files

A score is read, written and checked on its own. Files that refer to a score, such as performance or accompaniment files, check their own references each time they are read.

- Another file MAY refer to any record name written in the score, and MAY use global cuts and measure ranges.
- It refers to a repeat by its name, or by its first and last measure, for example `["m1", "m4"]`.
- It refers to a barline by a cut and an optional part or staff scope, for example `{"at": "m1@end", "scope": {"id": "p", "kind": "part"}}`. An omitted scope means the whole score. The reference means the barline in force there.
- It refers to a grace group by the head name of its host (the representative head of a chord) and the field `graces` or `tail_graces`, for example `{"host": "n1", "field": "graces"}`.
- To record which score it was made for, it holds only the SHA-256 digest of the complete bytes of the canonical score file.
- A reference from another file does not change how a score record is read or written.

---

## 5. Parts, staves and voices

### 5.1 Parts

A part is one instrument or singer, with its staves and the voices written on them:

```json
{"id": "pno", "name": {"value": "Piano", "abbreviation": "Pno."},
 "staves": [{"id": "rh"}, {"id": "lh"}],
 "voices": [{"id": "v1", "staff": "rh"}, {"id": "v2", "staff": "lh"}]}
```

<!-- fields: Part -->

| Field | Type | Presence | Definition |
| --- | --- | --- | --- |
| `id` | name | Absent if omitted | A part that has lyrics MUST have a name: they are stored under it. |
| `name` | object | Absent if omitted | The part name, below. |
| `staves` | array | Required, non-empty | Staves <!-- shape: Staff -->`{id?}`, from top to bottom. A staff may be empty. |
| `ossia` | array | Fixed default `[]` | [Section 5.3](#53-ossia) |
| `voices` | array | Required | [Section 5.2](#52-voices) |

<!-- fields: PartName -->

| Field of `name` | Type | Presence | Definition |
| --- | --- | --- | --- |
| `value` | plain string | Required | The name that identifies the part. |
| `text` | printed text | Relative default: `value` | The full name printed on the first system. |
| `abbreviation` | printed text | Absent if omitted | The name printed on later systems. |

### 5.2 Voices

A voice is <!-- shape: Voice -->`{id?, staff}`. The required `staff` MUST name a staff of the same part: the voice's **home staff**. A head may be written on another staff of the part with its own field `staff`.

The items of a voice are stored in each measure under the voice's name ([Section 6.1](#61-measure-fields)), so a voice with content MUST have a name.

The staves in `staves` and the voices whose home staff is one of them are **ordinary** staves and voices. The others belong to an ossia ([Section 5.3](#53-ossia)).

The **voice rank** orders the voices of a part: first the ordinary voices as declared, then the ossia voices by ossia, by host and as declared. The ossias are taken by first host, then by the start and the end of their range, then as declared.

### 5.3 Ossia

An ossia is a passage printed on its own staff beside the main one.

```json
"ossia": [{"id": "easy", "kind": "choice", "text": "facile", "staves": [{"id": "o", "host": "s"}]}]
```

<!-- fields: Ossia -->

| Field | Type | Presence | Definition |
| --- | --- | --- | --- |
| `id` | name | Absent if omitted | For a `choice`, the name of its choice point. |
| `kind` | enumeration | Required | `merge`, `choice` or `decoration`. |
| `text` | printed text | Absent if omitted | Printed once at the start of the ossia. |
| `main_voices` | array of voice names | Relative default (rule `ossia_main_voices`) | The main voices a `choice` replaces: all ordinary voices of its hosts, unless listed. MUST NOT be written for another kind; non-empty, distinct, each with a host as home staff. |
| `staves` | array | Required, non-empty | Member staves <!-- shape: OssiaStaff -->`{id?, host}`. The hosts MUST be distinct ordinary staves of the same part. The members count as declared in the order of their hosts. |

**What is played.**

- A `merge` ossia is always played, exactly as if its notes were written on the host staff. It is used for variants of a pass, with `times` on the notes of both sides.
- A `choice` ossia is an alternative to the main notes. In the default reading the main notes are played and the ossia is not ([Section 12](#12-choice-points)).
- A `decoration` ossia is printed only and never played.

A `merge` or `choice` ossia shares the key and time signatures of its host and the transposition and instrument of the part. The dynamics of the host staff, the part and the whole score apply to it too.

The notes of an ossia that is not played remain content of the page, but lyrics on them are not sung ([Section 13.4](#134-what-is-sung)).

**Range.** An ossia has one range (rule `ossia_range`): from the earliest start to the latest end of the notes, chords and rests on its member staves. An ossia without one MUST be refused. Empty beats and measures inside the range belong to it.

**What an ossia may hold.** An ossia is a passage of notes, not a second score. The table lists what MUST be refused; graces are judged by their own heads and the attack of their host. *In the range* means that the attack or cut lies from the start of the range (included) to its end (excluded), compared as moments. The *replaced* voices of a choice are its main voices.

| Record | Refused |
| --- | --- |
| item of an ossia voice | a head or rest on a staff that is not a member staff of the same ossia; `times` in a `choice` or `decoration` |
| item of an ordinary voice | a head or rest on a staff of an ossia |
| item of a replaced voice | in the range of the choice: a head or rest on a staff that is not one of its hosts; `times`. Also a note, chord, rest or tuplet that lies partly inside and partly outside the range. |
| item of another ordinary voice | in the range of a choice: a head or rest on one of its hosts, unless it is the home staff of the voice |
| clef | on a member staff, outside the range |
| key signature, barline | `scope` naming a member staff |
| text, chord symbol, figured bass | `staff` naming a member staff |
| dynamic | `scope` naming a member staff; `scope` naming an ossia voice, when the cut is not in the range or the row has `times` and the ossia is not a `merge`; `scope` naming a replaced voice, when the cut is in the range and the row has `times` |
| spans | [Section 10.8](#108-spans-at-an-ossia) |

**Example:** [ossia.mujson](examples/ossia.mujson), a choice, cue notes with words, a chord with graces, a tuplet.

---

## 6. Measures

### 6.1 Measure fields

A measure holds what all voices do in that measure. All staves share the same measures.

```json
{"id": "m1", "time": "3/4", "voices": {"v": [{"note": "C4", "type": "2", "dots": 1}]}}
```

<!-- fields: Measure -->

| Field | Type | Presence | Definition |
| --- | --- | --- | --- |
| `id` | name | Absent if omitted | |
| `time` | string | Required in the first measure; absent if omitted elsewhere | The printed time signature ([Section 6.2](#62-time-signatures)). Omitted, none is printed and the one in force continues (rule `meter_in_force`). |
| `length` | `Q` | Relative default (rule `measure_duration`) | The length of the measure, positive. Omitted, it is the nominal length of the time signature in force. Required in free time. |
| `number_from` | integer | Absent if omitted | The number of this measure, from which numbering continues. It may be negative. |
| `text` | printed text | Relative default: the measure number | The printed measure label. |
| `grouping` | array of integers | Relative default (rule `beat_grouping`) | The beat groups of the measure: 1 to 16 positive integers in units of the finest denominator of the time signature, adding up to its nominal length. MUST NOT be written in free time. The default is defined in [presentation, Section 7](presentation.md#7-beat-groups); it is not needed for reading. |
| `align` | enumeration | Fixed default `left` | `left` or `right`: at which end of the full measure a short measure lies. `right` MUST be used only in a short measure. |
| `numbered` | boolean | Relative default (rule `measure_count`) | Whether the measure is counted. |
| `context` | object | Fixed default `{}` | Clefs, key signatures, transpositions and labels ([Section 6.5](#65-clefs-keys-transpositions-and-labels)). |
| `voices` | object | Fixed default `{}` | Under the name of a voice, the list of its items; every key MUST be the name of a declared voice ([Section 7](#7-notes-chords-tuplets-and-spaces)). |
| `directions` | object | Fixed default `{}` | [Section 9](#9-directions) |
| `barlines` | array | Fixed default `[]` | [Section 6.4](#64-barlines) |

A **short** measure is shorter than the nominal length of its time signature, a **regular** measure equal to it, and a **long** measure longer. Free time has none of these.

Each voice starts at offset zero of the measure. Its items follow one another; none, spaces included, may extend beyond the measure. What remains of the measure after the last item is empty.

Barlines that do not align across staves, separate time signatures per staff and independent tempi cannot be written.

### 6.2 Time signatures

`time` is one of:

- a single term `"4/4"`;
- an additive numerator `"3+2+2/8"`;
- a composite of terms `"2/4+3/8"`;
- free time `"senza_misura"`.

A denominator ends its term: `"3+2/8+1/4"` has the terms `3+2/8` and `1/4`. Numerators are positive integers. Denominators are powers of two from 1 to 1024. The size limits are in [Section 3.12](#312-size-limits). The **nominal length** is the sum of the terms in quarter notes; free time has none.

Alternating time signatures, denominators that are not powers of two and a change of time signature inside a measure are not supported in this version and MUST be refused.

### 6.3 Measure numbers

Measures are counted from 1. The rules `measure_count` and `measure_number` ([Section 14.2](#142-the-content-rules)) give the number of each measure. Without `number_from`, a measure that is not counted, by default a short measure aligned `right`, has the number of the measure before it, so an opening pickup is by default measure 0. Numbers are only labels: positions in a file use measure names, never numbers.

### 6.4 Barlines

An ordinary barline at the end of a measure is not written. A row in `barlines` gives a barline a style, a fermata or a name, or puts a barline inside the measure.

```json
"barlines": [{"marks": ["fermata"], "style": "light_heavy"}]
```

<!-- fields: Barline -->

| Field | Type | Presence | Definition |
| --- | --- | --- | --- |
| `id` | name | Absent if omitted | |
| `at` | `L` | Fixed default `end` | The cut of the barline. `"0"` is the measure's left barline, which is independent of the end barline of the measure before. |
| `scope` | part or staff name | Omitted: the whole score | A narrower scope overrides the style of a wider one at the same cut. |
| `marks` | array | Fixed default `[]` | [Section 8](#8-marks) |
| `style` | enumeration | Fixed default `regular` | `regular`, `dotted`, `dashed`, `heavy`, `light_light`, `light_heavy`, `heavy_light`, `heavy_heavy`, `tick`, `short` or `none`. |

There MUST NOT be two barlines with the same cut and scope.

**Interior barlines.** A barline inside a measure does not start a new measure: the measure keeps its number and its beat grid. Its style MUST NOT be `none`. Notes, chords, rests and tuplets of every level with a head or rest in its scope MUST be split at it, those of ossias included; a sound that continues is written with a tie. Repeats and endings still need measure boundaries.

### 6.5 Clefs, keys, transpositions and labels

`context` holds the signs that stay in force until the next one of their kind: clefs, key signatures, transpositions and part labels. Notes are stored as concert pitches, so none of these changes what sounds.

```json
"context": {"clef": [{"name": "treble", "staff": "s"}], "key": [{"key": ["F#"]}]}
```

<!-- rows: MeasureContext -->

| Table | Row | Meaning |
| --- | --- | --- |
| `clef` | `{name, at?, staff, after_graces?, octave?}` | The clef of a staff. `name` is `treble`, `bass`, `alto`, `tenor`, `percussion`, `soprano`, `mezzo_soprano`, `baritone_c`, `baritone_f`, `french_violin` or `sub_bass`. `octave`, fixed default `0`, is an integer from −2 to 2: the octaves the clef's octave mark displaces the reading, positive upward. It MUST be 0 for `percussion`. `after_graces`: [Section 6.6](#66-signs-after-grace-notes). |
| `key` | `{at?, scope?, key}` | The key signature, as concert pitch classes in printed order: letters A–G, each followed by `bb`, `b`, `#`, `##` or nothing for a natural. Letters MUST NOT repeat. `[]` states no accidentals. `scope` is a part or staff; omitted, the whole score. |
| `transpose` | `{at?, part, transpose, key_signature?}` | The transposition of a part, below. |
| `label` | `{at?, part, name, abbreviation?}` | A change of the printed part name, from this point on. `name` and `abbreviation` are printed texts; `${auto}` in `name` inserts the part's `name.value`. |

**Cuts.**

- A row without `at` stands at the barline and gives the state the measure begins with.
- A clef at `at: "0"` stands after the barline, key signature and time signature, before the main notes. It requires an earlier clef row for the same staff; the opening clef of the same measure counts, the clef of an ossia's host does not. Key, transposition and label rows MUST NOT use `at: "0"`.
- A positive rational is a cut inside the measure. A row MUST NOT stand at the end of a measure; it is written at the start of the next.
- A table MUST NOT have two rows for the same place and target. The places are: no `at`, `at: "0"`, and each positive cut. The target is the `staff` of a clef, the scope of a key row, and the `part` of the others. `after_graces` does not make a place of its own.
- At the start of the score the label is the part name; a label row there MUST be refused.

**Which row holds.** A row holds from its cut until the next row for the same target. The key of a staff is that of the latest key row that covers the staff, whether for the staff, its part or the whole score; among rows at the same cut, the staff wins over the part, and the part over the whole score. Before the first key row the key has no accidentals; before the first transposition row the interval is `"+P1"`. A score without clefs is allowed. How keys, clefs and labels are printed is defined in [presentation, Section 5.1](presentation.md#51-printing-clefs-keys-and-labels) and is not needed for reading.

**Transposition.** `transpose` is the interval from written to concert pitch: a sign `+` or `-`, a quality (`P`, `M`, `m`, or a run of at most 120 `A` or `d`) and a degree from 1 to 71, for example `"-M2"` for a B flat clarinet. Perfect qualities apply to unisons, fourths and fifths and their compounds; major and minor to the others. `"+P1"` (or `"-P1"`) ends a transposition. `key_signature` is `derived` (fixed default) or `none`: with `none`, the part is written without a key signature and with accidentals note by note, and key rows give only the concert key. `none` holds only while its row is in force: a later transposition row that omits it is `derived` again.

### 6.6 Signs after grace notes

Clefs, octave line starts and pedal presses have the boolean `after_graces`, fixed default `false`. With `true`, the before-graces at the same cut come first, and then the sign applies to the main items of all voices. For a pedal this changes the performance; for the others only the printing.

The sign needs a before-grace whose host starts at its cut, in the same measure (`"m1@end"` is not `"m2"` here): for a clef or octave line, a grace head on the `staff` of the sign; for a pedal, a grace in any staff and voice of its part. Tail graces do not count. Without one, `after_graces: true` MUST be refused. Such a clef MUST write `at`: after opening graces it is `at: "0", after_graces: true`. A key change at the same cut still takes effect before the before-graces.

---

## 7. Notes, chords, tuplets and spaces

### 7.1 Items and durations

The content of a voice in a measure is a list of items. An item is a note or rest, a chord, a tuplet or a space; exactly one of the keys `note`, `chord`, `tuplet` and `space` says which.

```json
"v": [
  {"note": "C4", "type": "4"},
  {"note": "rest", "type": "8"},
  {"note": "D4", "type": "8"},
  {"type": "2", "chord": [{"note": "E4"}, {"note": "G4"}]}
]
```

Written values are the strings `maxima`, `long`, `breve`, `1`, `2`, `4`, `8`, `16`, `32`, `64`, `128`, `256`, `512`, `1024` (whole note to 1024th), and `measure` for a whole-measure rest. In quarter notes a `1` is 4, a `breve` 8, a `long` 16 and a `maxima` 32.

The onset of an item is the sum of the durations before it in its voice and measure (rule `position`). Its **duration** (rule `duration`) is

> value of `type` in quarter notes × (2 − 2<sup>−d</sup>) for *d* dots × `normal/actual` of every enclosing tuplet × `1/2` when the item is one of the two members of a measured tremolo ([Section 10.5](#105-measured-tremolos)).

A whole-measure rest has the length of the measure. A space has its own length × the ratios of the enclosing tuplets. A grace has no duration. Find the members of all two-note tremolos by their names before computing any duration.

### 7.2 Notes and rests

<!-- fields: Note -->

| Field | Type | Presence | Definition |
| --- | --- | --- | --- |
| `id` | name | Absent if omitted | |
| `staff` | staff name | Relative default (rule `note_staff`) | The staff of the same part on which the head is written; omitted, the voice's home staff. |
| `note` | string | Required | A concert pitch, `rest`, or `snare_drum`. |
| `type` | written value | Required | |
| `dots` | integer | Fixed default `0` | 0 to 8. |
| `times`, `of` | pass list, range | Relative default (rules `pass_set_times`, `pass_set_of`) | The passes on which the item is played ([Section 3.8](#38-pass-lists)). |
| `cue` | boolean | Fixed default `false` | A cue note or cue rest: printed small and silent. |
| `marks` | array | Fixed default `[]` | [Section 8](#8-marks) |
| `fingering` | string | Absent if omitted | [Section 7.7](#77-fingering) |
| `graces`, `tail_graces` | arrays | Fixed default `[]` | [Section 7.5](#75-grace-notes) |

**Pitch.** A pitch is a letter A–G, at most two sharps or two flats (`#`, `##`, `b`, `bb`), and an octave number, which may be negative: `C4` is middle C, MIDI number 60. Octave numbers change at the letter C, so `Cb4` is one semitone below `C4`. It is the concert pitch, whatever the transposition of the part. Its MIDI number MUST be from 0 to 127 (`C-1` to `G9`).

**Unpitched notes.** `snare_drum` is a stroke of the snare drum, the only unpitched note of this version.

**Whole-measure rest.** `type: "measure"` MUST be used only on a rest that starts at zero and fills the measure, without dots, outside tuplets and graces.

### 7.3 Chords

A chord is <!-- shape: Chord -->`{type, dots?, times?, of?, marks?, graces?, chord, tail_graces?}`. `chord` lists its heads, at least two, each <!-- shape: Head -->`{id?, staff?, note, cue?, marks?, fingering?}`. The fields mean the same as on a note; `times` and `of` select the chord as a whole.

- Heads are pitched and have no duration of their own. A rest or an unpitched note in a chord, an empty chord, and two heads with the same pitch spelling on the same staff, even if they differ otherwise, MUST be refused.
- `cue` is set per head. When at least one head sounds, the graces of the chord are played with the sounding heads. When all heads are cue heads, the graces are silent too.
- The marks of the chord belong to the whole chord; marks and fingerings of a head belong to that head.

The **representative head** stands for the whole chord wherever one name is needed: for marks of the chord, its tremolo, its lyric and the host of its graces. It is the head with the lowest spelling: the lowest octave and step letter (C to B), then the lowest alteration; among equal spellings, the first written. It is not always the lowest sounding key.

**A chord with one head** is accepted and read as a single note: the fields of the chord and of its head together, with both lists of marks joined. A mark of either group may then stand in either list, but a kind written on both MUST be refused. A grace chord MUST have at least two heads.

### 7.4 Tuplets

A tuplet is <!-- shape: Tuplet -->`{tuplet, items}`: the ratio `"actual:normal"` and a non-empty list of items. A triplet of eighths:

```json
{"tuplet": "3:2", "items": [
  {"note": "C4", "type": "8"}, {"note": "D4", "type": "8"}, {"note": "E4", "type": "8"}
]}
```

- The size limits are in [Section 3.12](#312-size-limits). Tuplets may be nested. A tuplet lies within one measure.
- The ratio is kept as written: `6:4` is not `3:2`.
- The items MUST fill the tuplet: their durations, without the ratios of this tuplet and of the tuplets around it, add up to `actual` × one written value with 0 to 8 dots. So dots and the halving in a measured tremolo count, a nested tuplet counts with its own sum × its `normal/actual`, and a space with its written length.
- A tuplet of spaces only MUST be refused, at any depth.

**Cross-staff tuplets.** A tuplet whose notes and rests, at any depth, stand on more than one staff MUST use exactly two adjacent ordinary staves of its part. It may hold notes, chords, rests and spaces, but no unpitched note, and each chord MUST be on one staff.

### 7.5 Grace notes

Grace notes belong to a host item. `graces` are played before the host and `tail_graces` after it:

```json
{"note": "D5", "type": "4", "graces": [{"note": "C5", "type": "8", "slash": true}]}
```

A grace note is <!-- shape: GraceNote -->`{id?, staff?, note, type, dots?, marks?, fingering?, slash?}`; a grace chord is <!-- shape: GraceChord -->`{type, dots?, marks?, slash?, chord}`.

- A grace takes no musical time: it stands at the attack of its host, or, as a tail grace, at the end of its host. How a performance finds time for it is not part of the score.
- `slash`, fixed default `false`, MUST NOT be `true` on a whole note or a longer value, which has no stem.
- The host is an item of the main sequence and MAY be a rest. Graces are pitched notes or chords; a rest, an unpitched note, a space, a tuplet or a grace of a grace MUST be refused.
- A grace is silent exactly when its host is a cue note, a cue rest or a chord of cue heads only. A cue grace of its own MUST be refused.
- A grace head without `staff` is on the staff of its host's representative head (rule `grace_staff`).

### 7.6 Spaces

A space is <!-- shape: Space -->`{space}`, for example `{"space": "1/2"}`: time in a voice in which nothing is printed or played. Its length is a required positive rational. Inside a tuplet it is scaled like the other items.

Consecutive spaces mean their sum. Spaces at the end of a voice mean nothing; they are accepted when they lie within the measure.

### 7.7 Fingering

`fingering` MUST be on a pitched head, including chord heads and graces. It is a non-empty string of entries separated by single spaces. Each entry is a digit from 0 to 5, or digits joined by hyphens for a change of finger, for example `"1 5-4-3"`.

---

## 8. Marks

### 8.1 Writing marks

`marks` lists the articulations, ornaments, technical signs and fermatas on a note, chord, head or barline. A mark is written as its kind, or as an object when it has parameters:

```json
"marks": ["staccato", {"string": {"number": 3}}, {"fermata": {"shape": "short"}}]
```

- Each kind MUST appear at most once in a list. The order of the list has no meaning.
- An object MUST have exactly one key, the kind, whose value is an object with the parameters.
- On a chord, the marks of the first group in [Section 8.2](#82-kinds-and-parameters) are written in the `marks` of the chord, those of the second group in the `marks` of each head they apply to. The other place MUST be refused. A single note takes both.
- A mark on a grace follows the same rules. A rest MUST have no marks but `fermata`, `breath_mark` and `caesura`. The last two come after the rest; its duration is unchanged.
- A barline MUST have no mark but `fermata`.
- A mark has no name, `scope` or `at`; it stands where its owner stands.

### 8.2 Kinds and parameters

Marks of a **whole item** (first group):

| Kind | Parameters |
| --- | --- |
| `fermata` | <!-- shape: Fermata -->`{shape?}`: fixed default `normal`; also `very_short`, `short`, `long`, `very_long`. |
| `staccato`, `staccatissimo`, `tenuto`, `detached_legato`, `spiccato`, `accent`, `strong_accent`, `strong_accent_down`, `stress`, `unstress`, `soft_accent`, `scoop`, `plop`, `doit`, `falloff`, `breath_mark`, `caesura` | None. |
| `other_articulation` | <!-- shape: OtherArticulation -->`{texts}`: required, a non-empty list of texts in printed order. The same text MAY occur more than once. |

Marks of a **head** (second group: technical marks, ornaments and `let_ring`):

| Kind | Parameters |
| --- | --- |
| `other_ornament` | <!-- shape: OtherOrnament -->`{text}`: required, printed as written. |
| `up_bow`, `down_bow`, `open_string`, `snap_pizzicato`, `thumb_position`, `stopped`, `harmonic` | None. `harmonic` is the circle of a natural harmonic. |
| `string` | <!-- shape: StringNumber -->`{number}`: required, a positive integer, the string counted from 1, printed in a circle. It MUST NOT be on a rest or an unpitched head. |
| `trill` | <!-- shape: Trill -->`{lower_accidental?, text?, accidental?}` |
| `mordent`, `inverted_mordent` | <!-- shape: Mordent -->`{long?, lower_accidental?, text?, accidental?, approach?, departure?}` |
| `turn`, `inverted_turn`, `delayed_turn`, `delayed_inverted_turn` | <!-- shape: Turn -->`{lower_accidental?, text?, accidental?, slash?}` |
| `vertical_turn`, `inverted_vertical_turn`, `shake`, `schleifer`, `haydn` | None. |
| `accidental_mark` | <!-- shape: AccidentalMark -->`{accidental}`: required, a free-standing accidental (below). |
| `let_ring` | None. An open arc after the head (l.v.), printed and not played. |

**Ornament parameters.** `accidental` is printed for the upper auxiliary note and `lower_accidental` for the lower one: `natural`, `flat`, `sharp`, `flat_flat` or `double_sharp`. `text` is printed with the sign and does not change its meaning. `long`, fixed default `false`, is a long mordent. `approach` and `departure`, `above` or `below`, are the sides from which a mordent starts and on which it ends. `slash`, fixed default `false`, is a turn with a vertical stroke. The other fields are absent if omitted.

**`accidental_mark`** takes one of these accidentals (the snake_case form of the MusicXML vocabulary):

```text
sharp natural flat double_sharp flat_flat
quarter_flat quarter_sharp three_quarters_flat three_quarters_sharp
sharp_down sharp_up natural_down natural_up flat_down flat_up
double_sharp_down double_sharp_up flat_flat_down flat_flat_up arrow_down arrow_up
triple_sharp triple_flat slash_quarter_sharp slash_sharp slash_flat double_slash_flat
sharp_1 sharp_2 sharp_3 sharp_5 flat_1 flat_2 flat_3 flat_4 sori koron
```

**`let_ring`** MAY be on a grace, and MUST NOT be on a rest or an unpitched note.

Harmonics that state a base, touched or sounding pitch, artificial harmonics, and tablature with frets are not defined in this version. The accidental of an ornament is a parameter of the ornament; an `accidental_mark` is a sign of its own.

---

## 9. Directions

### 9.1 Rows

Directions are the signs that stand at a point of a measure: dynamics, tempo marks, words, chord symbols, figured bass and rehearsal marks. `directions` holds one list per kind; one row is one printed sign.

```json
"directions": {"dynamic": [{"scope": "p", "value": "mf"}], "tempo": [{"text": "Allegro (${auto})", "bpm": 120}]}
```

<!-- rows: Directions -->

| Kind | Row | Meaning |
| --- | --- | --- |
| `rehearsal` | `{id?, at?, text, times?, of?}` | A rehearsal mark, for the whole score. |
| `harmony` | `{id?, at?, staff, value, text?, times?, of?}` | A chord symbol ([Section 9.4](#94-chord-symbols)). |
| `figured_bass` | `{id?, at?, staff, times?, of?, figures}` | [Section 9.5](#95-figured-bass) |
| `dynamic` | `{id?, return_to?, at?, scope?, value?, text?, times?, of?}` | [Section 9.2](#92-dynamics) |
| `text` | `{id?, at?, staff, text, times?, of?}` | Printed words at a staff. |
| `tempo` | `{id?, return_to?, at?, text?, beat?, bpm?, equals?, times?, of?}` | A tempo mark, for the whole score ([Section 9.3](#93-tempo)). |

In every kind, `at` is a local cut, `"end"` included, with the fixed default `"0"`, and `times` and `of` select passes ([Section 3.8](#38-pass-lists)). A direction takes effect in the order of [Section 3.9.1](#391-the-two-sides-of-a-cut). Directions at the same cut and scope take effect in the order of the table above, and within a kind in the order of the rows.

Words are kept as text. Their meaning for a performance, such as the amount of a ritardando, is not part of the score.

### 9.2 Dynamics

A dynamic holds for its `scope` until the next one. How dynamics of different scopes act together is not part of the format.

- `value` is required without `return_to`: `p` to `pppppp`, `f` to `ffffff`, `mp`, `mf`, `n`, `fp`, `ffp`, `pf`, `sf`, `sff`, `sfff`, `sfp`, `sfpp`, `sfz`, `sffz`, `sfffz`, `sfzp`, `fz`, `ffz`, `rf` or `rfz`. The printed sign and the meaning for a performance follow from it.
- `text` is printed in place of the dynamic sign; `${auto}` inserts the sign, as in `"${auto} *dolce*"`. Words without a dynamic value are a `text` row.
- `return_to` names a dynamic with the same scope, to which the music returns. That dynamic MUST come before the return in written order: at an earlier cut, or at the same cut in an earlier row. A return requires `text` and MUST NOT have a `value`.

A dynamic with an accent, such as `sf`, is a sign at its cut like any other; the accent applies only to the main attack. Before-graces follow their host; tail graces follow the state of the host before.

### 9.3 Tempo

A tempo mark has a printed text, a metronome mark, or both: a row MUST have at least one of `text`, `bpm` and `equals`.

- `bpm` is the number of beats per minute, a positive JSON number. Its value is the exact decimal that is written. It has no upper limit. Which spellings of a number are allowed is checked as [canonical, Section 2.4](canonical.md#24-numbers-in-bpm) says; it is not needed for reading.
- `equals` gives an equation of note values instead, such as "quarter = dotted quarter": it is the right side. `bpm` and `equals` MUST NOT both be written.
- `beat` is the note value counted, or the left side of the equation; fixed default `"4"`. Another value requires `bpm` or `equals`.
- `beat` and `equals` are written values other than `measure`, each optionally followed by one or two dots, for example `"4."`. They MAY be equal.
- With `bpm` or `equals` the default text is the metronome mark, and a written `text` MUST contain `${auto}` (the escaped `$${auto}` does not count). Approximations and ranges are written only as text.
- `return_to` names a tempo to which the music returns, which MUST come before the return in the same way ([Section 9.2](#92-dynamics)). A return MUST write its own `text`, and MUST NOT have `bpm` or `equals`. A return to a tempo that has only text restores the tempo in force at that text's cut.

### 9.4 Chord symbols

The form of a chord symbol, as in `"value": "Cmaj7(b9)/E"`, is `root quality(modification,modification)/bass`; the bracketed part and the bass are optional. Modifications MUST stand in brackets: `C7(b9)`, not `C7b9`. No chord is `N.C.`.

- Root and bass are letters A–G with `#`, `b`, `##` or `bb`, without octave. An accidental directly after a letter belongs to the letter: `Cb9` is a ninth chord on C flat. Transposition and inversion are not stored separately.
- The quality is empty (major triad), `m`, `aug`, `dim`, `7`, `maj7`, `m7`, `dim7`, `aug7`, `m7b5`, `mMaj7`, `6`, `m6`, `9`, `maj9`, `m9`, `11`, `maj11`, `m11`, `13`, `maj13`, `m13`, `sus2`, `sus4` or `5`.
- A modification is an alteration (an accidental and a degree: `b9`, `#11`), an addition (`add`, an optional accidental and a degree: `add2`, `addb9`) or an omission (`omit` and a degree: `omit5`). A degree is an integer from 1 to 99 without a leading zero. One degree MAY be modified more than once, as in `C7(b9,#9)` or `C7(b5,#5)`, but the same modification (operation, accidental and degree) MUST NOT be written twice, and one degree MUST NOT be both omitted and added or altered. The order of modifications has no meaning.

`text`, a printed text, is printed in place of the symbol; the chord is still that of `value`. Omitted, the symbol is printed in the style of [presentation, Section 4.4](presentation.md#44-chord-symbols).

**Accepted spellings of `value`.** The list is closed. A value that these spellings make readable in two ways MUST be refused. So `Do` (C or Ddim) and `Do7` (C7 or Ddim7) are never accepted; write `C` and `C7`.

- White space at both ends of the value and around each modification is ignored.
- No chord: `N.C.`, `NC`, `N.C`.
- Root and bass letters in either case; with a capital, the solfège names `Do`, `Re`, `Mi`, `Fa`, `Sol`, `La`, `Si` for C to B.
- Accidentals, everywhere: `♯` for `#`; `♯♯`, `𝄪` for `##`; `♭` for `b`; `♭♭`, `𝄫` for `bb`.
- Qualities: `M`, `maj` for the major triad; `-`, `min` for the `m` of every minor quality (`C-`, `Cmin7`, `C-7b5`); `+` for `aug`; `+7` for `aug7`; `°`, `o` for `dim`; `°7`, `o7` for `dim7`; `ø`, `ø7` for `m7b5`; `Δ`, `Δ7`, `M7` for `maj7`; `mΔ`, `-Δ`, `mΔ7`, `-Δ7` for `mMaj7`; `Δ9`, `Δ11`, `Δ13` for `maj9`, `maj11`, `maj13`; `sus` for `sus4`.
- Modifications: `no` for `omit`. No other spelling of a degree is accepted (`add02` and `add+5` MUST be refused).

### 9.5 Figured bass

`figures` lists 1 to 64 figures from top to bottom, each <!-- shape: Figure -->`{prefix?, number?, suffix?, extend?}`. `prefix` and `suffix` hold the signs before and after the `number`; the three are plain strings. `extend` is `start`, `continue` or `stop` of an extension line. Each figure MUST have at least one of the fields. Digits at the end of `prefix` or at the start of `suffix` are read as part of `number`, in printed order.

---

## 10. Spans

### 10.1 Rows

A span is a record with two ends: a tie, a slur, a hairpin, a pedal. `spans` holds one list per kind.

```json
"spans": {"hairpin": [{"from": "m1", "to": "m1@end", "kind": "crescendo"}], "slur": [{"from": "n1", "to": "n4"}]}
```

<!-- rows: Spans -->

| Kind | Row | Meaning |
| --- | --- | --- |
| `tie` | `{from, to}` | Joins two heads of the same key into one sound ([Section 10.2](#102-ties)). |
| `slur` | `{id?, from, to}` | A slur between two heads ([Section 10.3](#103-slurs-and-lines-between-notes)). |
| `glissando`, `slide` | `{id?, from, to, text?}` | A line between two note points. The fixed default of `text` is `""`. |
| `hammer_on`, `pull_off` | `{id?, from, to, text?}` | An arc between two note points. The fixed default of `text` is `"H"` and `"P"`. |
| `voice_leading` | `{id?, from, to}` | A line that shows the course of a voice; printed only. |
| `arpeggio` | `{id?, bottom, top, direction?}` | A chord broken from one head to another ([Section 10.4](#104-arpeggios)). `direction` is `up` or `down`; omitted, no arrow. |
| `non_arpeggiate` | `{id?, bottom, top}` | A bracket: these heads are not broken ([Section 10.4](#104-arpeggios)). |
| `tremolo` | `{id?, from, to?, slashes}` | A measured tremolo ([Section 10.5](#105-measured-tremolos)). |
| `hairpin` | `{id?, from, to, kind, scope?, times?, of?, niente?}` | `kind` is `crescendo` or `diminuendo`. `niente`, fixed default `false`: a crescendo from silence or a diminuendo to silence. |
| `pedal` | `{id?, from, to, kind, part, after_graces?, changes?}` | [Section 10.6](#106-pedals) |
| `octave_line` | `{id?, from, to, sign, staff, after_graces?, text?}` | [Section 10.7](#107-octave-lines-and-position-lines) |
| `line` | `{id?, from, to, scope?, text?}` | A line on the page, with or without text ([Section 10.7](#107-octave-lines-and-position-lines)). |

- In hairpins, pedals, octave lines and position lines, `from` and `to` are global cuts, `from` MUST come before `to`, and the span MUST have a positive musical length. The one exception is a position line with the same address at both ends, which marks a single cut ([presentation, Section 6.3](presentation.md#63-spans)).
- In the other kinds the ends are pitched heads, given by name (a tremolo may also stand on an unpitched note); `n@end` MUST be used only in glissandos, slides, hammer-ons and pull-offs.
- The two ends of a tie, slur, line between notes or two-note tremolo are different heads: a note MUST NOT be joined to itself, whether or not a repeat brings it back. The ends of an arpeggio enclose a range and may be one head.
- The two ends lie in the same part, except in glissandos, slides, hammer-ons and pull-offs, which MAY join heads of different parts.
- Spans of one kind MAY overlap, except pedals ([Section 10.6](#106-pedals)), octave lines on the same staff, and members of two arpeggios ([Section 10.4](#104-arpeggios)).
- The `scope` of hairpins and position lines follows [Section 3.7](#37-scope), the `times` and `of` of hairpins [Section 3.8](#38-pass-lists).

### 10.2 Ties

A tie says that the second head is not struck again: the first sound goes on.

- `from` and `to` name two pitched heads of the same part with the same MIDI key, both at their attacks. Both sound, or both are silent cue heads; one of each MUST be refused. A cue tie is printed only.

**When a tie connects.** Whether the tie takes effect is decided in each reading, because a repeat or a jump may separate its ends. Lay the visits of the reading ([Section 11.5](#115-visits-and-what-they-play)) end to end on one time line. Each visit that selects a head gives an **instance** of it, which starts at the attack and ends at the end of its item or of the visit, whichever is earlier. For an item with a measured tremolo it starts at the first stroke and ends at the end of the last, and every stroke is an attack of the key.

An instance *a* of `from` connects to an instance *b* of `to` when the attack of *b* is later than the last attack of *a* and the key is held from *a* to *b* in one of these ways:

1. *Overlap:* *a* ends after the attack of *b*.
2. *Shared boundary:* *a* ends exactly at the attack of *b*.
3. *Bridged gap:* *a* ends before the attack of *b*, and the sounding pitched items of the voice of `from` that are selected cover the time between them without a gap. This holds only within one stretch of the reading: across a jump, a repeat return or an ending skip, a tie joins only at the shared boundary.

In the cases 2 and 3 the key must also be free: no rest of the voice of `from` and no other attack of the same key in the part may lie strictly between the end of *a* and the attack of *b*, in the order that [Section 10.3](#103-slurs-and-lines-between-notes) gives to events at one moment. An attack that is itself the second end of a connected tie does not count. So a grace can be tied to the note after it, and a rest or another voice's attack that is not before *b* in this order breaks nothing. The instances *b* are taken in order of attack, and each connects to the latest *a* that qualifies. Where a tie does not connect, its heads sound on their own.

**Example** ([ties.mujson](examples/ties.mujson)). In 2/4, *a*, *b* and *d* are half notes and *c* is a quarter note, all C4, with ties *a–b*, *b–c* and *b–d*. The repeat m1–m4 has the endings m3 and m4.

| Visit | m1 | m2 | m3 (1.) | m1 | m2 | m4 (2.) |
| --- | --- | --- | --- | --- | --- | --- |
| Time | 0–2 | 2–4 | 4–6 | 6–8 | 8–10 | 10–12 |
| Sounds | *a* | *b*, tied | *c*, tied, to 5 | *a*, struck again | *b*, tied | *d*, tied |

All ties connect at a shared boundary: *a–b* across the barline on both passes, *b–c* on the first, and *b–d* on the second, over the ending skip. The result is two sounds, 0–5 and 6–12; a syllable on *a* lasts as long.

That a tie connects somewhere, and that ties do not compete for one note, is checked as [choices, Section 3.1](choices.md#31-ties) says; it is not needed for reading.

### 10.3 Slurs and lines between notes

- **Slur.** `from` and `to` name different heads, attack to attack; either MAY be a grace. A slur whose `to` does not come after `from` runs over a repeat or a jump. A content reader accepts it; whether some reading plays it is checked in [choices, Section 3.2](choices.md#32-slurs).
- **Glissando, slide, hammer-on, pull-off.** `from` MUST come strictly before `to`.
- **Voice-leading line.** The attack of `to` MUST be at a strictly later moment than that of `from`.

These ends are compared by their musical moment. At one moment they follow in this order: the end of a measured note (`n@end`); tail graces, the first of each host first; before-graces, by their distance from the host, the farthest first; the attack of a main item. The end of a grace comes directly after its own attack, before the next grace. Nothing else is compared: ends at the same place in this order, such as two heads of one chord, are neither before nor after each other.

### 10.4 Arpeggios

An arpeggio runs through all pitched heads of the part between `bottom` and `top`, also on several staves.

- `bottom` and `top` are required pitched heads of the same part at the same cut: both main heads, or both graces at the same place in the same kind of list (`graces` or `tail_graces`) of their hosts: `graces` are counted back from the host, `tail_graces` forward. One head MAY be both.
- The **members** are the pitched heads of the part at that cut that stand there in the same way (main heads, or graces at the same place in the same kind of list), from `bottom` to `top` inclusive, counted from the bottom up, on the staves from that of `bottom` to that of `top`. No ossia staff lies between two ordinary staves. A lower staff (later in declaration order) is lower; on one staff, a lower step (octave and letter, without alteration) is lower. Every head on the staff and step of an end is a member. Of two heads on the same staff and step, the one earlier in written position is the lower.
- When `bottom` is above `top`, the ends are read in the other order.
- No head may be a member of two spans of the kinds arpeggio and non-arpeggiate bracket; such an overlap MUST be refused.

### 10.5 Measured tremolos

A tremolo with `from` only repeats one note or chord. With `to`, two notes or chords alternate; each is written with the value of the whole tremolo and takes half of its time.

- `from` and `to` name the representative heads of main items without cue heads. An item MUST NOT be a member of two tremolos. `from` MAY be an unpitched note when there is no `to`.
- `slashes` is an integer from 1 to 8.
- **Strokes.** The number of strokes is *N* = value of the `type` of `from` in quarter notes × (2 − 2<sup>−d</sup>) for *d* dots × 2<sup>slashes + b</sup>, where *b* is the number of beams of the written value (0 for a quarter and longer, 1 for an eighth, 2 for a sixteenth and so on). *N* MUST be an integer of at least 2. The duration of the tremolo is that of `from`, plus that of `to` when written; each stroke lasts this duration divided by *N*.
- **Two notes.** The two items MUST be in the same voice and adjacent (`to` begins where `from` ends, also across a barline), with the same written value and dots, the same scaling by the tuplets around them (`3:2` and `6:4` are equal here) and equal durations, and neither MAY have `times`. Each has half of the duration it would have outside the tremolo ([Section 7.1](#71-items-and-durations)), so that both together take that duration once. A tuplet around them counts these halved durations.

### 10.6 Pedals

A pedal goes from one press to its release.

- `kind` is `damper`, `sostenuto` or `soft`. `part` is the part that uses it.
- Pedals of the same kind in the same part MUST NOT overlap. They MAY touch: at a shared moment the release comes first, then the press.
- `changes` lists the points within the pedal, each <!-- shape: PedalChange -->`{id?, at}` with a global cut, where the pedal is released and pressed again at the same moment. They MUST lie at different moments, strictly between the ends (`"m1@end"` and `"m2"` are one moment). A `soft` pedal MUST NOT have changes. That a pedal with changes is printed with a bracket is checked in [presentation, Section 4.3](presentation.md#43-pedals).
- `after_graces`, fixed default `false`, concerns only the press. With `true` the pedal is pressed at the earliest attack of the main items that follow the before-graces ([Section 6.6](#66-signs-after-grace-notes)); the release still comes before the before-graces.
- **In a reading**, a pedal is down at every position played that lies, in written order, from the press (included) to the release (excluded), unless the press lies in an ending that the current pass does not take. So a jump out of this stretch lifts the pedal, even when the release is skipped.

### 10.7 Octave lines and position lines

An **octave line** displaces the reading of the notes on one staff. Pitches are stored as concert pitches, so it does not change what sounds. `sign` is `8va`, `8vb`, `15ma`, `15mb`, `22ma` or `22mb`, and gives the displacement, one, two or three octaves up (`va`, `ma`) or down (`vb`, `mb`), and the default label. `staff` is the only staff it acts on. `after_graces` concerns only its start ([Section 6.6](#66-signs-after-grace-notes)).

A **position line** (`line`) is a line at a place of the score, for example `"*cresc.*"` followed by dashes. Its text is printed at its start. The line and its text are printed only; they give no gesture for a performance. On which readings it must be reachable is checked in [choices, Section 3.3](choices.md#33-position-lines-returns-and-print-segments).

### 10.8 Spans at an ossia

A span **touches** an ossia ([Section 5.3](#53-ossia)) when one of its ends is a head on a member staff, or when its `staff` or `scope` names a member staff or an ossia voice. Only these spans may touch an ossia; every other one MUST be refused.

| Span | Condition |
| --- | --- |
| tie, slur | The ends are not on the two sides of one choice (a head of the ossia and a head of a replaced voice in its range). At a `decoration`, both ends are on the same staff. |
| arpeggio, non-arpeggiate bracket | Both ends are in the same ossia. |
| voice-leading line | None. |
| tremolo | It has no `to`. |
| octave line | It lies within the range of the ossia; unlike the cuts in [Section 5.3](#53-ossia), it may end where the range ends. |
| hairpin | `scope` names a voice of the ossia, not a staff; it lies within the range, like an octave line; it has `times` only in a `merge`. |

A hairpin with `times` whose `scope` names a voice that a choice replaces MUST NOT overlap the range of the choice; it may touch it.

---

## 11. Routes

### 11.1 Route records

`routes` says in which order the measures are played. Printed words such as *D.C.* or *Fine* never act by themselves; only these records do.

```json
"routes": {
  "repeat": [{"measures": ["m1", "m4"], "endings": [
    {"measures": ["m3", "m3"], "times": [1]}, {"measures": ["m4", "m4"], "times": [2]}]}],
  "jump": [{"to": "end", "at": "m2@end", "times": [3]}, {"to": "start", "at": "m8@end"}]
}
```

This plays m1–m3, m1, m2, m4–m8, then returns to the start (*D.C.*), plays m1 and m2 and ends there (*Fine*, on the third arrival at the end of m2).

<!-- fields: Routes -->

| List | Holds |
| --- | --- |
| `repeat` | Passages that are played more than once, and their endings ([Section 11.2](#112-repeats-and-endings)). |
| `target` | Places to which a jump can go ([Section 11.3](#113-targets-and-jumps)). |
| `jump` | D.C., D.S., To Coda, Fine and optional cuts ([Section 11.3](#113-targets-and-jumps)). Of several jumps at one cut, the first in the list that matches the arrival is taken. |

A score without any of these records may still have a repeat, derived from its lyrics ([Section 13.5](#135-strophic-repeat)).

### 11.2 Repeats and endings

<!-- fields: Repeat -->

| Field of a repeat | Type | Presence | Definition |
| --- | --- | --- | --- |
| `id` | name | Absent if omitted | Needed when other files choose for the repeat. |
| `measures` | `R` | Required | The whole region of the repeat, with its endings. |
| `signs` | array of names | Fixed default `[]`; required and non-empty for an optional or open repeat | Names of text directions or position lines that tell the player about the choice. They change nothing in the reading. |
| `rounds` | integer or string | Fixed default `2` without endings; with endings, a number is a necessary value | How often the region is played: a positive integer. With endings it is the highest ending number (rule `repeat_rounds`). `"optional"` and `"open"`, with or without endings, make the repeat a choice point ([Section 12](#12-choice-points)): an **optional** or an **open** repeat. Every other repeat is a **fixed** repeat. |
| `endings` | array | Fixed default `[]` | The endings, below. Their order in the list has no meaning. |

An **ending** is a passage played only on some passes, <!-- shape: CountedEnding -->`{measures, text?, times}`. `measures` is the range under the bracket, `times` the passes on which it is taken. The default of `text` is the pass numbers in ascending order, each followed by a full stop, joined by a comma and a space: `1., 3.`.

- The endings of a repeat MUST be contiguous and inside the repeat, and the last MUST end where the repeat ends. Their pass numbers MUST NOT overlap and MUST cover 1 to the highest number.
- An optional repeat with endings MUST have exactly the passes 1 and 2 in its endings.
- An open repeat with endings MUST have exactly two adjacent endings <!-- shape: OpenEnding -->`{measures, text, when}`, in the order of the measures first the one with `when: "again"`, then the one with `when: "exit"`. Here `text` is required.

**Repeats inside a repeat.** Two repeats MUST have no measure in common, or one MUST lie inside the other; they MUST NOT have the same range. A repeat inside another MUST lie completely in the measures before the endings of the outer repeat, or completely in one of its endings. It MAY fill a whole ending.

### 11.3 Targets and jumps

A **target** is a place to which a jump can go, <!-- shape: RouteTarget -->`{id?, at, text?}`: a required global cut and the sign printed there, for example `${segno}` or `${coda}`. The fixed default of `text` is `""`, no sign.

A **jump** leaves at a cut and goes on elsewhere: D.C., D.S., To Coda or Fine.

<!-- fields: Jump -->

| Field | Type | Presence | Definition |
| --- | --- | --- | --- |
| `id` | name | Absent if omitted | |
| `to` | string or object | Required | `"start"`, `"end"`, or <!-- shape: JumpTarget -->`{target}` with the name of a target. |
| `optional` | boolean | Fixed default `false` | `true` makes the jump an optional cut, a choice point ([Section 12](#12-choice-points)). |
| `at` | `P` | Required | The cut where the jump leaves. |
| `text` | printed text | Relative default `D.C.` for `"start"` and `Fine` for `"end"`; required for a target and on an optional jump | The printed words or sign. A jump that is not printed is not part of a score, so the text MUST NOT be empty. |
| `times` | pass list | Fixed default `[1]` | The arrival numbers on which the jump is taken: `1` is the first time the music arrives at `at`. |
| `replica` | enumeration | Fixed default `senza` | `con`: repeats are played again after a return; `senza`: they are played once. `con` MUST be used only on a return. |

The **destination** of a jump is a written position: the start of the first measure, the end of the last measure, or the cut of the target. A **return** is a jump to `"start"`, or to a target whose destination is at or before the jump's cut. A jump to `"end"` is never a return.

A *Fine* takes effect only after the return of its *D.C.* or *D.S.*, so it writes its arrival number, for example `[2]`. The same holds for the *To Coda* of a *D.S. al Coda*. Arrivals count each time the cut is reached, repeats included.

A note (also a cue note), chord or tuplet that crosses the cut of a jump or of any target MUST be refused; rests and spaces MAY cross it. An item crosses a cut that lies strictly between its attack and its end.

### 11.4 The traversal

The **traversal** walks through the score and gives a sequence of **visits**: the parts of measures in the order in which they are played. The **printed reading** is the sequence with every choice point at its default ([Section 12](#12-choice-points)). Another reading is obtained by the same traversal with other choices ([choices, Section 1.1](choices.md#11-alternatives)).

**Route cuts.** The route cuts of a measure are its start, its end, the cuts at which jumps leave and the cuts to which jumps go. A target to which no jump goes is not a route cut. Cuts at one moment, such as `"m1@end"` and `"m2"`, are separate route cuts with their own arrivals.

**State.** The traversal is a state machine. Each step depends only on these variables, the route records and the choices of the reading.

| Variable | Initially | Meaning |
| --- | --- | --- |
| `at` | the start of the first measure | The cut the traversal has reached, in measure *m*; or beyond the last measure. |
| `arrivals`[*c*] | 0 for every route cut *c* | The number of arrivals at *c*. It is never reset. |
| `navigation_round` | 1 | One more than the number of returns taken. |
| `active`[*r*] | false | Whether the traversal is inside a run of passes of the repeat *r*. |
| `passes`[*r*] | undefined | While *r* is active: the number of passes of this run. |
| `pass`[*r*] | undefined | While *r* is active: the current printed pass. |
| `counted`[*r*] | 0 | The passes of *r* begun so far, over all runs. |
| `traversed`[*r*] | false | Whether a visit has been made in *r*. |
| `once`[*r*] | false | Whether runs of *r* that start from now on have a single pass (*senza*). Only returns change it. |
| `visit` | none | The visit under way, if any. |
| `begun`[*m*] | 0 | The number of visits to the measure *m* begun so far. |

The last two serve only the output; no step depends on them.

**Entry values.** At `at` in measure *m*, each repeat *r* containing *m* has entry values (*passes*, *pass*). When *r* is active they are `passes`[*r*] and `pass`[*r*]. Otherwise:

- the number of passes is 1 if `once`[*r*]; else the rounds of *r*, which in the printed reading are 2 for an optional or open repeat;
- the pass is the last printed round (the rounds of a fixed repeat, 2 for an optional repeat) when the number of passes is 1 and *r* is a fixed repeat or an optional repeat with endings, and 1 in every other case. So a fixed or optional repeat with endings that is played once takes the ending of its last round.

**Steps.** At each cut the traversal applies the first of these steps that applies, and then starts again from step 1.

1. **End.** If *m* is beyond the last measure, the traversal ends.
2. **Ending skip.** If `at` is the start of *m* and some repeat containing *m* has an ending that begins at *m* and is not taken on its entry pass, take the outermost such repeat: `at` becomes the start of the measure after that ending, and `active`[*r*] becomes false for every repeat *r* whose last measure lies before it. Nothing else changes; a skip is not an arrival. A numbered ending is taken on the passes in its `times`. For an open repeat the `again` ending is taken while its pass is below its number of passes, and the `exit` ending otherwise.
3. **Arrival.** Otherwise `arrivals`[`at`] increases by one; let *n* be its new value. Exactly one of the steps 4 to 6 follows.
4. **Jump.** If some jump leaving at `at` has *n* in its `times` (an optional jump only in a reading that takes it), the first such jump in written order fires:
   - For a return, `navigation_round` increases by one, and `once`[*r*] is set for every traversed repeat *r* that starts before `at` and ends in or after the measure of the destination: to true, or to false when the jump has `replica: "con"`.
   - `active`[*r*] becomes false for every repeat *r*, except, for a jump to a target that is not a return, those containing both *m* and the measure of the destination.
   - `at` becomes the destination; after a jump to `"end"` it is beyond the last measure.
   - The visit under way, if any, is complete.
5. **Repeat return.** Otherwise, if `at` is the end of *m* and some active repeat containing *m* returns at *m* with `pass`[*r*] < `passes`[*r*], the innermost such *r* returns: `pass`[*r*] and `counted`[*r*] increase by one, `active` becomes false for every repeat nested in *r*, `at` becomes the start of the first measure of *r*, and the visit under way, if any, is complete. A repeat without endings returns at its last measure. An open repeat with endings returns at the last measure of its `again` ending. Any other repeat with endings returns at the last measure of each ending whose `times` contains the current pass.
6. **Forward.** Otherwise:
   - at the end of *m*, `at` becomes the start of the next measure, `active`[*r*] becomes false for every repeat *r* whose last measure is *m*, and the visit under way, if any, is complete;
   - inside *m*, `at` becomes the next route cut of *m*. Every repeat *r* containing *m* that is not active takes its entry values, becomes active and increases `counted`[*r*] by one, and `traversed`[*r*] becomes true for every repeat containing *m*. If no visit is under way, `begun`[*m*] increases by one and a visit begins, from the old value of `at` to the new one. It records `begun`[*m*] as its ordinal, `navigation_round`, and the `pass` and `counted` of every repeat containing *m*. Otherwise the visit under way now ends at the new `at`.

A complete visit is the next visit of the reading, and `visit` becomes none.

**Example** ([traversal.mujson](examples/traversal.mujson)). The score of [Section 11.1](#111-route-records) gives these visits, all of whole measures:

| Visits | Measures | Pass in the repeat | `navigation_round` | What ends the last of them |
| --- | --- | --- | --- | --- |
| 1–3 | m1, m2, m3 | 1 | 1 | The repeat returns at the end of m3 (step 5). |
| 4–5 | m1, m2 | 2 | 1 | The second arrival at `m2@end` is not in the `times` of the *Fine*. At m3 the first ending is skipped (step 2). |
| 6–10 | m4 to m8 | 2 in m4, then none | 1 | The *D.C.* fires at `m8@end` (step 4) and sets `once` of the repeat. |
| 11–12 | m1, m2 | 2, because the repeat is played once | 2 | The third arrival at `m2@end`: the *Fine* fires, and the traversal ends (step 1). |

A jump, a repeat return and an ending skip are the **route transitions**. A **stretch** of a reading is a run of consecutive visits with no route transition between them.

**One play order.** Once the number of rounds of every repeat read `live` is given ([choices, Section 5](choices.md#5-the-play-order-guarantee)), at every cut exactly one step applies, and every traversal ends: each jump fires only on the finitely many arrivals in its `times`, and between two jumps each repeat returns a finite number of times. So every accepted file has exactly one play order for each reading; a machine-checked proof accompanies this specification.

### 11.5 Visits and what they play

A **visit** is a part `[from, to]` of one measure, of positive length, that is played without leaving the measure. A route cut that is passed without effect does not end it. Its **visit ordinal** is 1 for the first visit to the measure in the reading, 2 for the second, and so on; a second part of the same measure after a jump counts too.

**The pass of a visit** in a repeat is the `pass` of that repeat: in a fixed repeat, or an optional repeat with endings, that is played once, the last printed round; in any other repeat played once, 1. Outside repeats the pass of a visit is its visit ordinal.

**What a visit `[from, to]` reaches** depends on the side of the cut ([Section 3.9.1](#391-the-two-sides-of-a-cut)):

| Point | Reached when it lies in |
| --- | --- |
| left side: a tail grace, the end of a main note | `(from, to]` |
| the cut itself: a direction, a hairpin start, a span end written as a global cut | `[from, to]` |
| right side: the attack of a main item, a rest, a before-grace, the start of an omission | `[from, to)` |

A visit **selects** a record when it reaches the anchor of the record and the `times` of the record contains the pass of the visit in the repeat counted ([Section 3.8](#38-pass-lists)). For notes, chords, rests and graces, the voice must also be played in the reading ([Section 5.3](#53-ossia)). A grace is selected when the visit reaches the grace itself and the passes of its host are met; so a tail grace of a rest that crosses the cut of a jump may be played without the rest. Jumps are not selected by visits; they are settled by the arrivals at their cut, also where no visit begins or ends.

The rule `pass_set_times` lists the passes, in the repeat counted, on which the printed reading reaches the anchor, whether or not the voice is played. The list selects nothing: in every reading, a record without `times` counts on every pass.

**Example:** [passes.mujson](examples/passes.mujson), an open repeat and nested repeats, with `times` and `of`.

**What sounds.** On each visit the selected sounding heads sound, for their durations or to the end of the visit, and joined by ties ([Section 10.2](#102-ties)); graces sound without a duration of their own. When several heads of one part with the same key are struck at the same moment and at the same place in the order of [Section 10.3](#103-slurs-and-lines-between-notes), there is one sound; it belongs to the head first in written position.

---

## 12. Choice points

Some scores leave a choice to the player, such as an easier version or a passage that may be left out. Such a place is a **choice point**. Every choice point has a default, and a content reader reads the score with all defaults: this is the printed reading. The other readings, how they are combined, and the rules on where choice points may stand are defined in [choices.md](choices.md).

| Choice point | Written as | Default reading |
| --- | --- | --- |
| ossia choice | an ossia with `kind: "choice"` ([Section 5.3](#53-ossia)) | The main notes are played. |
| omission | a row of `music.omissions` ([Section 12.1](#121-omissions)) | The notes are played as written. |
| optional cut | a jump with `optional: true` ([Section 11.3](#113-targets-and-jumps)) | The jump is not taken. Reaching it still counts as an arrival. |
| optional repeat | a repeat with `rounds: "optional"` ([Section 11.2](#112-repeats-and-endings)) | 2 rounds. |
| open repeat | a repeat with `rounds: "open"` ([Section 11.2](#112-repeats-and-endings)) | 2 rounds. |

A choice point is named by its record: the `id` of the ossia group, omission, jump or repeat. It MAY be unnamed; then other files cannot choose for it.

A content reader checks the fields, names and values of these records as this document describes them. It need not find out where the choices begin and end, whether they overlap, or what another choice would play.

### 12.1 Omissions

An omission marks notes that may be left out. It is written as a range or as a list of heads:

```json
"omissions": [{"from": "m5", "to": "m7", "signs": ["vi"], "voices": ["v2"]}, {"heads": ["n7", "n9"]}]
```

- <!-- shape: OmissionRange -->`{id?, from, to, signs?, voices, times?, of?}`: the items of the listed ordinary voices whose attack lies from the global cut `from` (included) to `to` (excluded). The range MUST have a positive length.
- <!-- shape: OmissionHeads -->`{id?, heads, signs?, times?, of?}`: the named heads.

`voices` and `heads` are non-empty lists of names: ordinary voices, and pitched main heads. `signs`, fixed default `[]`, names text directions or position lines, as for a repeat. `times` and `of` limit the omission to some passes ([Section 3.8](#38-pass-lists)). In the printed reading an omission has no effect: the notes are played. Which notes an omission may contain, and what is played when it is taken, is defined in [choices, Section 2.2](choices.md#22-omissions) and is not needed for reading.

---

## 13. Lyrics

### 13.1 Lines, words and syllables

`lyrics` holds, for each part under its name, a list of lines. A line is a verse: a list of words, each a list of syllables, each on one note.

```json
"lyrics": {"p": [
  {"words": [[{"note_id": "n1", "text": "Glo"}, {"note_id": "n2", "extender": true, "text": "ria"}]]}
]}
```

<!-- fields: LyricLine -->

| Field of a line | Type | Presence | Definition |
| --- | --- | --- | --- |
| `language` | string | Absent if omitted | A language tag that is well-formed by BCP 47 (RFC 5646), without repeated variants or extensions; the registry of subtags is not consulted. |
| `times`, `of` | pass list, range | Relative default (rule `lyric_round`) | The passes on which the line is sung ([Section 13.3](#133-passes-of-lines)). |
| `words` | array | Required, non-empty | Words; each word is a non-empty array of syllables. |

<!-- fields: Syllable -->

| Field of a syllable | Type | Presence | Definition |
| --- | --- | --- | --- |
| `note_id` | name | Required | A pitched main note of the same part; for a chord, the representative head. |
| `extender` | boolean | Fixed default `false` | `true` when an extender line is printed after the syllable. |
| `text` | printed text | Required | One string. |

- Hyphens within a word follow from the structure; they are not written.
- When one note carries two words, the elision arc is written `${lyricsElision}`, for example `"me${lyricsElision}un"`; without an arc, a space: `"me un"`. The character `‿` (U+203F) and the glyph names `${lyricsElisionNarrow}` and `${lyricsElisionWide}` are accepted for `${lyricsElision}`.
- The syllables of a line MUST be written in the order of the attacks of their notes, and on different notes. Two notes of one moment may both have a syllable, for example two versions of a passage for different passes.
- A syllable on another head of a chord is read as one on the representative head when that head has a name and the chord carries exactly one syllable of the line. Otherwise it MUST be refused.
- **Words under cue notes.** A syllable on an item whose heads are all silent cue heads is printed and never sung. All that follows ([13.2](#132-languages) to [13.5](#135-strophic-repeat)) reads the lyrics as if it were absent: it has no passes, does not count as a syllable in a place, and ends no other syllable. A line without other syllables is not counted among the lines of its group, nor a group of only such lines among the groups.

### 13.2 Languages

The lines of a part with the same `language` (compared without regard to case) form a **language group**; lines without a language form one group of their own. All groups are printed, but only one per part is sung: by default the first group in the order of the lines. How a program chooses another group is outside this specification. The rules below hold for every group, because each may be chosen. A literal translation is written as a page text.

### 13.3 Passes of lines

A line with `times` is sung on those passes. `of` MUST name a written repeat that contains the notes of all syllables of the line.

In a line without `times`, each syllable has its own passes (rule `lyric_round`). They depend on the *place* of the syllable: always the innermost repeat around its note, a strophic one included, or, outside repeats, the measure, whatever `times` and `of` the note or a line writes.

- When no other line of the language group has a syllable in the same place, the syllable is sung on every pass.
- Otherwise it is sung on pass *k* of the place, where its line is the *k*-th of the language group. Outside repeats this is the *k*-th visit to the measure.

Every line of the group counts for this, also one that writes `times`. So a single verse under a repeat is sung each time, and two verses are sung in turn. A refrain that is printed only under the first of several verses in one repeat needs `times`.

**Example:** [languages.mujson](examples/languages.mujson), two languages, one of them with two verses in one of two repeats.

### 13.4 What is sung

A syllable is **sung** on a visit when the pass of the visit, in the repeat counted, is one of its passes, the item of its note is selected ([Section 11.5](#115-visits-and-what-they-play)) and a head of the item sounds. It is sung on the lowest sounding head ([Section 7.3](#73-chords)): the representative head, unless that is a cue head. Elsewhere it is printed only. This is no error: a pass may leave out its note, and a reading its voice.

**One singer sings one syllable at a time.** All syllables of one line belong to one singer, in whatever voice they are written. Two lines of one language group belong to one singer where they are sung in the same voice, and to two singers in different voices. So a later syllable **ends** an earlier one of the same language group when both are of the same line, or when their notes are in the same voice.

**How long it lasts.** A sung syllable lasts from its attack until the end of its item, of the notes tied to its head (their instances, [Section 10.2](#102-ties)) and of its extender, or until the attack of the next sung syllable that ends it, whichever is earlier.

**Extenders.** An extender runs through the items that follow in the syllable's voice. Its written end (rule `lyric_extender_end`) is found on the page: start at the item of the syllable, and go on while each item begins exactly where the one before ends. Stop before

- a rest, a gap or space, an unpitched note, or an item with only silent cue heads (when the syllable itself stands on one, it has no extender);
- an item whose attack is at or after the next syllable of the same line, in any voice;
- an item whose attack is at or after the next syllable, in the same voice and of another line of the group, whose passes have one in common with those of this syllable. Pass numbers are compared as they are, also when they count different repeats; *every pass* has one in common with any list.

*Next* means the first at a later moment. The extender ends at the end of the last item reached, which may be the syllable's own. In a reading it is held through the same items, but ends earlier at the first route transition and before the first item that is not selected.

**Conflicts.** At one moment, one line MUST NOT sing two syllables, and two lines of one language group MUST NOT sing the same note. They may sing different notes, as two singers of one part do.

**Example** ([lyrics.mujson](examples/lyrics.mujson)). In 2/4, m1 has the quarter notes n1 and n2, m2 has n3 and n4, m3 the half note n5. Measures m1 and m2 are repeated. Line 1 has *Ah* on n1 and *sing* on n4, line 2 has *Oh* on n2, all with extenders.

| Syllable | Passes | Written end of the extender | Sung |
| --- | --- | --- | --- |
| *Ah* | 1 | the end of n3: *sing* follows in its line. *Oh* does not count; it has no pass in common. | 0–3 |
| *sing* | 1 | the end of n5 | 3–4: the repeat returns at 4 |
| *Oh* | 2 | the end of n5: *sing* is sung on pass 1 only | 5–10: going on from m2 to m3 is no route transition |

### 13.5 Strophic repeat

A hymn with several verses under one line of music is repeated also without a repeat sign. When `routes` holds no repeat, no target and no jump, the rule `strophic_repeat` derives the repeat from the lyrics of all parts:

1. The *range* of a line runs from the first to the last measure of its syllables, extenders included. The passes are not known yet, so an extender stops here before every later syllable of its language group in its voice, and of its line, whatever its passes.
2. A line *uses its default round* when it has no `of`, and its `times` is omitted or is exactly `[k]` for its position *k* in its group. Such a line is a **verse** when its range shares a measure with that of another such line of its group. A text that only goes on in a second line makes no verses.
3. Verses whose ranges share a measure form one block, also through other verses and groups; ranges that are only adjacent do not. When there is more than one block, these are **separate strophic sections**, and the file MUST be refused.
4. Each group with verses proposes the largest position *k* of its verses as the number of rounds. Proposals that differ MUST be refused. The score then has one fixed repeat with this number of rounds and without endings, from the first to the last measure of the verses and of the other lines of their groups that do not use their default round (a refrain). Interludes are repeated; preludes and postludes outside are played once.

A written repeat can express any other case. The derived repeat prints nothing.

**Example** ([strophic.mujson](examples/strophic.mujson)). Five measures without `routes`: a prelude m1, two verses as lines 1 and 2 in m2 and m3, a refrain in m4 as line 3 with `times: [1, 2]`, and a postlude m5. Lines 1 and 2 are verses, so there are 2 rounds; line 3 is none, but belongs to the repeat. The repeat is m2–m4, and the visits are m1, m2, m3, m4, m2, m3, m4, m5.

---

## 14. Values derived for the content

### 14.1 Derivation rules

A **derivation rule** gives the value of a field that the file does not write, or a value that is never written. The rules of the *content level* are below, those of the *presentation level* in [presentation.md](presentation.md).

- The rules of both levels belong to the rule set the file declares ([Section 4.2](#42-derivation-rule-sets)). A rule set does not change once it is published; a change is a new version. Rules of different sets MUST NOT be mixed value by value.
- Each rule reads only what its row names. The rules form no cycle, none reads its own result on another object, and no content rule reads a presentation rule.
- A written value always takes the place of the derived one ([Section 3.2](#32-values-that-are-left-out)).

### 14.2 The content rules

A content reader needs exactly these 18 rules. *Reads* names the rules whose results a rule uses, beside the written score.

<!-- rules -->

| Rule | Gives | Definition | Reads |
| --- | --- | --- | --- |
| `note_staff` | the staff of a measured note, head or rest (`staff`) | The home staff of its voice. | — |
| `grace_staff` | the staff of a grace head (`staff`) | The effective staff of its host's representative head. | `note_staff` |
| `meter_in_force` | the time signature of a measure | The most recent printed `time` at or before the measure. | — |
| `measure_duration` | the length of a measure (`length`) | The nominal length of the time signature in force. | `meter_in_force` |
| `measure_count` | whether a measure is counted (`numbered`) | A measure aligned `right` is not counted; every other measure is. | — |
| `measure_number` | the number of a measure, the default of its `text` | A measure with `number_from` has that number. Any other has the latest `number_from` before it plus the number of counted measures after that one, up to and including itself; without a `number_from` before it, the number of counted measures from the start of the score. | `measure_count` |
| `duration` | the duration of a note, chord, rest or space | [Section 7.1](#71-items-and-durations). | `measure_duration` |
| `position` | the onset of an item in its voice | The sum of the durations of the preceding items of the voice in the measure, spaces included. | `duration` |
| `repeat_rounds` | the rounds of a fixed repeat with endings (`rounds`, necessary value) | The highest ending number. | — |
| `repeat_returns` | where a fixed or optional repeat returns | Without endings, at its end when it has more than one round. With endings, at the end of every ending that has a pass before the last round. | `repeat_rounds` |
| `ossia_range` | the range of an ossia | [Section 5.3](#53-ossia) | `position`, `duration` |
| `ossia_main_voices` | the voices an ossia choice replaces (`main_voices`) | All ordinary voices whose home staff is one of its hosts. | — |
| `pass_set_of` | the repeat whose passes a record counts (`of`) | [Section 3.8](#38-pass-lists) | `strophic_repeat`, `position`, `measure_duration` |
| `pass_set_times` | the passes of a note, chord, rest, direction, hairpin or omission (`times`) | [Section 11.5](#115-visits-and-what-they-play) | `pass_set_of`, `route_play_order`, `position` |
| `lyric_round` | the passes of a syllable in a line without `times` (`times`) | [Section 13.3](#133-passes-of-lines). For *every pass* it lists the passes, in the place, on which the printed reading reaches the note. | `strophic_repeat`, `route_play_order`, `position` |
| `lyric_extender_end` | the written end of an extender | [Section 13.4](#134-what-is-sung) | `position`, `duration`, `lyric_round` |
| `strophic_repeat` | the repeat of a score without routes | [Section 13.5](#135-strophic-repeat) | `position`, `duration` |
| `route_play_order` | the play order of the score | [Section 11.4](#114-the-traversal), over the written or strophic repeats | `repeat_rounds`, `repeat_returns`, `strophic_repeat`, `measure_duration` |

---

## 15. What a score does not say

The score layer keeps what is printed and its structure. It does not guess a performance. Tempo words, ranges of numbers, G.P. and rubato stay printed text; a return to an earlier dynamic or tempo is known only where the author wrote `return_to`. Grace notes, ornaments and arpeggios are recorded as signs, without timing. The settings of a program that uses a score are not part of the file.

Notation that this version does not support is named where it would be written, for example a change of time signature inside a measure ([Section 6.2](#62-time-signatures)) or tablature ([Section 8.2](#82-kinds-and-parameters)). Percussion is limited to the snare drum; its graces ([Section 7.5](#75-grace-notes)), such as flams, drags and ruffs, come with full percussion support. Verses printed as text after the music are not lyrics either: they can only be kept as page texts.

---

## Appendix A. Glossary

| Term | Meaning |
| --- | --- |
| Anchor | The point of a record that decides in which repeats it lies and on which visits it is selected ([Section 3.8](#38-pass-lists)). |
| Arrival | One reaching of a cut by the traversal; arrivals at a cut are numbered from 1 ([Section 11.4](#114-the-traversal)). |
| Choice point | A place where the score offers alternative readings ([Section 12](#12-choice-points)). |
| Cut | A point in musical time: local in a measure, or global in the score ([Section 3.6](#36-positions-and-ranges)). |
| Pass | One printed round of a repeat, or, outside repeats, the visit ordinal of a measure. |
| Printed reading | The reading with every choice point at its default. |
| Reading | The sequence of visits for one selection at the choice points. |
| Route transition | A jump, a repeat return or an ending skip. |
| Stretch | A run of consecutive visits with no route transition between them. |
| Visit | A part of a measure that is played without leaving it ([Section 11.5](#115-visits-and-what-they-play)). |
| Written position | The order of all written objects ([Section 3.9.2](#392-written-position)). |

The kinds of presence (required, fixed default, relative default, absent if omitted, necessary value) are defined in [Section 3.2](#32-values-that-are-left-out).

## Appendix B. A complete example

A score of two measures, played twice. In the first measure, three eighths form a triplet and the second beat is empty; the second measure is a whole-measure rest.

```json
{
  "format_version": 0,
  "derivation_rules": "standard/1",
  "metadata": {"title": "Study"},
  "page_texts": [
    {"id": "title", "role": "title", "text": "Two-beat exercise"}
  ],
  "music": {
    "parts": [
      {
        "id": "p",
        "name": {"value": "Piano"},
        "staves": [
          {"id": "s"}
        ],
        "voices": [
          {"id": "v", "staff": "s"}
        ]
      }
    ],
    "measures": [
      {
        "id": "m1",
        "time": "2/4",
        "context": {"clef": [{"name": "treble", "staff": "s"}], "key": [{"key": []}]},
        "voices": {
          "v": [
            {"tuplet": "3:2", "items": [
              {"id": "n1", "note": "C4", "type": "8", "marks": ["staccato"]},
              {"id": "n2", "note": "D4", "type": "8"},
              {"id": "n3", "note": "E4", "type": "8"}
            ]}
          ]
        },
        "directions": {"dynamic": [{"scope": "p", "value": "p"}], "tempo": [{"bpm": 72}]}
      },
      {
        "id": "m2",
        "voices": {"v": [{"note": "rest", "type": "measure"}]},
        "barlines": [
          {"style": "light_heavy"}
        ]
      }
    ],
    "spans": {"slur": [{"from": "n2", "to": "n3"}]},
    "routes": {"repeat": [{"measures": ["m1", "m2"]}]}
  },
  "appearance": {
    "page_text": [
      {"of": "title", "alignment": "center"}
    ],
    "stem": [
      {"of": "n1", "direction": "up"}
    ]
  },
  "lyrics": {"p": [{"words": [[{"note_id": "n2", "text": "La"}]]}]}
}
```
