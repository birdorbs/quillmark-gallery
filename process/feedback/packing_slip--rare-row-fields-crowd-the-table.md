---
area: editor
severity: idea
quill: packing_slip
title: A row field meant for a few documents still takes a column in every form
---
`sku` and `ordered` matter on some packing slips and are noise on a simple parcel. The page prints their columns only where a row has a value, but the form's table always shows all five, and the same holds for the timesheet's weekend. A `ui` hint that folds a row property away until it is asked for would keep the table as simple as the document.
