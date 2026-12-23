# MuJSON: how a score looks

Format version 0, a draft ([core, Section 4.1](core.md#41-top-level-fields)). Derivation rule set `standard/1`.

This document defines the object `appearance`, in which a file records the author's choices about the page, and the rules that give everything else a program needs to draw the score: written pitches, keys and clefs in force, stems, beams, accidentals, sides and stacking. It continues [core.md](core.md). Nothing here changes which notes sound, when, in which order or with which words.

## Contents

- [1. Overview](#1-overview)
  - [1.1 What is written and what is derived](#11-what-is-written-and-what-is-derived)
  - [1.2 Rows and addresses](#12-rows-and-addresses)
  - [1.3 Precedence](#13-precedence)
- [2. Styles](#2-styles)
  - [2.1 Style groups](#21-style-groups)
  - [2.2 Other shared fields](#22-other-shared-fields)
  - [2.3 Texts](#23-texts)
  - [2.4 Glyph variants](#24-glyph-variants)
- [3. Tables](#3-tables)
  - [3.1 The tables of `appearance`](#31-the-tables-of-appearance)
  - [3.2 Staff portions and carriers](#32-staff-portions-and-carriers)
  - [3.3 Notehead shapes](#33-notehead-shapes)
  - [3.4 Barlines, repeats and endings](#34-barlines-repeats-and-endings)
  - [3.5 Part groups](#35-part-groups)
  - [3.6 Shared stems](#36-shared-stems)
- [4. Policies](#4-policies)
  - [4.1 Choices for the whole score](#41-choices-for-the-whole-score)
  - [4.2 Multi-measure rests](#42-multi-measure-rests)
  - [4.3 Pedals](#43-pedals)
  - [4.4 Chord symbols](#44-chord-symbols)
- [5. Staves, clefs and keys](#5-staves-clefs-and-keys)
  - [5.1 Printing clefs, keys and labels](#51-printing-clefs-keys-and-labels)
  - [5.2 Percussion staves](#52-percussion-staves)
  - [5.3 Written pitch and written keys](#53-written-pitch-and-written-keys)
- [6. Signs and spans](#6-signs-and-spans)
  - [6.1 Stacking](#61-stacking)
  - [6.2 Printed staves and sides](#62-printed-staves-and-sides)
  - [6.3 Spans](#63-spans)
  - [6.4 Print segments](#64-print-segments)
  - [6.5 Ossias](#65-ossias)
  - [6.6 Dynamic signs](#66-dynamic-signs)
- [7. Beat groups](#7-beat-groups)
- [8. Presentation rules](#8-presentation-rules)
  - [8.1 How the rules are evaluated](#81-how-the-rules-are-evaluated)
  - [8.2 The rules](#82-the-rules)
  - [8.3 Accidentals](#83-accidentals)
  - [8.4 Beams](#84-beams)
  - [8.5 Voices and stems](#85-voices-and-stems)
  - [8.6 Partial beams](#86-partial-beams)

---

## 1. Overview

### 1.1 What is written and what is derived

A file writes only the author's choices. For example, this makes one stem point up; all other stems follow rule `stem_direction`:

```json
"appearance": {"stem": [{"of": "n1", "direction": "up"}]}
```

A field that changes what sounds or how the score is read is in `music` or `lyrics`. A field that changes only which symbols are printed, their direction or their position is in `appearance`.

A program that draws a score MUST implement the rules of this document and all content rules of [core, Section 14.2](core.md#142-the-content-rules). Values known only downstream, in layout, are not derived and not stored: line and page breaks, courtesy signs at the start of a system, the shape of slurs and ties across line breaks, beam slopes, curvature, spacing, the style of whole-measure rests. The score layer provides at most a field to override them. For a value that follows from the score there is no state "left to the renderer". What is printed in the end (tuplet numbers, measure numbers, key signatures, route texts, the slot of a lyric line) is computed by the program that draws.

A file whose rule set is `unspecified` leaves the relative defaults of this document to the program ([core, Section 4.2](core.md#42-derivation-rule-sets)).

### 1.2 Rows and addresses

`appearance` is an object of fixed tables. Its keys are the singular names of graphic parts or properties. `global` is an object ([Section 4.1](#41-choices-for-the-whole-score)); every other value is an array of rows.

- Every row begins with `of`, the address of the object it styles: an existing name of the type the table requires, or a global cut where the table says so. Rows of `shared_stem` are addressed by `items`, and rows of `part_group` by `parts`. A row has no name of its own.
- A component of an object is addressed by additional keys declared in the table, its *sub-keys* (for example `entry`, `line`, `mark`).
- There MUST NOT be two rows for one complete address (`of` together with its sub-keys), nor two rows that modify the same property of the same object.
- The choices and the styles of one graphic part are in the same row. A switch modifies only its own part of the graphic.
- A row for a whole chord addresses it by its representative head ([core, Section 7.3](core.md#73-chords)), except `stem`, `beam` and `hook` rows, which address the carrier of a staff portion ([Section 3.2](#32-staff-portions-and-carriers)).
- The tables of [Section 3.1](#31-the-tables-of-appearance) list all fields; any other field MUST be refused.
- **Address-only rows.** A row as written MUST contain at least one field besides its address; a row with only its address MUST be refused. `shared_stem`, `part_group`, `position` and `display_staff` are exempt, because their address fields are their content. A row that keeps only its address after explicit fixed defaults are left out is valid.

### 1.3 Precedence

Where a property can be set on several levels, the first of these that is written counts: the row of the object, the row of its part, `appearance.global`, the default. A value written on a higher level and an equal default mean the same. A higher level is never inferred from a lower one. An explicit value equal to the inherited one is a choice of the author, like every written relative default ([core, Section 3.2](core.md#32-values-that-are-left-out)).

---

## 2. Styles

### 2.1 Style groups

Each table states which categories of graphics it draws. Its rows accept the style group of each category, beside the fields of the table. Graphics whose stroke is fixed by their kind or by a field of their own accept only the generic group and the text group of text they print.

| Category | Fields |
| --- | --- |
| any graphic | `color`: `#RRGGBB` or `#AARRGGBB`. A fully transparent alpha `00` MUST be refused. `size`: `full`, `cue`, `grace_cue` or `large`: 100 %, 70 %, 50 % and 125 % of the graphic's base size. Omitted, the object's usual colour and size. |
| text (numbers, labels, printed strings, and musical glyphs inside a line of text) | The fields of any graphic, and `font` and `enclosure`. `font` is <!-- shape: Font -->`{style?, weight?, size?}`: `style` is `normal` or `italic`; `weight` is `normal` or `bold`; `size` is `xx_small`, `x_small`, `small`, `medium`, `large`, `x_large` or `xx_large`. Each is a relative default, inherited separately, and at last `normal`, `normal` and `medium`. The final size of a text is that of `font.size` multiplied by the ratio of `size`. Emphasis in the text overrides the matching field. `enclosure`, fixed default `none`: below. `time_form` does not admit `enclosure`. |
| line with a choosable stroke | The fields of any graphic, and `line_type`: `solid`, `dashed`, `dotted` or `wavy`; `dash_length` and `space_length`: non-negative `Q`, the lengths of the dashes and of the gaps. Without a value, the convention of that kind of line applies (a relative default), and unset lengths take the layout default. |

A *symbol*, for example an articulation, a fermata or the slashes of a tremolo, uses the fields of any graphic, and so does a *fixed line*.

**Enclosures.** `rectangle`, `square`, `oval` (an ellipse), `circle`, `bracket` (a rectangle without its bottom side), `inverted_bracket` (a rectangle without its top side), `triangle`, `diamond` (a rhombus), `pentagon`, `hexagon`, `heptagon`, `octagon`, `nonagon`, `decagon`, and `none`.

### 2.2 Other shared fields

- `placement` is `above` or `below`.
- `bracketed` is `round` or `square`: the printed object stands in a pair of round or square brackets. Omitted, no brackets. It records only the printed shape; a reader understands its meaning by convention. The brackets of a note are in the `notehead` row of the enclosed head, those of a rest in its `rest` row, of a fingering entry in its own `fingering` row, of a whole figured bass in its `direction` row, and of a single figure in its `bass_figure` row.
- `alignment` is the horizontal alignment: `left`, `center` or `right`. Route texts at the end of a measure (the printed texts of jumps and targets, such as D.C., Fine or a Coda sign) are right-aligned by default and end at the barline; other texts are left-aligned at their cut.
- `language` is the language of the text, a BCP 47 tag, used for font selection and hyphenation. The language of lyrics is that of their line.
- `smufl` selects a synonym of the default glyph ([Section 2.4](#24-glyph-variants)).

### 2.3 Texts

The texts in `appearance` use the syntax of [core, Section 3.10](core.md#310-printed-text):

| Field | Syntax | Empty | `${auto}` |
| --- | --- | --- | --- |
| `appearance.tuplet.text` | printed text | No number is printed; the ratio and the bracket rule remain. | allowed |
| `appearance.time_form.form.text` | printed text, 1 to 64 characters (Unicode scalar values) in its canonical spelling | refused | refused |
| `appearance.time_form.form.symbol` | plain string, 1 to 64 characters (Unicode scalar values) | refused | — |

Font, size, colour, alignment and enclosure of every text are set in `appearance`; emphasis inside the text is applied on top.

### 2.4 Glyph variants

`smufl` MAY only select a synonym of the row's default glyph; a glyph that is not admitted MUST be refused. The kind, reading, meaning, presence and position of the symbol stay the same. The default glyph MAY be written explicitly. Variants that differ only in size are expressed with `size`. The variants follow the SMuFL name table of this specification and Bravura 1.482.

| Table | Admitted glyphs |
| --- | --- |
| `accidental`, `ornament_accidental` | By the displayed alteration from −2 to +2 (for `ornament_accidental`, the auxiliary accidental the ornament prints): `accidentalDoubleFlat`, `accidentalFlat`, `accidentalNatural`, `accidentalSharp`, `accidentalDoubleSharp`. A double flat also admits `accidentalDoubleFlatJoinedStems`, a double sharp `accidentalSharpSharp`. An `accidental` row with `with_natural: true` MUST NOT write `smufl`. |
| `notehead` | By shape, written value and fill (`filled` of the row, else rule `notehead_filled`). `normal`: breve unfilled `noteheadDoubleWhole` (also `noteheadDoubleWholeAlt`, `noteheadDoubleWholeSquare`); whole unfilled `noteheadWhole`; whole filled `noteheadWholeFilled`; any other filled value `noteheadBlack`; long or maxima unfilled none; any other unfilled value `noteheadHalf`. `diamond`: breve unfilled `noteheadDiamondDoubleWhole`, whole unfilled `noteheadDiamondWhole`, half unfilled `noteheadDiamondHalf`, any filled value `noteheadDiamondBlack`, each also with its `Old` variant; other unfilled diamonds none. Every other shape: none. A head without a default glyph MUST NOT write `smufl`. |
| `clef` | By the clef row the appearance row addresses. Family: `treble`, `french_violin` → `gClef`; `bass`, `baritone_f`, `sub_bass` → `fClef`; `alto`, `tenor`, `soprano`, `mezzo_soprano`, `baritone_c` → `cClef`; `percussion` → `unpitchedPercussionClef1`. Octave suffix: 0 none, −1 `8vb`, and for G and F clefs +1 `8va`, −2 `15mb`, +2 `15ma` (for example `gClef8vb`, `fClef15ma`). A C clef with another octave has no default glyph and MUST NOT write `smufl`. Synonyms: `cClef` also admits `cClefFrench`, `cClefFrench20C` and `cClefSquare`; `fClef` admits `fClefFrench` and `fClef19thCentury`; `gClef8vb` admits `gClef8vbFrench` and `gClef8vbOld`; `unpitchedPercussionClef1` admits `unpitchedPercussionClef1Alt` and `unpitchedPercussionClef2`. |
| `mark` | By kind and side (*S* is `Above` or `Below`: the row's `placement`, else the derived side of rule `mark_placement`). `accent` `articAccentS` (also `articAccentSRossini`); `staccato` `articStaccatoS`; `tenuto` `articTenutoS`; `staccatissimo` `articStaccatissimoWedgeS` (also `articStaccatissimoStrokeS`); `detached_legato` `articTenutoStaccatoS`; `spiccato` `articStaccatissimoS`; `stress` `articStressS`; `unstress` `articUnstressS`; `soft_accent` `articSoftAccentS`; `strong_accent` `articMarcatoAbove`; `strong_accent_down` `articMarcatoBelow`; `breath_mark` `breathMarkComma` (also `breathMarkTick`, `breathMarkUpbow`, `breathMarkSalzedo`); `caesura` `caesura` (also `caesuraCurved`, `caesuraShort`, `caesuraSingleStroke`, `caesuraThick`); `up_bow` `stringsUpBow`; `down_bow` `stringsDownBow`; `open_string` `brassMuteOpen`; `snap_pizzicato` `pluckedSnapPizzicatoS` (also `pluckedSnapPizzicatoSGerman`); `thumb_position` `stringsThumbPosition`; `stopped` `brassMuteClosed`; `harmonic` `stringsHarmonic`; `trill` `ornamentTrill`; `mordent` `ornamentMordent`; `inverted_mordent` `ornamentShortTrill`; `turn`, `delayed_turn` `ornamentTurn`; `inverted_turn`, `delayed_inverted_turn` `ornamentTurnInverted`; `vertical_turn` `ornamentTurnUp`; `inverted_vertical_turn` `ornamentTurnUpS`; `schleifer` `ornamentSchleifer`; `haydn` `ornamentHaydn`; `accidental_mark` the accidental glyph of its `accidental` (as for `accidental`); `fermata` `fermataS`, `fermataShortS`, `fermataVeryShortS`, `fermataLongS` or `fermataVeryLongS` by its `shape` (short and long also admit `fermataShortHenzeS`, `fermataLongHenzeS`). Every other kind has no default glyph and MUST NOT write `smufl`. |
| `route_sign` | A single determinable route sign, by kind: `segno`, `segnoJapanese`, `segnoSerpent1`, `segnoSerpent2`, or `coda`, `codaJapanese`, `codaSquare`. A row whose text has no glyph has nothing to override. |

---

## 3. Tables

### 3.1 The tables of `appearance`

*Draws* gives the categories of [Section 2.1](#21-style-groups). *Fixed default* lists the fixed defaults of a table. The `enclosure` of the style groups, `none` in every table, is not repeated, and two that hold only under a condition stand in the last column (`beam.depth`, the `placement` of a fermata). Required are the fields of the address (only `scope` may be omitted, for the whole score), `symbol`, `pitch`, and the `staff` of `display_staff`. In the last column, *relative* marks a relative default supplied by the named rule ([Section 8](#8-presentation-rules)). Every other field is absent if omitted.

A row may style something that is not printed: the stem of a whole note, a beam or hook that is not drawn, the number of a tuplet with an empty `text`. Such a row is valid and is kept. A program that draws MAY report it.

<!-- rows: Appearance -->

| Table | Draws | Fields | Fixed default | Target, admission and other defaults |
| --- | --- | --- | --- | --- |
| `stem` | fixed line | `of`, `direction` | — | `of` names the carrier of a staff portion ([Section 3.2](#32-staff-portions-and-carriers)); graces are allowed. `direction`: `up`, `down` or `none`; relative (`stem_direction`). `up` or `down` on a rest or on a value without a stem (whole note and longer) MUST be refused; a grace MUST NOT have `none`. An item in a `shared_stem` MUST NOT have a `stem` row. Two stems on one head are written as two voices. |
| `shared_stem` | fixed line | `items`, `direction` | — | `items` names exactly two items that share one stem, each by its representative head. `direction`: `up` or `down`; relative (`shared_stem.direction`). [Section 3.6](#36-shared-stems). |
| `part_group` | — | `parts`, `symbol`, `join_barlines` | `join_barlines`: `false` | A group of staves across parts. [Section 3.5](#35-part-groups). |
| `beam` | symbol (beam block) | `of`, `depth` | — | `of` names the carrier of a staff portion ([Section 3.2](#32-staff-portions-and-carriers)) of an item that can be beamed. `depth`: relative (`beam_grouping`), a non-negative integer from 0 to 8: the number of levels joining this portion to the previous eligible item (0 breaks). It MUST NOT exceed the capacity of either of the two portions it joins: the written flag count, or for a rest (not a whole-measure rest) the capacity of [Section 8.4](#84-beams). A grace with a `depth` above 0 is joined to the item directly before it in the same list; 0 is accepted also on a grace without flags. Default groups follow written values, beat groups, range and cross-staff facts; they never cross a measure, but a valid explicit join MAY. The first item of a grace list has no previous item: `depth: 0` there is a fixed default, and a value above 0 MUST be refused. |
| `hook` | symbol (beam block) | `of`, `level`, `side` | — | `of` names the carrier of a staff portion ([Section 3.2](#32-staff-portions-and-carriers)). `level` is required: an integer from 2 to 8, at most the item's written flag count, with or without a `side`. `side`: `left` or `right`; relative (`beam_hooks`). With a side given, the level MUST be an isolated level of a beamed portion (above its joins on both sides) and the portion MUST have a beam neighbour on that side. A hook on a rest does not raise the capacity of the rest ([Section 8.4](#84-beams)). |
| `accidental` | symbol | `of`, `courtesy`, `bracketed`, `position`, `with_natural`, `smufl` | `courtesy`: `false`, `position`: `before`, `with_natural`: `false` | `of` names a pitched head. `courtesy` adds a courtesy print; a required accidental is always printed. `position`: `before` or `above`. `with_natural` only for a sharp or a flat. `smufl` selects only synonymous glyphs. |
| `notehead` | symbol | `of`, `smufl`, `shape`, `filled`, `bracketed` | `shape`: `normal` | `of` names a head of a note or chord, also a cue head. The written pitch follows from the concert pitch and the transposition. `shape`: [Section 3.3](#33-notehead-shapes). `filled`: relative (`notehead_filled`). |
| `position` | — | `of`, `pitch` | — | `of` names a rest or an unpitched note. `pitch` is a natural written step and octave. For an unpitched note it is relative (`unpitched_staff_position`, [Section 5.2](#52-percussion-staves)). The default position of a rest is left to layout. |
| `rest` | symbol | `of`, `bracketed` | — | `of` names a rest. |
| `dot` | symbol | `of`, `placement` | — | `of` names a head or a rest. `placement`: relative (`dot_placement`); it concerns only the dots of this head or rest. |
| `event` | symbol | `of` | — | `of` names a note (including a grace) or a rest. `color` and `size` apply to the whole rest, or to the note's head, stem, flag, its beam segments, its dots and its accidental. The colour and the size are each taken from the first that exists of: the component's row, the `event` row of the event the component belongs to, the usual value. The usual size is `full` for ordinary notes and rests and `cue` for silent cue notes and graces. Heads, accidentals and dots take their own head; the stem, flag, beam segments and partial beams of a chord take the carrier of their staff portion ([Section 3.2](#32-staff-portions-and-carriers)). For two items with a shared stem, even if both are chords, the shared stem and flag take `shared_stem` first, then the representative head of the voice declared first. The strokes of a tremolo belong to the tremolo span and do not inherit the style of its notes. |
| `tuplet` | text, fixed line | `of`, `depth`, `number`, `text`, `print_bracket`, `bracket_shape`, `placement` | `number`: `actual` | `of` names the first retained note or the representative head of the first retained chord of the level; `depth` is required, counted from the outside in (1 to 4). `number`: `actual` or `ratio`, the first number of the ratio as written, or the whole ratio. `6:4` prints `6`, whatever the number of items. `text` is printed instead; its default is that number ([Section 2.3](#23-texts)). `print_bracket`: boolean, relative (`tuplet_bracket`). `bracket_shape`: relative (`tuplet_bracket_shape`). `placement`: relative (`tuplet_placement`). |
| `direction` | text | `of`, `order`, `alignment`, `bracketed`, `language`, `placement` | — | `of` names a direction. `placement`: relative (`direction_placement`). `order`: a stacking pin ([Section 6.1](#61-stacking)). The text printed with a dynamic or tempo uses this row too. The harmony style of a single chord symbol is written only in `appearance.harmony_style`. |
| `display_staff` | — | `of`, `staff` | — | `of` names a dynamic, tempo, rehearsal mark, route target, jump, hairpin, position line or pedal; no other record MAY have this row (records whose staff is given by their content, such as octave lines, texts, chord symbols and figured bass, and note-anchored spans). The staff is relative (`direction_display_staff`, [Section 6.2](#62-printed-staves-and-sides)). |
| `mark` | symbol; a string number also prints text | `of`, `mark`, `order`, `bracketed`, `smufl`, `with_natural`, `placement` | `with_natural`: `false` | `of` names a head, a representative head or a barline; `mark` names the kind. The side of a fermata is a choice. Only `fermata` MAY have two rows, one per side, each with an explicit `placement`. The `placement` of a fermata row is required when the mark has two rows; otherwise its fixed default is `above`. `with_natural` is only for an `accidental_mark`, as in `accidental`. The side of any other mark is relative (`mark_placement`). The style of an `accidental_mark` is set here too. `order`: [Section 6.1](#61-stacking). |
| `other_articulation` | text | `of`, `entry`, `order`, `bracketed`, `placement` | — | `of` names a head or representative head; `entry` is the written number (from 1) of one of its custom articulation texts. The default side is given by `mark_placement`. |
| `fingering` | text | `of`, `entry`, `bracketed`, `placement` | `placement`: `above` | `of` names a head with a fingering; `entry` is an existing entry number (from 1), in the order of the space-separated entries. |
| `ornament_accidental` | symbol | `of`, `mark`, `auxiliary`, `bracketed`, `smufl`, `placement` | — | `of` names a head with that ornament. `mark` is required, `auxiliary` (`upper` or `lower`) is required; the ornament MUST actually print that auxiliary accidental. By default the auxiliary accidental follows the side of its ornament. |
| `lyric` | text | `of`, `line`, `bracketed`, `alignment`, `placement` | `placement`: `below` | `of` names a head with a syllable; `line` is an existing line number (from 1) of the part's lyrics. The language is written only on the lyric line. |
| `time_form` | text | `of`, `scope`, `form`, `alignment`, `language` | — | `of` names a measure; it MUST write `time`. A row without `scope` applies to all parts; a row whose `scope` is a part applies to that part only and takes precedence, like the other levels of appearance: the fields a part row does not write, including `form`, are taken from the score row. One measure MAY have one score row and one row per part. `form`: `fraction`, `common`, `cut`, `single_number`, `note`, `dotted_note` or `none`, or an object with one key: <!-- shape: Interchangeable -->`{interchangeable}` (another time signature of the same length, [core, Section 6.2](core.md#62-time-signatures)), <!-- shape: TimeSymbol -->`{symbol}` (a free symbol) or <!-- shape: TimeText -->`{text}` (a free printed text); the last two are described in [Section 2.3](#23-texts). `form` is relative (`time_form`). A metered time signature accepts `fraction` and `none`; `common` and `cut` only for a single term with a single numerator; `single_number`, `note` and `dotted_note` only for a single term (an additive numerator such as `3+2/8` is one term); and `interchangeable` when its string is a time signature of the same nominal length that is not the same meter. Free time accepts `none`, `symbol` and `text`. |
| `clef` | symbol | `of`, `staff`, `smufl` | — | `of` is the position of a clef row in `context`: the bare measure name for the opening clef, `m1@0` for the clef after the barline, or the cut inside the measure. |
| `key` | symbol | `of`, `scope` | — | `of` is the position of a key row in `context`, and `scope` that of the row; omitted, it addresses the whole-score key signature. Transposition rows have no appearance row. |
| `barline` | fixed line | `of` | — | `of` names a declared barline. The style of a barline at a measure boundary is also addressed through its barline record. |
| `span` | line with a choosable stroke and text, by kind | `of`, `spread`, `language`, `unbroken`, `placement`, `segments` | — | `of` names a span. `spread` is only for a `line` with `text`: a list of at least two strings, for example `["*cre", "scen", "do*"]`. The pieces joined and read as one printed text MUST be the text. Each piece MUST have visible content; white space between two pieces belongs to the earlier one. A cut MUST NOT fall inside an escape, `$$`, `${…}`, or the asterisks that close or that open a run of emphasis, but it may stand between the closing and the opening ones; emphasis continues across pieces. The pieces are spread evenly from the start to the end of the line, with the line drawn between them in its stroke, also across system breaks; a piece is not split. Position lines, slurs, hairpins, glissandos, slides, hammer-ons and pull-offs take the line group. The stroke of a position line is `solid` when omitted (a relative default). The side of curves is given by `slur_placement`, of other spans by `direction_placement`. `unbroken` of an arpeggio means it is drawn as one stroke across staves; relative (`arpeggio_unbroken`). Arpeggio and non-arpeggiate brackets are always printed left of the heads; the slashes of a measured tremolo are placed by the stem; these three kinds have no `placement`. |
| `pedal` | text, fixed line | `of`, `placement`, `style`, `print_release` | `placement`: `below` | `of` names a pedal. The text group (`font`, `enclosure`) is admitted only for a soft pedal whose effective style is not `bracket`. `style`: `sign`, `bracket` or `sign_bracket`; `print_release`: boolean. Both are relative (`pedal_style`, `pedal_print_release`). Printing: [Section 4.3](#43-pedals). |
| `span_end` | symbol | `of`, `end`, `line_end` | `line_end`: `none` | `of` names a position line or a pedal; `end` is `start` or `end`. `line_end`, only for a position line: `up`, `down`, `both`, `arrow` or `none`. |
| `tie` | line | `of`, `to`, `placement`, `print_start`, `segments` | — | `of` and `to` name the start and end heads of the tie. `placement` and the boolean `print_start` are relative (`tie_placement`, `tie_start_visible`). |
| `cross_staff_beam` | symbol (beam block) | `of`, `placement` | `placement`: `above` | `of` names the carrier of the first staff portion of a cross-staff group (its representative head, since the items of a cross-staff group lie on one staff each). |
| `part` | — | `of`, `stem_policy`, `beam_policy`, `harmony_style`, `tuplet_bracket_shape`, `pedal_style`, `pedal_print_release`, `multi_rest` | — | `of` names a part. The other fields are those of [Section 4.1](#41-choices-for-the-whole-score), for this part. |
| `staff` | fixed line | `of` | — | `of` names a staff. |
| `part_label` | text | `of`, `label`, `alignment`, `language` | — | `of` names a part; `label` (`name` or `abbreviation`) is required; each of the two has at most one row. |
| `page_text` | text | `of`, `page`, `area`, `valign`, `alignment`, `language` | `page`: `1`, `valign`: `middle` | `of` names a page text. `page`: from 1. `area`: `head` or `foot`, relative (`page_text_area`). `valign`: `top`, `middle` or `bottom`. `alignment`: relative (`page_text_alignment`). |
| `harmony_style` | — | `of`, `major_seventh`, `minor`, `diminished`, `half_diminished`, `augmented`, `note_names` | — | `of` names a chord symbol. [Section 4.4](#44-chord-symbols). |
| `bass_figure` | text | `of`, `figure`, `bracketed`, `language`, `placement` | — | `of` names a figured bass; `figure` is required, an existing entry number from 1. The default side of a figure follows its figured bass (`direction_placement`). |
| `repeat` | fixed line | `of`, `end`, `print_start`, `repeat_wings` | `repeat_wings`: `none` | `of` names the first measure and `end` the last measure of a repeat. `print_start`: boolean, relative (`repeat_print_start`). `repeat_wings`: `none`, `straight`, `curved`, `double_straight` or `double_curved`. |
| `ending` | text, fixed line | `of`, `print_bracket`, `print_label`, `alignment`, `language`, `placement`, `line_end` | `print_bracket`: `true`, `print_label`: `true`, `placement`: `above` | `of` names the first measure of an ending. When the endings of several repeats begin there, the row applies to each of them. The two print booleans MUST NOT both be `false`. `line_end`: relative (`ending_line_end`). The label itself is in `routes.repeat.endings`. |
| `route_sign` | text (including music-font signs) | `of`, `alignment`, `smufl`, `language`, `placement` | `placement`: `above` | `of` names a target or jump that prints text or a sign. The printed staff is given by `direction_display_staff`. |
| `ossia` | fixed line, text | `of`, `side`, `print_clef`, `print_key`, `barline_link` | `side`: `above`, `print_clef`: `true`, `print_key`: `true`, `barline_link`: `none`, `size`: `cue` | `of` names an ossia group. [Section 6.5](#65-ossias). |
| `global` | — | the fields of [Section 4.1](#41-choices-for-the-whole-score) | — | The choices for the whole score, an object. |

### 3.2 Staff portions and carriers

The heads of a measured or grace item on one written staff form a **staff portion**; an item whose heads are all on one staff has one portion. The **carrier** of a portion is its head with the lowest spelling, the first written among equal ones (as for the representative head, [core, Section 7.3](core.md#73-chords)); for the portion that contains the item's representative head, the carrier is the representative head. Each portion has its own stem, beam joins and hooks: `stem`, `beam` and `hook` rows address a portion by its carrier, and a row that names another head MUST be refused. The derived values of `stem_direction`, `beam_grouping` and `beam_hooks` are likewise given at the carrier. Across the portions of one item, stems are independent, but the beam is one: the `depth` choices of the `beam` rows of one item's portions MUST be equal, and so MUST the `side` choices of the `hook` rows of one level; a disagreement MUST be refused.

### 3.3 Notehead shapes

`notehead.shape` is one of `slash`, `triangle`, `diamond`, `square`, `cross`, `x`, `circle_x`, `inverted_triangle`, `arrow_down`, `arrow_up`, `circled`, `slashed`, `back_slashed`, `normal`, `cluster`, `circle_dot`, `left_triangle`, `rectangle`, `do`, `re`, `mi`, `fa`, `fa_up`, `so`, `la`, `ti`.

### 3.4 Barlines, repeats and endings

- A measure with an interior barline that applies to a printed staff is printed on its own, not in a multi-measure rest. Default beams break at the interior barlines of their staff, and accidentals are reset there.
- A repeat at the beginning of the piece prints no start sign by default. Every other repeat prints it, also one that directly follows another repeat or its last ending (rule `repeat_print_start`). Whether a repeat prints its start sign is not part of the play order.
- A left barline (`at: "0"`) is printed at the start of the measure on the new system when a system break comes before it.
- To hide the bracket or the label of an ending, use `print_bracket` or `print_label` of `ending`.

### 3.5 Part groups

Each `part_group` row is one group:

- `parts` lists at least two adjacent parts in written order.
- `symbol`, required, is `bracket`, `brace` or `square` (a thin square bracket; MusicXML `square`, MEI `bracketsq`).
- With `join_barlines: true` the barlines run through all staves of the group.

Nesting follows from containment; no level is written. Two groups MUST be disjoint or one MUST contain the other; crossing groups and two rows with the same parts MUST be refused. Without a row no group symbol is drawn. The brace of a part with several staves follows from the part and is not written. The outermost group is drawn next to the staves, inner groups further to the left. When a group joins barlines, the barlines of all levels inside it are joined.

Group names are not part of the format. Rows with unknown parts, or with parts that are not adjacent or out of order, MUST be refused, located at the row.

### 3.6 Shared stems

The two items of a shared stem MUST be stemmed notes or chords of the main sequence, on the same physical printed staff (an ossia item printed on its host with `side: "same_staff"` is on the host), at the same attack, in different voices. All heads of both items MUST be on that staff, and neither item may be beamed. A shared stem occupies the stem address of each item, so another row for the same stem is refused by the rule of unique appearance addresses. Both items keep their own durations, voices and per-head appearance. The side of dots, and of marks whose side follows the stem, follows the direction of the shared stem (`dot_placement`, `mark_placement`).

---

## 4. Policies

### 4.1 Choices for the whole score

<!-- fields: GlobalStyle -->

| Field of `global` | Values | Presence and meaning |
| --- | --- | --- |
| `stem_policy` | `standard`, `force_up`, `force_down` | Fixed default `standard` (rule `stem_direction`). |
| `beam_policy` | `standard`, `none` | Fixed default `standard`. `none` switches off the default beams of main notes and graces and keeps explicit beam joins. |
| `harmony_style` | object | [Section 4.4](#44-chord-symbols) |
| `tuplet_bracket_shape` | `straight`, `curved` | Fixed default `straight`. |
| `pedal_style` | `sign`, `bracket`, `sign_bracket` | Fixed default `sign` ([Section 4.3](#43-pedals)). |
| `pedal_print_release` | boolean | Fixed default `true` ([Section 4.3](#43-pedals)). |
| `multi_rest` | `separate`, `condense` | Fixed default `separate` ([Section 4.2](#42-multi-measure-rests)). |

A row of `appearance.part` MAY write the same fields for one part. There they are relative defaults, inherited from `global` ([Section 1.3](#13-precedence)).

### 4.2 Multi-measure rests

With `multi_rest: "condense"`, consecutive empty measures are printed as one rest. Which measures form a group is always derived when printing and never stored.

For the printed parts (all parts in a full score, each of which MUST allow it), a measure is **eligible** when: its actual length equals the nominal length of its meter; every voice of the printed parts that has items in it has exactly one item, a rest without marks and graces that fills the measure (a `type: "measure"` rest or a rest of a regular value of that length), and these rests cover every printed staff (ossia staves printed beside their host count); no barline of any style, `regular` included, that applies to a printed part lies inside the measure; no applicable clef, key, transposition or label row that writes `at` (any `at`, also a context row at `"0"` after the barline); no rehearsal mark, tempo or applicable text direction that writes `at`; and no applicable dynamic, chord symbol or figured bass. A row *applies* when it concerns a printed part: a clef, text direction, chord symbol or figured bass on one of its staves, a key, barline or dynamic without `scope` or whose `scope` names a printed part, one of its staves or a voice whose home staff is one of them; a transposition or label of a printed part; rehearsal marks and tempi always apply. A group is **broken before** a measure that writes `time`, that starts at a boundary of a written repeat or ending, at a jump or at a target (a repeat derived by rule `strophic_repeat` prints nothing and is no boundary), at a system break, that has an applicable clef, key, transposition or label row without `at` (at the opening), a rehearsal mark, tempo or applicable text direction without `at`, or an applicable barline at its start that has marks or a style other than `regular`; an opening clef also breaks before the previous measure, and such a barline at a measure end breaks before the next measure. A group is a maximal run of at least two consecutive eligible measures, each after the first not broken before; the measure before which a group is broken MAY begin the next group. A caller changes the printing only through explicit policy choices in the file. A group is also limited by system and page boundaries; each segment prints the number of measures it contains.

### 4.3 Pedals

The damper pedal uses `keyboardPedalPed`, the sostenuto pedal `keyboardPedalSost`; both release signs use `keyboardPedalUp`, an asterisk. The soft pedal prints *una corda* and *tre corde* in the text font.

| Style | Press | `print_release: true` | `print_release: false` |
| --- | --- | --- | --- |
| `sign` | pedal sign | release sign | nothing |
| `bracket` | start hook and line | end hook | line stops at the release |
| `sign_bracket` | pedal sign and line | end hook and release sign | line stops at the release |

`* Ped.`, `Ped. Ped.` and broken lines are each written as two pedals. Touching pedals keep their own printed staff, side, style and release choice. Only a pedal whose effective style (rule `pedal_style`) is `bracket` or `sign_bracket` MAY have `changes`; any other pedal with changes MUST be refused. A notch marks each change.

### 4.4 Chord symbols

A chord symbol without `text` is printed in a style with these fields. The style is taken field by field with the precedence of [Section 1.3](#13-precedence) (rule `harmony_style`).

<!-- fields: HarmonyPolicy GlobalHarmonyStyle -->

| Field | Fixed default | Other value |
| --- | --- | --- |
| `major_seventh` | `maj7` | `triangle` |
| `minor` | `m` | `minus` |
| `diminished` | `dim` | `circle` |
| `half_diminished` | `m7b5` | `slashed_circle` |
| `augmented` | `aug` | `plus` |
| `note_names` | `letters` | `solfege` |

These are the fixed defaults of `global.harmony_style`. In the rows of a part or a chord symbol the fields are relative defaults.

The score style is not checked against particular chords; a chord row's fields MUST apply to its chord. With *q* the canonical quality suffix: `major_seventh` applies when *q* contains `maj` or `Maj`; `minor` when *q* starts with `m` but not with `maj` and the chord is not half-diminished; `diminished` when *q* starts with `dim`; `half_diminished` to the half-diminished chord (`m7b5`); `augmented` when *q* starts with `aug`; `note_names` to every chord. No field applies to `N.C.`.

**The printed text.** The text a style prints for a value is: the root, the quality, any modifications in canonical form ([canonical, Section 2.8](canonical.md#28-chord-symbols)) and, if there is a bass, `/` and the bass. Root and bass are the letter (or, with `note_names: "solfege"`, the solfège name) followed by its accidental, if any: `#`, `##`, `b` or `bb`. The quality is the canonical suffix changed by each applicable field that has its non-default value:

| Field and value | Change to the canonical suffix |
| --- | --- |
| `major_seventh: "triangle"` | every `maj` or `Maj` becomes `Δ` (U+0394): `Δ7`, `Δ9`, `Δ11`, `Δ13`, `mΔ7` |
| `minor: "minus"` | the leading `m` becomes `-`: `-`, `-7`, `-6`, `-9`, `-11`, `-13`, `-Maj7` |
| `diminished: "circle"` | the leading `dim` becomes `°` (U+00B0): `°`, `°7` |
| `half_diminished: "slashed_circle"` | the suffix becomes `ø7` (U+00F8, then `7`) |
| `augmented: "plus"` | the leading `aug` becomes `+`: `+`, `+7` |

`N.C.` prints `N.C.` under every style.

---

## 5. Staves, clefs and keys

### 5.1 Printing clefs, keys and labels

A system starts with, in order: the opening clef, the key signature, the time signature, then the clef after the barline. The key signature is placed according to the opening clef. Courtesy signs at the end of the previous system are produced by layout and drawn only when the opening clef, key signature or time signature changes.

- **Clefs.** An explicitly written clef row is printed as written. Each staff needs a usable clef before the first cut where it has notes; a program that needs the height of a note on a staff without a clef reports the missing clef. Both clef places MAY be used in the same measure, including the first.
- **Key signatures.** Key signatures of the score and of a part are projected onto each staff according to its clef. What is printed on a staff is its effective written key (rule `signature_in_force`), where it changes. A row therefore prints nothing of its own where narrower rows at the same cut override it on every staff it covers, or where `key_signature: "none"` is in force. There is no other way to hide a key signature.
- **Labels.** For each part, layout takes the latest label change at the first cut of a system; a change inside a system applies from the next system. Each page begins with the full name and later systems print the abbreviation. Before any change the part's name applies.

### 5.2 Percussion staves

The clef in force on a staff and the notes on it MUST agree: a pitched note or chord head MUST NOT stand on a staff whose clef in force is a percussion clef, and an unpitched note MUST NOT stand on a staff whose clef in force is a pitched clef. A staff without a clef in force is not checked.

- A key signature written directly for a staff with a percussion clef MUST be refused. Only a percussion clef excludes a key signature; the notes play no part in this.
- An unpitched note MUST NOT stand in a part whose transposition in force is other than `"+P1"`.
- An unpitched note is printed at the position of its instrument (rule `unpitched_staff_position`) or of `appearance.position`, which MUST lie from C2 to G6: within sixteen diatonic steps of E4, the bottom line of a five-line staff read in the treble clef.
- Every item of a cross-staff tuplet MUST stand on a staff whose clef in force is a pitched clef.

### 5.3 Written pitch and written keys

The written pitch of a head follows from its concert pitch and the transposition in force (rule `written_pitch`). It MUST be a valid spelling, with at most two sharps or two flats, and MUST have a MIDI number from 0 to 127: concert `B##4` under `"-A1"` would need a written B triple sharp and is refused.

Where a transposition other than `"+P1"` is in force with `key_signature: "derived"`, the concert key in force on each pitched staff of the part MUST be a traditional key (the sharps or flats of a fifths key, in order), and the written key derived from it MUST have at most 14 sharps or flats; otherwise the key or transposition row is refused.

A part without a key signature is written with a part-scoped `key: []` when it does not transpose, and with `key_signature: "none"` on its transposition row when it does. While that row is in force the written key is none and nothing is printed.

---

## 6. Signs and spans

### 6.1 Stacking

Marks and fingerings on one side of an item stack outward from the head. So do the directions at one cut that are printed on the same staff and side, outward from the staff. This is rule `stacking_order`.

**Marks.** The group on one side contains the marks on that side, of the chord and of its heads. The fingerings of one head on one side are printed in a row and count as one item; a change of finger is joined by a small arc. The default order, from nearest the head outward, is:

1. short articulations: `staccato`, `staccatissimo`, `tenuto`, `detached_legato`, `spiccato`;
2. accents: `accent`, `strong_accent`, `strong_accent_down`, `stress`, `unstress`, `soft_accent`;
3. technical marks: fingering first, then `up_bow`, `down_bow`, `open_string`, `snap_pizzicato`, `thumb_position`, `stopped`, `harmonic`, `string`. They stay close to their own head;
4. ornaments: `trill`, `turn`, `delayed_turn`, `inverted_turn`, `delayed_inverted_turn`, `vertical_turn`, `inverted_vertical_turn`, `shake`, `mordent`, `inverted_mordent`, `schleifer`, `haydn`, `accidental_mark`, `other_ornament`;
5. slides into and out of a note, breaths and other articulations: `scoop`, `plop`, `doit`, `falloff`, `breath_mark`, `caesura`, `other_articulation` (each of its texts takes its own slot);
6. `fermata`.

`let_ring` is an arc beside the head and takes no slot; in a list of marks it stands last. Its length is a layout constant.

**Directions.** From the staff outward: figured bass, dynamic, text, chord symbol, tempo, rehearsal mark. Rows of one kind follow the canonical row order ([canonical, Section 3](canonical.md#3-order-of-lists)), the first nearest the staff. Hairpins and other spans take no rank in the group. Position lines with the same written range stack in canonical row order, the first nearest the staff.

**Pins.** The field `order` of `appearance.mark`, `other_articulation` and `direction` pins an item to a rank in its group, counted from 1, nearest the head or staff. Pinned items take their ranks; the others fill the remaining ranks in the default order.

- A pin in a group of only one item, two pins on the same rank, and a rank beyond the number of items in the group MUST be refused, located at the `order`.
- A pin orders only its own side. A fermata on both sides has two `appearance.mark` rows with explicit `placement`; each MAY set the `order` on its side.
- A direction MAY have one `order`, for the whole direction, also when it is printed on several lines.
- Pins do not change the order in which directions take effect ([core, Section 9.1](core.md#91-rows)).

### 6.2 Printed staves and sides

- Directions, route signs, hairpins, pedals and position lines are printed on the staff given by rule `direction_display_staff`; `appearance.display_staff` sets another. It MAY name any ordinary staff. It MAY name an ossia staff only for a dynamic or hairpin scoped to a voice whose home staff is that ossia staff.
- The default side of directions and position lines is given by `direction_placement`, of octave lines by `octave_line_placement`, of marks by `mark_placement`, and of a `let_ring` arc by `tie_placement`.
- `breath_mark` and `caesura` on a rest are printed after the rest. The brackets of a metronome mark are a choice of appearance.
- The lyrics of all language groups are printed. Each line takes the lowest slot in which it does not collide with earlier overlapping lines, by the range it spans on the staff. An extender that ends at a route transition is printed to the barline.

### 6.3 Spans

- **Doubles.** Two rows of one table of `spans` that agree in every field, and in the rows of `appearance` that address them, are one span written twice and MUST be refused. Names do not count, nor whether a fixed default is written out. Rows that differ in anything else, be it the text, the scope, the side or the stroke, are two spans. A tie has no name, so two ties with the same ends are always a double.
- An octave line is printed on the staff it acts on. An octave line on an ossia staff printed on the same staff as its host is printed on the host, and the displacement concerns only the ossia's notes. The glyphs are `ottavaAlta`, `ottavaBassaVb`, `quindicesimaAlta`, `quindicesimaBassaMb`, `ventiduesimaAlta` and `ventiduesimaBassaMb`, in the order of `8va`, `8vb`, `15ma`, `15mb`, `22ma`, `22mb`. With an empty `text` the line and its end hook remain.
- The strokes of a two-note tremolo are printed between the two notes; the slashes of a single tremolo on the stem.
- A position line prints its text at its start and the line after it, for example `"*cresc.*"` with a dashed line. The stroke is set by `line_type` of its `span` row, the end hooks by `span_end`. To print the text in pieces along the line (`cre - - scen - - do`), use `spread`.
- A **position line at a single cut** marks only that cut. When `from` and `to` of a `line` are the same moment, they MUST be the same address, and the line MUST be named and have the effective stroke `wavy`. When `m2` directly follows `m1`, a line from `"m1@end"` to `"m2"` MUST therefore be refused, located at the line.
- A wavy position line printed on the same staff as a trill, starting at the attack of the trill's head and without text or end hooks, is the extension line of the trill: it follows the trill sign and is printed on the trill's side. Other wavy position lines are printed independently.

### 6.4 Print segments

`segments` says where a span is continued in print, for example at a line break. It does not change the ends of the span.

- Segments are written `appearance.span: [{of, segments: [{at}]}]`, and for ties `appearance.tie: [{of, to, segments: [{at}]}]`. A segment is <!-- shape: Segment -->`{at}`; it cannot be the target of another appearance row.
- They are admitted on ties, slurs, glissandos, slides, hammer-ons, pull-offs, voice-leading lines, hairpins and position lines, and on no other span.
- `at` is a global cut for hairpins and position lines, and a note point (a head name, or `n@end`) for ties and for the spans anchored on notes.
- Each segment cut MUST be distinct and lie strictly inside its span. When `from` comes before `to` in written position, the segment lies strictly between them in written position. Otherwise the span runs along the route, and some checked reading ([choices, Section 1.2](choices.md#12-combinations)) MUST contain a point of the segment strictly between the first point of `from` and the last point of `to`. A **point** is here a pair of a visit and a written position that the visit reaches ([core, Section 11.5](core.md#115-visits-and-what-they-play)), ordered by visit and then by written position; the segment and an end MAY thus lie in one visit.

### 6.5 Ossias

`appearance.ossia` addresses an ossia group by its name. The whole group takes one side, one size and one choice for its signatures. Without a row an ossia is printed as an independent staff above its host.

- `side`: `above`, `below` or `same_staff`.
- `size`: `cue` (70 %), `full` or `large`. `grace_cue` MUST be refused on an ossia.
- `print_clef` and `print_key`: booleans; borrowed signatures MAY be left unprinted. `print_clef: false` MUST be refused on an ossia whose own clef starts at its first cut.
- Barlines inside the group are joined. `barline_link`: `solid`, `dashed`, `dotted` or `wavy` join it to the host, `none` does not.
- `text` is always printed in small italic type.
- A member staff follows the clef of its host until its first own clef, which it MAY write within its range (rule `ossia_staff_context`). Staff lines are continuous over the range of the ossia, and its beats are aligned with those of the main staves.
- Beams MAY cross staves between members of one ossia, and MUST NOT cross the boundary of an ossia.

**On the same staff.** `side: "same_staff"` is only for a `choice`; its voices are printed on their own hosts. An ossia voice is placed among the host voices by the highest written pitch in its range, graces not counted (rule `voice_rank`); its stems follow `stem_direction`. `text` stands with the topmost of the ossia's staves that is printed on a host staff: above that host staff when, in the measure where the ossia begins, a voice of the ossia printed there has the first `voice_rank` on it, otherwise below it. `appearance.shared_stem` MAY join an ossia item and a main item at the same cut on one stem. A `same_staff` ossia MUST NOT have its own clef, and `print_clef`, `print_key` and `barline_link` allow only their fixed defaults.

The sides of an ossia that are not played in a reading are printed all the same.

### 6.6 Dynamic signs

A dynamic without `text`, and `${auto}` in its text, prints the glyphs of its `value`:

<!-- dynamics -->

| Value | Glyphs |
| --- | --- |
| `p` | `dynamicPiano` |
| `pp` | `dynamicPP` |
| `ppp` | `dynamicPPP` |
| `pppp` | `dynamicPPPP` |
| `ppppp` | `dynamicPPPPP` |
| `pppppp` | `dynamicPPPPPP` |
| `f` | `dynamicForte` |
| `ff` | `dynamicFF` |
| `fff` | `dynamicFFF` |
| `ffff` | `dynamicFFFF` |
| `fffff` | `dynamicFFFFF` |
| `ffffff` | `dynamicFFFFFF` |
| `mp` | `dynamicMP` |
| `mf` | `dynamicMF` |
| `fp` | `dynamicFortePiano` |
| `sf` | `dynamicSforzando1` |
| `sfp` | `dynamicSforzandoPiano` |
| `sfpp` | `dynamicSforzandoPianissimo` |
| `sfz` | `dynamicSforzato` |
| `sff` | `dynamicSforzando`, `dynamicFF` |
| `sffz` | `dynamicSforzatoFF` |
| `sfff` | `dynamicSforzando`, `dynamicFFF` |
| `sfffz` | `dynamicSforzando`, `dynamicFFF`, `dynamicZ` |
| `ffz` | `dynamicFF`, `dynamicZ` |
| `ffp` | `dynamicFF`, `dynamicPiano` |
| `sfzp` | `dynamicSforzatoPiano` |
| `rf` | `dynamicRinforzando1` |
| `rfz` | `dynamicRinforzando2` |
| `fz` | `dynamicForzando` |
| `n` | `dynamicNiente` |
| `pf` | `dynamicPiano`, `dynamicForte` |

---

## 7. Beat groups

Beat groups decide which notes are beamed together. The groups of a measure without `grouping` follow from its time signature (rule `beat_grouping`):

- An explicit additive numerator uses the written groups.
- Otherwise, if the numerator is divisible by 3 and either the numerator is greater than 3 or the denominator is at least 8, each group has three denominator units, for example `6/4` and `3/8`.
- Otherwise, time signatures with a denominator of at most 4, and time signatures with numerator 1, have groups of one unit.
- Otherwise each group has two units; when the numerator is odd, the last group has three, for example `5/8 = 2+3` and `7/8 = 2+2+3`.
- A composite time signature groups each term separately, converts the groups to units of the finest denominator, and keeps the order and the boundaries of the terms: `2/4+3/8` has the groups `2, 2, 3` (in eighths).

An explicit `grouping` overrides the grouping of the whole measure. A left-aligned short measure takes the nominal grid from its start. A right-aligned short measure takes it from the point "nominal length minus actual length". A long measure repeats the nominal grid from zero until its actual length. Free time has no grid.

---

## 8. Presentation rules

### 8.1 How the rules are evaluated

These 43 rules, with the content rules of [core, Section 14.2](core.md#142-the-content-rules), give every relative default and every derived value the page needs. The principles of [core, Section 14.1](core.md#141-derivation-rules) apply. The rules that give clefs, keys and transpositions in force are evaluated in three phases, so that no rule reads its own result:

1. **Raw phases.** Each context row has a phase that the written flags give directly ([core, Section 3.9.2](core.md#392-written-position)): a clef row with `after_graces: true` is read after the before-graces of its cut; any other clef row at `at: "0"` after the barline; every remaining clef, key or transposition row at its cut; a row without `at` opens its measure. No rule is needed.
2. **Context.** From the rows in their raw phases, `transposition_in_force`, `written_key_in_force` and `signature_in_force` give, for each staff, the clef, transposition and written key in force immediately before and at each cut.
3. **Signature targets.** The targets of `written_key_in_force` are pairs of a staff and a place, each counted once: every clef row on its staff, at its cut and on its side of the barline (a row at `"0"` is after the barline), except the clef rows of the first measure written without `at`; every key row at its cut, on each ordinary staff of its scope that has an `id`; and every transposition row at its cut, on each ordinary staff of its part that has an `id` and where the written key in force immediately before the cut and at the cut differ. Key and transposition rows at offset zero of the first measure are not targets, and a key or transposition target at a cut coincides with the target of the same staff and cut on the side before the barline. The value at a target is the written key in force once every row of its place has taken effect: at the barline for a place without `at`, and at the main notes of the cut for every other place. Where a key change and a clef marked `after_graces` share a cut, the target therefore gives the key under the new clef; the before-graces of that cut already read the new key under the old clef ([core, Section 6.6](core.md#66-signs-after-grace-notes)), which `signature_in_force` states for each head.

| Rule | Reads |
| --- | --- |
| `transposition_in_force` | raw phases |
| `written_pitch` | `transposition_in_force` |
| `written_key_in_force` | `transposition_in_force`, the clef in force (raw phases) |
| `signature_in_force` | `written_key_in_force`, raw phases |
| `ossia_staff_context` | `signature_in_force`, `meter_in_force`, `transposition_in_force` |

The other rules read the content rules and the written structure, and each other as their inputs state.

Two relative defaults have no rule of their own: the alignment of a text is stated in [Section 2.2](#22-other-shared-fields), and the side of a `let_ring` arc is that of a tie from the same head (rule `tie_placement`).

### 8.2 The rules

<!-- rules -->

| Rule | Result (field supplied) | Inputs | Definition |
| --- | --- | --- | --- |
| `part_notation_policy` | The `beam_policy` or `stem_policy` of a part (`appearance.part`) | The same field on the score | Inherit the corresponding score policy, whose default is `standard`. |
| `harmony_style` | Each style property of a part or chord symbol (`appearance.part.harmony_style`, `appearance.harmony_style`) | The same property of the score, or of the part containing the chord symbol | Inherit each style property from the score on a part and from the part on a chord symbol. |
| `time_form` | The form of a printed time signature (`appearance.time_form.form`) | The meter of this signature | A metered sign defaults to `fraction`, and `senza_misura` to `none`. |
| `beat_grouping` | The beat groups of a measure (`grouping`) | Its effective meter, actual length and alignment | Derive the groups from the effective meter ([Section 7](#7-beat-groups)). A metrical term ends wherever its written boundary coincides with a group end. |
| `repeat_print_start` | Whether a repeat prints its start sign (`appearance.repeat.print_start`) | Its starting boundary and the first measure of the piece | Omit the start sign at the beginning of the piece and print it elsewhere. |
| `ending_line_end` | The end hook of an ending bracket (`appearance.ending.line_end`) | The barline and repeat return at its end | Use `down` at a repeat return or at a barline with style `light_light`, `light_heavy`, `heavy_light` or `heavy_heavy`. Otherwise use `none`. |
| `shared_notehead` | Whether simultaneous measured heads on one staff share one printed head (derived only) | Their voices, effective staff, written onsets and pitches, written note types and dot counts, and notehead shapes, fills and printed sizes | Measured pitched heads in different voices share one ink head when all of the following are equal: the measure and written onset; the written staff of the head (the staff it is written on, not the staff an ossia is printed on); the written pitch (before octave lines); the value family (whole, breve, long and maxima each form their own family, every shorter value one family); the notehead shape and fill (the row's values, else `normal` and rule `notehead_filled`); the printed size (the `size` of the notehead row, else of the `event` row, else `cue` for a silent cue head and `full` otherwise); and the effective glyph (the `smufl` of the notehead row, otherwise the default glyph of [Section 2.4](#24-glyph-variants), or none). This holds also in pass-selected voices. Preserve each head's stem, beam, flag and anchor. Print one set of augmentation dots at the shared head for each distinct nonzero dot count. |
| `cross_staff_membership` | The cross-staff group a staff portion belongs to (derived only) | The written beam depths of the voice's staff portions, their onsets and staves | See below. |
| `voice_rank` | The rank of a voice on a staff in a measure (derived only) | The declared order of the voices that have notes or rests on that staff in this measure | Rank the active voices on this staff in declaration order. Rests count as written events. A voice of an ossia printed on its host's staff is placed by `overlap_voice_rank` over the ossia's range, graces not counted: if it has notes there and outranks every active host voice that has notes there, it stands before all active host voices; otherwise before the first of them that it outranks, or else after all of them; ossia voices in one gap keep their declaration order. |
| `overlap_voice_rank` | The rank of a voice for a mark, dot or curve on a staff (derived only) | The heads other than rests, cue heads included, on the same staff during the interval, their pitches and voice declaration order | Rank the voices with such heads on the printed staff in the interval by highest written pitch, then by voice declaration order. The interval is the duration of the mark's or dot's item, the range of an ossia printed on its host's staff, or for a curve from its first onset through its end cut and at least its first note. For the range of an ossia only heads of main items count. |
| `direction_display_staff` | The printed staff of a direction, route sign or span (`appearance.display_staff.staff`) | The direction's or span's written scope or first anchor, the voice's home staff, or the staff order of a part | Use the first ordinary staff of the score for tempo, rehearsal and route signs. For a pedal use the last ordinary staff declared in its part. For other spans and directions use the anchored staff when present. Otherwise use the voice's home staff, the scoped staff itself, or the first ordinary staff of the scoped part or of the score. |
| `octave_line_placement` | The side of an octave line (`appearance.span.placement`) | The direction of the line's displacement | Place an upward displacement above and a downward displacement below. |
| `arpeggio_unbroken` | Whether an arpeggio is drawn as one stroke (`appearance.span.unbroken`) | The staves of its written bottom and top heads | `true` when those heads are on different staves, `false` otherwise. |
| `direction_placement` | The side of a direction or of a span that is not a curve (`appearance.direction.placement`, `appearance.span.placement`, `appearance.bass_figure.placement`) | Its kind, its default staff, the number of staves of that staff's part, whether that part has lyrics, and for a paired extension line the trill at its start | Words, rehearsal marks, tempo, chord symbols, slides and glissandos go above; figured bass and pedals below. A *paired wavy extension line* (a position line with stroke `wavy`, without `text`, `spread` or a `line_end` other than `none`) prints on the side of the trill found at its start on its printed staff (its `display_staff`, else its default staff): among the trill marks on main items and before-graces attacked at the line's `from` cut whose head is printed on that staff (a chord-level mark counts at the representative head), the one whose head comes first in written position; its side is its explicit `placement`, else its `mark_placement`. Other position lines, hairpins and dynamics go above when the part of their **default staff** has exactly one staff and has lyrics, otherwise below; `display_staff` does not change this. The default staff is: for tempo, rehearsal marks, targets and jumps, the first ordinary staff of the score; for a pedal, the last ordinary staff of its part (the same staff as rule `direction_display_staff`; a pedal goes below whatever it is); otherwise the written `staff`, else the staff of the head at `from`, else by `scope` (a part: its first ordinary staff; a voice: its home staff; a staff: itself; none: the first ordinary staff of the score). |
| `transposition_in_force` | The interval of a part at a cut (derived only) | The visible transposition changes of that part through this cut, taking account of the side of the cut | The latest interval visible from the cut governs. The initial interval is unison. |
| `written_pitch` | The written pitch of a pitched head (derived only) | Its concert pitch and the transposition of its part at that head | Invert the written-to-concert interval. |
| `written_key_in_force` | The written key of a part's signature change (derived only) | Its concert key, and the interval and key-signature mode in force at that change | Transpose the concert key into the part's written key, unless the transposition in force is written without a key signature (`key_signature: "none"`): then there is no written key. A staff whose clef in force is a percussion clef has no written key. |
| `signature_in_force` | The clef and written key of a staff at a cut (derived only) | The staff's clef and written key changes visible from the side of that cut | Carry the latest clef and key visible from the cut, in the order opening, after the barline, inside the measure. Without a key row, no alterations are in force. Place an opening key under the opening clef. |
| `ossia_staff_context` | The context of an ossia staff at a cut (derived only) | The clefs on this ossia through the cut, and the clef, key, time and transposition at its host | Use the latest explicit clef on the ossia or the host's effective clef. Share the host's key and meter and the part's transposition. |
| `display_pitch` | The displayed pitch of a pitched head (derived only) | Its written pitch and the printed octave line in force on the head's staff at the cut | Shift the written spelling by the active printed octave line. |
| `unpitched_staff_position` | The staff position of an unpitched head (`appearance.position.pitch`) | The instrument written for this head | Use the position of this unpitched instrument: C5 for the snare drum. |
| `staff_height` | The staff step of a pitched or unpitched head (derived only) | Its display pitch (written pitch moved by the octave lines in force on its written staff) or, for an unpitched head, its `position` pitch, and the clef in force on its written staff | Height = *d* − *b* − 7 × *o*, where *d* is the diatonic number of the displayed or position pitch (7 × octave + step, C = 0 to B = 6; C4 = 28), *o* the clef's `octave` and *b* its bottom line: `treble` 30 (E4), `bass` 18 (G2), `alto` 24 (F3), `tenor` 22 (D3), `soprano` 28 (C4), `mezzo_soprano` 26 (A3), `baritone_c` and `baritone_f` 20 (B2), `french_violin` 32 (G4), `sub_bass` 16 (E2), and for an unpitched head under a `percussion` clef 30. Zero is the bottom line; even heights are lines, odd heights spaces. A pitched head under a percussion clef, and any head without a clef in force, has no height. |
| `accidental_display` | The accidental that a pitched head H requires (derived only) | H's stored and displayed spelling, its effective key, the other heads on its staff, measure boundaries, scoped interior barlines and written key changes, any incoming tie and its predecessor's spellings in the relevant reading | See below. |
| `beam_grouping` | The beam depth joining an item to the previous one (`appearance.beam.depth`) | Written onset and end, flag levels, voice and staff, metrical group, displayed heights, shared stems and barlines, beam policy and written joins | See below. |
| `stem_direction` | The stem direction of a stemmed note or chord with its own stem (`appearance.stem.direction`) | Its head heights, cross-staff beam assignment, the active voices of its staff and the extreme heads of its beam, grace attachment, and the part's stem policy | See below. |
| `shared_stem.direction` | The direction of a shared stem S (`appearance.shared_stem.direction`) | All the heads of the items in S, their staff heights, and the part's stem policy | Apply the chord direction rule of `stem_direction` to the extreme heads of all items in S, subject to the part's stem policy. |
| `beam_hooks` | The side of an isolated secondary beam level L of item X in a primary beam (`appearance.hook.side`) | X's primary neighbours and the depth of their final joins to X, onset and end cuts, dotted written value, metrical group, cross-staff beam, and the innermost tuplet span with its total duration scale | See below. |
| `tuplet_bracket` | Whether a tuplet level prints its bracket (`appearance.tuplet.print_bracket`) | The beams through the items of this tuplet | Hide the bracket only if one complete primary beam component starts at the first item, ends at the last item and contains exactly the tuplet's heads, counting joined rests and all items inside nested tuplets. Only heads of main items count (graces are neither members nor obstacles); a space has no head and is not a member, but its duration belongs to the tuplet's span, so a beam must still start at the tuplet's first item and end at its last. Otherwise print it; in particular a tuplet inside a longer beam prints its bracket. |
| `tuplet_bracket_shape` | The bracket shape of a part or tuplet (`appearance.part.tuplet_bracket_shape`, `appearance.tuplet.bracket_shape`) | The bracket shape of the score for a part, or of the part for a tuplet | Inherit `straight` or the score's chosen shape on a part, and the part's shape on a tuplet. |
| `pedal_style` | The pedal style of a part or pedal (`appearance.part.pedal_style`, `appearance.pedal.style`) | The pedal style of the score for a part, or of its part for a pedal | Inherit `sign` or the score's chosen style on a part, and the part's style on a pedal. |
| `pedal_print_release` | Whether a part P or pedal S prints its release (`appearance.part.pedal_print_release`, `appearance.pedal.print_release`) | The inherited release boolean for P or S, and, for printing S, its effective pedal style and kind | The part inherits the score's boolean, the pedal that of its part. What is printed: [Section 4.3](#43-pedals). |
| `multi_rest` | The multi-measure rest policy of a part (`appearance.part.multi_rest`) | The policy of the score | Inherit the score's policy, whose default is `separate`. |
| `voice_side` | The side of a voice for a mark, dot or curve (derived only) | Its height rank among the overlapping voices and, for a middle voice, the direction of its stem | With at least two overlapping voices, put the highest above, the lowest below, and a stemmed middle voice on the side of its stem. A single voice or a stemless middle voice has no side. |
| `mark_placement` | The side of a mark M (`appearance.mark.placement`, `appearance.other_articulation.placement`) | M's kind and, for a mark of the third class, the voice side and final stem at its anchor | Three classes of kinds. (1) *Always above*: `strong_accent`, `breath_mark`, `caesura`, `fermata`, and all technical marks and ornaments of [Section 6.1](#61-stacking), `other_ornament` included. (2) *Always below*: `strong_accent_down`. The side of these two classes depends on nothing else: not on the stem, a shared stem, the voice side or whether the anchor is a rest. (3) *By voice side and stem*: every other kind, `other_articulation` included. On a shared stem, place the mark opposite that stem. Otherwise use the overlapping voice side when there is one. For a single voice, place it opposite the item's stem, or above if stemless. |
| `stacking_order` | The printed order of marks and fingerings on one side of an item, or of directions at one cut on one printed staff and side (derived only) | The items and sides in that group, their kinds, the canonical order of direction rows, and their pins | [Section 6.1](#61-stacking). |
| `dot_placement` | The space in which the dots of a dotted note or chord head are printed (`appearance.dot.placement`) | Its staff height, shared stem, stem direction and height rank | A head without height has no value. A head in a space (odd height) gives `same_space`. A head on a line: in a shared stem, the side of the stem (`up` above, `down` below); otherwise, for a main head whose staff has at least two voices overlapping it (*height rank*, below), `above` for the top voice, `below` for the bottom voice and the side of its stem for a middle voice; otherwise `above`. |
| `tuplet_placement` | The side of a tuplet (`appearance.tuplet.placement`) | The stem directions of all items in this tuplet | Place below when there is at least one stemmed item and all stemmed items point down. Otherwise place above. |
| `tie_placement` | The side of a tie and its printed segments, and of a `let_ring` arc (`appearance.tie.placement`) | The side of the tied voice, the first head's position among its chord heads, and its stem direction | Among overlapping voices use the tied voice's side. Otherwise place a tie above an upper-half chord head and below a lower-half one. For a middle head or a single note use the side opposite its stem, treating a stemless note as stemmed by its position. |
| `tie_start_visible` | Whether a tie prints its start stroke (`appearance.tie.print_start`) | The other ties from the same head, host and ossia destinations, their reachable route visits and destination cuts, and the written order of heads | A tie into an ossia shares its start stroke with a tie from the same head into that ossia's host. Among the remaining ties, a tie reachable only by a route jump shares its stroke with a tie that is not jump-only. If every remaining tie is jump-only, the first by end cut and by the written order of the destination head supplies the stroke. |
| `page_text_area` | The area of a page text (`appearance.page_text.area`) | Its role | `rights` defaults to `foot`, other roles to `head`. |
| `page_text_alignment` | The alignment of a page text (`appearance.page_text.alignment`) | Its role | `composer` defaults to `right`, `lyricist` and `arranger` to `left`, other roles to `center`. |
| `notehead_filled` | Whether a measured or grace head is filled (`appearance.notehead.filled`) | Its written note value | Half notes and longer values have open heads; shorter values have filled heads. |
| `slur_placement` | The side of a slur, hammer-on or pull-off arc (`appearance.span.placement`) | The side of its voice, the stems of the covered notes in the first note's voice, the stems at the ends, and any grace attachment | Among overlapping voices use the voice's side. Otherwise place it opposite the stems at its ends and the intervening stems of the first note's voice, and above when their directions differ. A slur from a grace to its host reads the grace's stem. A stemless note counts as stemmed by its position. |

### 8.3 Accidentals

Accidentals and cancelling naturals are computed against the written key of the staff.

Track alterations separately by physical staff, letter and octave. Start from the effective key, with naturals when there is no written key. A measure boundary, a scoped interior barline or a change of written key signature starts a fresh state. For a score without reading conditions use written order.

- A head is a **continuation** when a tie reaches it from a head of the same part with the same stored and the same displayed spelling: in a selected reading, a tie, sounding or cue, that connects on that visit; in written order, a tie whose first head comes before the second in written position. Entry by a jump without a connected predecessor is a new note.
- A change of measure or a return to an earlier cut starts a fresh visit state. A forward jump within the same measure carries the state within the same key and barline section.
- A continuation needs no sign by itself. A sounding continuation updates its receiving staff like an ordinary note when its predecessor is in the same accidental-state region on that staff. Across a measure boundary, a scoped interior barline or a key change it leaves the new region's state untouched. It still counts in simultaneous spelling conflicts, which require the distinct signs even on continuations.
- At a simultaneous measured attack, or within a grace chord, print one required sign among heads on the same staff with the same letter, octave and alteration. Give it to the first head that needs it, in voice declaration and chord head order. Cue heads read the state without establishing it.
- At a cut, tail graces read from the left; then, on the right, graces before their hosts and then principal notes. Each grace list reads in order. Separate lists on the same side of the cut start from the same staff state. Merge their changes, treating conflicting updates to a slot as ambiguous.
- A head that is not a continuation needs its sign when its alteration differs from the prior one or the prior slot is ambiguous. For a head absent from all selected readings, use the written result, and also require a sign if it differs from the key or from an earlier same-slot head in that section.
- The rule gives the union across readings. What is printed are these required signs and, in addition, the signs of the `accidental` rows with `courtesy: true`. An undecidable head cannot be treated as redundant.

### 8.4 Beams

Beams follow the written notes; the passes on which items are played do not change them.

**`beam_grouping`.** The units are the staff portions of main items of one voice ([Section 3.2](#32-staff-portions-and-carriers)), in order; graces are handled at the end. Within each written staff, two consecutive portions *A* and *B* are joined by default to the depth min(flags(*A*), flags(*B*)) when: *B* starts where *A* ends in the same measure; neither is a rest or is in a shared stem; both have metrical groups and their group origins are equal; and no interior barline that applies to the staff lies in (onset(*A*), onset(*B*)]. The flag count of a value is its number of beams (0 for a quarter and longer); a portion whose value cannot be beamed has 0 and so joins nothing.

*Group origin.* For a portion at offset *t* in a measure with a beat grid ([Section 7](#7-beat-groups): unit *u*, groups *g*₁…*g*ₙ, nominal length *N*, phase *p* = *N* − actual length for a right-aligned short measure, else 0), let *a* = *t* + *p* and *c* = ⌊*a* / *N*⌋ × *N*; walk the groups from *c*, adding *g*ᵢ × *u*, to the last group start *s* ≤ *a* (the nominal vector, repeated each cycle for a long measure). The origin is *s* − *p*, which is negative when a pickup begins inside a group. Free time has no grid, so no default joins.

*Partition by range.* Each maximal run of default-joined portions whose heights are all known is split: from the first portion of the remaining run, take the longest prefix whose heights span at most 8 steps (a single portion wider than 8 stays alone). If the prefix ends before the run, the next run starts at the last portion *i*, counted from the third portion of the prefix (index ≥ start + 2) up to the portion after the prefix, whose onset minus its group origin is a multiple of an eighth note (half a quarter), searching from the end; if there is none, at the portion after the prefix. A part with `beam_policy: "none"` has no default joins.

*Written joins.* A written `depth` on a portion replaces the default join to the previous portion of the same staff lane; it is limited by the capacity min(flags) of the two portions, where a rest takes the larger of its flags and the written joins on its two sides. A run of portions, as the rule `cross_staff_membership` forms it, that spans two staves is a cross-staff group; it is beamed as one lane with the written depths, and its portions are removed from their staff lanes. Successive grace items of one grace list join up to the smaller flag count when they are on the same staff and the part does not switch off default beams; if a written join links grace items on different staves, the whole list is beamed as one lane on the staves of the items' representative heads.

**`cross_staff_membership`.** Within one voice, its main staff portions, in order across the whole score, are divided into runs: a portion with a written `depth` above 0 and an onset strictly later in the time of the whole score than that of the previous portion continues the run of that portion; every other portion starts a new run. A run whose portions lie on more than one staff is a cross-staff group, owned by the carrier of its first portion; it MUST lie on two adjacent staves of one part, with pitched clefs, contain no shared stem and only notes and rests, and consist of items whose heads are all on one staff. The *upper staff* of the group is the earlier declared of the two.

### 8.5 Voices and stems

**Height rank** (rule `overlap_voice_rank`). For a main head, the voices that have main heads other than rests on its printed staff overlapping the head's item in time (from its attack to its end, in the same measure) are ranked from 1 by their highest written pitch in that span (an unpitched head counts lowest), higher first, and among equal pitches by declaration order. With at least two such voices, a head is in the top voice when its voice has height rank 1, and in the bottom voice when it has the last one.

**`stem_direction`.** For each staff portion ([Section 3.2](#32-staff-portions-and-carriers)), in order of precedence: an item in a shared stem takes the shared stem's direction; a rest or a value without a stem has `none`; a forcing stem policy of the part (`force_up`, `force_down`) applies; a portion in a cross-staff group points down on the upper staff and up on the lower staff; if two or more voices have main heads (notes or rests) printed on the portion's printed staff in this measure, the first of them by `voice_rank` points up, the last points down, and a middle voice uses the extreme rule on its own heads; a before-grace in the only voice of its staff whose host has a head on the same staff points up; otherwise the extreme rule on the heights of its primary beam component, or of its own heads when it is not beamed. *Extreme rule:* with lowest height *l* and highest *h* (both 4, the middle line, when no height is known): if *l* = *h*, up when *l* < 4, else down; otherwise up when |*l* − 4| > |*h* − 4|, else down. A written `stem` row replaces the result.

Heads that are printed as one (rule `shared_notehead`) MUST NOT have incompatible colours or brackets.

### 8.6 Partial beams

**`beam_hooks`.**

1. For a grace, point toward the deeper connection below L. When the depths match, point right within the primary beam.
2. A measured rest supplies no unwritten hook, but a joined rest can be a neighbour.
3. For a measured note or chord at either end of the beam, point inward.
4. At an interior undotted sixteenth with L = 2, if X and both neighbours are notes or chords outside tuplets, point toward the strictly nearer onset.
5. In every remaining interior case, if X belongs to a tuplet and exactly one neighbour fits wholly within X's innermost tuplet span, point toward it.
6. Otherwise compare the number of final joined levels below L on each side, and point toward the deeper connection if they are unequal.
7. If they are equal, choose an origin: the start of the innermost tuplet, or outside tuplets the start of the metrical group containing X's onset, including pickup alignment. Outside tuplets use the measure start for a cross-staff beam or when there is no metrical group. Subtract the origin from X's end, divide by the product of its tuplet duration factors (1 outside tuplets), then divide by twice X's written duration including dots. If the result is an integer, point left; otherwise right.
