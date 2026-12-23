---
area: typst-helper
severity: friction
quill: invoice
title: qm.region on a field the schema lacks stops the render, which makes shared components brittle
---
The billing kit's `amount-due` claimed its figure with `qm.region("items", ..)` and its currency code with `qm.region("currency", ..)`, the field names ten sibling quills share. A sibling whose schema has no `items` (a statement with `entries`) failed to compile: `assertion failed: region: "items" is not a schema field address`. The claim is advisory in every other respect (`check --regions` reports and does not fail), so I expected a warning. I gave every kit component a `claims:` dictionary whose entries may be `none`, and documented that a plate must pass `none` for a field it lacks. A non-fatal form, `qm.region(field, body, strict: false)`, or a `qm.has(field)` test a package can call, would let a package claim a field where it exists.
