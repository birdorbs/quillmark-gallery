---
area: docx
severity: friction
quill: recipe_card
title: Word keeps a real footnote where the plate has replaced the mark and hidden the entry
---
With `show footnote.entry: none` and `show footnote: it => super(..)`, the PDF prints only what the plate draws. In recipe_card (`note-parts`) the Word file still draws the footnote rule at the page's foot with bare numbers and no text. In zine with `output: pages` (`accents-and-notes`) the marks are frozen at document-wide numbers (2 and 3) where the plate restarts at 1 on each page, so marks and texts disagree. Expected: a mark the plate has replaced exports as the replacement, and no Word footnote is made for an entry that shows nothing.
