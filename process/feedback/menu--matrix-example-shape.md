---
area: cli
severity: papercut
quill: menu
title: A nested matrix example of the wrong shape is reported thirteen times against the outer array
---
`sections` is an array whose rows hold `dishes`, an array whose rows hold `marks`, a `matrix`. I wrote each row's example as a list, `marks: [dairy_free, raw_or_undercooked]`, because the reference says a matrix's example "is the members it holds", which reads as a list of ids. `quillmark check` answered:

```
error: field schema 'sections' declares type 'matrix' but example is array ([…]). (quill::example_type_mismatch)
```

thirteen times (once per row), each naming `sections`, plus once `'sections'[].dishes[].marks`. The field named is the outer array, which declares no matrix, so the message points at the wrong place.

Expected: one line per bad value with its full path (`sections[0].dishes[1].marks`), and a hint showing the shape a matrix example takes, `{dairy_free: true}`. The reference's example of a matrix's `example:` would settle it too.
