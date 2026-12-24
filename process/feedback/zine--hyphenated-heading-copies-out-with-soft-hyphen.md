---
area: engine
severity: papercut
quill: zine
title: A word Typst hyphenates copies out of the PDF with a soft hyphen in it
---
The zine's 13 pt heading "Rotkehlchenbeobachtung" (fixture `design/zine/fixtures/long-values.md`) is set with `text(hyphenate: true, ..)` and breaks as "Rotkehlchen-" / "beobachtung". The PDF's text for it is `Rotkehlchen\u00adbeobachtung` (pdftotext and pdfplumber both give U+00AD between the halves). Most apps hide a soft hyphen, but it is an invisible character inside a copied word: pasted into a search box or a file name, the word no longer matches.

Expected: the word as typed, with the inserted hyphen drawn but not in the text, as the PDF/UA ActualText of the hyphenated span could say.

Did instead: nothing in the plate; the brief records it. A plate cannot hyphenate without it.

Would have helped: Typst (or Quillmark's PDF step) giving a hyphenated word an ActualText of the unbroken word, or a note in the plate guide that hyphenation adds U+00AD to the copied text.
