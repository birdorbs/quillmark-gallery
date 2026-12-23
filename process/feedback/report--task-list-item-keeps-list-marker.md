---
area: engine
severity: papercut
quill: report
title: A task-list item prints the list marker beside its checkbox, and the plate cannot tell it from an ordinary item
---
`- [x] Done` and `- [ ] Open` arrive as `list.item(body: context())`. With a plate that sets a list marker (`set list(marker: [–])`) each prints as "– ☑ Done": a dash and then the box. The item's body is an opaque `context`, so a show rule cannot recognise a task item to drop its marker, and `set list(marker: ..)` cannot depend on the item.

Expected: either the engine emits task items with no marker of their own (for instance as a `list` whose marker is the box), or the helper offers a way to recognise them (`qm.is-task(item)`), or the docs say what a plate should do. I left the dash and recorded it in the brief.
