# Pitch

This chapter describes how to get the sound of a note, and where it is printed.

## Form

A pitch is a letter, an accidental and an octave. `C4` is middle C. The accidentals are `#`, `##`, `b` and `bb`.

It is always the pitch that sounds, and always written in full: with F♯ in the key signature, the note still says `F#4`. To play or analyse a note, nothing but the note itself is needed.

| Form | MIDI pitch |
| --- | --- |
| `C4` | {{midi C4}} |
| `F#4` | {{midi F#4}} |
| `A4` | {{midi A4}} |
| `Bb4` | {{midi Bb4}} |
| `Cb5` | {{midi Cb5}} |

A rest is `"note": "rest"`. The snare drum, which has no definite pitch, is `"note": "snare_drum"`. A chord lists its notes in `chord` and states the length once:

```json
{"type": "4", "chord": [
  {"note": "C5"},
  {"note": "E5"}
]}
```

## Clefs and key signatures

Clefs and key signatures are in `context` of a measure and apply from there on. A clef belongs to one staff. A key signature without `scope` applies to the whole score. It lists the altered letters, so it is not limited to the usual keys. Without a key signature nothing is altered.

{{cut file "context": {}}

A key signature affects only what is printed, not the notes. Whether an accidental is printed before a note follows from its pitch and the key signature; see {{rule accidental_display}}.

## Transposing instruments

Notes of transposing instruments are written at sounding pitch as well. `transpose` gives the interval from the printed note to the sounding one, and the printed note follows from it. For a clarinet in B flat it is `-M2`: it sounds a major second lower than printed. The key signature is the sounding key too.

{{score transpose}}

{{cut transpose "context": {}}

{{cut transpose "v1": [}}

## Octave lines

Notes under an octave line are also written at sounding pitch, and printed an octave away.

{{score octave}}

{{cut octave "octave_line": [}}

{{cut octave "v1": [}}

## Where a note is printed

From the pitch in the file to a line or space takes three steps: apply the transposition, then the octave line, then the clef.

## Related

{{fields Note.note MeasureContext.clef MeasureContext.key MeasureContext.transpose Spans.octave_line}}

{{rules written_pitch display_pitch signature_in_force accidental_display}}
