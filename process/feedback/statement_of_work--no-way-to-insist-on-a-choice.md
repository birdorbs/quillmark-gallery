---
area: engine
severity: idea
quill: statement_of_work
title: A schema cannot say that an enum must be chosen before the document is finished
---
Whether a statement of work stands alone or falls under a master agreement must be the writer's choice. Leaving out `default:` keeps the engine from answering it, but nothing in the schema tells a form or a model that a blank is unfinished: the docs say nothing is required. The plate warns and prints a notice, and must first test whether the document has been started, since the same warning on the blank form fails `check --strict`.

A key such as `expects_answer: true`, which warns on a document but not on the blank form and appears in the JSON Schema's description, would replace that and stay in the interface.
