---
area: docx
severity: friction
quill: memo
title: A table rebuilt inside a show rule vanishes from the Word file and breaks PDF/UA-1
---
To widen a Markdown table's last column to `1fr`, the letter kit returned a new `table(..)` from `show table: it => layout(area => ..)`. The PDF looked right, but `check --strict` failed with `typst::pdf_ua invalid table (Table) structure`, and the Word file dropped the whole table with `docx::ink_dropped`, leaving its height empty. The new table counts as nested in the old one.

The kit now keeps `it` and pads the last column's cells by the room left over. The Word table stays at its natural width.

What would have helped: a line in the Typst backend guide saying a show rule on `table` may restyle but not replace it, or a way to set the column widths of a Markdown table.
