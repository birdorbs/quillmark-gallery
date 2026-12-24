---
area: docx
severity: friction
quill: resume_two_column
title: The space above a heading is lost in Word where the PDF set that heading at the top of a page
---
A heading is a block with `above: 18pt` and a rule on its top edge. Where the PDF puts it at the top of a page, Typst drops the space, and the exported paragraph has none. Word breaks its pages elsewhere, so the heading lands mid-page with its rule against the line above. See "Projects" on page 2 of `design/resume_two_column/fixtures/maximal.md` rendered to `.docx`.

Expected: the space the document declares, since Word drops space at a page top by itself. Tried, with no effect in Word: the space as the previous block's `below`, as a `v(18pt)` before the heading, and as a bottom inset on the previous block. The limit is recorded in the brief instead.

What would help: exporting a block's declared spacing where it was trimmed at a region break, or a helper that states a paragraph's Word spacing.
