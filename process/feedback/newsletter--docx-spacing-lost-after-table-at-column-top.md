---
area: docx
severity: friction
quill: newsletter
title: Every space after a table that opens a column is exported as zero
---
In a `columns(2)` flow, a bordered grid holding a nested grid (a notice with a date tile) lands at the top of the right column. Every paragraph after it in that column gets `w:spacing w:before="0"`: the contact box's rule touches the notice and its entries run together. With one line of text above the grid in the same column, the same blocks export 487, 79, 109 and 80 twips. `design/newsletter/fixtures/a4.md` shows it. No warning is raised.

Expected: only the space above the grid itself to be affected by the column top. An empty block between the two, `context`, and breakable or sticky variants made no difference. The brief records the limit.
