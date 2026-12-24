---
area: docx
severity: friction
quill: newsletter
title: Content wrapped in `pdf.artifact` exports to Word as an anchored text box at the end of the body, over other text
---
A pull quote repeats a sentence of its article, so the plate wrapped it in `pdf.artifact(block(stroke: (top: 1pt, bottom: 1pt), inset: (y: 9pt), ..))` to keep a screen reader from reading it twice. In the PDF it is right and reads as an artifact. In the .docx the paragraph that followed the quote got `w:spacing w:before="1625"`, and the quote itself was written as a `wp:anchor` text box inside the document's last paragraph, positioned from the page. LibreOffice drew it over the next paragraph. No `docx::` warning was raised. The same block without `pdf.artifact` exports as an ordinary paragraph with top and bottom borders, exactly as wanted.

I dropped `pdf.artifact`, so the quote is read twice by a screen reader, and recorded the trade in the brief. Expected: an artifact exports as the same paragraph it would be without the wrapper (Word has no artifacts), or a warning when it cannot.
