---
area: docx
severity: papercut
quill: mutual_nda
title: Bottom strokes on cells either side of a column-gutter join into one line in Word, with no warning
---
The signature table has a rule under each party's cell and `column-gutter: 14pt` between them. In the PDF these are two rules, one for each signer. In the Word file they are one line across both parties. Nothing warns.

Word tables have no gutter, but an empty column the width of the gutter would hold the gap. I left it and recorded it in the brief, since adding the empty column in the plate would put an empty cell in every row of the PDF's tagged table.
