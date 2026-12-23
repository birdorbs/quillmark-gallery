---
area: docs
severity: papercut
quill: resume
title: An array with no example of its own gets a row built from its items' examples, and the docs do not say so
---
`quill-yaml-reference` says "A field with no `example` is left out and renders its default." An array of objects whose properties each carry an `example` but which has no array-level `example` is not left out: the example document gets one row assembled from the property examples. The resume has eleven section arrays, and its one-page example should show five of them, so six sections appeared uninvited and pushed the example to two pages.

`example: []` on the array keeps it out while the property examples stay in the JSON Schema for a model to read. That works and is what I did, but I found it by trying. The reference should state the assembling rule and name `example: []` as the way to leave an array out.
