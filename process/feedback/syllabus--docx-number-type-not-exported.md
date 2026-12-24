---
area: docx
severity: papercut
quill: syllabus
title: text(number-type: "lining") does not reach the Word file, so a face with old-style default figures changes them
---
The school kit sets `number-type: "lining"` for all text. Vollkorn's default figures are old-style, so in the PDF the title "HORT 120: Growing Food in Small Spaces" has lining figures, while the `.docx` (viewed in LibreOffice) sets "120" old-style. `word/document.xml` holds no `w14:numForm` for any run.

Expected: `number-type` exported as `<w14:numForm w14:val="lining"/>` (and `number-width` as `w14:numSpacing`), or a `docx::` warning that it is dropped.

Did instead: nothing; the brief notes the difference. LibreOffice may ignore `w14:numForm` even when present, so this was not confirmed in Word itself.
