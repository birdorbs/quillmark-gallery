---
area: engine
severity: friction
quill: syllabus
title: An email autolink in Markdown becomes a link without mailto:, which a viewer cannot open
---
In a `richtext` field, `<access@ferncliff.example>` prints the address underlined as a link, but the PDF's link annotation has `/URI (access@ferncliff.example)`, with no `mailto:` scheme. A viewer treats it as a relative file or web address, so the click fails. CommonMark says an email autolink's destination is `mailto:` plus the address.

Reproduction: `accessibility: "Contact <access@ferncliff.example>."` in the syllabus; `pdftotext`/a PDF parser shows the URI without `mailto:`. `[access@ferncliff.example](mailto:access@ferncliff.example)` gives the right URI.

Did instead: the example writes the address as an explicit Markdown link. Writers who type the short form get a dead link with no warning.

Would have helped: autolinks given `mailto:` as CommonMark specifies, or a warning on a link with no scheme.
