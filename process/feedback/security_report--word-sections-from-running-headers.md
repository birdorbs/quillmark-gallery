---
area: docx
severity: papercut
quill: security_report
title: A header that differs from page to page becomes next-page sections in Word, without a warning
---
A running header that names the finding a page continues ("F-07, continued") exports as one Word section per run of equal headers, each starting on a new page. The headers are right, but the page breaks of the PDF are now fixed in the Word file: text added before one leaves a short page. No `docx::` warning says so, and the plate cannot give Word a plain header, since nothing tells it which format is being rendered.

A warning, or a hint in `qm.hints` that names the header Word should use, would help.
