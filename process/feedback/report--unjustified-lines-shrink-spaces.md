---
area: engine
severity: papercut
quill: report
title: A ragged heading in a snug block prints with squeezed word spaces
---
A 46 pt heading with `par(justify: false)` was set in a block whose width had been found by measuring the narrowest one that keeps the title to two lines. "Holding the Connection" broke as "Holding / the Connection" with the space in the second line visibly squeezed, as if justified. Setting `linebreaks: "simple"` on the heading's paragraph gave even spaces and the break "Holding the / Connection".

Expected: ragged text never compresses its spaces. The fixture `design/report/fixtures/cover.md` showed it.

What would have helped: a line in the docs' Typst page that the optimized line breaker shrinks spaces in ragged text too, and that display type wants `linebreaks: "simple"`.
