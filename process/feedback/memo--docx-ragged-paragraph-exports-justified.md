---
area: docx
severity: papercut
quill: memo
title: A ragged body paragraph whose lines come out nearly even exports to Word justified
---
The letter kit sets `par(justify: false)`. In `quills/memo` the first paragraph of the example (four lines, the first three within a few points of the measure) arrives in `word/document.xml` with `<w:jc w:val="both"/>`, so Word stretches its words, while every other paragraph stays ragged. Nothing warns. It is also the paragraph that anchors the placed letterhead frames, so either fact may be the cause; I did not separate them. This looks like `report--docx-wrapped-heading-exports-justified` in ordinary body text, so any ragged quill can meet it.

Expected: `jc` follows `par.justify`. I changed nothing and recorded it in the brief.
