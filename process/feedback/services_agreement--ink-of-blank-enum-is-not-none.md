---
area: typst-helper
severity: papercut
quill: services_agreement
title: qm.ink of an unanswered enum is not none, so a blank-guard misses it
---
`kit.value(qm.ink(sow, "currency"))` draws a rule to write on when its argument is `none`, which works for text, dates and optional numbers. `currency` is an `enum` with no default. Unanswered, its ink is not `none`: the rule was missing and the blank form read "Amounts on this Cover Page are in  unless". Nothing warned; only looking at the blank page showed it.

Expected: a blank enum's ink reads `none`, as a blank text's does. Instead the plate tests the raw value first: `if sow.currency != "" { qm.ink(sow, "currency") }`.

Would have helped: the same `none` for every blank, or a line in the docs listing which types give it.
