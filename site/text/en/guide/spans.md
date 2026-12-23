# Slurs and other spans

This chapter describes what extends from one place to another. Spans are in `music.spans`, one list per kind. Each has a `from` and a `to`.

## Ends: notes or positions

| Ends | Kinds |
| --- | --- |
| Names of notes | `tie`, `slur`, `glissando`, `slide`, `hammer_on`, `pull_off`, `voice_leading`, `tremolo` |
| The lowest and highest note at one moment (`bottom`, `top`) | `arpeggio`, `non_arpeggiate` |
| Positions in measures | `hairpin`, `pedal`, `octave_line`, `line` |

## Ties and slurs

They look alike but mean different things, so they are two kinds. A `tie` joins two notes of the same pitch: the second is not played again, the sound goes on. A `slur` does not change any length.

{{score curves}}

{{cut curves "spans": {}}

To get how long a note sounds, follow its ties and add up the lengths. A tied note can be tied again, and a tie can cross a barline.

## Hairpins and pedals

A crescendo or diminuendo is a `hairpin`; `kind` says which. A `pedal` runs from pressing to releasing. Both ends are positions, not notes.

{{score pedal}}

{{cut pedal "spans": {}}

To release the pedal and press it again at once, write two records. The `to` of the first and the `from` of the second are the same moment; the release comes first. For a pedal that is printed as a line, `changes` can list such points within one record.

## Text with a line

A `line` is drawn from one place to another and can begin with a text, such as `cresc.` with a dashed line. How the line looks is in `appearance`. It is printed content only: do not guess changes of dynamics from the text.

```json
"line": [
  {"id": "grow", "from": "m1", "to": "m2@end", "text": "*cresc.*"}
]
```

```json
"appearance": {
  "span": [
    {"of": "grow", "line_type": "dashed"}
  ]
}
```

## What to check when reading

- Notes at both ends belong to the same part. Only glissandos, slides, hammer-ons and pull-offs may join two parts.
- Tied notes have the same pitch, and in playing order the first sounds until the second begins.
- Where the ends are positions, the end is after the start. Only a wavy line may start and end in the same place.
- Pedals of one kind do not overlap within a part, and octave lines do not overlap on a staff.

## Related

{{fields Spans.tie Spans.slur Spans.hairpin Spans.pedal Spans.line}}

{{rules slur_placement tie_placement direction_placement}}
