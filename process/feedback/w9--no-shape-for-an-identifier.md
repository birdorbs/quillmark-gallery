---
area: engine
severity: friction
quill: w9
title: Text has a maximum length and no pattern or minimum, so a short number passes in silence
---
`ssn_first_3: "12"`, or a W-4 social security number typed without its hyphens, renders with no warning. `max_length` catches only the other direction. On an identifying number, one digit too few is the likely mistake and the costly one.

Did instead: said the number of digits in the description. A `pattern:` or `min_length:` that warns as `max_length` does would fit all three forms.
