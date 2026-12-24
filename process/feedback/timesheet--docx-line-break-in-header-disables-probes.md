---
area: docx
severity: friction
quill: timesheet
title: A line break in a table heading turns off the layout probes for the whole Word file
---
A column headed "MON" over "9" was first written as a heading with a line break, `[Mon \ 9]` or the string `"Mon\n9"`, inside a `table.header` whose cells are styled `upper(..)`. The PDF was right. The Word export answered `docx::probes_disabled`, "This document's layout could not be measured fully, so the Word file has less structure", and lost things nowhere near the table: the band stopped short of the page's top, the monogram lost its initials, the title "Timesheet" wrapped to "Timeshee / t" and the signatures moved to a second page.

`[Mon #block(above: 3pt, "9")]` prints the same page and exports whole, so that is what the plate does. It took six variants to find, because the warning names neither the table nor the cell. Naming what could not be measured, or keeping the failure to the one cell, would have saved the search.
