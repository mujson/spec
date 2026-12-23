# Repeats and jumps

This chapter describes how to get the playing order. Repeats and jumps are in `music.routes`. A program follows these records, not the printed words.

## Repeats

A repeat names its first and last measure. Without a number it is played twice. Different endings are listed in `endings`, and `times` says on which passes each is used. The range of the repeat includes the last ending.

{{score endings}}

{{cut endings "repeat": [}}

Playing order, by the numbers of the measures: {{played endings}}.

## Jumps

In `jump`, `at` is where the jump leaves and `to` where it goes: `start`, `end`, or one of the places in `target`.

`times` says on which arrival it is taken; left out, on the first. The Fine below is passed the first time and ends the piece only after the return to the beginning, so it has `[2]`.

{{score fine}}

{{cut fine "jump": [}}

Playing order, by the numbers of the measures: {{played fine}}.

After a jump back, a passage that has been repeated already is played once, as on its last pass. To repeat it again, write `"replica": "con"` in the jump.

## Getting the playing order

1. Start at the first measure and go on from measure to measure.
2. At an ending that is not used on this pass, skip it.
3. At a jump, check the jump first. If `times` contains the number of this arrival, take it. If several jumps at the same place qualify, take the one written first.
4. If no jump is taken, and a repeat ends here with passes left, return to its first measure. A repeat with endings returns at the end of the ending used on this pass.
5. Stop after the last measure, or when a jump goes to `end`.

When a repeat contains another, the inner one starts again from its first pass on every pass of the outer one.

## Content on some passes only

Notes, dynamics, texts and hairpins can have `times`, the passes on which they appear. Inside several repeats, the innermost is counted. To count another, give its range of measures in `of`.

```json
"dynamic": [
  {"value": "f", "times": [1]},
  {"value": "p", "times": [2]}
]
```

## Choices left to the player

Some scores let the player choose whether to repeat, skip a passage, or repeat for as long as needed. Then `rounds` is `"optional"` or `"open"`, a jump has `"optional": true`, and notes that may be left out are in `music.omissions`. The format defines a default for each choice; a program can let the user choose otherwise.

## Several verses without a repeat sign

Some songs print several verses but no repeat sign. A rule then gives the number of passes; see [Lyrics](site:guide/lyrics).

## Related

{{fields Routes.repeat Routes.target Routes.jump Music.omissions}}

{{rules repeat_rounds route_play_order pass_set_times}}
