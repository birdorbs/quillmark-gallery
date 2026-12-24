---
area: docx
severity: friction
quill: swiss_qr_invoice
title: A filled block with an outset into the margin starts below the margin in Word, and white boxes placed over a picture vanish, neither with a warning
---
Two shapes that the PDF holds move or disappear in the Word file (seen through LibreOffice), and no `docx::` warning says so.

1. `block(width: 100%, height: 27mm, fill: cream, outset: (top: 18mm, ..), body)` at the head of the page bleeds to the paper's top edge in the PDF. In Word the fill and its text start 18 mm lower, so they run into an address placed by measure under it, and the page grows onto a second sheet.
2. A black box holding two white `rect`s, placed over an SVG image, arrives as the black box only, partly under the picture.

Done instead: the band is a `rect` placed at the page's corner with the text in a plain block after it, and the cross is an SVG image. Both then export in place, and the whole invoice keeps to one page in Word as in the PDF.

Would help: the outset exported as a shape behind the text, or a warning for each case; and a line in the docs that a placed `rect` or an image survives where an outset or stacked boxes do not.
