---
area: docx
severity: friction
quill: name_badge
title: A card drawn from placed content loses its height in Word
---
What happened: `name_badge` draws each 4 x 3 in badge (a `block(width: 4in, height: 3in)` cell of the `cards` kit's grid) from `place(top + left, dy: ..)` calls, so that every line sits on a fixed baseline. In the Word file each table row is `<w:trHeight w:val="3612" w:hRule="atLeast"/>` (2.51 in) instead of 4320 (3 in). LibreOffice then closes the rows up, and each badge's bar lands on the next badge's event line. The export raises no `docx::` warning.

Smallest reproduction: the `cards` kit README's badge plate gives rows of 4320, because its content flows. Replace its `front` with a block holding only `place(top + left, dy: 200pt, [x])` and the rows shrink. Adding `v(100%)`, a `v(1fr)`, or an empty `place(.., dy: 3in, box())` to the cell does not bring the height back.

Expected: a cell whose block has an explicit height exports that height, `exact` or at least `atLeast` that value, whatever its content.

What I did instead: left it, and recorded in the brief that the PDF is the file to print. One related saving: a `grid` inside the event line made each badge a nested table (14 tables on the sheet); a row of boxes keeps it to the kit's own.

What would have helped: the exporter taking a fixed-height block's height for its row, or a `docx::` warning saying the row's height was estimated.
