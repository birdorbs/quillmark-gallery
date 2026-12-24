---
area: docx
severity: friction
quill: event_ticket
title: An edge-to-edge sheet of tickets exports to Word with its fourth row on a second page
---
The event ticket's Letter sheet is eight 5.5 × 2.125 in cards from `cards.each-card(.., paper: "us_letter", landscape: true)`: four rows of 153 pt on a 612 pt page with no margin. The PDF is one page. The `.docx`, converted by LibreOffice (`soffice --headless --convert-to pdf`), puts six tickets on the first page and two on the second. Word itself was not tried.

What I could narrow down, counting tickets per page of the converted file:

- The kit alone, `each-card(range(8), i => block(width: 100%, height: 100%, inset: 5mm, [Ticket #i]), width: 5.5in, height: 2.125in, ..)`, keeps all eight on page 1, then adds an empty page 2.
- Each ticket is a two-column `grid(columns: (3.5in, 2in), rows: 2.125in, body, stub)`. With the stub cell replaced by plain text it keeps eight on page 1; with the body cell's 100 %-height block alone, or a one-word cell alone, it moves the fourth row; `stack(dir: ltr, ..)` instead of the grid is worse (four and four). The rows are written `w:hRule="atLeast"`, so whatever height LibreOffice adds to a cell's paragraphs pushes a sheet that fills the page exactly past its foot.

Expected: a Typst row of fixed height written as `w:hRule="exact"`, so a sheet that fits the page in the PDF fits it in Word. I recorded the loss in the quill's brief; a print shop's file is the PDF in any case.
