---
area: docx
severity: friction
quill: mutual_nda
title: An inline box with a stroke all round and text inside exports with only its top and bottom lines
---
A ticked checkbox was `box(width: 8.4pt, height: 8.4pt, stroke: 0.8pt, align(center + horizon, sym.times))` in a grid cell. In Word (seen through LibreOffice) the mark survived but the box had only a top and a bottom rule; the empty checkbox beside it, the same box with no text, kept all four sides. No `docx::` warning was raised, though the stroke was partly lost.

Drawing the mark with `place` before an empty stroked box exports both correctly, and that is what the kit does. I expected either a full paragraph or cell border, or `docx::shape_dropped`. A checkbox is common enough in forms that a line in the plate docs, or a `qm` helper that becomes a real Word checkbox, would help.
