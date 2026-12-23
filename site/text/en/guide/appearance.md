# Appearance and derivation

This chapter describes what decides how a score looks, and how a program treats values the file leaves out.

## Music and appearance

What changes the sound or the reading is in `music` and `lyrics`. What changes only the print is in `appearance`. Without `appearance` the music is the same. A program that needs only the music can ignore it, but has to keep it when it writes the file back.

## Form

`appearance` has one list for each thing that can be changed. Every row names its record in `of`. The first score below has no appearance. In the second, the four notes are beamed together and the first notehead has a colour.

{{scores plain appearance}}

{{cut appearance "appearance": {}}

Many rows share the same fields: `color`, `size`, `font`, `line_type`, `placement` (above or below), and `bracketed`.

## Where a value comes from

Values such as the direction of a stem or the side of a slur are found in this order:

1. The value written for this record.
2. For some values, a setting for the part or the whole score, such as `stem_policy` for stems.
3. Otherwise, the [derivation rules](site:rules).

## Deriving values

- The page of each rule lists what it reads and what reads it. There are no cycles, so one pass in order gives every result.
- Implement only the rules you need. A program that only plays needs no rule for stems.
- After a change, compute the values that depend on it again.

## Editing

- Do not write derived results into the file. A written value is one the author fixed; it no longer follows later changes.
- Write a value only when the user wants it fixed, even if it equals the result of the rule.
- When a record is deleted, delete the appearance rows that name it.

## What the format leaves open

How many measures fit on a line, how far a slur bends, and how wide notes are spaced are up to the engraving program. The format has no page coordinates.

## Rule sets

`derivation_rules` names the set of rules. `standard/1` is the standard set. It does not change once it is published; later changes get a new number. A set of your own is named after a domain you control, such as `com.example.house/3`.

## Related

{{fields Document.appearance Appearance.global Document.derivation_rules}}
