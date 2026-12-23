---
area: editor
severity: idea
quill: resume
title: A collapsed row is labelled by its first field alone, so two roles at one employer look the same
---
JSON Resume records a promotion as two `work` rows with the same `name`. The editor labels a collapsed row from its first value, so the form shows "Lakehead Freight Systems" twice and the writer must open both to find the senior role. Putting `position` first would label them apart but lose the employer, which is what identifies every other row.

A `ui` hint naming the properties that make the label (`ui: { label: [name, position] }`), or falling back to the next field when two neighbours collide, would solve it.
