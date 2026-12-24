---
area: engine
severity: papercut
quill: certificate
title: A text field keeps the spaces around a pasted value, and they move the line on the page
---
`name: " Ana Souza"`, as a list pasted from a spreadsheet gives it, prints through `qm.ink` with its leading space, so the name starts to the right of the edge the page hangs from. A value of spaces only does read as blank. A plate cannot trim ink: a show rule on `^\s+` also matches inside the text it is split into, so the kit reads the string, trims and curls it itself, and claims it with `qm.region`. Trimming a single-line `text` value on load, or a `trim` option on `qm.ink`, would do it for every quill.
