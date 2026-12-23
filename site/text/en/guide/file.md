# Reading and writing a file

This chapter describes the parts of a file, and what a program has to observe when it reads or writes one.

## Parts of a file

| Field | Content |  |
| --- | --- | --- |
| `format_version` | The format version, an integer | required |
| `derivation_rules` | The set of rules that gives the values the file leaves out | required |
| `metadata` | Title, authors, source, remarks. For lookup; never printed |  |
| `page_texts` | The title, composer and other texts printed on the page |  |
| `music` | The music: parts, measures, spans, repeats | required |
| `appearance` | How it is printed |  |
| `lyrics` | The lyrics |  |

A complete file:

{{score file}}

{{cut file {}}

## Reading

- Read `format_version` first. Refuse a version you do not know; do not read it as another version.
- The fields of every object are fixed. An unknown field, a repeated key, `null`, a value of the wrong type or a reference to nothing is an error. Say where in the file it is.
- The order of fields, spaces and line breaks carry no meaning.
- If `derivation_rules` names a set you do not know, read the content as usual, use `standard/1` for the values left out, and tell the user that the result may differ from what the author meant. Keep the name when you write the file back.

## Writing

The same content has exactly one canonical form. Two files can be compared directly, and version control shows only the lines that changed.

- UTF-8, LF line ends, one line end at the end of the file.
- Fields in the specified order. Where a line ends is specified too.
- Fractions in lowest terms: `"1/2"`, not `"2/4"`.
- Optional fields without content are left out.

A reader accepts other forms as long as their meaning is clear, and a writer puts them into the canonical form. These two lines have the same content. The second is canonical:

```json
{"type": "4", "note": "C5", "cue": false}
{"note": "C5", "type": "4"}
```

## Values left out

There are two kinds, and a writer treats them differently.

|  | Example | If the author wrote the same value |
| --- | --- | --- |
| Fixed default | `cue` is `false` | Leave it out. Writing it makes no difference |
| Given by a rule | Stem direction | Keep it. The result of a rule changes with other content; a written value means the author fixed it |

See [Appearance and derivation](site:guide/appearance).

## Metadata and printed texts

Nothing in `metadata` is printed. The title and names to print go into `page_texts`. The two are independent, so a title may read differently in each. Remarks of the author, for example on a correction, go into `metadata.remarks`.

```json
"metadata": {"remarks": "Measure 12 corrected from the first edition", "title": "Minuet in G major"},
"page_texts": [
  {"role": "title", "text": "Minuet"}
]
```

## Related

{{fields Document.format_version Document.metadata Document.page_texts Document.derivation_rules}}
