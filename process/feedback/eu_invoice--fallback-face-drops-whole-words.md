---
area: engine
severity: friction
quill: eu_invoice
title: The built-in fallback prints one Greek word and draws boxes for the next, and the warning then names letters it did print
---
`description: "Κτίριο όροφοι"` in a quill whose only text face is Figtree prints "Κτίριο" in Noto Sans Math and draws six empty boxes for "όροφοι". Only the word whose first letter is ό is lost. `typst::missing_glyph` then says "no loaded font has a glyph for ι, ο, ρ, φ", though those letters print in the word beside it.

It looks as if the fallback face is chosen by the first letter of a run and given up for the whole run. Expected either the letters the face has, or no Greek at all, and a warning that names only the letter that is missing.
