---
area: engine
severity: papercut
quill: character_sheet
title: "heading title could not be determined" names no heading
---
The character's name is the level 1 heading. My first plate fitted its size inside the heading: `heading(level: 1, text(fitted(qm.ink(d, "name"), ...)))`, where `fitted` returns a `context` block. Every render then warned `typst::pdf_ua not PDF/UA-1: heading title could not be determined`, with no location, so I had to guess which of fourteen headings it meant.

Expected: the warning to carry the heading's span, and a hint that a `context` (or other non-text content) inside the heading body hides its text.

Did instead: computed the size in the surrounding `layout`, and passed the heading a plain `text(size: s, name)`.
