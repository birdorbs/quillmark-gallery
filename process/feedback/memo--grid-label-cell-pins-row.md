---
area: docs
severity: papercut
quill: memo
title: A list too tall for the page inside an unbreakable grid cell is cut off without a warning
---
`grid.cell(breakable: false)` around a value taller than the page runs off the foot of the sheet. `check --strict` and the render say nothing, and forty recipients became thirty-seven. One unbreakable cell also pins its whole row, so making only the value's cell breakable changes nothing.

Would help: a render warning where text prints outside the page box. It is the worst fault a document can have, and it is mechanical to find.
