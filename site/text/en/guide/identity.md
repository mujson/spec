# Names, positions and ranges

This chapter describes how one place in a file refers to another.

## Names

`id` is the name of a record. It is optional, and needed only when something refers to the record.

- A record that is referred to must have an `id`.
- Keep every `id` that is written, even if nothing in this file uses it. Another file may.
- A name is unique in the score, contains no white space and no `@`, and is not `score`.

A program that has to tell unnamed records apart can number them internally. Do not write those numbers into the file. When an edit has to refer to an unnamed record, give it a name then.

Voices and staves normally have names, because a measure stores its notes under the name of the voice, and a voice says which staff it is on.

## Referring to a note

Write the name of the note. In a chord every note has its own name. Some things belong to the whole chord, such as its stem; for these, write the name of its lowest note. This slur runs from note `a` to note `d`:

{{cut curves {"id": "a"}}

{{cut curves "slur": [}}

## Referring to a position

| Form | Meaning | Used in |
| --- | --- | --- |
| `"at": "3/2"` | Position 3/2 in this measure. Left out: the start of the measure | Records inside a measure |
| `"m2"` | The start of measure `m2` | Records outside a measure |
| `"m2@3/2"` | Position 3/2 in measure `m2` | The same |
| `"m2@end"` | The end of measure `m2` | The same |

The unit, and how positions are computed, are described in [Time](site:guide/time).

## Referring to a range of measures

Write the names of the first and the last measure. Both are included: `["m1", "m4"]`.

## How far something applies

For dynamics, hairpins and similar content, `scope` names the part, staff or voice it applies to. Left out, it applies to the whole score.

{{score scope}}

{{cut scope "dynamic": [}}

`staff` is not `scope`: `staff` says which staff something is on, `scope` says how far it applies.

## Only on some passes

Where music is repeated, a note or a direction can belong to certain passes only. `times` lists them; see [Repeats and jumps](site:guide/routes).

## Related

{{fields Note.id Dynamic.at Dynamic.scope Note.times}}
