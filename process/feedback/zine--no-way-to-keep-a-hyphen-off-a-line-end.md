---
area: docx
severity: friction
quill: zine
title: A plate cannot stop a line breaking after a hyphen without Word changing the hyphen
---
The zine breaks a long address before its marks (Chicago 14.18), so that no line ends in a dot or a hyphen a reader copying it by hand takes for punctuation: "alder-street-birdwatchers" / "-collective.example". Setting each part in a `box` stops Typst's own break after a hyphen, but the Word export then turns every hyphen in a box into U+2011 (as `mutual_nda--docx-box-turns-hyphens-non-breaking.md` reports), so the address copies out of Word wrong. Every other wrapper tried (`link`, `strong`, `emph`, `underline`, `raw`, `highlight`, `smallcaps`, nested boxes, `box` around `move`, a hyphen that opens its own box) does the same; `text(costs: (hyphenation: ..))` does not price a break after a typed hyphen.

Reproduction: `aa#box("-bb")` in a paragraph exports to Word as `aa‑bb` with U+2011; `#box("aa")-#box("bb")` exports `aa-bb` but can break after the hyphen in the PDF.

Did instead: the plate boxes every part but leaves each hyphen bare between boxes, so the PDF can still end a line in a typed hyphen where Typst finds that break better, and the brief says so. The fixtures all break before the hyphen.

Would have helped: Word keeping U+002D in a box (a box's no-break is a layout fact Word reflows anyway), or a `qm.hints` mark that says "this box's characters are the text".
