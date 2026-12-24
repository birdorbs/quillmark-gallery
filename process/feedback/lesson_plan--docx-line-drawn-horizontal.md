---
area: docx
severity: friction
quill: lesson_plan
title: A vertical line exports to Word as a horizontal one
---
Smallest reproduction, inside a `place`d drawing: `place(top + left, dx: 100pt, line(angle: 90deg, length: 24pt, stroke: 1pt))`, and the same with `line(start: (100pt, 0pt), end: (100pt, 24pt))`. The PDF draws a vertical tick; the Word file (opened in LibreOffice) draws a 24 pt horizontal line from the same point. No `docx::` warning says the drawing changed.

Expected: the line's direction kept, or a warning that it was not.

What I did: drew the period ruler's tick as a 1 pt wide filled `rect`, which Word keeps.
