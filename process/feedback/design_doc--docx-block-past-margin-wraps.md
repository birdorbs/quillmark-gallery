---
area: docx
severity: friction
quill: design_doc
title: A block wider than the text column is narrowed to the column in Word, which wraps a wide text diagram
---
The report kit lets a wide drawing in a code block run on into the right margin (`block(width: 450pt, raw)` in a column of 374 pt), so that a diagram of about 100 characters keeps its shape. The PDF is right. The Word file holds the paragraph to the page's margins, so every line wraps and the diagram is destroyed, with no `docx::` warning. `design/design_doc/fixtures/wide.md` shows it.

Expected: a negative right indent on the paragraph, or a warning. A table that runs into the margin the same way does keep its width in Word. Nothing was done instead; the brief records the loss.
