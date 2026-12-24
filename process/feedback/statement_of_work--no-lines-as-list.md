---
area: typst-helper
severity: idea
quill: statement_of_work
title: No helper gives a `lines` field as an array of its lines
---
`customer_obligations` is one duty to a line, a natural shape for a writer and the one `services_agreement` already uses for the key. To number the duties, the plate walks the content's `.children` and splits it at `linebreak` and `parbreak`, twelve lines that depend on how the engine builds the content. `qm.str(..).split("\n")` is shorter but loses the click on each line.

A `qm.lines(dict, key)` returning one piece of inked content per line would cover addresses, signature blocks and lists of duties.
