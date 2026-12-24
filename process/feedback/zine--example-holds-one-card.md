---
area: engine
severity: friction
quill: zine
title: The example document holds one card of each kind, so a quill made of cards cannot show a full example
---
A zine is its cover fields plus one `page` card per inside page. The example document is built from `Quill.yaml` and holds exactly one card of each kind (`exampleDocument()` gives one `page`), so the zine's example, and so its gallery preview, shows a cover, one written page and five empty panels. The brief's six-page example lives in a fixture (`design/zine/fixtures/pictures.md`) instead.

Repro: any quill with a card kind; `node scripts/example.mjs <name>` prints one `~~~ $kind: <kind>` block.

What would help: a way to give a card kind several examples (an `examples:` list of seeds), or an `example:` on `main` that names the cards, so the example document can be a finished document when the document is mostly cards. An image field's lack of an example is the same gap for pictures: the zine's example cover has no picture, though every real zine cover has one.
