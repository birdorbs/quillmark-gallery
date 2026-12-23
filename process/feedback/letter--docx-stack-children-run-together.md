---
area: docx
severity: papercut
quill: letter
title: Two text blocks in a `stack` export to Word as one run with no break, and nothing warns
---
The letterhead's contact details were `stack(spacing: 9pt, address, contact)`, each a few lines of small text. In the PDF they are two groups. In the Word file (seen through LibreOffice) the second group started on the first group's last line: "Providence, RI 02903(401) 555-0148". No `docx::` warning was raised. This looks like the same family as `invoice--docx-stack-loses-break-before-large-text`.

I replaced the stack with `block(above: ..)` per group, which Word keeps apart. The `stack` in the kit's `aside` (date over references, each a block) exported correctly, so it seems to be stacks whose children are inline text.
