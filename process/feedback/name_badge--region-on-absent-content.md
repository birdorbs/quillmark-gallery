---
area: engine
severity: idea
quill: name_badge
title: No way to claim a field whose value prints nothing
---
What happened: a badge's `role` prints a coloured bar, except for `attendee`, the default, which prints nothing. `check --regions` then lists `attendees[5].role` as unreachable, and rightly. I tried claiming an empty `block(width: .., height: ..)` where the bar would be, with `qm.region(path, block(..))`; the check still lists the field, so an empty region claims nothing.

Expected: some way to give a click target to an area that is empty on purpose, so the writer can click where the bar would be to add one. The same arises for any enum whose default draws nothing (a "no watermark" choice, a "no stamp" choice).

What I did instead: dropped the empty region and recorded in the brief why no click reaches the field on such a badge.

What would have helped: `qm.region` claiming the bounds of an empty box it is given, or a documented note that regions follow drawn content only.
