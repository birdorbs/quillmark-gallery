---
area: cli
severity: papercut
quill: site
title: quillmark schema refuses --json, the flag every other verb takes
---
`scripts/lib.mjs` runs every verb through one helper that appends `--json` and parses the report. `quillmark schema quills/letter/0.1.0 --json` answers `quillmark schema takes no --json` (exit 2), so the schema needs its own spawn and its own error handling.

I expected `--json` to be accepted, as a no-op or wrapping the schema in the usual `{ ok, diagnostics }` report, so a failure reads the same way as a failed render.
