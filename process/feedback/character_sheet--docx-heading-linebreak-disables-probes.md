---
area: docx
severity: friction
quill: character_sheet
title: A linebreak() inside one heading turns off Word layout probes for the whole document
---
A level 2 heading written `heading(level: 2)[Heroic #linebreak() inspiration]`, under a show rule that sets `upper(it.body)` in a block, made the Word export warn `docx::probes_disabled` ("This document's layout could not be measured fully, so the Word file has less structure"). Cells elsewhere on the page then wrapped ("+" and "0" on two lines). The PDF was right.

Expected: only that heading loses fidelity, or the warning names the element that caused it. The cause was found by bisecting the plate. Setting the heading in a `block(width: ..)` so that it wraps by itself avoids it.
