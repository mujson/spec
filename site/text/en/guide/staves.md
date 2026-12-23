# Staves and voices

This chapter describes how parts, staves and voices relate.

## Parts

A part is one instrument or one singer. It has one or more staves, listed from top to bottom, and one or more voices. Each voice names the staff it is normally on.

{{cut cross "parts": [}}

The instrument name is in `name`: `value` is the name, `text` is how it is printed (left out, the name itself), and `abbreviation` is what later systems print.

## Voices

A voice is a sequence of notes and rests, one after another. Notes that start together and last equally long can form a chord. Notes that move independently belong to different voices. In each measure, `voices` stores the content under the name of the voice. A voice without content can be left out.

A voice can start in the middle of a measure, after a `space`. A space prints nothing. To print a rest, write a rest.

{{score voices}}

{{cut voices "voices": {}}

When several voices share a staff, their order in the part decides which is the upper one: the stems of the first voice point up, those of the last point down.

## Notes on another staff

A note can be printed on another staff of the same part. Write `staff` in the note. It still belongs to its voice; only the place where it is printed differs.

{{score cross}}

{{cut cross "right": [}}

## Ossia

An ossia is an alternative printed next to a staff. It is written in `ossia` of the part and has its own staves and voices. `host` names the staff it accompanies, and `kind` says how it relates to it. The fields are described in [Fields](site:fields/parts#Ossia).

## What to check when reading

- The staff named by a voice or a note belongs to the same part.
- Every name in `voices` of a measure is a declared voice.

## Related

{{fields Music.parts Part.voices Note.staff Space.space Part.ossia}}

{{rules note_staff stem_direction}}
