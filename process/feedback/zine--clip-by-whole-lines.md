---
area: typst-helper
severity: idea
quill: zine
title: No way to hold a fixed box's text to the lines that fit; the workaround costs the Word export
---
A zine page is a fixed box: words that overrun it must stop at the last whole line, not be sliced through a line by `clip: true`, and must not spill onto the neighbouring panel of the sheet. Typst has no "fill this box, drop the rest by lines". I flow the overrun into a second column outside a clipped box:

```typst
block(width: w, height: h, clip: true, outset: (bottom: descent),
  block(width: 2 * w + 10mm, height: h, columns(2, gutter: 10mm, body)))
```

and use it only when `measure` says the text overruns, because a `columns` in a box taller than its content makes the Word export report `docx::probes_disabled`, and any `columns` becomes `docx::columns_flattened`. The hidden column's text is also still in the PDF's tags and text layer.

What would help: a helper such as `qm.fit(body, height:, field:)` that lays out what fits by whole lines, drops the rest from the PDF entirely, and warns at `field`, so every fixed-box quill (cards, labels, zines, forms) gets the same behaviour and the same message.
