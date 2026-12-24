---
area: editor
severity: friction
quill: letter
title: Grouped fields always follow ungrouped ones, so a letter's "To" is twelfth in the form
---
In `quills/letter` the recipient (`to`, an `object`) is the first thing a writer fills, but the form draws every ungrouped field first and the groups after them, whatever order the schema declares. "To" sits collapsed below eleven fields, among them `fold_marks` and `paper`. I expected declaration order to hold, or a way to pull a group up. Flattening `to` would lose the shared party shape. A `ui:` key that places a group among the fields, or opens it by default, would have helped.
