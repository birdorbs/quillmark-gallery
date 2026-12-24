---
area: docx
severity: papercut
quill: meeting_agenda
title: Text a repeated grid header prints only from its second page on is missing in Word
---
An agenda item longer than a page says "6, continued" on the next one: a `grid.header` whose cell is a `context` that is empty on the item's first page. The PDF prints it; the Word file reports `docx::ink_dropped`, "1 piece of text or image on page 4 is missing from the Word file". Word repeats one header row unchanged, so it could not vary, and the warning is right. A hint naming the cause (content that differs between repeats of a header) would save the search for it.
