## meter_in_force | Time signature in force

The time signature a measure is counted by.

1. The measure has a time signature: use it.
2. Otherwise: the most recent one before it.

## measure_duration | Length of a measure

How long a measure is by its time signature, with a quarter note as 1.

1. It follows from the time signature in force: 4 for 4/4, 3 for 6/8.
2. In free time there is no such length, so `length` must be written.

Where `length` is written, the measure has that length instead.

>> For example a pickup measure; written in the measure

## measure_count | Whether a measure counts

Whether a measure is counted in the measure numbers.

1. A pickup measure (shorter than its time signature, with `"align": "right"`) is not counted.
2. All others are.

>> Written in the measure, so that a pickup counts too

## measure_number | Measure numbers

The number of a measure.

1. A measure with `number_from` has that number.
2. Otherwise: start from the most recent `number_from` and add 1 for every measure that counts. Without one, start from 0, so the first measure that counts is 1.

Without `number_from`, a measure that does not count has the number of the one before it. `text` of a measure prints something else instead.

## duration | Duration

How long a note, rest or space lasts.

- A whole-measure rest: the length of the measure.
- A space: the length written, multiplied by the ratios of the tuplets around it.
- Anything else: the note value with its dots, multiplied by the ratios of the tuplets around it. A 3:2 tuplet multiplies by 2/3.
- In a tremolo between two notes, each note is multiplied by 1/2 as well.

For worked examples see [Time](site:guide/time) in the guide.

## position | Position

Where an item starts in its measure.

- The first item of a voice starts at 0.
- Every other item starts at the sum of the lengths before it.

Spaces count. Grace notes do not.

## note_staff | Staff of a note

Which staff a note is printed on.

1. The note has `staff`: use it.
2. Otherwise: the staff its voice is normally on.

>> This note is printed on another staff

## grace_staff | Staff of a grace note

Which staff a grace note is printed on.

1. The grace note has `staff`: use it.
2. Otherwise: the staff of the note it belongs to.

>> This grace note is printed on another staff

## repeat_rounds | Number of passes

How many times a repeat is played.

1. It has endings: the highest number of an ending.
2. It has none, and `rounds` is written: use that.
3. Neither: twice.

> The highest ending number is 3, so three times

With endings the number is not written, because the endings give it already.

## repeat_returns | Where a repeat returns

Where a pass ends and goes back to the start of the repeat.

- Without endings: at the end of the repeat, if it is played more than once.
- With endings: at the end of every ending used before the last pass.

## route_play_order | Playing order

The measures passed when the piece is played, in order.

- Go from the first measure onwards.
- At a jump whose arrival number matches, take it.
- At the end of a repeat with passes left, go back to its start.
- Skip endings that are not used on this pass.
- Stop after the last measure, or when a jump goes to the end.

For the details and examples see [Repeats and jumps](site:guide/routes) in the guide.

## pass_set_of | Repeat used for counting passes

When a note or a direction lists its passes, the repeat they are counted in.

1. `of` is written: the repeat it names.
2. Otherwise: the innermost repeat around it.
3. Outside any repeat: the visits to the measure are counted.

>> Counted in the repeat from m1 to m8

## pass_set_times | Passes of a note or direction

The passes on which a note or a direction appears.

1. `times` is written: use it.
2. Otherwise: every pass.

> The two dynamics have [1] and [2]

A chord and its grace notes share one value.

## lyric_round | Passes of a line of lyrics

The pass on which a line of lyrics is sung.

1. `times` is written: use it.
2. No other line of the same language has a syllable in the same place: every pass.
3. Otherwise: the first line of the language on the first pass, the second on the second, and so on.

> The first line on the first pass, the second on the second

>> This line is sung on both passes

The place is the innermost repeat around the note or, outside repeats, the measure. So a single verse under a repeat is sung each time, and two verses are sung in turn.

## lyric_extender_end | End of extender lines

How far the extender line of a syllable runs.

- Up to the next syllable, rest or space.
- With a single note: to the end of that note.

> The line of “Ah” ends before “so”; “long” has a single note

## strophic_repeat | Repeats given by verses

How a score is repeated that has several verses but no repeat signs.

1. Repeats or jumps are written: follow them; this rule is not used.
2. There is one verse: no repeat.
3. There are several: the measures from the first with lyrics to the last are repeated once for each verse.

