---
area: docs
severity: papercut
quill: invoice
title: AUTHORING.md asks for `paper` declared last, and the engine warns when an ungrouped field follows an object
---
The gallery's AUTHORING.md shared vocabulary says `paper` is "declared last". With `bill_to` and `from` as top-level objects, a `paper` enum after them draws:

```
[WARN] Field 'paper' on 'schema.main' is declared after the object 'bill_to', but draws above every panel. (quill::field_after_object)
```

which fails `check --strict`. I expected the two rules to agree. I declared `paper` as the last ungrouped field, before the first object. AUTHORING.md should say "last among the ungrouped fields", or the engine should let a trailing scalar draw below the panels, which is where a writer expects a rarely touched setting.
