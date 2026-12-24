---
area: docx
severity: friction
quill: syllabus
title: Two lines of different sizes in one paragraph overlap in Word
---
A level-1 heading holding a 14 pt course code, `linebreak()`, then a 28 pt title (`text(top-edge: "cap-height")`, `par(leading: 0.4em)`) prints right in the PDF. In the `.docx`, seen through LibreOffice, the code's line sits on the title's capitals, with no `docx::` warning. The paragraph appears to take one line height for both lines.

Expected: a line height that holds the larger line, or a warning. Setting the code in a block of its own over the heading avoids it.
