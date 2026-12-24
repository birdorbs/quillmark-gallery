---
area: docx
severity: friction
quill: eu_invoice
title: A block of fixed height holding a grid lands lower in Word, and what is placed after it does not follow
---
`window-head` of the billing kit draws a band as a `block(height: ..)` with an outset into the top margin, then a block with three `place`d parts: return line, address, facts. In Word, seen through LibreOffice, the band starts about 17 mm down instead of at the paper's edge, the grid in it sits lower, the monogram (a filled round box with text) disappears, and the placed address stays put, so the band's end runs behind it. No warning names any of this. The invoice's `band`, the same block with no fixed height, exports well.

Expected: the block at its height and the placed parts at their offsets, or a warning. The brief tells the writer to post the PDF. Not tried in Word itself.
