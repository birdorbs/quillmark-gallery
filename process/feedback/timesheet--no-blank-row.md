---
area: typst-helper
severity: friction
quill: timesheet
title: A paper form's empty rows need a path of their own through every cell
---
The timesheet's blank is a form to fill in by hand, so an empty `jobs` array draws ten ruled rows. No row can be handed to `qm.ink` or `qm.region`, so every column function carries an `if by-hand` branch and the table is given `(("$path": ""),) * 10`. The certificate met the same wall with its one blank page (`certificate--no-blank-row`). A `qm.blank-row("jobs")` that prints nothing, and claims the array's own field, would let one function draw both.
