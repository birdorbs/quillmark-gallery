---
area: docx
severity: friction
quill: syllabus
title: A table row whose cells are unbreakable blocks gets no w:cantSplit, so Word splits it across pages
---
The school kit's `rows-table` wraps every cell in `block(breakable: false, ..)`, so in the PDF no row of the syllabus's schedule, grading or grade-scale table ever splits across a page. In the `.docx` of the syllabus example, only the rail's rows (a two-column `grid` inside an unbreakable `block`) carry `<w:cantSplit/>` in their `w:trPr`; none of the `table` body rows do. LibreOffice then splits the example's Week 5 row: "Week 5 / Watering, drainage and" at the foot of page 2, "Tue, May 4 / self-watering pots" on page 3, which parts a class's date from its topic.

Reproduction: `quillmark render quills/syllabus/0.1.0 -o example.docx`, then in `word/document.xml` 13 of 45 `w:tr` carry `w:cantSplit`; the 13 are the rail rows and the two header rows, none a body row of a `table`.

Expected: a row whose cells are all unbreakable blocks (or a `table.cell(breakable: false)`, if Typst grows one) exported with `<w:cantSplit/>`, or a `docx::` warning that the row may split. Did instead: recorded it in the brief's "What Word cannot hold".
