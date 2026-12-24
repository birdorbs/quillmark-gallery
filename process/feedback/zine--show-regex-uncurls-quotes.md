---
area: engine
severity: papercut
quill: zine
title: A show rule on a text regex leaves straight quotes inside its match uncurled
---
`#show regex("[\\p{L}\\p{P}]{8,}"): it => it` prints "crossing's" with a straight apostrophe, while "male's", too short to match, prints a curled one. The rule returns its match untouched, so I expected no change on the page. It went unseen through several reviews because only words of eight characters or more were affected. I took `'` and `"` out of the character class. A line in the Typst backend guide, beside its advice on show rules, would have helped.
