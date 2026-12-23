---
area: docx
severity: papercut
quill: report
title: Boxes set side by side with `h(1fr)` export to Word as a staircase; only a grid survives
---
The kit's facts strip first set its cells as inline boxes joined by `h(1fr)` inside a `stack` (so that cells could wrap onto further rows). PDF: one row, edge to edge. Word: each box became its own paragraph-like frame, stepped down and to the right, with no `docx::` warning. Rewriting each row as a `grid` whose `column-gutter` is `1fr` fixed it, and the row is a Word table.

Expected: a `docx::` warning where inline boxes on one line cannot be kept on one line, as `v(1fr)` already gets (`docx::spacing_dropped`), so the author learns it from `check` and not from opening the file.
