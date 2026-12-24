---
area: engine
severity: friction
quill: recipe_card
title: qm.region on an empty box is not clickable, a transparent fill is
---
A card's `format` and a page's `paper` print nothing of their own, so I claimed the page's empty ground for them from `set page(background: ..)`. `qm.region("format", box(width: 100%, height: 100%))` and a `rect` with no fill reach nothing: `check --regions` still lists the field. `rect(.., stroke: none, fill: white.transparentize(100%))` works. Expected: a region over a sized empty box claims its area, or the docs say a claim needs painted content and name the transparent-fill idiom. A documented way to claim a choice that changes the whole page (size, paper, theme) would help every quill with a `paper` field.
