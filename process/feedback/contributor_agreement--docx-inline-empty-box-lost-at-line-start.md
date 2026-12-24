---
area: docx
severity: friction
quill: contributor_agreement
title: An inline empty box with a bottom stroke disappears from Word where it begins a line
---
The agreements kit draws an inline blank as `box(width: 190pt, height: 0.7em, stroke: (bottom: ..), outset: (bottom: 2pt))`. In `quillmark render quills/contributor_agreement/0.1.0 --blank -o blank.docx`, opened in LibreOffice, the first of three (mid-line) shows. The two that fall at the start of a line in the PDF take no room and show no rule: the text reads "managed by (the "Steward")". No `docx::` warning says so.

Not checked in Word itself, so the fault may be LibreOffice's. I recorded it in the brief and point people to the PDF for the blank. A `docx::` warning, or an underlined run of the box's width, would have helped.
