---
area: docs
severity: papercut
quill: zine
title: qm.region wrapped around pdf.artifact claims nothing; it has to sit inside it
---
The zine's fold marks and printing line are PDF artifacts and should open the `guides` field when clicked. `qm.region("guides", pdf.artifact(kind: "other", marks))` left `main.guides` in `check --regions`' unreachable list; `pdf.artifact(kind: "other", qm.region("guides", marks))` reaches it.

The Write a plate page says "A footnote, float or #place is never claimed from outside. Put the qm.region inside it". An artifact behaves the same way, and is the natural wrapper for every mark a print quill draws (crop marks, fold lines, registration). Adding `pdf.artifact` to that sentence would have saved a round.
