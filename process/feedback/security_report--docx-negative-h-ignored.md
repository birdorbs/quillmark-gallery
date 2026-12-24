---
area: docx
severity: papercut
quill: security_report
title: A negative h() that hangs a heading's number is dropped, with no warning
---
A finding's title hangs its number in a left inset: `block(inset: (left: w), h(-w) + it.body)`. With the inset on the same block as a coloured top rule, the Word file (seen through LibreOffice) set the number at the inset and started the rule there too, so every finding stood indented from its own text. `quillmark check` and the export said nothing.

Moving the inset to a block inside the ruled one put the heading back at the margin, but the hang is lost: the second line of a long title starts at the margin. A left inset with a leading negative `h` is Word's hanging indent (`w:ind w:left w:hanging`), so the export could write it as that, or warn that it dropped the space.
