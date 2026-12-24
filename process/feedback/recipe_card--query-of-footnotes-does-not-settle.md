---
area: typst-helper
severity: friction
quill: recipe_card
title: A footnote in a measured or placed body has no supported way to print beside its words
---
A card or a zine page has to print a body's footnotes under that body, not at the foot of the sheet. `footnote.entry: none` with a `query(footnote)` works until the same note is marked twice (`[^a] ... [^a]`): then the document does not converge within five attempts, because the repeated mark is a `context` and the note is measured before it is placed. What worked: walk the body's content for `footnote` elements, number them by position, and replace the marks with a `show footnote` rule (`notes-in` in the plates of recipe_card and zine). A helper such as `qm.notes(body)`, returning the body's notes in order, would save every plate that places its bodies from writing this.
