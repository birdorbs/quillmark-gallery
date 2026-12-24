---
area: engine
severity: friction
quill: w9
title: A viewer redraws every box at its own automatic size, so the page seen is not the page rendered
---
Each text box is written with `0 Tf` (automatic size) and the file with `/NeedAppearances true`, so a viewer discards the engine's drawing. One box 13.3 pt high prints at 8.6 pt in the engine's picture and about 9 pt in pdfium. A box 11 pt high falls to a smaller step in pdfium than its neighbour of 11.5 pt. poppler enlarges text until descenders are cut at the lower rule ("Bindery", "Burlington,").

Did instead: made every one-line box at least 11.5 pt high and compared both pictures.

Would help: writing the size the engine chose into `/DA`, or leaving `/NeedAppearances` out where the baked appearance is complete.
