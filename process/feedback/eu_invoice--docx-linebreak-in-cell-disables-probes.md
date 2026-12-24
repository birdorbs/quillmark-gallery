---
area: docx
severity: friction
quill: eu_invoice
title: One plain linebreak in a right-aligned table heading turns off layout probes for the whole Word file
---
The line-items table took a heading `[Unit price \ excl. VAT]`, a plain `linebreak()`, in a right-aligned column. Word export then warned `docx::probes_disabled`, and the whole document suffered: amounts wrapped (`€8,400.0 / 0`), "Invoice" broke in two and the foot moved to a second page. The hint names `linebreak(justify: true)`, `pad` and `columns`, none of which the heading used, and no location, so finding it took fifteen bisecting renders. The same happened with a two-line heading in the VAT grid.

Expected: the probe to fail for that cell alone, or the warning to say where. Instead the headings became one string with a no-break space, and one a `box` of fixed width round a soft hyphen. A source position on this warning would have been enough.
