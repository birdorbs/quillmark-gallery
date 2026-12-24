---
area: docs
severity: papercut
quill: design_doc
title: "`qm.ink` of an empty array returns `()`, not `none`, though the ink table says a blank value gives none"
---
`#let goals = qm.ink(d, "goals")` followed by `if goals != none` printed the label "Goals" over nothing for a document with no goals. The table under "Print with ink" has two rows that both apply to an empty array: "an array of those: an array of their ink" and "a blank value: none". The first wins. `check --strict` passes, since nothing is wrong to the engine; I saw it only by looking at a fixture with non-goals and no goals.

I test `d.goals.len() > 0` instead. A word in the table ("an empty array gives `()`") would have been enough.
