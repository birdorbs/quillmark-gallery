---
area: editor
severity: papercut
quill: invoice
title: The body editor takes no title, so it sits unlabelled under the form
---
`schema.main.body` accepts `description` and `example` only. In the app's form every field has a label, and the body editor at the bottom has none: the invoice's note to the client is a bare text area under the `From` group, and its `description` ("A note to the client, printed beside the totals") is not shown as a label. A reviewer read it as an unfinished form. I expected `body.title: Note` to label the editor as a field's `title` does. I left it as it is; a `title` key on `body`, or showing the description above the editor, would have helped.
