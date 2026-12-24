---
area: docx
severity: friction
quill: gift_certificate
title: Placed text in the first row of a page-high grid is written 5.6 pt too high
---
Three like cards fill a page as rows of a grid, each 252 pt high: a 1 pt line, `v(250pt)`, a 1 pt line, and the text in `place(top + left, dy: 43pt, ..)`. In the blank form the cards are identical, yet the text boxes of the first have a `wp:posOffset` of 772338 and those of the second and third 843458, which is 71120 EMU or 5.6 pt more. The anchoring paragraph also has `w:before` 4777 beside 4889. In LibreOffice the first card's text rides up towards its border.

Expected the same offsets in each row. With the placed parts before the 1 pt line, the three agree but all stand about 6 pt low. No warning.
