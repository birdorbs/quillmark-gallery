---
area: docx
severity: friction
quill: gift_certificate
title: A fixed-height grid row exports shorter by its top and bottom room
---
A grid row of 252 pt whose cell holds `block(height: 100%, inset: (top: 43pt, bottom: 36pt), ..)` exports with `w:trHeight w:val="3561"` (178 pt) beside `w:tcMar` of 798 and 682 twips. `lower/tables.rs` takes the inferred margins off the height. LibreOffice counts the margins inside the row height, so three cards on a sheet close up from 252 to about 192 pt each, while the borders, anchored to the page, stay where they were: the text of card two prints over the border of card one. I have not tried Word itself. No `docx::` warning was raised, and `check --strict` passes.

Using `v()` or `place()` in place of the inset changed nothing, since the margin is inferred from the first and last line. I put a 1 pt line holding a no-break space on the head and the foot of each card, and the height came out as 5040. A height that includes the margins, or a warning that a fixed row was shortened, would have helped.
