---
area: editor
severity: friction
quill: site
title: A static site cannot link to a document with pictures
---
The gallery's quill page opens a finished document in the app `quillmark build` wrote, from a `#doc=` link. A link carries an image's key and not its bytes, and the app answers only keys of the shape it mints itself (`images/<32 hex>.png`) out of its own IndexedDB database. So a linked zine with three pictures opens with "Image not found" three times, and an example document cannot hold a picture either, since an `image` field takes no `example`.

Expected a way to ship a document with its pictures beside a static app, for example `build --documents <dir>` that serves named documents and their attachments as `?document=<name>`, read over http like the quiver.

What we did instead: an in-between page on the same origin writes the pictures into the app's database under names of its shape, then goes to the link. It rests on undocumented storage, so `npm run site:check` opens one in Chrome to notice when a release moves it.
