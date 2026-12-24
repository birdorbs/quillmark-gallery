---
area: docs
severity: friction
quill: recipe_card
title: A qm.warn followed by return is silently dropped
---
`qm.warn` returns content that must be placed for the warning to fire. In a function such as

```typst
#let range-of(low, high) = {
  if high <= low {
    qm.warn("ingredients.0.quantity_to", "The top of this range is not above its bottom.")
    return low
  }
  ..
}
```

the `return` discards the warning. Typst prints only a generic `this return unconditionally discards the content before it` compile warning (on the hostile render, not on `check` of the example), and the plate warning never reaches the writer. I expected the warning to be a side effect, as its name reads. I wrote `return qm.warn(..) + low` instead. One sentence in "Warn that a value does not fit" (the warning is content, so place it or join it to what you return) would have saved the debugging.
