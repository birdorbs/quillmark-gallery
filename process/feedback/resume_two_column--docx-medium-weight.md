---
area: docs
severity: papercut
quill: resume_two_column
title: The docs do not say Word keeps only some font weights
---
Roles set in Fira Sans Medium drew `docx::font_weight_flattened`: "Word shows Fira Sans's medium weight as regular", so the hierarchy vanished in Word. Zilla Slab Medium at 14 pt in the same document drew no warning. SemiBold exports as bold and keeps its look. The warning is good; the "Fonts" section of "Write a plate" should say to choose semibold or bold for hierarchy that must survive Word, since by then the fonts have been picked and vendored.
