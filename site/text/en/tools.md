# Tools

Two commands for the command line, a schema for editors, and tests for programs. The commands are written in Rust and are the reference implementation of the format, [mujson-rs](https://github.com/mujson/mujson-rs). They read and write format version {{version}} only.

## Install

With Rust 1.85 or later:

```console
$ cargo install --locked mujson-check mujson-import
```

Without Rust, take the archive for your system from the [releases](https://github.com/mujson/mujson-rs/releases): Windows, macOS and Linux. It contains both programs. The programs are not signed, so Windows and macOS may warn when you first start them.

The examples on this page use files of the [repository](https://github.com/mujson/mujson-rs).

## Import MusicXML

`mujson-import` turns a MusicXML file (`.musicxml`, `.xml`, `.mxl`) into a MuJSON file. It says what it had to assume:

```console
$ mujson-import crates/mujson-import/examples/data/scale.musicxml -o scale.mujson
info[DEFAULTED_VOICE]: Missing voice labels use voice 1.
  --> crates/mujson-import/examples/data/scale.musicxml:7:3

info[DEFAULTED_STAFF]: Missing staff labels or staff count use staff 1.
  --> crates/mujson-import/examples/data/scale.musicxml:7:3
```

The numbers are the line and column in the source. The importer does not guess: a source that is not valid MusicXML, or that uses something MuJSON cannot write, is refused with the place and the reason. It leaves out exact positions, page breaks and playback data.

## Check a file

`mujson-check check` says whether a file is a valid score, and whether it is written in the canonical form:

```console
$ mujson-check check scale.mujson
canonical
```

For a refused file it lists the errors, each with its line, its column and a JSON Pointer:

```console
$ mujson-check check crates/mujson-core/examples/data/refused.mujson
error[INVALID_ANCHOR_EVENT]: No record has the name "n1". "from" must name a pitched note or a grace note.
  --> crates/mujson-core/examples/data/refused.mujson:9:33 /music/spans/slur/0/from

error[INVALID_ANCHOR_EVENT]: No record has the name "n2". "to" must name a pitched note or a grace note.
  --> crates/mujson-core/examples/data/refused.mujson:9:45 /music/spans/slur/0/to

2 errors
$ echo $?
2
```

A valid file may be written in another than the canonical form:

```console
$ mujson-check check crates/mujson-core/examples/data/noncanonical.mujson
info[NONCANONICAL_INPUT field_order]: The fields of this record are not in the canonical order: "note", "type" and "dots". This is reported once for each kind of record.
  --> crates/mujson-core/examples/data/noncanonical.mujson:7:52 /music/measures/0/voices/v/0

info[NONCANONICAL_INPUT field_order]: The fields of this record are not in the canonical order: "format_version", "derivation_rules" and "music". This is reported once for each kind of record.
  --> crates/mujson-core/examples/data/noncanonical.mujson:1:1

info[NONCANONICAL_INPUT fixed_default]: "rounds" is 2, the value it has without being written. It can be left out.
  --> crates/mujson-core/examples/data/noncanonical.mujson:10:64 /music/routes/repeat/0/rounds

not canonical
```

With `--json` the result is one JSON object, for programs.

## Format a file

`mujson-check format` prints the canonical form. `--in-place` writes it into the file instead, and `-o` into another one.

```console
$ mujson-check format crates/mujson-core/examples/data/noncanonical.mujson
{
  "format_version": 0,
  "derivation_rules": "standard/1",
  "music": {
    "parts": [
      {"id": "p", "staves": [{"id": "s"}], "voices": [{"id": "v", "staff": "s"}]}
    ],
    "measures": [
      {"id": "m1", "time": "3/4", "voices": {"v": [{"note": "G4", "type": "2", "dots": 1}]}},
      {"id": "m2", "voices": {"v": [{"note": "A4", "type": "2", "dots": 1}]}}
    ],
    "routes": {"repeat": [{"measures": ["m1", "m2"]}]}
  }
}
```

## Leave out what the rules give

A MusicXML file often states every stem and every beam, and the importer keeps what the source states. Most of these values are the same as the [rules](site:rules) give. With `--drop-derived` both commands leave them out:

```console
$ mujson-import crates/mujson-import/examples/data/scale.musicxml --drop-derived -o short.mujson
info[DEFAULTED_VOICE]: Missing voice labels use voice 1.
  --> crates/mujson-import/examples/data/scale.musicxml:7:3

info[DEFAULTED_STAFF]: Missing staff labels or staff count use staff 1.
  --> crates/mujson-import/examples/data/scale.musicxml:7:3

2 derived values left out
$ mujson-check format scale.mujson --drop-derived -o shorter.mujson
2 derived values left out
```

The score means the same and looks the same as before, and a value that differs from the rules stays. So do the lists of passes, `times` and the `of` beside it, because they choose what is played. The file becomes shorter and easier to read and to edit, often by a third.

What you give up: a value that was left out follows the rules again. When you change a note, its stem may turn and its beam may break, where a written value would have stayed. Keep the values if they are to stay as the source printed them, whatever changes later. The option does nothing in a file that says `"derivation_rules": "unspecified"`, because no rules are fixed there.

## Help

Both commands have `--help`. Their READMEs list every option and exit status: [mujson-check](https://github.com/mujson/mujson-rs/tree/main/crates/mujson-check), [mujson-import](https://github.com/mujson/mujson-rs/tree/main/crates/mujson-import).

## In an editor

A JSON Schema gives editors completion, a sentence on each field and a first check while typing. Visual Studio Code needs no extension. Put this in the settings of the workspace, `.vscode/settings.json`:

```json
{
  "files.associations": {"*.mujson": "json"},
  "json.schemas": [
    {"fileMatch": ["*.mujson"], "url": "{{schema address}}"}
  ]
}
```

Then, in a `.mujson` file, resting the pointer on a field shows its description, and `Ctrl+Space` offers the fields and words that are possible. The address can also be that of [a copy of the schema]({{schema file}}) on your disk.

The schema looks at one record at a time, so it does not find every error; `mujson-check` does. *Format Document* gives a file the layout of the editor. The score stays the same, but the file is no longer canonical. [More on the schema](site:spec/schema).

## Test your own program

The [conformance tests](site:spec/conformance) are {{count tests}} small tests for programs in any language. `run.py` gives a program the files and compares its answers. For the reference:

```console
$ cargo build --locked --release -p mujson-core --example conformance
$ P=target/release/examples/conformance
$ python3 spec/tests/run.py --check "$P check"
{{output check}}
```

The files are in the submodule `spec`; `git submodule update --init` fetches it. Other options test what a program reads, the values of the presentation rules it derives, and what it writes.

## In a program

The library [mujson-core](https://github.com/mujson/mujson-rs/tree/main/crates/mujson-core) reads and checks a score, gives the values of all rules and the playing order, and writes the canonical file.
