---
area: cli
severity: idea
quill: site
title: web.links in app.yaml takes only https:// addresses, so an app under a site cannot link to its parent
---
The gallery builds Quillmark App into `dist/app/` beside its own pages, and the whole of `dist/` is relocatable: every link is relative. The one exception is the app's "Gallery" link back to the index, because `web.links` maps labels to `https://` addresses. `app.yaml` therefore hard-codes `https://gallery.quillmark.dev/`, and a preview deploy at another address links out to production.

A relative address such as `../` in `web.links` would keep an app built into a subfolder of a site self-contained.
