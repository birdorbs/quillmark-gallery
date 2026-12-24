---
area: editor
severity: friction
quill: menu
title: A matrix cannot be a table column, so a row with a few tick boxes loses the table layout
---
A dish row is `name`, `description`, `price` and `marks`, a matrix of eight diet and allergy ticks. With `ui: { layout: table }` on `dishes`, `quillmark check` refuses it: `quill::table_column_not_leaf`, "a column holds one cell, and a container addresses below it." So the dishes open one at a time instead of as a grid, and an owner editing twenty dishes cannot see at a glance which are marked vegan.

What I did instead: dropped the table layout, and set `ui: { compact: true }` on the matrix so its boxes sit side by side when a dish is open.

What would have helped: a matrix with no columns (a plain checklist) drawn in a table cell as a compact cluster of tick boxes, or a popover. Its members are leaves; only the cell is a container. (The form screenshot tool was not available in this workspace, so I could not see how the collapsed rows read.)
