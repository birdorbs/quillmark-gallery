---
area: typst backend, docx export
severity: medium
quill: report
title: A table rebuilt inside `show table` fails PDF/UA and vanishes from Word
---

To fit a wide pipe table, a plate naturally writes `show table: it => table(columns: .., ..it.children)`. The new table's tag nests in the old one's, so the PDF fails PDF/UA-1, and the Word export drops the table without a diagnostic. The kit works around it by returning `it` and setting each cell's width from `show table.cell`.

A `docx::` warning when a table is dropped would show the loss, and a line in the plate guide, "restyle a table through its cells, never by drawing another", would prevent it.
