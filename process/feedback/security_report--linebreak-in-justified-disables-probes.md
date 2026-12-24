---
area: docx
severity: friction
quill: security_report
title: One linebreak() in a justified paragraph makes a whole Word file lose its structure
---
A `linebreak()` between two parts of a one-line label, in a document with `set par(justify: true)`, gave `docx::probes_disabled` and `docx::unstructured_text` for the whole 19-page file: headings overlapped their rules and lines became paragraphs. The label was in the masthead; the message says "could not be measured fully" and names no place. It took a bisection of the plate over ten exports to find it. `parbreak()` or `h(1fr) + linebreak()` avoids it.

It would help if the warning named the block whose ink moved, and if one such block cost only its own structure.
