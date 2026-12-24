---
area: cli
severity: idea
quill: resume_two_column
title: Nothing shows the text order a rendered PDF extracts in
---
A two-column resume is judged by the text an applicant tracking system pulls out of it, so its reading order is part of the quill's correctness. `quillmark check` proves the page renders, is tagged and is clickable, but says nothing about order. The first draft passed `check --strict` while `pdftotext` read "Experience, Skills, Lakehead Freight Systems, Languages", because poppler took headings and entries level across the page for a table. The only way to find it was poppler itself and its source.

I wrote `design/resume_two_column/verify.mjs`, which compares the order of section headings. What would have helped: `quillmark render -f txt` (or `check --text`) printing the text in the tagged reading order, and a paragraph in "Write a plate" on what makes a multi-column page extract badly (level rows in two columns, zero-width spaces in addresses, flush-right dates).
