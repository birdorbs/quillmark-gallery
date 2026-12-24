---
area: docx
severity: friction
quill: letter
title: A two-column grid inside a placed block collapses to one letter per line in Word
---
The references beside the address are a label and a value on one line, in a block set with `place`. Written as `grid(columns: (52pt, 1fr), ..)`, the Word file (opened in LibreOffice) set the value one letter to a line and lost the second row. No `docx::` warning was printed.

The kit writes each line as label, `h(..)`, value instead, which arrives whole, a few points higher than in the PDF.

What would have helped: the frame taking the width of the block it comes from, or a warning.
