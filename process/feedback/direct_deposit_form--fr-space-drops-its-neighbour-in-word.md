---
area: docx
severity: friction
quill: direct_deposit_form
title: A fractional space drops the fixed spaces beside it in the Word file
---
`v(3mm)` followed by `v(1fr)` between two blocks exports with no space at all, and the only warning is that `v(1fr)` has no Word equivalent. On a page whose sections were spread with fractional spaces, every part closed up and drawings placed by position landed on the wrong rows, one over the comb of digits.

Expected the fixed 3 mm to survive, or the height the layout gave the fraction. The plate now measures its body and spreads the spare height as plain lengths. Exporting a resolved fractional space as its laid-out height would remove the need.
