---
area: engine
severity: friction
quill: certificate
title: A blank page for an empty list cannot be drawn with a row function
---
The certificate draws one page per row of `recipients`, and one blank page when the list is empty. A drawing function written with `qm.ink(row, "name")` has no row to be given then. A hand-made row `(name: "", on: none, "$path": "r.0.")` works for text, but `qm.ink(row, "on", "[year]")` fails with `ink: a display pattern applies to a date address, and "r.0.on" is not one`, though `on` is declared a date: the message is wrong, since the address is a date and merely has no value. Without `$path` every call asserts.

I pass `none` as the row and read it through a kit function `cell(row, key, ..pattern)` that guards. A `qm.blank-row("recipients")`, or accepting a pattern on a declared date with no value, would let one function serve both.
