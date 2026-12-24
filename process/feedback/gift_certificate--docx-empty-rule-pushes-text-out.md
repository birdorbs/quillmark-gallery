---
area: docx
severity: friction
quill: gift_certificate
title: Text under an empty ruled block vanishes in Word
---
In a placed block: a grid of two `block(height: 21pt, stroke: (bottom: ..))` with nothing in them, a caption under each, then a paragraph. With a name over each rule the paragraph is in the Word file as seen in LibreOffice. With the blocks empty the captions sit lower and the paragraph is not shown at all, since the text box is measured from the ink and is too short. No warning.

A no-break space in the empty block restores it. It is close to `certificate--docx-place-measured-from-ink`, but here a line of terms and conditions disappears.
