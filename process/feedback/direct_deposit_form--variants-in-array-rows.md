---
area: engine
severity: friction
quill: direct_deposit_form
title: An enum inside an array row cannot carry `variants`
---
Each account on a direct deposit form chooses how much it takes: the rest, a fixed amount or a percentage, and only the last two carry a figure. That is exactly what `variants` is for, so the schema first read:

```yaml
accounts:
  type: array
  items:
    type: object
    properties:
      deposit:
        type: enum
        values: [rest, amount, percent]
        variants:
          amount: { amount: { type: number } }
          percent: { percent: { type: number } }
```

`quillmark check` refuses it: "Field 'accounts[].deposit' declares 'variants' where a world may not open: an array element carries none. Variants apply to a card-level enum field or a typed dictionary's property." (`quill::variant_placement`).

What I did instead: one `figure: number` beside the enum, described as "the dollars or the percentage, as deposit says", read by the plate only for `amount` and `percent`, with a plate warning when the rest carries a figure. It works, but the schema no longer tells a model that the figure belongs to two of the three choices, and the editor shows the figure for the rest too.

What would have helped: variants on an enum inside an array row (a row is a typed dictionary too), or, failing that, the reference page saying under Variants that array rows are excluded, and why, before a writer designs around them.
