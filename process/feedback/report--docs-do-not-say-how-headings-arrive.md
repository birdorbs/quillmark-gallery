---
area: docs
severity: idea
quill: report
title: The "Papers" section does not say which heading level a body's `#` is, or how to keep level 1 for the title
---
AUTHORING and the PDF/UA check both want the document's title as the level-1 heading. A report's body is full of the writer's own `#` headings, which also arrive at depth 1. The typst-backend page's Papers section shows `set heading(numbering: "1.1")` and stops; it does not mention `set heading(offset: 1)`, that body headings carry `depth` (so the offset works), that numbering then needs a function that drops the title's level ("1.2" must not print as "1.1.2"), or that `@sec:x` references pick the numbering up. I found each by `repr` of `$body`. A short "A title above the body" recipe there would save every long-document quill the same hour.
