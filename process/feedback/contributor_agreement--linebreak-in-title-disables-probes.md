---
area: docx
severity: friction
quill: contributor_agreement
title: A forced break between two words of a heading disables the Word layout probes for the whole document
---
A level-1 heading holding `Individual Contributor \ License Agreement #text(size: 9.8pt)[("Agreement")]` draws `docx::probes_disabled`, and the damage lands far from it: the footer "Page 1 of 3" wraps, the header's right column wraps, two paragraphs of clause 1 join without a space, and the closing lines become separate paragraphs. The same heading with its first line wrapped in one `#text(..)[..] \` does not. The PDF is right either way.

Expected: a break in a heading to stay a break. Instead the title sits in a `block(width: 370pt)` that wraps it at the same word.

The hint names `linebreak(justify: true)`, `pad` and `columns`, none of which the plate had there. Naming the line of the plate that stopped the measuring would have saved a seven-way bisection.
