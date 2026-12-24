---
area: typst-helper
severity: friction
quill: zine
title: A footnote in a page drawn as a box lands on the sheet, and its Word text follows the hidden entry
---
The zine draws eight zine pages in boxes on one sheet. A `[^1]` in a page's body prints its note at the foot of the sheet, under a different zine page, and with a zero margin and full-height content it adds a PDF page. Nothing warns. `show footnote.entry: none` with zero `clearance` and `gap` frees the room, and the plate then prints each page's notes itself from `query(footnote)` between two marks.

Two surprises on the way. A body that cites a note twice holds a second `footnote` whose `body` is a label, so `show footnote: it => [ (#it.body)]` attaches that label to the text before it and the document stops converging. And with the entry hidden, Word export replaces whatever the `show footnote` rule draws with the bare mark, loses the note's text, and still warns "their text ends the section" (`docx::footnote_frozen`).

What would help: a section in "Writing a Plate" on footnotes inside boxes, and a `docx::` warning that says the text was dropped when the entry drew nothing.
