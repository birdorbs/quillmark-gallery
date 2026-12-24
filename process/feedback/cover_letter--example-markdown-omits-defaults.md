---
area: engine
severity: papercut
quill: cover_letter
title: The example document written as Markdown leaves out fields at their default
---
`exampleDocument().toMarkdown()` leaves out `look: classic` and `paper: us_letter`, whose value is their default. A person who copies the example to start a document does not see that the letter has a second look, or that A4 exists. Replacing `look: classic` in a fixture with sed silently changed nothing, so my first "two_column" render was the classic page. Expected: an option to write every field, or the omitted ones as comments.
