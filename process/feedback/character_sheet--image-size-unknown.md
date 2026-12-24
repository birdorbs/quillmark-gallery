---
area: typst-helper
severity: idea
quill: character_sheet
title: qm.image could say a picture's pixel size, so a plate can warn about a low-resolution portrait
---
The sheet's optional portrait fills a 56 × 75 mm frame. A 45 × 60 px picture fills it too, upscaled, and prints as a soft blur; a writer gets no warning, because the plate has no way to read the attachment's pixel size (the bytes are the host's, and `qm.image` returns only the drawn image).

Expected: a helper such as `qm.image-info(qm.data, "portrait")` returning `(width:, height:)` in pixels, or `none`, so a plate can `qm.warn("portrait", "This picture is small for its frame and will print soft.")`.

Did instead: nothing warns; the brief records that small pictures print soft.
