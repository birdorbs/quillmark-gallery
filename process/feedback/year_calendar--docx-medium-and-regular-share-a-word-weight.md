---
area: docx
severity: papercut
quill: year_calendar
title: A plate using Inter Medium and Inter Regular gets one weight in Word
---
The calendar sets its small text in Inter Medium and its dates in Inter Regular, both under the family name `Inter`. The Word export warns `docx::font_weight_flattened`: "Word shows Inter's regular weight as medium", and the dates print a shade heavier in Word than in the PDF. Word's font model has only a regular and a bold per family, so this is understandable, but the warning gives no way out.

What would have helped: the exporter naming the non-regular weight as its own Word family (Inter Medium is installed by its own name on most systems and embeds as such), or a `qm.hints.font` recipe in the docs for mapping a weight to a Word family. I left it as a documented loss.
