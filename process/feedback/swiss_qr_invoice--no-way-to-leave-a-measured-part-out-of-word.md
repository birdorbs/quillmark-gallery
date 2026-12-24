---
area: docx
severity: idea
quill: swiss_qr_invoice
title: A part that must be exact is exported to Word all the same, and nobody is told
---
The foot of a Swiss invoice is a payment slip whose measures are prescribed to the millimetre. In the Word export, seen through LibreOffice, the invoice above it runs onto a second page and placed parts move. The slip still looks payable. The only notes are `docx::rasterized` and `docx::font_weight_flattened`; neither tells the writer that the slip should not be used from Word.

Expected: a way for a plate to say "this block is for the PDF only", with a note or a replacement text in Word. I found none in the docs, though I did not read them all. Done instead: the brief tells the writer to send the PDF. Not tried in Word itself.
