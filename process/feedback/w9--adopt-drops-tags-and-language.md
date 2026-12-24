---
area: cli
severity: friction
quill: w9
title: quillmark adopt loses the form's accessibility tags, language and metadata
---
The IRS and USCIS files are tagged PDFs with a language and a title. After `quillmark adopt`, `form.pdf` has no structure tree and no `/Lang`, and neither has the rendered form. The pages draw the same, and a screen reader gets much less.

Did instead: recorded it in `provenance.yaml`. Expected `adopt` to remove the widgets and keep the rest of the catalogue, or to print what it removed.
