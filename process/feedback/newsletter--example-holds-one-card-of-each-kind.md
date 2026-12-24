---
area: engine
severity: friction
quill: newsletter
title: The example document holds exactly one card of each kind, so a newsletter's example cannot show a lead story beside an ordinary one
---
A newsletter is several articles and notices in the writer's order, and the plate treats the first article as the lead (24 pt headline) and the rest at 17 pt. The example document is built from `Quill.yaml`, one card per kind from each kind's field examples and `body.example`, so the gallery page and the app open on one article and one notice. The difference between the lead and the other stories, two notices, an article with a photo (see report--example-cannot-show-an-image-figure), the page running onto a second page with its running head: none of it can be in the example. The full issue lives in `design/newsletter/fixtures/short-column.md`, where a visitor will not see it.

What would help: an `example:` on `schema` (or `main`) holding a list of cards, each a kind and its values, used in place of the one-of-each default; or an example document file named in `Quill.yaml` that the engine validates as strictly as the inline examples.
