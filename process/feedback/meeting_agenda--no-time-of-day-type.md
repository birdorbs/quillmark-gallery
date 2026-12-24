---
area: engine
severity: friction
quill: meeting_agenda
title: There is no time-of-day type, so every meeting or event quill writes a parser
---
A `date` is typed, checked and given a picker; a start time is not. `datetime` holds one only together with a day, takes no 12-hour input and would repeat `held_on`. I declared `starts_at` and `ends_at` as `text` and wrote about 40 lines in the report kit that read "9:30 AM", "2 pm" and "14:30", with a `qm.warn` where they fail.

A `time` type (`HH:MM`, a picker, a Typst `datetime` with only hour and minute in the plate) would remove the parser and the warning, and tell a model what to write.
