---
area: docx
severity: friction
quill: gift_certificate
title: A placed grid whose first cell holds large display type exports with a negative indent
---
In a placed block, a grid with `$150` at 58 pt in its first cell exports with `w:tblInd w:w="-367"`, a first column widened by the same 18 pt, and `w:ind w:left="367"` to bring the text back. LibreOffice ignores a negative table indent inside a text box, so the figure and all that follows stand 18 pt too far right. A headline at 21 pt in the same cell exports with an indent of 13.

An empty `0pt` column before it brings the indent back to 35. The left edge of the grid should be the table's edge.
