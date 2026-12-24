---
area: typst-helper
severity: papercut
quill: security_report
title: A field loses its click region when a set rule wraps qm.ink and a show rule splits the text
---
A table cell held `{ set smartquote(enabled: false); qm.ink(row, "target") }` inside the report kit's `breaking`, a `show regex("\\S{30,}")` that joins the run back with empty boxes. For the row whose address is over 30 characters, `quillmark check --regions` said no click reached `main.scope[0].target`; the shorter second row was reached. The same cell without the `set` wrapper had been reached before. Not reduced further than the quill.

Expected the field to stay clickable, since its text is on the page. Claiming the whole cell with `qm.region(path, ..)` around it fixed it. A line in the Typst backend guide saying that a show rule may drop ink's region, and that `qm.region` restores it, would have saved the search.
