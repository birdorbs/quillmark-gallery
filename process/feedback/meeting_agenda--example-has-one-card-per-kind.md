---
area: engine
severity: friction
quill: meeting_agenda
title: The example document holds one card of each kind, so a document made of cards previews as a single item
---
An agenda item with its notes is a card by the docs' own "card or row" rule. I built it so, and the example, which the app opens on and the gallery shows, was an agenda of one item: no clock running down the page. I found no key that puts a second card of a kind in the example. I changed the items to an array of objects with a `richtext` `blocks` field, whose array-level `example` holds six rows.

An `examples:` list on a card kind, each with fields and a `$body`, would let the right shape win. The reference could also say today that the example has one card per kind, since that decides the schema.
