# MuJSON score format

MuJSON is an open format for music scores, based on JSON. It records the musical structure of a piece: notes, voices, repeats and endings. Values that are left out follow from fixed rules, so every file has exactly one meaning, and the same content is always written the same way. [Draft: format version {{version}} may still change.](site:spec/core#41-top-level-fields)

<div class="feat">
<div>
## One way to write each thing
The same content has only one way to be written, so the same score always gives the same file.
</div>
<div>
## Defaults by fixed rules
Values that are not written follow from published rules. Every program gets the same result, with no ambiguity.
</div>
<div>
## Clear musical structure
Repeats, endings, D.S. and Coda are written out explicitly, and the format fixes the order in which the music is played.
</div>
<div>
## Content apart from appearance
The music and the way it looks are recorded separately.
</div>
<div>
## Easy to check
Ambiguous writing is refused, and the checker shows where in the file a problem is.
</div>
<div>
## Rules from real scores
The derivation rules are drawn from real scores. They stay simple and cover the common cases.
</div>
</div>

## Example

<div class="link">
{{score start/minuet link label=The first two measures of a minuet}}
{{caption The first two measures of a minuet (BWV Anh. 114). The staccato dots were added for this example. Point at a note or a line to see what belongs together.}}
{{cut start/minuet link "measures": [}}
</div>

## Derivation

The file above does not say where the stems point, which notes are beamed, or on which side the staccato dots are. Rules give the answers, so programs that follow the same rules get the same result.

To get something else, write it. A written value comes before the rules. Here the first note of each measure has its stem up; everything else is the same. To point at these two notes, they first get the names `n1` and `n6`:

<div class="link">
{{cut start/minuet-stems link {"id": "n1"}}
{{cut start/minuet-stems link {"id": "n6"}}
{{cut start/minuet-stems link "appearance": {}}
{{score start/minuet-stems link label=The same two measures with the stems of both Ds up}}
</div>

The top of the file names the set of rules it uses:

{{cut start/minuet "derivation_rules"}}

[All derivation rules](site:rules)

## Files

The extension is `.mujson` and the encoding UTF-8. The format version is {{version}}, [a draft](site:spec/core#41-top-level-fields).
