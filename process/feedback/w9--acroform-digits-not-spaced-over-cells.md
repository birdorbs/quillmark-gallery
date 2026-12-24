---
area: engine
severity: friction
quill: w9
title: A box over printed digit cells cannot space its characters, align them or split one field over several boxes
---
The W-9's taxpayer number and the I-9's social security number are printed as one cell per digit. The issuers' own files use comb fields (`/Ff` bit 25 with `/MaxLen`). `quillmark adopt` strips them and `Form.yaml` has no comb, no alignment and no font size, so nine digits print as one left-aligned run, and at the size the box height gives them the cell dividers strike through some.

Did instead: narrowed and shortened each box until every digit stands clear of the dividers. The W-9 number, printed as three groups of cells, became three fields (`ssn_first_3`, `ssn_middle_2`, `ssn_last_4`) because one field cannot be split over boxes, which makes the schema worse than "social security number".

Would help: `comb: 9` on a text widget, `align:`, and a slice of a field (`chars: 0..3`).
