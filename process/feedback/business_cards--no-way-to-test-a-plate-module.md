---
area: cli
severity: idea
quill: business_cards
title: No way to run a plate's helper module against test cases
---
The card's vCard rules (how a name splits into family name, given names and suffixes, the RFC 2426 escapes, the URL scheme) are pure string functions in `vcard.typ`, beside the plate. The gallery owner asked for them to be tested on their own. The CLI has no verb for that, so the test (`design/business_cards/tests/vcard_test.py`) copies the file into a throwaway quill in a temporary directory, writes a plate of `if got != want { failures.push(..) }` lines and a final `panic`, and renders it to read the result from the JSON report.

The end-to-end half was harder still: the only way to see what the plate put into a QR code was to render a PNG and decode it with a QR reader written for the test, since nothing in the toolchain reports a payload.

What would have helped: `quillmark check --tests` running `tests/*.typ` beside a quill's plate (with the plate's directory on the import path, and excluded from the pack), where `assert.eq` failures are reported per file; and, for QR codes, the kit or the engine reporting each code's payload in `render --json`.
