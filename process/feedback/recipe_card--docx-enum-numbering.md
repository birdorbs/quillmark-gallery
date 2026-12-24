---
area: docx
severity: idea
quill: recipe_card
title: Styled enum numbers become fixed text in Word
---
The method is `enum` with `numbering: n => box(.., text(fill: accent, size: 14pt, str(n)))`, so the numbers can be accent-coloured, larger than the step and on its baseline. Word export warns `docx::list_marker_replaced` and writes the numbers as fixed text, so a step added in Word does not renumber. Typst has no way to style an enum's numbers apart from its body other than a numbering function. A docx hint that says "this numbering is decimal, styled", or reading a function whose output is `str(n)` wrapped in styling as decimal numbering with that run style, would keep Word's list live.
