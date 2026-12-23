---
area: engine
severity: idea
quill: mutual_nda
title: A date field cannot refuse `today`, which is wrong for a date that must not move
---
Every `date` accepts the word `today`, stored as such and resolved at each render. For a contract's Effective Date that is a trap: the same document rendered next month states another date, and the term counts from it. A model reading the JSON Schema sees `^(today|…)$` and Common Paper's own hint "[Today's date]", so `today` is the likely answer.

I gave the field no default and wrote in the description not to use `today`. An option on the field that resolves `today` to the day when it is entered, or refuses it, would settle it.
