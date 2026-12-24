---
area: cli
severity: papercut
quill: site
title: Writing a document's link needs a running server
---
`POST /api/link` is the only supported way to make a `#doc=` link. A script that builds a static site has to start `quillmark serve --port 0` over the built quiver, read the port from its first line of output, post the documents and stop it. Expected `quillmark link <document.md> --base <url>`, or the function exported from the package, whose `exports` is empty.
