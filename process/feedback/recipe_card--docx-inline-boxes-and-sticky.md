---
area: docx
severity: papercut
quill: recipe_card
title: Inline boxes of stacks stack vertically in Word, and sticky blocks part
---
Two layout intents a plate states are lost in Word, through LibreOffice at least:

- A strip of facts written as inline `box(stack(label, value))`s joined by `h()` (so the PDF wraps between whole facts) arrives as one fact under another, a column six facts tall that pushed the card's front onto a second page. I now use a one-row `grid` when the strip fits, which Word keeps as a table row, and fall back to the boxes only when it wraps.
- A `block(sticky: true)` group heading that the PDF carries to the next page with its first row is left at the foot of page 1 in Word (`maximal` fixture).

A `docx::` warning for each, as other losses get, would have pointed at them before I opened the file.
