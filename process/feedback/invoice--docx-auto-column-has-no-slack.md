---
area: docx
severity: papercut
quill: invoice
title: An auto-width grid column becomes a Word cell exactly as wide as its ink, so the 44 pt word wraps in LibreOffice
---
The masthead grid had columns `(auto, 1fr, auto)` with the heading "Invoice" (Instrument Serif Italic, 44pt) in the last. The export wrote `<w:tcW w:w="2300">` with `<w:noWrap/>`, the measured width to the twip. LibreOffice ignores `noWrap` and its metrics for the embedded italic are a hair wider, so the file opened with "Invoic" on one line and "e" on the next. An `inset` on the cell became a paragraph indent and did not widen the cell.

I gave the column an explicit width of the measured heading plus 12pt. A point or two of slack on cells the export sizes from an `auto` track would make this robust without the plate author knowing about it.
