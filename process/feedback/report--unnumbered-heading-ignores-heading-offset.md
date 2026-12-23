---
area: engine
severity: friction
quill: report
title: A `{.unnumbered}` heading arrives with a fixed `level`, so `set heading(offset:)` does not move it
---
A body heading arrives as `heading(depth: 2, body: ..)`, and a plate that keeps level 1 for the document's title shifts the body with `set heading(offset: 1)`. The same heading written `## Notes {.unnumbered}` arrives as `heading(level: 2, numbering: none, body: ..)`: `level` is explicit, the offset no longer applies, and the heading prints one level too high (an unnumbered `# Heading` becomes a second document title). A plate that reads `.depth` from body headings also fails on it with "field depth in heading is not known at this point".

Reproduction: a quill whose plate is `#set heading(offset: 1)` then `#qm.data.at("$body")`, and a body of `# A` and `# B {.unnumbered}`; `repr` the body to see the two shapes.

Expected: `heading(depth: n, numbering: none, ..)`, so both shapes move together. The report kit's `sections` rebuilds such headings by hand, which costs a pass over the body's children.
