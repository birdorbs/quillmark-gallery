---
area: docx
severity: friction
quill: invoice
title: Word export joins a stack's two children into one paragraph when the second is large text in a region
---
A labelled fact was `stack(spacing: 6pt, label, body)`. For most facts the export wrote the label, a `<w:br/>`, then the value. For the amount due, whose body is `qm.region("items", text(font: "Instrument Serif", size: 26pt, ..))` followed by an optional line, the label and the figure came out as two runs of one paragraph with no break, at one exact line height, so Word printed "AMOUNT DUE · USD$12,534.10" on one line and wrapped it. No `docx::` warning was raised.

I expected a `stack` child to start a new line in Word as it does on the page. Changing `fact` to two `block`s (`block(below: 6pt, label)`, `block(body)`) exported correctly. A note in the Word section of the plate docs that `block` exports more reliably than `stack` for vertical runs would have saved the detour, as would a warning when two stack children are merged.
