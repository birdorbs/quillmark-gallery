---
area: editor
severity: idea
quill: resignation_letter
title: A field left blank so the plate computes it looks unanswered in the form
---
`last_day` is blank in the ordinary case: the plate counts it from the notice and prints it. The form shows an empty `mm / dd / yyyy` box, the same as a date nobody has thought about, and only the help text says the page has it in hand. An invoice's due date has the same shape.

What would help: a way for the plate to report the value it used for a field, as `qm.warn` reports a problem, so the editor can show it as the field's placeholder ("October 16, 2026, counted"). `qm.region("last_day", ..)` already ties the printed text to the field.
