---
area: engine
severity: idea
quill: meeting_minutes
title: A document moved to a sibling quill must have every field declared there, printed or not
---
Minutes start from the agenda of the same meeting, so `meeting_minutes` uses the field names of `meeting_agenda` and the agenda opens as minutes by changing `$quill`. Two of the agenda's fields have no place in minutes: `preparation` and `items[].duration_minutes`. To carry them without loss I declared both and wrote "It is not printed" in their descriptions, so the form shows two inputs that change nothing on the page.

A field marked as kept and not shown (`ui: { hidden: true }`, or a `carries:` list of names accepted from another quill) would hold the values and leave the form clean.
