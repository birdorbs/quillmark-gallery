---
area: typst backend
severity: low
quill: report
title: A heading is left at the foot of a page when the paragraph after it carries a footnote
---

`block(sticky: true)` on a heading does not hold when the next paragraph's footnote no longer fits the page: the paragraph moves on and the heading stays. The kit holds the headings and a short noted paragraph in one unbreakable block. This is Typst's behaviour, and every quill with headings and footnotes meets it.
