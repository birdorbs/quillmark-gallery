---
area: docx
severity: friction
quill: status_report
title: Symbols such as ■ ▲ ● ✓ draw as empty boxes in LibreOffice, because the run names no eastAsia font
---
The example of `status_report`, rendered to `.docx` and opened in LibreOffice 24.2, shows a crossed box in place of each ■, ▲, ● and ✓. The plate sets them in JetBrains Mono, which is embedded in the file and holds all four. Each run is written as `<w:rFonts w:ascii="JetBrains Mono" w:hAnsi="JetBrains Mono" w:cs="JetBrains Mono"/>`, with no `w:eastAsia`, and LibreOffice falls back to another font for these characters.

Adding `w:eastAsia="JetBrains Mono"` to those runs by hand made every symbol draw. Not tried in Word itself. Writing `w:eastAsia` with the same family on every run would help.
