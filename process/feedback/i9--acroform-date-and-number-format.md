---
area: engine
severity: friction
quill: i9
title: Acroform prints a date as 2027-01-04 and a number as 25.5, whatever the form asks for
---
A `date` field bound to a box prints ISO and a `number` prints its shortest decimal. Form I-9 prescribes mm/dd/yyyy in every date box, and a dollar amount wants `25.50`.

Did instead: the I-9's dates are `text` capped at ten characters, which loses the date picker and the check, so `13/45/2027` passes without a word. On the W-4 the first date of employment prints ISO and 25.5 prints as 25.5.

Would help: `format:` on a `Form.yaml` field, taking a date pattern or a number of decimals with grouping.
