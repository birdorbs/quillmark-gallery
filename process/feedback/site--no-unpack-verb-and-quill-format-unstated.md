---
area: cli
severity: papercut
quill: site
title: Nothing says a .quill file is a zip, and no verb unpacks one
---
The gallery page for each quill prints the command that turns its `.quill` file into a folder to edit. `quillmark pack --help` says "Pack the quill into one .quill file" and no more; `packages/cli/src/quill/tar.ts` reads `.tar.gz`, which suggested tar, and `tar -xzf letter-0.1.0.quill` fails. `file letter-0.1.0.quill` shows a zip, and `unzip letter-0.1.0.quill -d letter` gives back the quill's directory byte for byte, which `quillmark serve --watch letter` then opens.

That works, so the site prints `unzip`. It leaves the one step of the journey that is not `npx quillmark`, and Windows has no `unzip` (its `tar -xf` does read a zip).

What would have helped: one sentence in `pack --help` and the docs that a `.quill` is a zip of the quill's directory, and a verb that reverses pack, such as `quillmark init my-letter --from letter-0.1.0.quill` or `quillmark unpack`.
