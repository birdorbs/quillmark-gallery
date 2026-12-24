---
area: docx
severity: papercut
quill: press_release
title: A filled one-column grid of width 1fr in the page header comes out as wide as the text column
---
The embargo band at the head of later pages is `grid(columns: 1fr, fill: ..)` in a `box(width: 490pt)` in the page header. In the PDF it is 490 pt wide; in Word it is 354 pt, the text column, and its line wraps. The same grid in the page's body keeps its width. Writing the width out, `grid(columns: 490pt, ..)`, cured it.

Two more from the same page: a grid nested in a grid's cell clipped the logo inside it to half its height, cured by one flat grid; and a `block` with rules above and below lost the room under its text, cured by a `grid` with the same stroke and inset.
