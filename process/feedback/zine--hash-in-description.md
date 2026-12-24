---
area: cli
severity: papercut
quill: zine
title: A " #" in an unquoted description silently ends it, and check does not notice
---
`description: Which issue this is, such as No. 2, Spring or #14. Leave blank for a one-off.` is read by YAML as ending at `or`, the rest a comment. `quillmark check --strict` passes and the JSON Schema a model reads says "such as No. 2, Spring or". I found it only by reading `quillmark schema`.

The markdown-syntax page warns about ` #` in a document's values; nothing warns in `Quill.yaml`.

What would help: `check` reading Quill.yaml with comments kept and flagging a comment that follows a plain scalar on the same line of a `description`, `title` or `example` (a trailing comment there is almost never meant), or the reference page's Traps list naming it.
