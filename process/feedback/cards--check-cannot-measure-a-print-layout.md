---
area: cli
severity: idea
quill: cards kit
title: No way to assert where things land on the page
---
Cards must match perforated stock and their backs must land behind their fronts. `check` proves a quill renders, not where it prints, so proving the grids took a PDF reader outside the toolchain (pdfplumber: corner marks in, coordinates out). `quillmark render --json` with the boxes of each `qm.region` in points would let a quill's own test state "card 3 starts at 54, 180".
