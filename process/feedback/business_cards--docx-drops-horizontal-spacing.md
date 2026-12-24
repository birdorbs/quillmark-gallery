---
area: docx
severity: papercut
quill: business_cards
title: Word drops h() spacing inside a line
---
The card joins its phone and website with a middle dot set as `[#left#h(0.2em)~·~#h(0.2em)#right]`: no-break spaces hold the dot to both parts, and 0.2 em of `h` on each side gives it air. The PDF shows the spacing. The Word file, opened in LibreOffice, shows only the no-break spaces, so the dot sits tight against its neighbours; nothing warns.

A first version wrapped the dot and the right part in `box[#h(0.4em)·#h(0.4em)#right]` so that they would not part at a break. In Word that came out as a wide gap before the dot.

Expected: `h` of a fixed length inside a paragraph exported as character spacing or a fixed-width space, or a `docx::` warning that it was dropped.
