---
area: docx
severity: friction
quill: press_release
title: A filled block with width 100% comes out in Word narrower than the plate set it
---
The embargo band was `block(width: 100%, fill: accent, inset: ..)` inside a block 490 pt wide that reaches past the text column into the right margin. In the Word file (seen through LibreOffice) the filled band ended at the text column, about 354 pt, and its line of text wrapped, while a `block(width: 100%, stroke: (y: ..))` in the same place drew its rules at the full width.

Expected: the fill reaches as far as the rule does. `grid(columns: 1fr, fill: .., inset: ..)` with the same content exports at the full width, so the plate uses that and carries a comment saying why.
