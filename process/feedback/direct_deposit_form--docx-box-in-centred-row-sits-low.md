---
area: docx
severity: friction
quill: direct_deposit_form
title: A stroked block in a grid row with centred text exports about 2 mm low, and a 10 mm box under a label overhangs its table row
---
Two placement faults in the Word export, both seen through LibreOffice, neither with a `docx::` warning.

**A box in a centred row sits low.** The deposit row was one grid row, 8 mm tall, `align: left + horizon`, holding tick boxes with words and two empty write-on boxes (`block(width: 100%, height: 8mm, stroke: 0.5pt)`). The export gives every cell of the row the same margins (`<w:tcMar>` top 119, bottom 112 twips), which centre the words, and anchors each box as a shape at the top of its cell's paragraph, so each box starts about 2.1 mm below the row and its lower edge runs 2 mm into the next table. In this form it struck through the word "Checking" in every panel. Aligning just the box cells `left + top`, or letting the row height be `auto`, changed nothing: the margins stayed row-wide.

What worked: stroking the cells themselves (`stroke: (x, y) => if x in (4, 7) { rule }`) and dropping the block's stroke, so the box becomes the cell's borders. A side effect: an empty box no longer has ink of its own, so `qm.region` around it reaches nothing, and the plate claims the "%" sign for the field instead.

**A box taller than the default overhangs its row.** A grid of three label-over-box columns with 10 mm boxes (label 3.6 mm, gap 1 mm) exported with `<w:trHeight w:val="714">`, 12.6 mm, as if the boxes were 8 mm; the shapes hang 2 mm below the row. The same grid with 8 mm boxes exported 657 twips, 11.6 mm, also 1 mm short. The fixed `v(3mm)` and a `block(height: 3mm)` after the grid were both dropped, so the next table (the payroll band) touched the boxes. An empty trailing grid row, `rows: (auto, 3mm)`, survives as a table row and keeps the space.

Expected: the box placed where the PDF places it, the row as tall as its tallest cell, and fixed spacing between two tables kept. Failing that, a `docx::` warning naming the shape that leaves its cell would have saved a long look through `document.xml`.
