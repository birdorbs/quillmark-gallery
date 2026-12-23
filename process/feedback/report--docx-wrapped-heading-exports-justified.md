---
area: docx
severity: papercut
quill: report
title: A heading that wraps to several lines exports to Word justified, with a right indent
---
The report kit sets body text justified (`set par(justify: true)`) and headings ragged (`show heading: set par(justify: false)`). A one-line title exports cleanly. A title long enough to wrap to four lines (the `maximal` fixture of `report`, with or without `cover_page`) arrives in `word/document.xml` as

    <w:pPr><w:pStyle w:val="Heading1"/>…<w:ind w:right="1569"/><w:jc w:val="both"/></w:pPr>

so Word stretches the words of each line across the measure ("a    Nightly    Batch    to    a"). A two-line title of the same quill exports with no `jc` and no indent. The Typst output is ragged in both cases, so the exporter seems to infer justification from the laid-out lines (the lines of a balanced heading are nearly equal in length under `linebreaks: "optimized"`) instead of reading `par.justify`.

Expected: a paragraph's `jc` follows `par.justify` at that paragraph. I found no way to prevent it from the plate (an explicit `set par(justify: false)` beside the heading changes nothing) and recorded it in the brief.
