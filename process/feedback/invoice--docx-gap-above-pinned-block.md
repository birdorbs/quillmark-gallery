---
area: docx
severity: papercut
quill: invoice
title: The space above a block pinned with v(1fr) is lost in Word along with the fraction
---
The billing kit pins a foot to the bottom of the last page with `v(-reserve)`, `v(1fr)` and then a block that opens on a full-width rule. The Word export drops the `v(1fr)` and says so (`docx::spacing_dropped`), which is expected. The 12 pt that stand between the fraction and the rule go too: seen through LibreOffice, the foot's rule sits directly under the last line of the totals. I tried the 12 pt as the block's `above`, as a `v(12pt)` after the fraction and as the block's top `inset`; all three print in the PDF and none changed the Word file. I did not isolate whether the negative `v` cancels them.

I expected a fixed length beside a dropped fraction to be kept. I left it as it is. It would help if the converter kept fixed spacing next to a fraction, or if the docs said which spacing survives.
