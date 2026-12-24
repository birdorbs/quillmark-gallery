---
area: docx
severity: friction
quill: memo
title: A placed letterhead lands on page 2 when the table after it runs over a page
---
A plate opens with `block(height: ..)[#place(top + left, letterhead)]`, then a grid, then text. The drawing is anchored to the first paragraph after the grid, not before it. Where the grid runs on to page 2, so does the letterhead, printed over the running head; page 1 has none.

Expected: the anchor in the paragraph that already stands for the block's height, which the exporter writes before the table.

Did instead: a 1 pt paragraph holding a no-break space straight after the letterhead, pulled back with a negative `v`. `par(box())`, `sym.zws` and `hide[..]` also take the anchor but lose the gap above the table, because `lower/space.rs` `table()` sees no line before it.

Would help: a pending drawing anchored to the spacer that `table()` writes for the gap above a table that opens the body.
