---
area: engine
severity: papercut
quill: statement_of_work
title: A `lines` text field holding one plain line still warns when printed inside `par(..)`
---
`expenses` is `text` with `shape: lines`. Printing `par[*Expenses.* #qm.ink(d, "expenses")]` with a value of one line and no trailing newline draws `typst::compile`: "parbreak may not occur inside of a paragraph and was ignored". The hint is good and names the cause, but the value holds no paragraph break, so nothing in the document explains it, and it fails `check --strict`.

I expected a value of one line to arrive as inline content. I printed it in a `block` instead. Dropping the break around a single line, or a sentence in "Write a plate" saying that a `lines` field is always block content, would have saved the detour.
