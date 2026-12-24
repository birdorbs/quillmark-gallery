---
area: engine
severity: friction
quill: year_calendar
title: An enum inside an array row cannot carry variants
---
A year calendar's marked days are rows of `label`, `day` and `kind` (holiday, event, birthday, anniversary). Only holidays and events take an end date (`through`), and only birthdays and anniversaries take `show_years`, so the natural schema puts each under `kind`'s `variants:`. Quillmark refuses it:

```yaml
marked_days:
  type: array
  items:
    type: object
    properties:
      kind:
        type: enum
        values: [holiday, event, birthday]
        variants:
          holiday: { through: { type: date } }
```

`error: Field 'marked_days[].kind' declares 'variants' where a world may not open: an array element carries none. Variants apply to a card-level enum field or a typed dictionary's property. (quill::variant_placement)`

I expected a variant to work in a row as it does on a card or an object property: the row is a typed dictionary too. What I did instead: `through` and `show_years` are flat row fields, every row shows both in the form and the JSON Schema, the descriptions say which kinds read them, and the plate warns when `through` is set on a birthday. A model reading the schema sees two fields it may fill wrongly. Variants in array rows, or a `ui` hint that hides a property unless a sibling enum holds one of some values, would have kept the form and the schema honest.
