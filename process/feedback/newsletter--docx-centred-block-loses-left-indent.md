---
area: docx
severity: papercut
quill: newsletter
title: A centred narrow block exports with a right indent only, so the measure loses its left margin in Word
---
The one-column layout set the flow on a 4.75 in measure centred on the page: `align(center, block(width: 4.75in, align(left, flow)))`. The PDF is right. In the .docx every paragraph carries `<w:ind w:right="1836"/>` and no left indent, so the text starts at the left margin and runs 6 in wide. No warning was raised. `pad(x: 1.275in, flow)` with the inset computed from the paper width exports `w:left` and `w:right` both, and that is what the plate uses. A centred block of fixed width could export as equal left and right indents.
