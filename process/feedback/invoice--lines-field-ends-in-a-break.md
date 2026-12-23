---
area: engine
severity: friction
quill: invoice
title: A `shape: lines` text value written as a YAML `|` block reaches the plate ending in linebreak() and parbreak()
---
`from.address` is `type: text, shape: lines`. Its example, and any document that writes it the usual way,

```yaml
address: |
  214 Wharf Street, Suite 3
  Portland, ME 04101
```

arrives as `sequence([ ], [214 Wharf Street, Suite 3], linebreak(), [Portland, ME 04101], linebreak(), parbreak())`. Printing the tax ID on the line after the address (`qm.ink(d, "from.address"); linebreak(); qm.ink(d, "from.tax_id")`) leaves an empty line between them. A `richtext` lines field ends in a `parbreak()` the same way.

I expected the block scalar's closing newline to be dropped, since `|` versus `|-` is not something a form writer or a developer serialising YAML thinks about. I wrote `kit.trimmed`, which pops trailing `linebreak`, `parbreak` and space children off the sequence, and use it wherever a lines field is followed by anything. Trimming trailing breaks in the engine, or a `qm.lines(dict, key)` that returns an array of line contents, would remove the need to walk `.children`.
