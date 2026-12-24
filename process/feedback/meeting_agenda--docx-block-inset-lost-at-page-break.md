---
area: docx
severity: papercut
quill: meeting_agenda
title: Consecutive blocks with an inset and a top rule run together in Word where the PDF breaks between them
---
Each agenda item was `block(stroke: (top: ..), inset: (y: 12pt), grid(..))`. In a six-page document, at the two places where the PDF starts a new page between items, the Word file (seen through LibreOffice) showed the item before and the item after with no space and no rule between them, since they no longer fall on a page break there. Items elsewhere were right. No `docx::` warning.

Moving the stroke and the inset from the block to the grid's cells kept them. The export could carry the block's own inset and stroke instead of what the page break left of them.
