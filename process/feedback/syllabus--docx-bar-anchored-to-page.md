---
area: docx
severity: friction
quill: syllabus
title: Drawn shapes in the flow are anchored to the page at their PDF position, so they drift from their text in Word
---
The school kit's `bar` is a `block` of `place`d `rect`s under the syllabus's grading table. In the `.docx`, every segment is a `wp:anchor` with `<wp:positionV relativeFrom="page"><wp:posOffset>4802092</wp:posOffset>`, the segment's position on the PDF's page. Word lays out the text before it by its own metrics, so the bar stays at that height while the table moves. In the A4 fixture, LibreOffice draws the bar across the grade scale below the grading table (the US Letter example happens to land in place). No `docx::` warning.

Expected: a shape placed inside a block in the flow anchored to that block's paragraph (`relativeFrom="paragraph"`) with its offset from it, or exported inline, so it moves with its text. Did instead: recorded it in the brief and the kit README.
