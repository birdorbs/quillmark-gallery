---
area: engine
severity: friction
quill: i9
title: An enum with variants cannot stand inside a variant, so "one of three numbers" goes unchecked
---
Item 4 of the I-9 status is "authorized to work until ..., enter one of these: USCIS A-Number, Form I-94 number, foreign passport number". The status is an enum with variants, and the natural shape is a second such enum within `authorized_to_work`. `quillmark check` refuses it (`quill::variant_placement`), also when it is wrapped in an object.

Did instead: three text fields whose descriptions each say to fill one of the three. A person who fills all three gets no warning. One further level of nesting, or an "at most one of" rule on an object, would close it.
