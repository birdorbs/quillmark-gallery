---
area: editor
severity: friction
quill: letter
title: An enum with variants whose only example is on a variant field opens the form with a blank picker
---
First schema: `salutation` an enum with `default: dear` and `variants: { dear: { name: { type: text, example: Ms. Marchetti } } }`, no `example` on the enum itself. The example document the gallery builds came out as `salutation: { name: Ms. Marchetti }` with no `value`. The page printed "Dear Ms. Marchetti," (the default applied), but the editor form showed the Salutation picker on its blank row and did not show the `name` field at all, so the form and the page disagreed.

I expected either the example to carry `value: dear` (the default, since a variant field of that choice has an example) or the form to show the default the page renders.

I replaced the variant with a plain enum and a `to.greeted_as` text field, which also gives a model a flatter schema (the variant produced a four-branch `oneOf`). I did not go back to test whether `example: dear` on the enum cures it.