> Two verses, so the passage is played twice

An introduction and a postlude are played once; an interlude is repeated with the verses. If the parts have different numbers of verses, or the verses form separate sections, the file is refused and needs written repeats.

## ossia_range | Range of an ossia

Where an ossia begins and ends.

- From the first note or rest on any of its staves to the last one. Spaces in between belong to it.

> The ossia begins on the third beat

## ossia_main_voices | Voices an ossia replaces

The voices of the main staff that are not played when the ossia is chosen.

1. `main_voices` is written: use it.
2. Otherwise: all ordinary voices on the staves it accompanies.

>> Replaces only v1; written in the ossia

## beat_grouping | Beat groups

How the beats of a measure are grouped. Beams break between these groups.

1. `grouping` is written: use it.
2. The upper number is a sum, such as 3+2/8: use the parts of the sum.
3. The upper number is divisible by 3, and is greater than 3 or the lower number is at least 8: groups of three units. Examples: 6/8, 9/8, 6/4, 3/8.
4. The lower number is at most 4, or the upper number is 1: groups of one unit. Examples: 2/4, 3/4, 4/4.
5. Otherwise groups of two units, and if the upper number is odd the last group has three: 2+3 for 5/8, 2+2+3 for 7/8.

> 6/8: groups of three
> 5/8: 2+3
> 3+2/8: as written

>> 5/8 grouped as 3+2

In a sum of time signatures, each is grouped by itself. A pickup measure is grouped as if its missing first beats were there.

## time_form | Form of a time signature

How a time signature is printed.

1. The form is written: use it.
2. With a meter: as a fraction.
3. Free time (`senza_misura`): not printed.

> A fraction

>> Printed as C

## multi_rest | Multi-measure rests

Whether consecutive measures of rest are combined or printed one by one.

1. The part states it: use that.
2. The score states it: use that.
3. Otherwise: one by one.

> One by one

>> Combined

Measures are combined only where every part rests. A time signature, key signature, repeat, tempo and the like start a new group.

## repeat_print_start | Start repeat sign

Whether a sign is printed where a repeat begins.

1. It is written: use it.
2. At the beginning of the piece: no.
3. Otherwise: yes.

> The first repeat begins the piece and has no sign; the second has one

>> A sign at the beginning too

## ending_line_end | Right end of ending brackets

Whether the bracket over an ending closes with a short downward line.

1. It is written: use it.
2. The repeat returns here: yes.
3. The ending is at a double barline, final barline or other special barline: yes.
4. Otherwise: no.

> The first ending returns and is closed; the last is not

>> The second ending is closed too

## page_text_area | Area of page texts

Whether a title, a name or another page text is at the top or the bottom of the page.

1. It is written: use it.
2. Copyright (`rights`): bottom.
3. Otherwise: top.

>> At the bottom

## page_text_alignment | Alignment of page texts

Whether these texts are at the left, in the centre or at the right.

1. It is written: use it.
2. Composer (`composer`): right.
3. Lyricist (`lyricist`) and arranger (`arranger`): left.
4. Otherwise: centre.

>> At the left

## transposition_in_force | Transposition in force

The interval by which an instrument currently transposes.

1. The most recent `transpose`.
2. If there is none, it does not transpose.

## written_pitch | Written pitch

How a note is written for a transposing instrument.

- Apply the interval of transposition backwards to the sounding pitch. With `-M2`, a sounding Bb4 is written C5.

> The file says Bb4, C5, D5, Eb5

## written_key_in_force | Written key signature

The key signature printed for a transposing instrument.

1. The transposition has `"key_signature": "none"`: no key signature.
2. The staff has a percussion clef: no key signature.
3. Otherwise: the sounding key moved by the same interval.

## signature_in_force | Clef and key in force

The clef and key signature of a staff at a given moment.

- Use the most recent ones.
- If no key signature was ever written, nothing is altered.

> The clef changes on the third beat; the last two notes are read in the bass clef

Within a measure, clefs at its start come first, then those after the barline, then those in the middle.

## ossia_staff_context | Clef and signatures of an ossia

The clef, key signature and time signature of an ossia.

- Clef: the most recent one written for the ossia; if there is none, that of the main staff.
- Key signature, time signature and transposition: those of the main staff.

## display_pitch | Printed pitch

How a note reads in its clef. It decides the line or space the note is on.

