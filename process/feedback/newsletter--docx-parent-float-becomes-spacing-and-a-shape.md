---
area: docx
severity: friction
quill: newsletter
title: A parent-scoped bottom float in two columns exports to Word as a huge space-before and a page-anchored shape, and overlaps the text
---
The newsletter's brief wanted its contact box as `place(bottom, float: true, scope: "parent", block(stroke: 1pt, ..))` under `set page(columns: 2)`, so it would span both columns at the foot of the last page. The PDF is right, and its tags keep source order. In the .docx:

- On a one-page issue the box became a first-page footer (`footerReference w:type="first"`, `titlePg`), which is not where it belongs once a second page exists.
- On a two-page issue its heading became a paragraph in the two-column section with `w:spacing w:before="11877"` (594 pt), its stroke a `wp:anchor` rectangle positioned from the page, and its two-cell grid a full-width table inside one column. LibreOffice drew the heading in the right column, the rectangle over the left column's text, and the table overflowing. No `docx::` warning was raised.
- Inside a `columns(2)[..]` call instead of page columns, the same float lost a grid cell ("PTA chair" vanished) in Word, and in the PDF sat under column one's content rather than at the page foot.

Smallest reproduction: page columns, 30 paragraphs, then the float above. I took the brief's fallback: the contact box ends the flow in one column, breakable between entries. What would have helped: a parent bottom float on the last page exported as a continuous section break and a one-column section (Word then balances the columns above it, which would be better than the PDF), or at least `docx::float_moved` saying the float could not be kept.
