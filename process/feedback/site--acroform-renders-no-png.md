---
area: cli
severity: friction
quill: site
title: An acroform quill renders to PDF alone, so nothing in Quillmark can picture it
---
`quillmark render quills/sample_form/0.1.0 -o page.png` fails with `png is not supported by the acroform backend (backend::format_not_supported)`, hint `supported formats: pdf`; SVG fails the same way. The gallery's site shows every page of every quill as an image, and `scripts/references.mjs --update` writes `previews/<name>.png` the same way, so the official forms (w9, w4, i9) get no picture from Quillmark itself.

I expected `render -o x.png` to rasterise the filled PDF, as it does a Typst page.

Instead `scripts/site.mjs` renders the PDF and shells out to `pdftoppm` (poppler-utils), which the site workflow now installs with apt. `references.mjs` still writes no preview for an acroform quill.

A PNG path for the acroform backend would help, or failing that a line in `render --help` saying which backends write which formats.
