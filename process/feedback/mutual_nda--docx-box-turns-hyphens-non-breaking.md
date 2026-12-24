---
area: docx
severity: friction
quill: mutual_nda
title: Text inside a box reaches Word with its hyphens replaced by U+2011, so an address copies out wrong
---
`#box("legal-notices@regional-office.example")` exports to Word as `legal‑notices@regional‑office.example` with U+2011 NON-BREAKING HYPHEN in `word/document.xml`. The PDF keeps U+002D. Copied from Word into a mail client, the address is invalid and looks right. Nothing warns.

Expected: the characters typed. Word can hold a hyphen that does not break without changing the text's meaning on paste, or the exporter could warn.

Did instead: kept text out of boxes and put an empty `box()` between the parts of a long address, which gives Typst a place to break and adds no character to either file.

Would have helped: a line in the Word section of the plate guide, or a helper such as `qm.breakable(text)` that offers breaks in an address without adding characters.
