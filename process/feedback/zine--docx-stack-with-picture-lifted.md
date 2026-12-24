---
area: docx
severity: friction
quill: zine
title: A placed stack that holds a picture exports as a text box lifted above the page
---
A booklet page is placed as one block: `place(block(width: w, height: h, stack(dir: ttb, spacing: 4.5mm, heading, credit, align(center, image(width: ...)), words)))`. The PDF is right. The Word export writes one text box for it whose vertical offset is negative (−0.45 in on a half-letter page whose box starts at 0.5 in) and whose height is 8.7 in against the block's 7.2 in, though the picture inside it has exactly the PDF's size. In LibreOffice's rendering the heading is above the page and lost. No `docx::` warning is raised.

It needs all three of heading, picture and words: heading with picture, picture with words, or heading with words each export in place. The lift grows with the picture's width (a narrower picture of the same height lifted less), and is not caused by `clip`, the `align`, or a `measure` of the image's natural size, each of which I removed in turn.

What I did: placed each part on its own at the depth the parts above it leave (`place(dy: ..)`), which exports every part where the page has it. Expected the stack's text box to take the placed block's frame, as it does without a picture. A `docx::` warning when a text box's computed offset falls outside the page would have found this sooner.
