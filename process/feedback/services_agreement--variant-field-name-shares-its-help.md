---
area: engine
severity: papercut
quill: services_agreement
title: Two variants cannot both have an "amount" with help text of its own
---
`fees` is an enum whose `fixed` choice carries `amount` ("The whole fee for this SOW") and whose `monthly` choice also carries `amount` ("The fee for each month"). Both are `number?` with the same bounds; only `description` and `example` differ. The quill does not load: `quill::variant_field_collision`, every variant declaring a name must declare it identically.

The error is clear and says what to do. The type must agree, since the stored cell is one, but help text and an example describe the choice, not the cell. I renamed one to `monthly_fee`, so a reader of the data has two names for "how much".

Would have helped: requiring only `type`, `shape` and bounds to agree, and letting `title`, `description` and `example` belong to the variant.
