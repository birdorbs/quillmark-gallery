---
area: docx
severity: friction
quill: gift_certificate
title: A centred word in a stack under an image turns off layout probes for the whole Word file
---
`stack(image(..), align(center, [Redeem]))`, placed in the ring of each card, raised `docx::probes_disabled`. Every measured width in the document was then lost, and messages ran on into the ring. The hint names `linebreak(justify: true)`, `pad` and `columns`, none of which the plate used, and gives no location; six small documents found it. Placing the word on its own, in a `block` of fixed width, avoids it.

A source position on the warning would have been enough. It is the same gap as `eu_invoice--docx-linebreak-in-cell-disables-probes`.