- Start from the written pitch.
- Under a line that raises the octave, print it that much lower; over a line that lowers it, that much higher.

> The file says C6, D6, E6, F6

## unpitched_staff_position | Position of unpitched percussion

The line or space for an instrument without definite pitch.

1. A position is written: use it.
2. The snare drum is where C5 is in the treble clef.

> Snare drum

>> The second note is printed where E5 is

## staff_height | Height on the staff

How high a note is on its staff. The bottom line is 0, and each line or space above adds 1.

- It follows from the printed pitch and the clef in force.
- Percussion uses its position on the staff.

> Heights 0, 1, 4 and 8

## accidental_display | Accidentals

Whether a sharp, flat or natural is printed before a note. Pitches are always written in full, such as `F#4`; this rule decides about the sign.

- Every letter in every octave on every staff has a current alteration.
- At the start of a measure it is the one in the key signature.
- If a note is altered differently, the sign is printed and becomes the current one. If not, nothing is printed.
- In the next measure, or after a change of key, start again from the key signature.
- A note tied from the one before has no sign. In a new measure it does not change the current alteration either.

> The second F♯ in a measure has no sign
> In the next measure the sign is printed again
> Octaves are independent
> With F♯ in the key signature the first has no sign; after a natural, the sharp is needed
> The tied note has no sign; the next one played needs it

>> F was sharp in the measure before, so a reminder is printed here

