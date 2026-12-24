---
area: docs
severity: papercut
quill: name_badge
title: A heading whose body is fitted with `context` fails PDF/UA
---
What happened: each badge's large name is its level-1 heading, sized to fit its line by a function that measures it inside `context`. Writing `heading(level: 1, fit(name))` rendered fine but warned `typst::pdf_ua: not PDF/UA-1 in 7 places: heading title could not be determined`, with a hint that a context expression in the heading caused it. The fix is to give the heading the plain body and fit it in a show rule: `show heading: it => fit(it.body)`, then `heading(level: 1, name)`.

Expected: the hint was enough to find it, but the typst-backend page's PDF/UA note ("a first heading below level 1") says nothing of this, and the certificate kit only shows the pattern without saying why.

What would have helped: one sentence on the Write a plate page, under Output formats: style a heading's size or fit in a `show heading` rule, never by wrapping its body in `context`.
