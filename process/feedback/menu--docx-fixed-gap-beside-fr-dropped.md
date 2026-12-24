---
area: docx
severity: friction
quill: menu
title: The Word writer drops a fixed gap that stands beside a `v(1fr)`, not only the fr push
---
What happened: the menu closes its last side with `v(21pt)`, `v(1fr)` and then the note, so the note sits at the foot in the PDF and, in Word, where the fr push cannot go, 21 pt under the last course. In the `.docx` the note's paragraph gets `w:spacing w:before="51"` (about 2.5 pt, the paragraph spacing alone), so it sits directly under the last dish. The 21 pt is lost along with the fr.

Smallest reproduction: `quills/menu/0.1.0` with `design/menu/fixtures/card.md`, rendered to `.docx`; read `word/document.xml` at "With love from both our families."

I tried four arrangements, and each gave the same `before="51"`: `v(21pt)` then `v(1fr)`; `v(1fr)` then `v(21pt)`; the gap as the note block's own `above: 21pt`; and the gap inside the note's block, as a leading `v(21pt)` or as an empty `block(height: 21pt)`.

Expected: `docx::spacing_dropped` says "what it pushed down moves up". I read that as the fr's share alone being dropped, and fixed spacing beside it kept, as it is between dishes.

What I did: kept `v(21pt)` and `v(1fr)`, and recorded under "What Word cannot hold" in the brief that in Word the note follows the last course closely.

What would have helped: keep the fixed part of a run of spacing that holds an fr, or let the plate name a Word-only gap.
