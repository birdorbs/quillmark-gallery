---
area: engine
severity: friction
quill: design_doc
title: The example document holds exactly one card of each kind, so a quill built on repeated cards cannot show the repetition
---
"Alternatives considered" is the part of a design document that most needs two or three entries, and it is a card because each entry has a title and prose. The example document is built from `Quill.yaml` with one card of each kind, so the page a visitor judges the quill by shows one alternative under a plural heading. An array of rows can hold as many example rows as the author writes; a card kind cannot.

I put five alternatives in a stress fixture, which nobody but the author sees. An `examples:` list on a card kind (each with fields and `$body`), or an example document file beside `Quill.yaml`, would let the example show the document as it is really used. A model reading the schema would also learn that several are expected.
