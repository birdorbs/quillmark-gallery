---
area: docs
severity: papercut
quill: direct_deposit_form
title: A Greek name prints in a fallback face with no warning, while Cyrillic and Japanese draw empty boxes; nothing says which is which
---
The quill carries only Atkinson Hyperlegible Next (Latin). A hostile document with `department: Αρχιτεκτονική` and `employer.name: Δ` rendered with no warning at all: the Greek printed in another face, at a lighter weight than the 12 pt Bold around it. Characters no font has at all (the MICR symbols U+2446 and U+2448, `☐`) do draw `typst::missing_glyph`.

A later test (`employee.name: Ольга Кузнецова`, and `山田 太郎`) went the other way: the Cyrillic and the Japanese printed as empty boxes and drew `typst::missing_glyph` ("no loaded font has a glyph for `Б` …"), with no field named. So the built-in fallback covers Greek but not Cyrillic or CJK, and the first version of this quill's brief, written from the Greek test alone, said Cyrillic falls back too.

So the engine silently falls back to a built-in face for scripts it carries, and warns only for what nothing covers. That is reasonable, but the invoice brief (and this quill's first brief) say "a name in Greek, Cyrillic or CJK draws the engine's `typst::missing_glyph` warning", and the typst-backend page says "a family name nothing supplies falls back to it with a warning" without saying that per-glyph fallback is silent.

What would have helped: one sentence under Fonts saying which scripts the built-in fallback covers (here: Greek yes, Cyrillic and CJK no) and that a glyph it supplies draws no warning, so a quill author knows a writer will see a mixed-weight line rather than an error. A warning when a typed field falls back (as an `info`) would let a form that must match a record say so at the field.