A sign that is needed cannot be removed; only reminders can be added. Notes played together, grace notes, cue notes, barlines inside a measure, and repeats and jumps have further details; see the [specification](site:spec/presentation#83-accidentals).

## notehead_filled | Filled noteheads

Whether a notehead is filled or open.

1. It is written: use it.
2. Half notes and longer: open.
3. Shorter notes: filled.

> Whole, half, quarter and eighth notes

>> A half note with a filled head

## voice_rank | Order of voices

The order of the voices on one staff. Stem directions use it.

- Only voices with content in this measure count. Rests are content.
- They are in the order in which the part declares them.

> The voice declared first is the upper one

A voice of an ossia printed on the main staff is placed among the others by its highest note. The whole range of the ossia counts for this, not only this measure, and grace notes do not count.

## overlap_voice_rank | Height of voices

Which voice on a staff is higher within a given range. Marks, dots and curves use it.

- Only voices with notes in this range count.
- They are ordered by their highest note, from high to low.
- If the highest notes are equal, the order of declaration decides.

For a mark or a dot the range is the length of its note, for a curve everything it spans. For an ossia printed on the main staff it is the whole range of the ossia, and there grace notes do not count.

## voice_side | Side of a voice

On which side the marks, dots and curves of a voice belong.

1. It is the only voice in the range: no side.
2. The highest voice: above.
3. The lowest voice: below.
4. A voice in between: the side its stem points to; without a stem, no side.

> Accents of the upper voice are above, those of the lower voice below

## shared_notehead | Shared noteheads

When notes of two voices coincide, whether one notehead is printed or two.

1. Same staff, same start, same printed pitch, and noteheads that look the same: one.
2. Otherwise: one each.

> An eighth note and a quarter note have the same notehead and share it
> A quarter note and a half note do not

Each voice keeps its own stem. If the numbers of dots differ, each set is printed.

## part_notation_policy | Settings for stems and beams

The setting a part uses for its stems and beams.

1. The part states it: use that.
2. The score states it: use that.
3. Otherwise: `standard`, which means the rules decide.

>> All stems up

`stem_policy` can be `force_up` or `force_down`. `beam_policy` can be `none`: no automatic beams.

## stem_direction | Stem direction

Whether a stem points up or down.

1. The direction is written: use it.
2. A beam between two staves: stems on the upper staff point down, those on the lower staff up, towards the beam.
3. Several voices on one staff: the first points up, the last down. A voice in between follows point 5.
4. A single voice: stems of grace notes before a note point up.
5. Otherwise look at the note farthest from the middle line. Below the line: up. Above or on it: down. Equally far on both sides: down. Notes under one beam are taken together.

> The distance from the middle line decides; the third note is on the line, so down
> Beamed notes together: in the first group the farther note is above, so down; in the second it is below, so up
> Two voices: the first up, the second down

>> The third note is written as `up`

Voices are counted by measure: a voice without notes or rests in the measure does not count. A `stem_policy` of the part or the score comes right after point 1.

## shared_stem.direction | Direction of a shared stem

Where the stem points when two voices share it.

1. The direction is written: use it.
2. The part or the score sets the direction of stems: use that.
3. Otherwise: treat the notes of both voices as one chord and look at the note farthest from the middle line.

> Two voices share their stems

>> Written as `down`

## beam_grouping | Beams

Which notes are joined by beams, and by how many.

- The number of beams to the previous note is written: use it.
- Neighbouring notes of one voice, on one staff and in one beat group, that both have flags are joined by as many beams as the one with fewer flags has.
- Rests, spaces, barlines inside a measure and shared stems break a beam.
- A group that spans more than eight steps is split.

> By beat group; an eighth and a sixteenth are joined by one beam
> A rest breaks the beam
> The first note is too far from the others

>> The third note is joined to the previous one by one beam

A group that spans too much is split at a multiple of an eighth note if possible. Nothing is joined in free time. Grace notes of one group are joined to each other. `beam_policy` of the part or the score turns automatic beams off.

## cross_staff_membership | Beams between staves

Whether a beam runs to another staff.

- Only written connections count. Neighbouring notes that are written as joined, and are on different staves, share a beam between the staves.

> The four notes are written as joined

No rule joins notes of different staves by itself.

## beam_hooks | Partial beams

Whether a short beam that belongs to one note points left or right.

1. The direction is written: use it.
2. First note of a group: right. Last note: left.
3. A sixteenth in the middle: towards the neighbour that starts closer to it.
4. In a tuplet, if only one neighbour belongs to the same tuplet: towards that one.
5. If the neighbours are joined by different numbers of beams: towards the side with more.
6. Otherwise look at where the note ends. At a multiple of twice its own value: left. If not: right.

> In the first group the short beam is on the last note and points left; in the second it is on the first and points right
> The sixteenth in the middle is closer to the next note, so right

>> Written as `left`

Point 3 is only for sixteenths without a dot and outside tuplets. The last point counts from the start of the beat group, or of the tuplet. For grace notes the side with more beams decides, and if they are equal, right.

## dot_placement | Position of dots

The space an augmentation dot is in.

1. Above or below is written: use it.
2. The note is in a space: that space.
3. The note is on a line and its stem is shared: the space on the side of the stem.
4. The note is on a line and there are several voices: the space on the side of its voice.
5. Otherwise: the space above.

> In a space, the dot is in the same space; on a line, in the space above
> The lower voice is on a line, so its dot is below

>> Written as `below`

## tuplet_bracket | Tuplet brackets

Whether a bracket is printed with the number of a tuplet.

1. It is written: use it.
2. One beam joins exactly the notes of the tuplet, from the first to the last: no bracket.
3. Otherwise: a bracket.

> One beam joins them all: no bracket
> No beam: a bracket
> The first item is a rest, which the beam does not include: a bracket

>> Beamed, with a bracket written

Nested tuplets are decided level by level. The notes of an inner tuplet belong to the outer one too.

## tuplet_placement | Side of tuplet numbers

Whether the number and bracket of a tuplet are above or below.

1. The side is written: use it.
2. All stems point down: below.
3. Otherwise: above.

> The stems of the first tuplet point up, those of the second down

>> Written as `above`

## tuplet_bracket_shape | Shape of tuplet brackets

Whether the bracket of a tuplet is straight or curved.

1. The tuplet states it: use that.
2. The part states it: use that.
3. The score states it: use that.
4. Otherwise: straight.

> Straight

>> Curved

## slur_placement | Side of slurs

Whether a slur is above or below the notes.

1. The side is written: use it.
2. There are several voices: the side of this voice.
3. The stems at both ends and in between point the same way: the side opposite the stems.
4. They do not: above.

> Stems up, slur below
> Stems down, slur above
> Both directions, so above
> Two voices, each on its own side

>> Written as `above`

Hammer-ons and pull-offs use the same rule. For a slur from a grace note to its note, the stem of the grace note counts. A note without a stem counts as if it had one.

## tie_placement | Side of ties

Whether a tie is above or below the notes.

1. The side is written: use it.
2. There are several voices: the side of this voice.
3. In a chord, ties of the upper half are above, those of the lower half below.
4. The middle note of a chord, and a single note: the side opposite the stem.

> Single notes: opposite the stem
> In a chord the top tie is above, the bottom one below, the middle one opposite the stem

>> Written as `above`

The curve of `let_ring` uses the same rule.

## tie_start_visible | First part of a tie

When several ties start from one note, which of them draws the first part of the curve.

1. It is written: use it.
2. There is only one: it does.
3. Some ties connect only after a jump: those that need no jump draw it, the others do not.
4. All of them need a jump: the one that ends earliest draws it.

>> This tie draws it too

An example is a note before two endings: on the first pass it is tied into the first ending, on the second into the second. A tie into an ossia and one into its main staff share the first part.

## arpeggio_unbroken | Arpeggios across staves

Whether the wavy line of an arpeggio on two staves is continuous or drawn on each staff.

1. It is written: use it.
2. The outer notes are on different staves: continuous.
3. They are on one staff: there is only one line.

> Continuous

>> One line for each staff

## mark_placement | Side of marks

Whether articulations, fermatas and other marks are above or below the note.

1. The side is written: use it.
2. A fermata, breath mark, caesura or `strong_accent`, a bowing or other technique, an ornament: above. `strong_accent_down`: below.
3. The stem is shared: opposite the stem.
4. There are several voices: the side of this voice.
5. A single voice: opposite the stem, or above if there is no stem.

> Articulations opposite the stem
> A fermata above
> Two voices, each on its own side

>> The first staccato dot is written as `above`

## stacking_order | Stacking order

When there are several marks on one side of a note, or several directions in one place, their order from near to far.

- One with a written rank takes that rank.
- The other marks, starting at the notehead: staccato, tenuto, accents, fingerings, bowings and other techniques, ornaments, scoops and falls, breath marks and caesuras, marks with your own text, fermatas.
- The other directions at one place on one staff and side, starting at the staff: figured bass, dynamics, text, chord symbols, tempo, rehearsal marks. Several of one kind keep their order in the file, the first nearest the staff. Above and below the staff alike, rank 1 is nearest the staff.

> Staccato is closest, then the accent, then the fermata

>> The accent is written as rank 1, closest to the notehead

Fingerings of one notehead on one side form a row and count as one.

## direction_placement | Side of directions

Whether dynamics, texts, hairpins and so on are above or below the staff.

1. The side is written: use it.
2. Texts, rehearsal marks, tempo, chord symbols, slides and glissandos: above.
3. Figured bass and pedals: below.
4. Dynamics, hairpins and other lines: above if the part has a single staff and lyrics, otherwise below.

> Instrumental: text above, dynamics below
> With lyrics: dynamics above

>> The dynamic is written as `above`

A wavy line that continues a trill is on the side of the trill.

## direction_display_staff | Staff of directions

Which staff a direction is printed on.

1. The staff is written: use it.
2. Tempo, rehearsal marks and the words of jumps: the first staff of the score.
3. Pedals: the last staff of the part.
4. Otherwise it follows from what the direction applies to. A staff: that staff. A voice: the staff of the voice. A part or the whole score: its first staff.

> Tempo and dynamics at the first staff, the pedal at the last

>> The dynamic is written for the lower staff

Only ordinary staves count, not those of an ossia.

## octave_line_placement | Side of octave lines

Whether an octave line is above or below the staff.

1. The side is written: use it.
2. It raises the octave (`8va`, `15ma`): above.
3. It lowers the octave (`8vb`, `15mb`): below.

> 8va above
> 8vb below

## harmony_style | Form of chord symbols

How the kinds of chords are written in chord symbols, such as major sevenths.

1. The chord symbol states it: use that.
2. The part states it: use that.
3. The score states it: use that.
4. Otherwise: `maj7`, `m`, `dim`, `m7b5`, `aug`, and letters for the roots.

> maj7

>> Major sevenths as a triangle

Each kind of chord is looked up separately.

## pedal_style | Pedal style

Whether a pedal is printed with signs or with a line.

1. The pedal states it: use that.
2. The part states it: use that.
3. The score states it: use that.
4. Otherwise: signs.

> Signs

>> A line

## pedal_print_release | Pedal release

Whether the release of a pedal is marked.

1. The pedal states it: use that.
2. The part states it: use that.
3. The score states it: use that.
4. Otherwise: it is marked.

> The release is marked with an asterisk

>> Not marked

For a line, this rule decides whether it ends with a hook. The release of the soft pedal is printed as tre corde.
