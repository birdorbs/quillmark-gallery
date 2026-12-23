---
area: typst-helper
severity: friction
quill: letter
title: Keeping a letter's sign-off with the end of the body takes introspection and a walk of `$body`
---
A letter must never open a page with "Sincerely," alone. The body is one opaque content value, so the plate cannot say "keep the last paragraph with what follows". Typst's `sticky` works on the block before, not on the last paragraph of a field.

What I did in `kits/letter/package/lib.typ` (`body`): split `$body.children` at its last `parbreak`, put a zero-height marker block before the last paragraph, read the marker's position with `query(..).location().position()`, measure the paragraph and the ending, and wrap both in an unbreakable block when the ending alone would spill. Two traps on the way: a bare `metadata` marker attaches to the block after it and moves with it, so the layout never converged until the marker had a block of its own; and `measure` ignores `set` rules written earlier in the same `context` block, so a measured address was measured at the wrong size.

A helper such as `qm.paragraphs(body)` (the body as an array of block-level pieces, links kept), documented beside "$body is content", would make this and similar jobs (drop caps, numbered paragraphs, keep-with-next) a few lines.
