---
area: engine
severity: friction
quill: w4
title: An acroform quill cannot fill a box with a value worked out from other fields
---
Form W-4 Step 3 is "add the amounts from Steps 3(a) and 3(b) and enter the total here", and 3(a) is itself a number of children times $2,300. A `Form.yaml` field binds one path and prints it, so `withholding.credits.total` has to be a field the person types, and nothing says when it disagrees with its parts. In a Typst quill the plate would do the sum and the total would not be a field.

Did instead: a typed total whose description says what it must equal. A `value:` in `Form.yaml` that sums or multiplies named fields would cover this form and most tax forms. Failing that, a warning rule over two fields.
