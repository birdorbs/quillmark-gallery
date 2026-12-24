---
area: docx
severity: blocker
quill: resignation_letter
title: A grid placed to the right of the text column exports with the column's offset as an indent inside its own cell, and its text vanishes
---
The dates stand in the narrow column, placed by the letter kit's `opening` (`place(top + left, dx: measure + gutter, block(width: aside, ..))`). Written as `grid(columns: 1fr, [label \ date ..])`, the recipe that gives a sender block at the left its slack (see `resignation_letter--docx-placed-frame-has-no-slack`), the frame reaches Word with a 1722-twip cell whose paragraphs carry `<w:ind w:left="7042"/>` and whose table carries `<w:tblInd w:w="-7042"/>`. 7042 is the distance from the frame to the edge of the text column. The paragraph is indented five times the width of its cell, and LibreOffice shows neither date. The PDF is right and nothing warns.

Expected: offsets inside a frame measured from the frame, or a `docx::` warning.

Instead the dates are plain lines over `place(line(length: 100%, stroke: 0.5pt + white))`. An empty `box`, `h(..)`, `block(width: 100%)` and an unstroked `rect` all left the frame exactly as wide as the longest date, which LibreOffice then wrapped and clipped. Only something drawn widened it.
