---
area: cli
severity: papercut
quill: year_calendar
title: check --regions lists every row's defaulted field the plate deliberately ignores
---
The year calendar's rows carry `show_years` (boolean, default true), which only birthday and anniversary rows read. In the 19-row example, `npm run check` prints `no click reaches main.marked_days[0].show_years, main.marked_days[1].show_years, …` for all fifteen holiday and event rows, because the default counts as filled. Nothing is wrong with those rows: the field means nothing there and prints nothing.

The note is long enough to bury a real miss (a row whose label is not inked would hide among fifteen expected lines). What would have helped: not counting a field that holds only its schema default, or a way for the plate to say a field prints nothing on purpose (`qm.region(path, none)` claiming no area, or a `qm.ignore(path)`), so the note lists only true misses.
