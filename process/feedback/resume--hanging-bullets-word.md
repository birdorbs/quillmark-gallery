---
area: docx
severity: friction
quill: resume
title: A list that hangs in the page margin loses its hang in Word
---
`list(indent: -10pt, body-indent: 0.6em, ..)`, or the same list in `pad(left: -10pt, ..)`, hangs its bullets outside the text edge in the PDF. The Word export writes `<w:ind w:left="0" w:hanging="0"/>` for the level: the bullet lands on the margin, and the text is glued to it or pushed to the next tab stop. No `docx::` warning is raised. `lower/lists.rs` has `.min(left)` on the hanging indent, so a label can never start left of its column.

Expected: `w:left="0" w:hanging="200"`, which Word supports, or a warning.

Instead, the page margin is narrower by the hang and the whole body is padded back by it, and in a two-column grid the wide cell is widened the same way. It works, but a plate author would not guess it.
