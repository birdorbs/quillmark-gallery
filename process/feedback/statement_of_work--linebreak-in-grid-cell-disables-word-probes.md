---
area: docx
severity: friction
quill: statement_of_work
title: A plain line break in one grid cell turns off layout measuring for the whole Word file
---
The kit's `signatures` sets each party's name as a small-cap label in the first row of a grid whose later cells are boxes of a fixed height. Passing `[Customer \ Lakeshore Transit Authority]` as that label made `quillmark render -o example.docx` report `docx::probes_disabled` ("This document's layout could not be measured fully, so the Word file has less structure") and `docx::unstructured_text` for five lines. The same label on one line, `[Customer: Lakeshore Transit Authority]`, which wraps to the same two lines, exports with no warning.

The hint names `linebreak(justify: true)` and `pad` or `columns` in a cell taller than what it holds. None of those was in the plate; the break was an ordinary `\`, and the `pad` was in a kit the plate only calls. Finding it took removing changes one at a time.

I expected a forced break to be no harder than a wrapped line, or a warning that names the place. I wrote the label without a break instead. A source position on the warning, or measuring that fails for one block and not for the document, would have helped.
