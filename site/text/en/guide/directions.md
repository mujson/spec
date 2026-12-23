# Dynamics, tempo and text

This chapter describes what a measure contains besides notes. It is in `directions` of the measure, one list per kind.

{{score directions}}

{{cut directions "directions": {}}

| Kind | Content | Where it applies |
| --- | --- | --- |
| `dynamic` | Dynamics | `scope`; left out, the whole score |
| `tempo` | Tempo | The whole score |
| `text` | Other texts, such as pizz. or legato | `staff` says which staff it is on |
| `harmony` | Chord symbols, such as `Cmaj7/E` | `staff` |
| `figured_bass` | Figured bass | `staff` |
| `rehearsal` | Rehearsal marks | The whole score |

The position is in `at`. Left out, it is the start of the measure.

## Dynamics

`value` is the name of the dynamic, such as `p`, `mf` or `sfz`. A program reads the dynamic from it. What is printed follows from it as well; write `text` to print something else.

## Tempo

`bpm` is the number of beats per minute, and `beat` the note value of one beat; left out, a quarter note. A tempo with words only has no number. Do not turn Allegro into one.

To go back to an earlier tempo, point to it with `return_to`:

```json
"tempo": [
  {"return_to": "t1", "at": "2", "text": "a tempo"}
]
```

## Writing text

All printed texts use the same notation.

| Form | Printed |
| --- | --- |
| `*dolce*` | Italic |
| `**Fine**` | Bold |
| `${auto}` | What the record would print by itself, such as the dynamic sign or “♩ = 108” |
| `${segno}` | A musical symbol, by its SMuFL name |
| `\*`, `$$`, `\\` | An asterisk, a dollar sign, a backslash |

## Related

{{fields Directions.dynamic Directions.tempo Directions.text Directions.harmony}}

{{rules direction_placement direction_display_staff stacking_order}}
