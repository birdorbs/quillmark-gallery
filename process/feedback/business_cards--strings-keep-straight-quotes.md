---
area: typst-helper
severity: friction
quill: business_cards
title: A text value a plate handles as a string prints straight quotes, while qm.ink curls them
---
`qm.ink(row, "name")` prints `Siobhan O'Brien` with a curled apostrophe. A plate that breaks, joins or cuts the text itself needs `qm.str(row.name)`, and `qm.region(path, that-string)` prints the apostrophe straight. So one page mixes both, and an email printed with `qm.ink` is curled, which changes the address. A `show regex(..)` rule over `qm.ink` straightens the quotes it matches too.

Three quills met it. The cards kit now carries `curled(value)`, a string with its quotes curled, and the plates set `smartquote(enabled: false)` on email and website.

What would have helped: `qm.str(value, quotes: "smart")` or the same as a helper, and a line in the Typst backend guide on which route curls quotes and how to print an address as typed.
