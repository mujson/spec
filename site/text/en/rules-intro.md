# Derivation rules

These rules give what a file leaves out. A written value always comes first, and no rule changes it. The rules belong to the set `standard/1`, named by `derivation_rules` at the top of the file. Once the set is published, its rules do not change.

Each rule says what it gives and then lists the cases. If they are numbered, the first one that applies is used; if not, all of them apply. “Reads” lists what the rule uses, “Read by” the rules that use it. These pages explain the rules; the exact wording is in the [specification](site:spec/core#14-values-derived-for-the-content).

There are {{count rules}} rules on two levels. The {{count content rules}} **content** rules give what sounds, when and in which order; a program that only reads or plays a score needs no others. The {{count presentation rules}} **presentation** rules give what is needed to draw it. No content rule reads a presentation rule.
