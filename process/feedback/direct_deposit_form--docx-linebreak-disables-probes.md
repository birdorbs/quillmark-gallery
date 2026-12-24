---
area: docx
severity: friction
quill: direct_deposit_form
title: A `\` line break in a grid cell turns off Word's layout probes, and the hint points elsewhere
---
The Word export of the whole form warned `docx::probes_disabled` ("This document's layout could not be measured fully, so the Word file has less structure"), with the hint "A `linebreak(justify: true)` does this, as does a `pad` or `columns` alone in a box or cell taller than what it holds." The plate had a `pad`, so I chased it first, then the `columns`; neither was the cause.

Bisecting by truncating the plate found it: a forced line break in a two-line label, in a grid cell with `align: left + horizon` that is taller than the label:

```typst
#grid(
  columns: (24mm, 1fr),
  align: left + horizon,
  text(size: 9pt)[FOR PAYROLL \ USE ONLY],
  block(height: 9mm, stroke: 0.5pt)[Received],
)
```

Replacing `[FOR PAYROLL \ USE ONLY]` with `stack(spacing: 1.4mm, [FOR PAYROLL], [USE ONLY])` brought the probes back, and with them the structure: `docx::unstructured_text` went from 14 lines to none, and a header whose lines were joined with `linebreak()` stopped running its address into its phone number in Word.

What would have helped: the warning naming the element (or its page position) that stopped the probe, or the hint listing a plain `linebreak()` in a taller cell among the causes.
