---
area: engine
severity: friction
quill: character_sheet
title: A URL typed in a footer fails check --strict as "PDF artifacts may not contain links", with no pointer to where
---
The SRD licence requires an attribution statement with two URLs. I printed it in page 2's footer as markup: `#let attribution = [... available at https://www.dndbeyond.com/srd. ...]`. Typst turns a bare URL in markup into a link, the footer is an artifact, and `quillmark check --strict` failed twice with `typst::pdf_ua not PDF/UA-1: PDF artifacts may not contain links`, no span and no field.

Smallest reproduction: `#set page(footer: [see https://example.com])` in any plate.

Expected: the diagnostic to point at the footer or header and say that a URL in markup becomes a link (hint: use a string, or `show link: it => it.body`).

Did instead: made the statement a `str`, which prints the addresses as text.
