---
area: docx
severity: friction
quill: security_report
title: A Word export of some 430 cards traps the engine, where the PDF of the same document renders
---
A security report of 432 short findings renders to PDF in 19 s; `-o x.docx` ends after 42 s with "The backend build trapped (unreachable)" and `runtime::backend_trapped`. 200 findings export in 19 s, twice the PDF's time. The hint says out of memory or stack, or a panic, and does not say which or at what size.

I expected an error that names the limit, or the export to work wherever the PDF does. `design/security_report/verify.mjs` splits its vectors into batches of 144 instead.
