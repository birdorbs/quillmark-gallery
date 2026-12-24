---
area: typst-helper
severity: papercut
quill: swiss_qr_invoice
title: A `qm.warn` returned where a value is expected fails far from the warning
---
A plate often works out a value or explains why there is none. `qm.warn` returns content, so this compiles until the faulty branch runs:

```typst
#let paid = if qm.str(d.code).len() < 9 { qm.warn("code", "Too short.") } else { (lines: ("a",)) }
#if paid != none { paid.lines.join() }
```

The error is `metadata does not have field "lines"`, at the use in the second line. It names neither `qm.warn` nor the field, and the writer never sees the warning that was meant for them.

Expected: some hint that the value is a warning. Done instead: the plate collects faults as `(field, message)` pairs and calls `qm.warn` on them once, in the body.

Would help: a sentence in the helper's documentation of `warn` saying that it returns content to be placed, with that pattern.
