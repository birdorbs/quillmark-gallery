---
area: engine
severity: friction
quill: menu
title: The example document holds one card of each kind, so a quill built of repeated cards cannot show a real example
---
The reviewed brief made a menu section a card kind (`schema.section`, with `title`, `choose_one`, `dishes` and a body). The example document is derived as "the seeded document with every declared `example:` committed" (CHANGELOG, #2329), and the seeded document has one empty card per kind. So the example, which the gallery uses as the preview and the app opens on, could only ever show one section: one heading and its dishes, never "To start / Mains / Sides / Sweet", and never the two-column layout the quill exists to show.

Smallest reproduction: any quill with `schema.main` and one card kind `section` whose fields have examples; `quillmark render <quill>` prints one section.

What I did instead: made `sections` an array of objects on `main`, whose `example:` can hold four sections. That works, and the brief now records why, but it decided the schema for a reason the document did not give.

What would have helped: a way to give the example several cards, for instance `example:` on a card kind taking a list of cards (each `{fields, $body}`), or `schema.main.example_cards:`. At least, a sentence in `quill-yaml-reference` under "Card or row" saying that the example shows each kind once, so an author choosing between a card and a row knows the cost.
