---
area: docs
severity: friction
quill: invoice
title: A show rule that rebuilds a run from `it.text` silently drops the field's click
---
The billing kit let long values break with `show regex("\S{10,}"): run => run.text.matches(..).map(part => part.text).join(box())`. The page looks right, but the new strings carry the plate's span, so a long `reference` or `from.email` opened nothing, and only when the value was long enough to break, which no example shows. Six plates wrapped the field in `qm.region` to work around it.

Keeping the element works: `show regex("."): part => part + box(); run`. The Typst backend page could say it in one line beside `qm.ink`: a show rule may wrap or split the content it is given, but text rebuilt from `it.text` no longer belongs to the field. `check --regions` finds the fault only when it is handed a document with a long value.
