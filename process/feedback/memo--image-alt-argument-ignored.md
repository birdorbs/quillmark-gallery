---
area: typst-helper
severity: papercut
quill: memo
title: "`qm.image(.., alt: ..)` still warns that the image has no alt text"
---
The memo's logo can be described by a field the document already has: `qm.image(d, "logo", decorative: false, alt: qm.str(d.organization), height: 36pt)`. With `organization: Calder & Wynn` and no `alt` in the image field, the render still warned `image::no_alt` at `main.logo`. The docs say `qm.image` takes "any named argument Typst's `image` takes" and that "an image whose field has no `alt` warns", so both sentences hold, but a writer is then asked for text the plate has supplied. I did not check whether the PDF carried the alt.

Expected: an `alt` given by the plate stands in for a missing one in the field. I marked the logo decorative and printed the name under it.
