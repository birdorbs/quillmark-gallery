---
area: engine
severity: idea
quill: award_certificate
title: Centred text of two or three lines cannot be balanced
---
A citation centred under a name breaks greedily or by cost, and ends in a line of one or two words. Typst has no balanced line breaking, so the kit narrows the block by measuring it nine times (`kit.balanced`). Every quill with a centred paragraph needs this; a `qm.balanced(body, width:)` in the helper would spare each kit writing it, and could report the long word that overflows the narrowed block, which `measure` hides.
