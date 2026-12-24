---
area: docx
severity: papercut
quill: letter
title: An auto-width table column exports a hair too narrow, and an amount breaks mid-number
---
A markdown table with a right-aligned `Amount` column (`auto` width, cell inset 0 on the left and 1.2em on the right) holds "$186,400" on one line in the PDF. In the Word file, seen through LibreOffice, it breaks as "$186,40 / 0" while "$4,200" fits. `design/letter/fixtures/maximal.md` shows it. I expected a column measured for its widest cell to hold that cell. No warning was raised. A point or two of slack on exported auto columns would cure it.
