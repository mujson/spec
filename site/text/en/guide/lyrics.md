# Lyrics

This chapter describes how lyrics relate to notes. They are in `lyrics` at the end of the file, grouped by part and separate from the notes, so editing the lyrics leaves the notes alone.

## Words and syllables

A line of lyrics is a list of words, and a word is a list of syllables. Each syllable names its note in `note_id`. Hyphens within a word are not written; they follow from its syllables.

{{score lyrics}}

{{cut lyrics "lyrics": {}}

For a chord, write the name of its lowest note.

## One syllable on several notes

A syllable lasts as long as its note and the notes tied to it. When it goes on over further notes, write `"extender": true`; an extender line is then printed. Where it ends follows from a rule: before the next syllable, a rest or a space.

## Two words on one note

Write both in one syllable, with `${lyricsElision}` for the sign that joins them: `"me${lyricsElision}un"`.

## Verses

Each verse is a line. Where several lines of one language share a passage, the first is sung on the first pass, the second on the second, and so on. A line that is alone in a passage is sung on every pass. `times` states anything else. `language` separates languages, and each language is counted by itself.

```json
{"language": "de", "words": […]},
{"language": "de", "words": […]},
{"language": "en", "words": […]}
```

Here German has two verses, sung on the first and the second pass. English has one, sung on both.

If a score has several verses but no repeats or jumps at all, the measures with lyrics are repeated once for each verse, and an introduction and a postlude are played once. If repeats are written, they are followed.

## What to check when reading

- The note of a syllable belongs to the part and has a pitch.
- The syllables of a line are in the order of their notes.
- Two lines of one language do not use the same note on the same pass.

## Related

{{fields Document.lyrics LyricLine.words Syllable.extender LyricLine.language}}

{{rules lyric_round lyric_extender_end strophic_repeat}}
