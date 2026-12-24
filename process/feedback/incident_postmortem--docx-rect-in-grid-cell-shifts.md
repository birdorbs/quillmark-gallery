---
area: docx
severity: papercut
quill: incident_postmortem
title: A bar drawn in the last column of a grid exports a little high and past the margin
---
The first page draws four bars to scale, one to a row: a grid of `(auto, auto, auto, 1fr)` with `align: horizon`, whose last cell is `layout(space => pad(left: x, rect(width: w, height: 5pt)))`. In the PDF each bar is centred on its line and the longest ends at the text's right edge. In the Word file, seen through LibreOffice, each bar stands about 4 pt above the middle of its line and the longest runs about 7 pt past the margin. No `docx::` warning was raised.

Expected: the drawing at the cell's own horizontal origin, and the row's vertical alignment applied to it. I left it, since it reads correctly.
