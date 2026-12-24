---
area: typst-helper
severity: friction
quill: contributor_agreement
title: A Typst plate can place text and signature fields but no checkbox
---
The posted agreement is a PDF other people complete. `qm.form-field` makes every written blank fillable, but its `type` takes only `text` and `signature`, so the form's one checkbox ("check this box only if you entered names with your family name first") stays a drawn square that a contributor can only mark by hand or with a reader's drawing tools. The docs send checkboxes to an acroform quill, which would mean giving up the Typst layout for one box.

Expected: `qm.form-field("family_name_first", type: "checkbox", field: "contributor.family_name_first")`. Instead the box is left to the pen and the group's description says so.

A second, smaller surprise: any field at all drops the PDF from PDF/UA-1 to plain tagged PDF, and neither `render` nor `check --strict` says so. Only the docs do. An `info` diagnostic would have told me.
