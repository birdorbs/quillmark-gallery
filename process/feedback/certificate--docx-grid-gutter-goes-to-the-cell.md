---
area: docx
severity: papercut
quill: certificate
title: A column gutter becomes part of the cell beside it, so bottom strokes join up
---
`grid(columns: (108pt, 1fr, 1fr), column-gutter: 20pt)` whose cells carry `stroke: (bottom: 0.5pt)` prints three separate rules in the PDF and one unbroken line in Word, because the gutter is added to the cell's width. Explicit empty columns of 20 pt fixed it. The export could emit the gutter as a column wherever a cell beside it has a stroke or a fill, or the docs could say so.
