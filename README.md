<h1>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/images/mujson-dark.svg">
  <img src=".github/images/mujson-light.svg" alt="MuJSON" width="260">
</picture>
</h1>

[![Format version: 0, draft](https://img.shields.io/badge/format-version_0_(draft)-8e2a2a)](spec/core.md#41-top-level-fields)
[![Check](https://github.com/mujson/spec/actions/workflows/check.yml/badge.svg)](https://github.com/mujson/spec/actions/workflows/check.yml)
[![Conformance tests](https://img.shields.io/badge/conformance_tests-829-555)](tests/README.md)
[![Specification: CC BY 4.0](https://img.shields.io/badge/specification-CC_BY_4.0-555)](#licences)
[![Tests and schema: CC0](https://img.shields.io/badge/tests_and_schema-CC0-555)](#licences)

MuJSON is an open format for music scores, based on JSON. It records the musical structure of a piece: notes, voices, repeats and endings. Values that are left out follow from fixed rules, so every file has exactly one meaning, and the same content is always written the same way.

- **One way to write each thing.** The same content has only one way to be written, so the same score always gives the same file.
- **Defaults by fixed rules.** Values that are not written follow from published rules. Every program gets the same result, with no ambiguity.
- **Clear musical structure.** Repeats, endings, D.S. and Coda are written out explicitly, and the format fixes the order in which the music is played.
- **Content apart from appearance.** The music and the way it looks are recorded separately.
- **Easy to check.** Ambiguous writing is refused, and the checker shows where in the file a problem is.
- **Rules from real scores.** The derivation rules are drawn from real scores. They stay simple and cover the common cases.

This repository holds the specification, the conformance tests and the JSON Schema.

## Example

The right hand of the first two measures of a minuet (BWV Anh. 114):

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/images/minuet-dark.svg">
  <img src=".github/images/minuet-light.svg" alt="Two measures in three-four time with one sharp: D5 as a quarter note, G4, A4, B4 and C5 as eighth notes in two beams, then D5, and G4 twice with staccato dots" width="560">
</picture>

The staccato dots were added for this example. This is the complete file:

```json
{
  "format_version": 0,
  "derivation_rules": "standard/1",
  "music": {
    "parts": [
      {"id": "piano", "staves": [{"id": "rh"}], "voices": [{"id": "v1", "staff": "rh"}]}
    ],
    "measures": [
      {
        "time": "3/4",
        "context": {"clef": [{"name": "treble", "staff": "rh"}], "key": [{"key": ["F#"]}]},
        "voices": {
          "v1": [
            {"note": "D5", "type": "4"},
            {"note": "G4", "type": "8"},
            {"note": "A4", "type": "8"},
            {"note": "B4", "type": "8"},
            {"note": "C5", "type": "8"}
          ]
        }
      },
      {
        "voices": {
          "v1": [
            {"note": "D5", "type": "4"},
            {"note": "G4", "type": "4", "marks": ["staccato"]},
            {"note": "G4", "type": "4", "marks": ["staccato"]}
          ]
        }
      }
    ]
  }
}
```

The file does not say where the stems point, which notes are beamed, or on which side the staccato dots are. Rules give the answers. To get something else, write it: a written value comes before the rule.

The extension is `.mujson` and the encoding UTF-8.

## Status

This is format version 0, **a draft**. It may change without a new number, and later programs need not read it. Keep the source of a score that you want to keep.

Version 1 comes when a second implementation has confirmed the presentation rules and the checker, and others have used the format. Version 1 then does not change; every later change gets a new number.

## What is here

| | |
| --- | --- |
| [spec](spec/README.md) | The specification, in four parts. Most programs need only the first, [core.md](spec/core.md). |
| [tests](tests/README.md) | Conformance tests for programs in any language, and `run.py`, which runs them. |
| [schema](schema/README.md) | A JSON Schema, for completion in editors and as a list of all fields for programs. |
| [site](site/README.md) | The website, [mujson.org](https://mujson.org), built from the files here. |
| [formal](formal/README.md) | The rules on repeats and jumps in Lean, with proofs that every accepted score has exactly one play order for each reading (the player decides the rounds of a `live` repeat). |

To write a reader, begin with [core.md](spec/core.md) and test it with the directories `content` and `refuse` of the tests.

## Tools

[mujson-rs](https://github.com/mujson/mujson-rs) is the reference implementation in Rust: a library, a checker and formatter for the command line, and an importer for MusicXML.

## Questions and problems

Please open an [issue](https://github.com/mujson/spec/issues): for a question, a text that can be read in two ways, a test that contradicts the text, or music that the format cannot write. [CONTRIBUTING.md](CONTRIBUTING.md) says what a change of the format needs. Problems of the tools belong to [mujson-rs](https://github.com/mujson/mujson-rs/issues).

## Licences

| Part | Licence |
| --- | --- |
| the specification, `spec/`, the texts of the website, `site/`, and the other texts | [Creative Commons Attribution 4.0](spec/LICENSE), by "The MuJSON authors" |
| the glyph names, `spec/smufl-names.txt` | the terms at the beginning of the file |
| the examples, `spec/examples/` and `site/examples/`; the tests, `tests/`; the schema, `schema/` | public domain ([CC0 1.0](tests/LICENSE)) |
| programs: `formal/`, and the programs in `site/`, `tests/`, `schema/` and `.github/` | [MIT](LICENSE-MIT) or [Apache-2.0](LICENSE-APACHE), at your option |
