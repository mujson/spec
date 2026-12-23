# Time

This chapter describes how to get the position and length of every note.

## Unit

Positions and lengths are fractions of which a quarter note is 1, written as strings: `"1"`, `"3/2"`, `"1/3"`. Decimals cannot hold the length of a triplet exactly, so compute with fractions too.

This is time on the page. It does not depend on how fast the music is played.

## Measures

Measures are listed in order in `measures` and shared by all staves. The length of a measure follows from the time signature: 4 for 4/4, 3 for 6/8. A measure without `time` keeps the time signature before it.

A measure whose actual length differs says so in `length`. A pickup measure adds `"align": "right"`: the beats that are missing are the first ones.

{{score pickup positions}}

```json
{"time": "3/4", "length": "1", "align": "right", …}
```

## Length

| Form | Length |  |
| --- | --- | --- |
| `"type": "4"` | {{length {"type": "4"}}} | Quarter note |
| `"type": "8"` | {{length {"type": "8"}}} | Eighth note |
| `"type": "2", "dots": 1` | {{length {"type": "2", "dots": 1}}} | Dotted half note. Each further dot adds half of what the one before added |
| `"type": "breve"` | {{length {"type": "breve"}}} | Double whole note. `long` is 16, `maxima` is 32 |
| `"space": "3/2"` | {{length {"space": "3/2"}}} | A space; its length is written directly |
| `"type": "measure"` | The measure | Whole-measure rest |
| `"tuplet": "3:2"` | The sum of its items | The length of each item is multiplied by 2/3. In nested tuplets, multiply level by level |

## Position

The file does not state the positions of notes. Each voice starts at 0 at the beginning of the measure, and every item starts where the one before it ends. A chord is one item. The numbers below are computed positions.

{{score position positions two-rows}}

{{cut position "voices": {}}

One case needs care: a tremolo that alternates between two notes (`spans.tremolo` with `to`). Both notes state the length of the whole tremolo, and each takes half of it.

## Grace notes

Grace notes are written inside the note they belong to and take no time. `graces` come before the note, `tail_graces` after it.

{{score grace positions}}

{{cut grace {"note": "C5"}}

## Stating a position

Dynamics, texts and hairpins are not attached to a note, so they state a position: `at` inside a measure, and the name of the measure with a position outside it.

| Form | Meaning |
| --- | --- |
| `"at": "2"` | Position 2 in this measure. Without `at`: the start of the measure |
| `"m2"` | The start of measure `m2` |
| `"m2@2"` | Position 2 in measure `m2` |
| `"m2@end"` | The end of measure `m2` |

`"m1@end"` and `"m2"` are the same moment, but one is before the barline and the other after it. Keep them apart.

{{score at}}

{{cut at "dynamic": [ #1}}

{{cut at "hairpin": [}}

## Repeats

All these positions are positions on the page. With repeats, a measure is passed more than once; [Repeats and jumps](site:guide/routes) describes the playing order.

## What to check when reading

- A voice is not longer than its measure. It may be shorter; the rest is then empty.
- A tuplet is complete: the lengths in it, without its own ratio and those of the tuplets around it, add up to the first number of `3:2` times one note value, which may be dotted. Dots, the ratios of inner tuplets and the halving in two-note tremolos count.
- A tuplet does not cross a barline.
- A whole-measure rest is the only item of its voice in the measure.

## Related

{{fields Music.measures Measure.voices Measure.directions Music.spans}}

{{rules meter_in_force measure_duration duration position}}
