# JSON Schema of the MuJSON score format

[mujson.schema.json](mujson.schema.json) describes a score file of format version 0, a draft, in JSON Schema, draft 2020-12. It serves

- **editors**: completion of fields and values, a sentence on each field, and a first check while typing;
- **implementers**: a list of all records and fields with their types, default values and key order, for a program to read.

**It does not decide whether a file is a valid score.** The rules are those of the [specification](../spec/README.md), and only a checker applies them all. Every valid score validates against the schema, in every accepted writing, not only in the canonical one; if one does not, that is an error in the schema. The converse does not hold: [below](#what-the-schema-does-not-check) is what the schema leaves out.

The file is generated from the record definitions of the [reference implementation](https://github.com/mujson/mujson-rs). Do not edit it.

## In an editor

**Visual Studio Code** needs no extension. Put this in the settings of the workspace (`.vscode/settings.json`), with the path of the schema seen from the folder that is open:

```json
{
  "files.associations": {"*.mujson": "json"},
  "json.schemas": [
    {"fileMatch": ["*.mujson"], "url": "./schema/mujson.schema.json"}
  ]
}
```

In the settings of the user, `url` is an absolute address such as `file:///home/me/mujson.schema.json`. Then, in a `.mujson` file:

- resting the pointer on a field shows its description;
- `Ctrl+Space` offers the fields that are still possible, or the words that a field admits;
- what the schema refuses is underlined and listed under *Problems*.

Two things to know:

- A score cannot name its schema itself. A field `$schema` would be an unknown field, and the file would be refused.
- *Format Document* gives a file the layout of the editor. The score stays the same, but the file is no longer canonical.

Other editors that use JSON Schema need the same two facts: files `*.mujson` are JSON, and this is their schema.

## For programs

The definitions in `$defs` are the records of the specification, named in one word: `Measure`, `GraceNote`, `PedalChange`. A row of the table `stem` in `appearance` is a `StemStyle`, and so on. `Item`, `Grace`, `Mark`, `Ending` and `Omission` are choices between several forms. After the records come the vocabularies and the kinds of strings, such as `WrittenValue` and `GlobalCut`, each string with its `pattern` and with its meaning in `$comment`.

| Keyword | Meaning here |
| --- | --- |
| `required` | the fields that every such record writes. A field that only some records need stands under `then` or `else`. |
| `default` | the fixed default ([core, Section 3.2](../spec/core.md#32-values-that-are-left-out)): writing this value means the same as leaving the field out |
| `description` | one sentence. For a field without a fixed default it says what an omitted field means, where that is not simply nothing; *rule* names the derivation rule that gives the value. |
| `x-key-order` | the canonical order of the fields ([canonical, Section 6](../spec/canonical.md#6-order-of-keys)). One exception, for the marks of a fermata, is stated in the `$comment` of `MarkStyle`. |
| `x-layout` | the layout class of the canonical form: `record` (R), `group` (G) or `object` (O) |
| `x-item-per-line` | `true` for the lists of a group that are written with one item on each line (†) |

A program that does not know a keyword beginning with `x-` ignores it. The patterns use what ECMAScript and most other dialects have in common; they mean the same with and without the flag `u`.

## What the schema does not check

A schema looks at one record at a time. It checks the fields, types, words, ranges and spellings, and a few conditions between the fields of one record. A checker is needed for the rest:

- **JSON itself:** a key that is written twice; an integer written with a fraction or an exponent (`1.0`), which JSON Schema takes for an integer; a byte order mark.
- **Names:** that a name is unique, and that a reference names an existing record of the right kind.
- **Time:** that items, spaces and cuts lie in the measure, that tuplets are filled, that beat groups add up, that the start of a span or range comes before its end, that a time signature has at most 1,024 units.
- **Relations between records:** two rows for one place, overlapping pedals and octave lines, ends in different parts or voices, ties between different keys, one pitch twice in a chord, notes across an interior barline or a jump, clefs against the notes under them, what an ossia may hold.
- **Repeats, jumps and choices:** the shape and order of repeats and endings, what is reached and played in the readings, everything about where a choice may stand.
- **Lyrics:** the order of the syllables, their notes, and who sings what at one moment.
- **Appearance:** that a row fits the object it names: flags, stems, glyphs, entries, ranks and sides.
- **Inside strings:** that emphasis is closed and well nested, that a glyph name exists, the lengths of texts, a chord symbol that can be read in two ways, writes one modification twice, or omits a degree that it also adds or alters, a repeated part of a language tag.
- **Tempo:** that a `bpm` with a fraction is the shortest decimal of its value.

The schema also says nothing about whether an accepted file is canonical, or about a likely mistake in the music.

## The programs beside it

They need only Python 3.11.

| | |
| --- | --- |
| `validate.py FILE...` | prints the first errors of each file. It is a validator for the keywords that this schema uses, and stops at a schema with any other keyword. |
| `coverage.py` | compares the schema with the [conformance tests](../tests/README.md). It fails when the schema refuses a valid file; `--misses` lists what is left to a checker. |
| `test_validate.py` | tests the validator, and the patterns of the schema with it: in Python, and in ECMAScript when there is a `node`. |

## Licence

The schema is dedicated to the public domain ([CC0 1.0](LICENSE)). The programs are licensed under [MIT](../LICENSE-MIT) or [Apache-2.0](../LICENSE-APACHE), at your option.
