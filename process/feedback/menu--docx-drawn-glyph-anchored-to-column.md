---
area: docx
severity: papercut
quill: menu
title: A small drawn glyph in a line of text becomes pictures anchored to the column, so it drifts off its text in Word
---
What happened: the menu's spicy mark is a chilli drawn with three `curve`s in a `box(height: 0.8em, width: 0.78 * h)` that sits inline after a dish name ("Squash blossoms v 🌶"). In the `.docx` each curve becomes its own `wp:anchor` picture with `wrapNone` and `positionH relativeFrom="column"`, at the x offset the PDF had (`posOffset 2223478`). Word lays the text out with its own metrics, so the line moves and the pictures stay: in LibreOffice the chilli sits about an em to the right of "v", and in the key it sits on top of the gap before "spicy" instead of in its own place.

Smallest reproduction: `quills/menu/0.1.0`, rendered to `.docx` (the example); read `word/document.xml` for the first `<w:drawing>`, or look at "Squash blossoms" through LibreOffice.

Expected: an inline box becomes an inline picture (`wp:inline`), sized to the box, so it follows its text the way a glyph would. The box's width is already the drawing's width, so narrowing it, which the critic suggested, changes nothing.

What I did: left it, under `docx::rasterized` in the brief's "What Word cannot hold".

What would have helped: rasterize an inline `box` as one `wp:inline` picture, rather than one anchored picture per shape in it.
