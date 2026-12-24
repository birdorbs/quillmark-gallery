---
area: docx
severity: friction
quill: event_ticket
title: An edge-to-edge sheet of tickets exports to Word with its fourth row on a second page, and a one-to-a-page ticket with a blank page after it
---
The event ticket's Letter sheet is eight 5.5 × 2.125 in cards from `cards.each-card(.., paper: "us_letter", landscape: true)`: four rows of 153 pt on a 612 pt page with no margin. The PDF is one page. The `.docx`, converted by LibreOffice (`soffice --headless --convert-to pdf`), puts six tickets on the first page and two on the second. Word itself was not tried.

What I could narrow down, counting tickets per page of the converted file:

- The kit alone, `each-card(range(8), i => block(width: 100%, height: 100%, inset: 5mm, [Ticket #i]), width: 5.5in, height: 2.125in, ..)`, keeps all eight on page 1, then adds an empty page 2.
- Each ticket is a two-column `grid(columns: (3.5in, 2in), rows: 2.125in, body, stub)`. With the stub cell replaced by plain text it keeps eight on page 1; with the body cell's 100 %-height block alone, or a one-word cell alone, it moves the fourth row; `stack(dir: ltr, ..)` instead of the grid is worse (four and four). The rows are written `w:hRule="atLeast"`, so whatever height LibreOffice adds to a cell's paragraphs pushes a sheet that fills the page exactly past its foot.

Expected: a Typst row of fixed height written as `w:hRule="exact"`, so a sheet that fits the page in the PDF fits it in Word. I recorded the loss in the quill's brief; a print shop's file is the PDF in any case.

## The print-shop page: a blank page after every ticket

`each-card(.., paper: none, bleed: 0.125in)` with a 5.5 × 2 in ticket exports a section whose `w:pgSz` is the trim size (7920 × 2880 twips; the bleed is dropped), one outer table per ticket, and after each table the paragraph Word requires, written `w:line="1" w:lineRule="exact"`. Through LibreOffice the table fills the page to its foot, so that 1-twip paragraph starts a page of its own: two tickets make four pages, the second and fourth empty. Expected: the paragraph after a table that fills its page carries no height of its own, or the page break goes on the table's last paragraph, so that one ticket is one page. A plate cannot set the ticket a hair shorter for Word alone, since nothing tells it the output is Word.

## A4: upright lines drawn on their side

On the A4 sheet (148.5 × 52.5 mm tickets) LibreOffice draws every vertical line, the placed `line(angle: 90deg, length: 52.5mm, ..)` division and the 2 mm ticks, rotated a quarter turn: the dashed division runs across the ticket. On the Letter sheet the same plate's lines are upright. Both are written as `wps:wsp` with `prstGeom prst="line"`, `a:ext cx="0" cy="<length>"`, and anchors of the same shape. Writing the line by its end point (`line(end: (0pt, 52.5mm))`) adds `flipV="1"` and changes nothing. Editing the A4 file by hand: `cy="1890000"` and `cy="1892000"` turn on their side, `cy="1895000"`, `cy="1900000"` and Letter's `cy="1943100"` stay upright, and once the division is upright the ticks are too. So this looks like LibreOffice's import rather than the export; Word itself was not tried. Noted in case the exporter can write a vertical line in a form LibreOffice reads reliably (a `rot` on a horizontal line, or a cell border for a line that runs a cell's full height).

