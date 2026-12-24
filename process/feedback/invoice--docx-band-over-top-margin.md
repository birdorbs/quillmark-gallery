---
area: docx
severity: friction
quill: invoice
title: A block lifted into the top margin splits in Word, and its fill lands short of its content
---
The billing kit wanted a deep top margin for the running head of later pages, with the first page's cream band lifting its content 0.3 in into that margin. Either `block(fill: .., inset: (top: -0.3in), ..)` or `v(-0.3in)` before the block is right in the PDF. In the .docx the first table in the block becomes a floating table (`w:tblpPr`, `w:tblpY="-432"`), while the band's fill stays anchored to the paragraph after it with an offset from the page top. With the table floated out of the flow that paragraph rises, so in LibreOffice the fill ends about 50 pt above the end of its content. No `docx::` warning is raised.

The kit now keeps the band inside the body area (0.7 in top margin on every page). A warning for content above the body area, or a fill anchored to the page rather than to a paragraph below a floated table, would have shown it sooner. A first-page margin in Typst would remove the need.
