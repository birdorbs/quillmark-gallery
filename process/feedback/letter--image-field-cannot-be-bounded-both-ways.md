---
area: typst-helper
severity: friction
quill: letter
title: Holding a writer's logo inside a box of fixed width and height needs two `qm.image` calls
---
A letterhead takes a logo of unknown proportions and must bound it in both dimensions (180 × 44 pt) while keeping it flush left. `qm.image(d.from, "logo", height: 44pt)` lets a banner run across the page; `width:` lets a tall mark grow down into the address.

What I did: the kit's `bounded(draw, width:, height:)` takes a function, calls `draw(height: ..)`, measures it in `context`, and calls `draw(width: ..)` instead when it is too wide. So a plate passes `mark: (..size) => qm.image(d.from, "logo", decorative: true, ..size)` rather than the image itself, which is an odd signature for a component. I did not try `width` and `height` together with `fit: "contain"`, because Typst centres the picture in the box and a letterhead needs it at the left edge.

A `qm.image(.., max-width:, max-height:)`, or a documented recipe for this, would let a component take plain content.
