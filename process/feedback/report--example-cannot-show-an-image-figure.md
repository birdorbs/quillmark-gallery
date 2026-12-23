---
area: engine
severity: friction
quill: report
title: A quill's example document cannot carry a picture, so a report quill cannot show its image figures
---
The report quill styles image figures (caption below, numbered "Figure 1"), but its example cannot show one. An image in a body names an attachment; the example in `Quill.yaml` has nowhere to supply attachments; `![A chart](chart.png)` in the example fails `check --strict` with `image::missing` ("no attachment is supplied under 'chart.png'"). A file inside the quill (`assets/chart.png`) is not reachable from a body either. The markdown-syntax page's own figure example names `sun.png`, which a reader must supply.

So the example shows a table figure and a code listing, and the picture figure lives only in a fixture outside the quill. For a quill whose whole job is a Markdown body, the first thing a visitor would look for (a chart with a caption) is missing from the gallery page.

What would help: let an example name files the quill ships, for instance `example_attachments: { chart.png: assets/example/chart.png }` on the card, or resolve a body image against the quill's `assets/` when no attachment answers.
