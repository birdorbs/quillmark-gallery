---
area: docx
severity: papercut
quill: cards kit
title: A page that sets both background and foreground to none loses its margins in Word
---
`#page(margin: 0pt, background: none, foreground: none)[..]` exports with `docx::margins_assumed: Margins could not be read; 1 inch is used`. The exporter carries its page probe in the page's background and foreground, so a plate that clears both on one page (a sheet of cards after a bordered page) removes it. Clearing only one keeps it.

Expected: the margins of a page that states them. I cleared the background alone. The warning, or the Typst backend page, could say that an explicit `background:` and `foreground:` together hide the margins.
