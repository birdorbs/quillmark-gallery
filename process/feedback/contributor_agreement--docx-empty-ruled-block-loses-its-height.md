---
area: docx
severity: friction
quill: contributor_agreement
title: An empty block with a bottom stroke loses its height, so a rule to write on moves up
---
On a blank form the agreements kit draws a rule to write on as `block(width: 100%, height: 11pt, stroke: (bottom: ..))` with no content. In the PDF there are 11 pt to write in above the rule. In the Word file, seen in LibreOffice, the rule sits just under the row's hairline, and where a checkbox line follows it in the same cell (Full name), the rule prints below the checkbox text instead of above it. No warning names it.

Seen with `quillmark render quills/contributor_agreement/0.1.0 --blank -o blank.docx`. Not checked in Word itself.

I left it, since the blank is meant to be printed from the PDF, and recorded it in the brief. Would have helped: exporting an empty block of fixed height as a paragraph of that exact line height with a bottom border, or a `docx::` warning.
