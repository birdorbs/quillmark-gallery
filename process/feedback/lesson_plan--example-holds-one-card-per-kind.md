---
area: engine
severity: friction
quill: lesson_plan
title: The example document holds one card of each kind, so a page made of a sequence of cards cannot show a finished example
---
A lesson plan's page is mostly its phases: five to eight `phase` cards, each timed, drawn together on a period ruler and totalled at the foot. The example document is built from `Quill.yaml` with one card per kind (the docs say so in wrapping-typst-templates: "the example document shows each kind once"), so the lesson plan's example, which the gallery's page, preview and README thumbnail all show, holds a single 15-minute phase in a 50-minute period. Its ruler is one segment and a long open stretch, and its foot reads "15 of 50 minutes · 35 minutes unplanned": a plan that looks a third written.

Expected: a way to give a card kind several example cards, for instance an `examples:` list on the card kind (each entry a card's fields and `$body`), or a document-level example file the quill can name (`example: design/example.md`, excluded from the package or kept in it).

What I did: kept phases as cards (AUTHORING rule 9; an array of rows would lose the phase body's lists and paragraphs), wrote the full five-phase lesson as the fixture `design/lesson_plan/fixtures/five_e.md`, and noted in the brief that the example shows one phase. The same limit reaches any quill whose page is a run of cards: agendas, minutes, a syllabus's policies.
