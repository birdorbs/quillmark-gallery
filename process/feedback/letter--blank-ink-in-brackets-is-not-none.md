---
area: docs
severity: papercut
quill: letter
title: "`[#qm.ink(..)]` of a blank field is empty content, not none, so a `!= none` guard prints the label"
---
A kit component guarded its label with `if body != none`. The plate called it as `kit.reference[Your ref][#qm.ink(d, "your_reference")]`. For a blank field `qm.ink` returns `none`, but wrapped in content brackets it becomes `[]`, which is not `none`, so the blank form printed "YOUR REF" and "OUR REF" over nothing. `check --strict` passes, since nothing is wrong to the engine.

I expected the docs' blank-values table to warn about this, as it is the natural way to pass a field into a two-argument component. I wrote a `_blank(value)` helper in the kit that treats `none`, `""`, `[]` and `()` alike.

A `qm.blank(value)` helper in quillmark-helper, or one line in "Blank values" saying that `[#none] == []` and is not `none`, would have saved the round trip.
