---
area: engine
severity: friction
quill: resume_two_column
title: Two quills that share a schema must each carry a copy of it
---
`resume` and `resume_two_column` have one schema by design: a document moves between them by its `$quill` line. `Quill.yaml` has no include, so 540 lines are copied and `cover_letter` copies the 90 of `basics`. A script of ours compares the first pair; nothing keeps the third in step. Expected: a way to declare fields once (a `packages/` file a schema can name, or one quill with several plates). What I did instead: a copy and a check.
