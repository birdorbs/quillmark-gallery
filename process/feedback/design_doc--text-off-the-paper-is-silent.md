---
area: engine
severity: friction
quill: design_doc
title: Text that runs off the paper raises nothing
---
A code block holding one line of 100 characters without a space ran out of its box and off the edge of the page, and `render` and `check --strict` both passed clean. The same goes for an 80-character word in a paragraph. An overfull line is the commonest way a writer's own text breaks a page, and only a person looking at the page finds it.

Expected: a warning that names the field whose text ends past the page's edge, from the same place that already reports a missing glyph. The kit now measures code and breaks it, with its own `qm.warn`, but each quill has to do so for itself and an unbroken word in prose is still not covered.
