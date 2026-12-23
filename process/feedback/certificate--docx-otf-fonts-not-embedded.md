---
area: docs
severity: papercut
quill: certificate
title: The fonts docs do not say that OpenType CFF fonts are left out of Word files
---
The quill first carried Fraunces as `.otf`. PDF was right; Word opened in a fallback face and ran onto six pages. The `docx::font_not_embedded` warning explains it well, but the Fonts section of the plate docs lists `.ttf, .otf, .ttc, .otc` as equals. One line there ("carry TrueType where the family offers it, since Word files embed only that") would save choosing twice.
