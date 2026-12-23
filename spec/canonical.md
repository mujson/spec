# MuJSON: canonical writing

Format version 0, a draft ([core, Section 4.1](core.md#41-top-level-fields)).

This document defines the one exact form in which a program writes a score, and what a checker reports about an accepted file. It continues [core.md](core.md). The canonical form makes files comparable: files that differ only in what this document settles (spelling, order, layout and what is left out) have the same canonical form, byte for byte.

## Contents

- [1. What a writer does](#1-what-a-writer-does)
- [2. The form of single values](#2-the-form-of-single-values)
  - [2.1 Times, positions and lists of passes](#21-times-positions-and-lists-of-passes)
  - [2.2 Omitted and merged content](#22-omitted-and-merged-content)
  - [2.3 Colours and languages](#23-colours-and-languages)
  - [2.4 Numbers in `bpm`](#24-numbers-in-bpm)
  - [2.5 Printed texts](#25-printed-texts)
  - [2.6 Length of a printed text](#26-length-of-a-printed-text)
  - [2.7 Brackets written as text](#27-brackets-written-as-text)
  - [2.8 Chord symbols](#28-chord-symbols)
- [3. Order of lists](#3-order-of-lists)
- [4. Layout](#4-layout)
  - [4.1 Text of the file](#41-text-of-the-file)
  - [4.2 Lines](#42-lines)
  - [4.3 Layout algorithm](#43-layout-algorithm)
- [5. Findings about an accepted file](#5-findings-about-an-accepted-file)
  - [5.1 Whether the file is canonical](#51-whether-the-file-is-canonical)
  - [5.2 Findings about the content](#52-findings-about-the-content)
  - [5.3 Text against value](#53-text-against-value)
- [6. Order of keys](#6-order-of-keys)

---

## 1. What a writer does

A conforming writer:

1. MUST write only canonical files.
2. MUST write the same bytes for files that differ only in what this document settles. Reading a canonical file and writing it again MUST reproduce the file byte for byte, and read, write, read, write MUST yield identical bytes for any accepted input.
3. MUST keep every value the author wrote, except where item 4, [Section 2](#2-the-form-of-single-values) or the rule on appearance rows below leaves it out or rewrites it: names that nothing refers to ([core, Section 3.3](core.md#33-names-and-references)), relative defaults equal to their derived value, a time signature, clef, key signature (also an empty one at the start of the score) or label equal to the one in force, an explicit `scope` or `of`, key rows at the level where they are written (it neither merges nor splits them), both forms of an omission, and explicit glyphs.
4. MUST leave out an explicit fixed default, a necessary value equal to its determined value, and an empty optional collection.
5. MUST NOT write values derived by a rule into fields the author did not set, unless the author asks for the value to be fixed. In the same way a program MAY, when the author asks for it, leave out relative defaults equal to their derived value, if the value of every field, the result of every rule and what every reading plays stay the same.
6. MUST write the declared `derivation_rules` of a file it read back unchanged; a new file is written with `"standard/1"`.

An appearance row that keeps only its address after fixed defaults are left out is dropped ([presentation, Section 1.2](presentation.md#12-rows-and-addresses)).

---

## 2. The form of single values

### 2.1 Times, positions and lists of passes

- A rational is reduced, with a positive denominator, without leading zeros; an integer is written without a denominator.
- The zero offset of a global cut is written `"m"`, except `"m@0"` as the address of a clef after the barline ([core, Section 3.6](core.md#36-positions-and-ranges)). A cut at the length of the measure is written `"m@end"`, or `"end"` in a local cut. The end of a measure is never rewritten as the start of the next.
- Pass lists are ascending.
- The numbers in time signatures, tuplet ratios, pitches and transpositions are written without leading zeros; a tuplet ratio is not reduced. The transposition `"-P1"` is written `"+P1"`.

### 2.2 Omitted and merged content

| Content | Canonical writing |
| --- | --- |
| an explicit `at` equal to its default (`"0"` in directions, `"end"` in barlines) | omitted |
| consecutive spaces in one list | added together, after their range and scale are checked |
| spaces at the end of a voice's top-level list | omitted after they are checked; inside a tuplet they are kept |
| an optional collection that is empty, or becomes empty because its members are omitted; an empty item list of a voice; a part without lines in `lyrics` | omitted |
| a measured chord with one head | a single note with the fields of both and one list of marks |
| a mark object without parameters left | the kind name |
| `rounds` equal to the count given by the endings | omitted |
| a transposition row `"+P1"` without `key_signature` at the start of the first measure | omitted; anywhere else it is kept |
| `depth: 0` in the `beam` row of the first item of a grace list | omitted |
| `placement: "above"` in the `mark` row of a single fermata above | omitted; a fermata below writes `below`, and with two rows both sides are written |
| a **bare end barline**: an ordinary end barline without a name, marks or appearance that overrides nothing | omitted. A row overrides something when a barline of a wider scope at the same cut has a written style. |
| the ends of an arpeggio or non-arpeggiate bracket when `bottom` is above `top` | exchanged |
| digits at the end of `prefix` or the start of `suffix` of a figure | moved into `number` |
| a syllable on a head that is not the representative head ([core, Section 13.1](core.md#131-lines-words-and-syllables)) | moved to the representative head, with its `appearance.lyric` row |

### 2.3 Colours and languages

Colours are written in upper case, and an alpha of `FF` is omitted. A `language` is kept as the author wrote it.

### 2.4 Numbers in `bpm`

`bpm` is a JSON number. An integer value is written as an integer in decimal. A non-integer value MUST be exactly the decimal value of its canonical spelling, defined as follows; a number whose exact decimal value differs from that of its canonical spelling MUST be refused.

1. Let *x* be the IEEE 754 binary64 value nearest to the written number (ties to even).
2. Among all decimal numbers that read back as *x* (whose nearest binary64 value, ties to even, is *x*), take those with the fewest significant digits; among these the one nearest to *x*, and of two equally near the one whose last digit is even. It gives the digits *D* (without trailing zeros) and the decimal exponent *E* of its first digit (the value is *D*₁.*D*₂… × 10<sup>*E*</sup>). At most 17 digits are needed. The shortest decimal is not always the nearest of its length: 2<sup>−24</sup> is `5.960464477539063e-8`, because the nearer `5.960464477539062e-8` reads back as another value.
3. When −5 ≤ *E* ≤ 15, the spelling is fixed notation: the digits with the decimal point placed after *E* + 1 digits, with leading `0.` and zeros when *E* < 0, for example `66.66666666666667` and `0.000015`. Otherwise it is the first digit, then `.` and the other digits if there are any, then `e` and *E* in decimal with `-` when negative, for example `1.25e-7`. (A non-integer binary64 value has *E* ≤ 15.)

A different spelling of the same value (such as `120.50` or `1.205e2`) is accepted.

### 2.5 Printed texts

- White space at the ends of a text is omitted; at the edge of an emphasised run it stands where [core, Section 3.10](core.md#310-printed-text) reads it. Adjacent runs with the same emphasis are merged, and reserved characters use the shortest escapes. White space inside the text, characters without ink anywhere, line breaks and Unicode spellings are kept as written.
- A text of only `${auto}` is omitted, except in `context.label.name`, `appearance.tuplet.text` and on an optional jump, where it is kept.
- `""` is omitted where it means the same as the omitted field ([core, Section 3.10](core.md#310-printed-text)), and kept everywhere else.
- An explicit glyph is kept, also a synonym such as `${segnoSerpent1}`: a variant named in the text and one selected by `appearance.route_sign.smufl` are different writings, and neither is rewritten into the other.
- The elision of a syllable is written `${lyricsElision}`.
- The pieces of a `spread` ([presentation, Section 3.1](presentation.md#31-the-tables-of-appearance)) are cut from the canonical text. Each piece after the first begins with the same first character as before, white space not counted, and with the asterisks that open emphasis there; everything before, closing asterisks included, belongs to the piece before. So `*a***b**`, cut before the *b*, gives `*a*` and `**b**`.

### 2.6 Length of a printed text

One printed text MUST NOT exceed 4,096 bytes of UTF-8 in its canonical spelling: the spelling after white space, emphasis runs, escapes and lyric elisions are normalised. The limit is checked once, on that spelling, when the field is read; a longer written text whose canonical spelling fits is accepted. A text that is too long is reported like an error of its syntax, at the smaller of 4,096 and its written length.

Moving brackets to appearance ([Section 2.7](#27-brackets-written-as-text)) and omitting a text equal to the default happen after the check. They only shorten or remove the text, so every text a reader accepts is written back as a text it accepts. A chord symbol `value` is bounded by its grammar and has no separate limit.

### 2.7 Brackets written as text

Literal brackets around a text are moved into `bracketed` ([presentation, Section 2.2](presentation.md#22-other-shared-fields)) in exactly these cases:

- the text of a named rehearsal mark, chord symbol, dynamic, text direction or tempo (its `direction` row), an `other_articulation` text on a named head (its `other_articulation` row with the entry), or the text of a syllable (its `lyric` row with the line);
- leaving emphasis aside, the text begins with `(` or `[` and ends with the matching `)` or `]`, that pair encloses the whole text (the bracket that opens it is closed only by the last character), and what remains inside is visible;
- the addressed appearance row does not already set `bracketed`; a missing row is created.

The pair is removed from the text and its shape written in `bracketed`. A figure with a `number` or an `extend` whose `prefix` is `(` and `suffix` is `)`, or `[` and `]`, on a named figured bass, is moved in the same way to its `bass_figure` row. In every other case the brackets remain text: for example the text `"(pizz.)"` of an unnamed direction is kept as written.

### 2.8 Chord symbols

The canonical `value` uses the letters, accidentals and qualities of [core, Section 9.4](core.md#94-chord-symbols) and none of its other spellings. It has no white space. Modifications are ordered by ascending degree; at the same degree, alteration, then `add`, then `omit`; within one operation by accidental, in the order `bb`, `b`, none, `#`, `##`. So `C7(#9,b9)` is written `C7(b9,#9)`.

An explicit `text` whose runs are all plain text without emphasis, and whose characters are exactly what some style prints for the value ([presentation, Section 4.4](presentation.md#44-chord-symbols)), is another spelling of that style:

- if that is the effective style, the text is omitted;
- otherwise the fields in which that style differs from the effective style are written into the chord symbol's own `appearance.harmony_style` row (created if needed) and the text is omitted. This requires the chord symbol to have a name and its row not to choose any of these fields already; when either fails, the text is kept.

Any other `text` is kept.

---

## 3. Order of lists

A list is written *as written*, in the order the author gave, or it is sorted by the key in this table. Keys are compared component by component, and rows that the key does not tell apart stay as written. A list is named by the object that holds it and its key; `marks` and the other names without a full stop stand for the list of that name in any object.

<!-- orders -->

| List | Key |
| --- | --- |
| `metadata.creators`, `metadata.rights`, `page_texts`, `music.parts`, `parts.staves`, `music.measures`, `measures.grouping`, `key.key`, `figured_bass.figures`, `texts`, `span.spread`, `part_group.parts`; the items of a voice, `items`, `graces`, `tail_graces`, `chord`; the lines of a part in `lyrics`, `words` and the syllables of a word | as written |
| `times` | the number |
| `parts.ossia` | rank of the first host, *position* of the start and of the end of its range ([core, Section 5.3](core.md#53-ossia)), as written |
| `ossia.staves` | rank of `host` |
| `ossia.main_voices`, `omissions.voices`, `shared_stem.items` | rank of the voice |
| `parts.voices` | the voice rank ([core, Section 5.2](core.md#52-voices)), as written |
| `marks` | the order of the kinds in [presentation, Section 6.1](presentation.md#61-stacking), `let_ring` last |
| `context.clef`, `context.key`, `context.transpose`, `context.label` | *position* of `at`, *scope* |
| `directions.rehearsal`, `directions.harmony`, `directions.figured_bass`, `directions.dynamic`, `directions.text`, `directions.tempo` | *position* of `at`, *scope*, as written |
| `measures.barlines` | *position* of `at`, *scope* |
| `spans.arpeggio`, `spans.non_arpeggiate` | *position* of `bottom`, *position* of `top`, *content* |
| the other tables of `spans` | *position* of `from`, *position* of `to`, *scope*, *content* |
| `pedal.changes`, `segments` | *position* of `at` |
| `routes.repeat`, `repeat.endings` | rank of the first measure, rank of the last measure |
| `routes.target` | *position* of `at`, *content* |
| `routes.jump` | *position* of `at`, as written |
| `music.omissions` | *position* of `from`, or of the first attack of its `heads` |
| `signs`, `omissions.heads` | *place* of the object |
| `appearance.part_group` | rank of the first part, number of parts, the larger first |
| `appearance.display_staff` | *position* and *scope* of the object; its kind in the order `rehearsal`, `target`, `jump`, `hairpin`, `dynamic`, `line`, `tempo`, `pedal`; its row in the file |
| `appearance.shared_stem` | *place* of the first item |
| `appearance.mark` | *place* of `of`, `order` (0 when omitted), the name of the kind as UTF-8 bytes, `above` before `below` |
| `appearance.ornament_accidental` | *place* of `of`, the name of the kind as UTF-8 bytes, `upper` before `lower` |
| `appearance.span_end` | *place* of the end that is addressed, `start` before `end` |
| `appearance.part_label` | *place* of `of`, `name` before `abbreviation` |
| `appearance.clef`, `appearance.key` | the key of the addressed row of `context` |
| the other tables of `appearance` | *place* of `of`, then the other key of the address if the table has one: `tuplet.depth`, `hook.level`, `entry`, `line`, `figure` as numbers; *scope* of `time_form`; *position* of `tie.to` and of the measure `repeat.end` |

The components:

- **Rank**: the place in the order of declaration, for voices the voice rank. It is always the order of the canonical file, in which the ossias of a part are sorted already, and the staves of an ossia by their hosts; member staves come after the ordinary staves.
- **Position**: the written position ([core, Section 3.9.2](core.md#392-written-position)) of a cut, a note point or a measure, without a scope. A clef after the barline has its phase, and so has a clef, pedal or octave line with `after_graces`. A missing end comes before every other.
- **Scope**: that of `scope`, `staff` or `part`, compared by steps 4 to 7 of the same section: the whole score, then part by part the part, its staves and its voices.
- **Content**: the row in canonical key order without any `id`, as compact JSON (no white space, strings as in [Section 4.1](#41-text-of-the-file)), compared as bytes.
- **Place**: *position* and *scope* of the object, and among equal ones the order in which the objects stand in the canonical file. A part, a staff, an ossia and a page text have no position; only their order in the file counts.

The order of keys of `voices` in a measure and of `lyrics` is in [Section 6](#6-order-of-keys). Where simultaneous events of a performance come from several rows, they follow the order of the rows.

---

## 4. Layout

### 4.1 Text of the file

The canonical text is:

- UTF-8, with LF line ends, two spaces of indentation per level, exactly one line feed at the end of the file, and no white space at the end of a line;
- `: ` between a key and its value; `, ` between items on one line; when items are on separate lines, a line feed follows the comma directly;
- strings in double quotes. `"`, `\`, backspace, tab, line feed, form feed and carriage return are escaped as `\"`, `\\`, `\b`, `\t`, `\n`, `\f` and `\r`; the other characters U+0000 to U+001F as `\u00xx` with lower-case hexadecimal digits; all other characters are written directly as UTF-8. The solidus `/` is not escaped;
- integers in decimal, without a plus sign or leading zeros.

### 4.2 Lines

**Line width.** In the rules below, one character is one Unicode scalar value of the laid-out text; an escape sequence counts as its characters.

1. **Records** (kind R in [Section 6](#6-order-of-keys)) are always written on one line, also when the line is longer than 100 characters.
2. **Groups** (G: tuplets, chords, notes and rests) write their other fields on the first line; then their lists follow, one item per line. Empty lists are omitted, and a note without lists is on one line. Each grace, including a grace chord, is one line.
3. **Other objects** (O) are written on one line when the one-line form, together with the indentation, the key and a following comma on the same line, has at most 100 characters, for example `"name": {"value": "Piano", "abbreviation": "Pno."}`; otherwise one key per line.
4. Arrays of scalars are always on one line.
5. When an object is on one line, the groups and arrays inside it are also on one line.
6. In an object written over several lines, an array whose elements are objects or arrays has one element per line.

### 4.3 Layout algorithm

The canonical bytes of a document are `render(document, depth 0, inline false, tail 0)` followed by one line feed. This algorithm states the rules of [Section 4.2](#42-lines) exactly. Scalars are written as compact JSON ([Section 4.1](#41-text-of-the-file)). The **one-line form** of a value is its compact JSON with `, ` between members and `: ` after each key; its **width** is its number of Unicode scalar values. The **column** is the number of Unicode scalar values written on the current line so far. An indent of depth *d* is 2*d* spaces. The kinds R, O and G are those of [Section 6](#6-order-of-keys).

`render(value, d, inline, tail)`:

1. A scalar: its compact JSON.
2. A record (R): its one-line form, whatever its width.
3. An object (O): it is written inline when `inline` is true or its width is at most 100 − column − `tail`. Inline: `{`, the members as `"key": ` followed by `render(member, d+1, true, 0)`, separated by `, `, then `}`. Otherwise: `{`; for each member, a `,` after the previous member if any, a line feed, the indent of *d*+1, `"key": ` and `render(member, d+1, false, t)` where *t* is 1 for every member but the last and 0 for the last; then a line feed, the indent of *d* and `}`. An empty object is `{}`.
4. An array: it is written inline when `inline` is true or every element is a scalar; otherwise like a multi-line object with elements in place of members and `[`, `]` as brackets. An empty array is `[]`.
5. A group (G): when `inline` is true, its one-line form. Otherwise `{`, then its members separated by `, `, each as `"key": ` followed by: for a list field marked † in [Section 6](#6-order-of-keys), `[`, then for each item a `,` after the previous item if any, a line feed, the indent of *d*+1 and `render(item, d+1, false, t)` where *t* is 1 for every item but the last and 0 for the last, then a line feed, the indent of *d* and `]`; for any other member `render(member, d, true, 0)`. Then `}`. A list field that follows another one thus continues on the line of the closing `]`, as in `], "chord": [`, and a group that ends with a list closes with `]}`.

---

## 5. Findings about an accepted file

### 5.1 Whether the file is canonical

A checker MUST say of every accepted file whether it is canonical, that is, whether its bytes are its canonical bytes. How it describes the differences, how many it lists and what it calls them is up to the program. Typical ones are keys or rows in another order, an explicit default or empty collection, another spelling of a number, cut, colour or chord symbol, and white space in the file.

### 5.2 Findings about the content

These findings point to a likely mistake in the music. The file is accepted, and everything is kept as written. A checker MUST report them, and any other reader SHOULD: one finding for each record concerned, with the record and the kind. A program that is not a checker and has not the capacity to try all readings may still read and write the file; it does not report *unreachable content* and SHOULD say so.

| Finding | Record | Reported when |
| --- | --- | --- |
| Unreachable content | note, chord, rest, direction, hairpin, tie, jump, omission, ossia, lyric line | the record, or one of its passes, is reached in no reading ([choices, Section 3.6](choices.md#36-unreachable-content)) |
| Text against value | dynamic, chord symbol, counted ending, jump | its text clearly stands for another value ([Section 5.3](#53-text-against-value)) |
| Unknown rule set | the document | `derivation_rules` is neither `standard/1` nor `unspecified` ([core, Section 4.2](core.md#42-derivation-rule-sets)) |

### 5.3 Text against value

Exactly the following texts are compared with the value of their object. The canonical text is compared with the canonical value, after brackets have moved to appearance and a text that a style prints has been omitted; so a file and its canonical form give the same findings. A metronome text is not compared with `bpm`, because its default must be placed with `${auto}`.

| Object | The text stands for another value when |
| --- | --- |
| dynamic | a maximal run of consecutive glyphs in `text` is exactly the glyph sequence of a dynamic value other than `value` ([presentation, Section 6.6](presentation.md#66-dynamic-signs)). A return has no value and is not compared. |
| counted ending | every run of `text` is plain text (any emphasis), and its characters are exactly the canonical label of a pass list (ascending distinct positive integers in decimal without leading zeros, each followed by a full stop, joined by `, `) that differs from the label of `times`. The comparison is of text: a pass number of any size is compared by its digits. |
| chord symbol | `text` contains no `${auto}`; its characters, after removing one bracket pair that still encloses the whole text and with each glyph replaced by its code point, parse as a chord symbol ([core, Section 9.4](core.md#94-chord-symbols)) different from `value`. |
| jump | every run of `text` is plain text (any emphasis), its characters are exactly `D.C.`, `Fine` or `D.S.`, and `to` is not respectively `"start"`, `"end"` or a target. |

---

## 6. Order of keys

This is the only statement of key order; the field tables of the other documents are not. Each object writes its present fields in the order listed. *Kind* gives the layout class ([Section 4.2](#42-lines)): **R** a record, always written on one line; **G** a group, whose list fields marked † are written one item per line; **O** any other object. Arrays and the keyed maps (`lyrics`, the `voices` of a measure) are O, with one exception: a lyric word (the array of the syllables of one word) is R.

**Exceptions.** A row of `appearance.mark` whose `mark` is `fermata` writes `placement` directly after `order` (after `mark` when `order` is absent): `of`, `mark`, `order`, `placement`, `bracketed`, `enclosure`, `smufl`, `with_natural`, `color`, `size`, `font`. The three object forms of `appearance.time_form.form` are R: `{interchangeable}`, `{symbol}` and `{text}`.

<!-- keys -->

| Object | Kind | Keys in order |
| --- | --- | --- |
| document | O | `format_version`, `derivation_rules`, `metadata`, `page_texts`, `music`, `appearance`, `lyrics` |
| `metadata` | O | `remarks`, `title`, `work_number`, `opus`, `movement_title`, `movement_number`, `source`, `creators`, `rights` |
| `context` | O | `clef`, `key`, `transpose`, `label` |
| `directions` | O | `rehearsal`, `harmony`, `figured_bass`, `dynamic`, `text`, `tempo` |
| `spans` | O | alphabetical: `arpeggio`, `glissando`, `hairpin`, `hammer_on`, `line`, `non_arpeggiate`, `octave_line`, `pedal`, `pull_off`, `slide`, `slur`, `tie`, `tremolo`, `voice_leading` |
| `routes` | O | `repeat`, `target`, `jump` |
| `appearance` | O | `global`, then the tables in alphabetical order |
| measure `voices` | O | voice names, by part and, within a part, by voice declaration order |
| `lyrics` | O | part names, by part declaration order |
| lyric word | R | (an array of syllables) |
| creator | R | `role`, `text` |
| rights | R | `kind`, `text` |
| page text | R | `id`, `role`, `text` |
| `music` | O | `parts`, `measures`, `spans`, `routes`, `omissions` |
| part | O | `id`, `name`, `staves`, `ossia`, `voices` |
| part name | O | `value`, `text`, `abbreviation` |
| staff | O | `id` |
| ossia | R | `id`, `kind`, `text`, `main_voices`, `staves` |
| ossia member staff | R | `id`, `host` |
| voice | R | `id`, `staff` |
| measure | O | `id`, `time`, `length`, `number_from`, `text`, `grouping`, `align`, `numbered`, `context`, `voices`, `directions`, `barlines` |
| clef row | R | `name`, `at`, `staff`, `after_graces`, `octave` |
| key row | R | `at`, `scope`, `key` |
| transposition row | R | `at`, `part`, `transpose`, `key_signature` |
| label row | R | `at`, `part`, `name`, `abbreviation` |
| barline | R | `id`, `at`, `scope`, `marks`, `style` |
| note or rest | G | `id`, `staff`, `note`, `type`, `dots`, `times`, `of`, `cue`, `marks`, `fingering`, `graces`†, `tail_graces`† |
| chord | G | `type`, `dots`, `times`, `of`, `marks`, `graces`†, `chord`†, `tail_graces`† |
| chord head | R | `id`, `staff`, `note`, `cue`, `marks`, `fingering` |
| grace note | R | `id`, `staff`, `note`, `type`, `dots`, `marks`, `fingering`, `slash` |
| grace chord | R | `type`, `dots`, `marks`, `slash`, `chord` |
| tuplet | G | `tuplet`, `items`† |
| space | R | `space` |
| mark parameters: `fermata` | R | `shape` |
| mark parameters: `string` | R | `number` |
| mark parameters: `other_articulation` | R | `texts` |
| mark parameters: `other_ornament` | R | `text` |
| mark parameters: `trill` | R | `lower_accidental`, `text`, `accidental` |
| mark parameters: `mordent` | R | `long`, `lower_accidental`, `text`, `accidental`, `approach`, `departure` |
| mark parameters: `turn` | R | `lower_accidental`, `text`, `accidental`, `slash` |
| mark parameters: `accidental_mark` | R | `accidental` |
| rehearsal | R | `id`, `at`, `text`, `times`, `of` |
| harmony | R | `id`, `at`, `staff`, `value`, `text`, `times`, `of` |
| figured bass | R | `id`, `at`, `staff`, `times`, `of`, `figures` |
| figure | R | `prefix`, `number`, `suffix`, `extend` |
| dynamic | R | `id`, `return_to`, `at`, `scope`, `value`, `text`, `times`, `of` |
| text direction | R | `id`, `at`, `staff`, `text`, `times`, `of` |
| tempo | R | `id`, `return_to`, `at`, `text`, `beat`, `bpm`, `equals`, `times`, `of` |
| tie | R | `from`, `to` |
| slur, voice-leading line | R | `id`, `from`, `to` |
| glissando, slide, hammer-on, pull-off | R | `id`, `from`, `to`, `text` |
| arpeggio | R | `id`, `bottom`, `top`, `direction` |
| non-arpeggiate bracket | R | `id`, `bottom`, `top` |
| tremolo | R | `id`, `from`, `to`, `slashes` |
| hairpin | R | `id`, `from`, `to`, `kind`, `scope`, `times`, `of`, `niente` |
| pedal | R | `id`, `from`, `to`, `kind`, `part`, `after_graces`, `changes` |
| pedal change | R | `id`, `at` |
| octave line | R | `id`, `from`, `to`, `sign`, `staff`, `after_graces`, `text` |
| position line | R | `id`, `from`, `to`, `scope`, `text` |
| repeat | O | `id`, `measures`, `signs`, `rounds`, `endings` |
| counted ending | R | `measures`, `text`, `times` |
| open ending | R | `measures`, `text`, `when` |
| target | R | `id`, `at`, `text` |
| jump | R | `id`, `to`, `optional`, `at`, `text`, `times`, `replica` |
| jump destination object | R | `target` |
| omission of a range | R | `id`, `from`, `to`, `signs`, `voices`, `times`, `of` |
| omission of heads | R | `id`, `heads`, `signs`, `times`, `of` |
| lyric line | O | `language`, `times`, `of`, `words` |
| syllable | R | `note_id`, `extender`, `text` |
| `appearance.global` | O | `stem_policy`, `beam_policy`, `harmony_style`, `tuplet_bracket_shape`, `pedal_style`, `pedal_print_release`, `multi_rest` |
| harmony style object | O | `major_seventh`, `minor`, `diminished`, `half_diminished`, `augmented`, `note_names` |
| `font` | O | `style`, `weight`, `size` (always inside a record, so always on one line) |
| print segment | R | `at` |
| `accidental` | R | `of`, `courtesy`, `bracketed`, `position`, `with_natural`, `smufl`, `color`, `size` |
| `barline` | R | `of`, `color`, `size` |
| `bass_figure` | R | `of`, `figure`, `bracketed`, `enclosure`, `language`, `placement`, `color`, `size`, `font` |
| `beam` | R | `of`, `depth`, `color`, `size` |
| `clef` | R | `of`, `staff`, `smufl`, `color`, `size` |
| `cross_staff_beam` | R | `of`, `placement`, `color`, `size` |
| `direction` | R | `of`, `order`, `alignment`, `bracketed`, `enclosure`, `language`, `placement`, `color`, `size`, `font` |
| `display_staff` | R | `of`, `staff` |
| `dot` | R | `of`, `placement`, `color`, `size` |
| `ending` | R | `of`, `print_bracket`, `print_label`, `enclosure`, `alignment`, `language`, `placement`, `color`, `size`, `font`, `line_end` |
| `event` | R | `of`, `color`, `size` |
| `fingering` | R | `of`, `entry`, `bracketed`, `enclosure`, `placement`, `color`, `size`, `font` |
| `harmony_style` | R | `of`, `major_seventh`, `minor`, `diminished`, `half_diminished`, `augmented`, `note_names` |
| `hook` | R | `of`, `level`, `side`, `color`, `size` |
| `key` | R | `of`, `scope`, `color`, `size` |
| `lyric` | R | `of`, `line`, `bracketed`, `enclosure`, `alignment`, `placement`, `color`, `size`, `font` |
| `mark` | R | `of`, `mark`, `order`, `bracketed`, `enclosure`, `smufl`, `with_natural`, `placement`, `color`, `size`, `font`; a fermata row as in the exceptions above |
| `notehead` | R | `of`, `smufl`, `shape`, `filled`, `bracketed`, `color`, `size` |
| `ornament_accidental` | R | `of`, `mark`, `auxiliary`, `bracketed`, `smufl`, `placement`, `color`, `size` |
| `ossia` | R | `of`, `side`, `print_clef`, `print_key`, `barline_link`, `enclosure`, `color`, `size`, `font` |
| `other_articulation` | R | `of`, `entry`, `order`, `bracketed`, `enclosure`, `placement`, `color`, `size`, `font` |
| `page_text` | R | `of`, `page`, `area`, `valign`, `enclosure`, `alignment`, `language`, `color`, `size`, `font` |
| `part` | R | `of`, `stem_policy`, `beam_policy`, `harmony_style`, `tuplet_bracket_shape`, `pedal_style`, `pedal_print_release`, `multi_rest` |
| `part_group` | R | `parts`, `symbol`, `join_barlines` |
| `part_label` | R | `of`, `label`, `enclosure`, `alignment`, `language`, `color`, `size`, `font` |
| `pedal` | R | `of`, `enclosure`, `placement`, `style`, `print_release`, `color`, `size`, `font` |
| `position` | R | `of`, `pitch` |
| `repeat` | R | `of`, `end`, `print_start`, `repeat_wings`, `color`, `size` |
| `rest` | R | `of`, `bracketed`, `color`, `size` |
| `route_sign` | R | `of`, `alignment`, `smufl`, `enclosure`, `language`, `placement`, `color`, `size`, `font` |
| `shared_stem` | R | `items`, `direction`, `color`, `size` |
| `span` | R | `of`, `spread`, `enclosure`, `language`, `unbroken`, `placement`, `color`, `size`, `font`, `line_type`, `dash_length`, `space_length`, `segments` |
| `span_end` | R | `of`, `end`, `color`, `size`, `line_end` |
| `staff` | R | `of`, `color`, `size` |
| `stem` | R | `of`, `direction`, `color`, `size` |
| `tie` | R | `of`, `to`, `placement`, `print_start`, `color`, `size`, `line_type`, `dash_length`, `space_length`, `segments` |
| `time_form` | R | `of`, `scope`, `form`, `alignment`, `language`, `color`, `size`, `font` |
| `time_form.form` objects | R | `interchangeable`; `symbol`; `text` (one key each) |
| `tuplet` | R | `of`, `depth`, `enclosure`, `number`, `text`, `print_bracket`, `bracket_shape`, `placement`, `color`, `size`, `font` |
