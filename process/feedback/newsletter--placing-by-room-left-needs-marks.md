---
area: typst-helper
severity: friction
quill: newsletter
title: A plate cannot ask how much of a column is left, so placing a photo or pull quote by room needs marks read back from the last layout
---
A newsletter article puts its photo under the headline, but when the column has too little room left that stack moves whole to the next column and leaves a hole (the critic measured 3 to 4.5 in). The fix is to decide per article: under the headline if it fits, else after the first paragraph that leaves room. Typst has no "space left in this region" query, so the plate puts `box[#metadata(name)#label(name)]` in lines (start of each headline, end of each paragraph) and reads `query(label(name)).first().location().position()` in a `context` to get the room under that baseline. Two surprises cost time:

- A bare `metadata` at the end of a paragraph reports the position of the *next* paragraph's first line, not its own line; wrapped in a `box` it reports its own line's baseline. A `metadata` between blocks becomes a paragraph of its own and adds space.
- Measuring the flow (`measure(block(width: .., flow))`, to balance a one-page issue) while that flow contains the labelled marks made the document fail to converge: "number of elements labelled `<newsletter-0-p0>` did not stabilize", alternating 0 and 1 across the five runs. Building a second copy of the flow without marks for the measurement fixed it.

What would have helped: a helper such as `qm.room()` (the height left in the current region, from the last layout), or a note in the typst-backend docs showing the boxed-mark idiom and warning against measuring labelled content.
