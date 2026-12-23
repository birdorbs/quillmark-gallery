---
area: docx
severity: friction
quill: certificate
title: A placed table loses its top room and its last line in Word
---
`place(top + left, dy: .., block(grid(rows: (40pt, auto), ..)))`, with the first row's text at the bottom of its 40 pt cell. The export writes a text box whose offset and height are measured from the ink (the top of the text, 493.8 pt down and 47.7 pt tall), while the table inside keeps its 457-twip top cell margin. The empty room is counted twice: the table sits 23 pt too low and its last line (the signers' titles) falls outside the box and is not shown. No `docx::` warning was raised.

Expected the box to take the placed block's frame. I dropped the empty room from the row and kept it clear elsewhere. A fill-white quiet zone round a QR code moved the same way, by its inset.
