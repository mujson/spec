# Marks and grace notes

This chapter describes what is attached to a note: articulations, ornaments, fermatas, fingerings and grace notes.

## Marks

Marks are listed in `marks` of the note, at most one of each kind. A mark without parameters is a name; one with parameters is an object.

{{score marks}}

{{cut marks "v1": [}}

| Kind | Examples |
| --- | --- |
| Articulations | `staccato`, `tenuto`, `accent`, `breath_mark` |
| Techniques | `up_bow`, `down_bow`, `harmonic`, `string` |
| Ornaments | `trill`, `mordent`, `turn` |
| Fermata | `fermata` |
| Let ring | `let_ring` |

In a chord, articulations and fermatas are written on the chord and belong to all of it. Ornaments and techniques are written on the note they belong to.

Whether a mark is above or below the note, and which of several marks is closest to it, follow from {{rule mark_placement}} and {{rule stacking_order}}.

## Fingerings

A fingering is a string in `fingering`. A change of finger is `"5-4"`. Several fingers are separated by spaces.

## Grace notes

Grace notes are written inside the note they belong to: `graces` before it, `tail_graces` after it. They take no time and do not move the notes that follow. `slash` puts a stroke through the stem. A grace can also be a chord.

{{score graces}}

{{cut graces "v1": [}}

The file states only the pitches and the printed note values. How long a grace note lasts, and from which note it takes its time, is up to the performance.

## Cue notes

A note with `"cue": true` is printed small and not played. It takes time as usual.

## Related

{{fields Note.marks Note.fingering Note.graces Note.tail_graces Note.cue}}

{{rules mark_placement stacking_order grace_staff}}
