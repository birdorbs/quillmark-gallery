---
area: docx
severity: friction
quill: resignation_letter
title: A placed block becomes a Word frame exactly as wide as its longest line, so the line wraps and is clipped
---
A sender block placed at the top of the page (`place(top + left, block(width: 100%, [name \ address \ email · phone]))`, through the letter kit's `opening`) exports as a frame cut to the longest line. LibreOffice sets that line a hair wider, wraps it, and the fixed-height frame hides what wrapped: "daniel@levesque.example · (401) 555-" and the rest of the telephone number is gone. `block(width: 100%)` did not widen the frame. `grid(columns: 1fr, ..)` around the same content did.

Expected: the frame keeps the width the plate gave the block, or takes a few points of slack and grows in height rather than clipping. Nothing warns that text may be lost, and it is text that disappears, not a line that moves. A line in the docx section of the plate docs naming the `grid(columns: 1fr)` form would have saved the search.
