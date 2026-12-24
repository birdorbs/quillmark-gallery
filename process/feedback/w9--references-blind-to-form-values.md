---
area: cli
severity: friction
quill: w9
title: The reference comparison calls two differently filled forms the same
---
`compare.mjs` in this repository reads page content. An acroform quill puts its values in widgets, so a W-9 filled for one person and one filled for another both came out "Within tolerance", and a mapping that broke would have passed.

Did instead: `scripts/references.mjs` also compares every box's name, place and value for acroform quills, and `scripts/form-mapping.mjs` checks where each value is drawn. A `quillmark` verb that prints a filled PDF's boxes and values as JSON would remove the need to read the PDF by hand.
