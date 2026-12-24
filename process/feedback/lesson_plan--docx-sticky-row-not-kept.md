---
area: docx
severity: papercut
quill: lesson_plan
title: A sticky block is not kept with the next one in Word, so a heading row can stand alone at a page's foot
---
The school kit's `section-head` is `block(sticky: true, grid(columns: (1.4in, 1fr), heading(level: 2, [Sequence]), none))`, followed by the first phase's row. In the PDF the two move together. In the Word export (checked through LibreOffice) the heading row stays at the foot of page 1 and the phase starts page 2.

Expected: a sticky block exported with Word's "keep with next" on its paragraphs (or the table row), as Word can hold.

What I did: nothing; the brief records it under what Word cannot hold.
