---
area: editor
severity: friction
quill: i9
title: The editor never shows the main card's description
---
`schema.main.description` holds what a filler of the whole form must know: on `i9`, who fills which section and by when, that dates are not checked, and that the page is signed by hand. `quillmark serve --watch quills/i9/0.1.0` shows the title alone. The text is not in the page's HTML on opening, on hovering a label, or with a field focused; a group's description does get an information icon beside its title.

Expected the main description under the document's title, or behind the same icon. Without it, an author has to repeat the text in the help of some field. An icon beside the document's title, opening the description, would be enough.
