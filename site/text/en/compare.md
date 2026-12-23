# One passage in three formats

Every example is written in MuJSON, [MusicXML](https://www.w3.org/2021/06/musicxml40/) 4.0 and [MNX](https://mnx.formats.music/docs/), each as a complete file. MNX is a JSON format that a W3C community group is developing; it is not final. Point at a note or sign in the score to see the matching parts of the files.

## minuet | Notes | The first two measures of a minuet, right hand

The basics: clef, key signature, time signature, pitches, note values and staccato.

|  | MuJSON | MusicXML | MNX |
| --- | --- | --- | --- |
| Stem direction, if not written | Rule {{rule stem_direction}} | [`stem` is optional](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/note/); the documentation does not say how it is found | [Up to the reading program](https://mnx.formats.music/docs/mnx-reference/objects/event/) |
| Which notes are beamed, if not written | Rule {{rule beam_grouping}} | [`beam` is optional](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/note/); the documentation does not say how it is found | [Up to the reading program](https://mnx.formats.music/docs/mnx-reference/objects/support/) |
| Side of the staccato dot, if not written | Rule {{rule mark_placement}} | [`placement` is optional](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/staccato/); the documentation does not say how it is found | [Up to the reading program](https://mnx.formats.music/docs/mnx-reference/objects/placement/) |

## piano | Two staves and a chord | The first two measures of a minuet, both hands

One staff for each hand. The left hand begins with a chord of three notes.

|  | MuJSON | MusicXML | MNX |
| --- | --- | --- | --- |
| Chord | One record: the note value once, with the notes inside | [One `note` per pitch](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/chord/), with `chord` from the second on; each states the note value | [One `event`](https://mnx.formats.music/docs/mnx-reference/objects/event/): the note value once, with the notes inside |
| Staff of a note | Stated once for the voice, and followed by its notes; a note on another staff says so | [`staff` in every note](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/staff/), if the part has more than one staff | [`staff` once for each voice in each measure](https://mnx.formats.music/docs/mnx-reference/objects/sequence/) |
| From the right hand to the left | Each voice has its own list | [`backup` goes back to the start of the measure](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/backup/) | Each voice has its own `sequence` |

## voices | Two voices | Two voices on one staff, the lower one descending by semitones

Two voices on one staff. The lower one descends by semitones, so sharps and naturals alternate.

|  | MuJSON | MusicXML | MNX |
| --- | --- | --- | --- |
| Printed accidentals, if not written | Only the pitch is written; rule {{rule accidental_display}} | [`accidental` is optional](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/note/); the documentation does not say how it is found | [Up to the reading program](https://mnx.formats.music/docs/mnx-reference/objects/note/) |
| Stems of the two voices, if not written | Rule {{rule stem_direction}}: up for the upper voice, down for the lower | [`stem` is optional](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/note/); the documentation does not say how it is found | [Up to the reading program](https://mnx.formats.music/docs/mnx-reference/objects/event/) |

## tuplets | Tuplets and grace notes | Two triplets and a grace note

Two triplets, one beamed and one not. There is a grace note before the C.

|  | MuJSON | MusicXML | MNX |
| --- | --- | --- | --- |
| Ratio of a tuplet | Once for the group, as `"3:2"` | [In every note](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/time-modification/) | [Once for the group](https://mnx.formats.music/docs/mnx-reference/objects/tuplet/) |
| Bracket, if not written | Rule {{rule tuplet_bracket}}: none if one beam joins exactly the group | [Up to the reading program](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/tuplet/) | [Defined: printed only without a beam](https://mnx.formats.music/docs/mnx-reference/objects/tuplet/) |
| Grace note | Inside the note it belongs to | [A `note` of its own](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/grace/) before the main note | [An item of its own](https://mnx.formats.music/docs/mnx-reference/objects/grace/) before the main note |

## slurs | Slurs and dynamics | Three measures from soft to loud, with a slur and a tie

One slur and one tie, with a crescendo from soft to loud.

|  | MuJSON | MusicXML | MNX |
| --- | --- | --- | --- |
| Slur | One record that names the first and the last note | [Marked on both the first and the last note](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/slur/) | [In the first note, naming the last](https://mnx.formats.music/docs/mnx-reference/objects/slur/) |
| Tie | One record that names both notes | [On both notes, once for the sound and once for the print](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/tied/) | [In the first note, naming the second](https://mnx.formats.music/docs/mnx-reference/objects/tie/) |
| Side of the slur, if not written | Rule {{rule slur_placement}} | [`placement` is optional](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/slur/); the documentation does not say how it is found | [Up to the reading program](https://mnx.formats.music/docs/mnx-reference/objects/slur-side/) |
| Side of the dynamics, if not written | Rule {{rule direction_placement}} | [`placement` is optional](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/direction/); the documentation does not say how it is found | [Up to the reading program](https://mnx.formats.music/docs/mnx-reference/objects/multi-staff-placement/) |

## repeats | Repeats | A measure followed by two endings

The first pass takes the first ending, the second pass the second.

|  | MuJSON | MusicXML | MNX |
| --- | --- | --- | --- |
| Where the repeat is written | One record with the range, the endings and the passes that use them | [On the barlines](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/barline/), start and end apart | [In the measures concerned](https://mnx.formats.music/docs/mnx-reference/objects/measure-global/) |
| Right end of an ending bracket | Rule {{rule ending_line_end}}: closed at a repeat, double or final barline | [Has to be written](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/ending/) | [Written with `open`](https://mnx.formats.music/docs/mnx-reference/objects/ending/); if it is not, the documentation does not say |

## lyrics | Lyrics | Two measures with two verses

One melody with two verses. The score has no repeat sign.

|  | MuJSON | MusicXML | MNX |
| --- | --- | --- | --- |
| Where lyrics are written | Apart from the notes, by word; each syllable names its note | [Inside every note](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/lyric/) | [Inside the note or chord](https://mnx.formats.music/docs/mnx-reference/objects/event/) |
| Hyphens within a word | They follow from the syllables of the word | [Each syllable is marked as a whole word, or its beginning, middle or end](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/syllabic/) | [Each syllable is marked as start, middle or end of a word; without a mark it is a whole word](https://mnx.formats.music/docs/mnx-reference/objects/event-lyric-line/) |
| Which line is sung on which pass, if not written | Rule {{rule lyric_round}} and {{rule strophic_repeat}}: the passage is sung twice, line by line | [Can be written with `time-only`](https://www.w3.org/2021/06/musicxml40/musicxml-reference/elements/lyric/); if it is not, the documentation does not say | The documentation does not say |

---

All three formats can state stem directions, sides and so on; these files do not. What is said about MusicXML and MNX follows their published documentation as of December 23, 2026. The MuJSON files are written in format version {{version}}; their rules belong to the set `standard/1`, named by `derivation_rules` at the top of the file.
