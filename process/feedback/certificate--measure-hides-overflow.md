---
area: docs
severity: friction
quill: certificate
title: measure(body, width: w) reports w for a word wider than w, so a shrink-to-fit plate runs off the page unseen
---
A plate that sets a long name on two lines looks for the least width at which `measure(name, width: w)` is two lines tall. For one unbreakable 55-letter word the call returns a height of one line and a width of `w`, though the word is twice that wide, and the name printed off the edge of the page. No warning was drawn.

Expected some way to learn of the overflow, or a warning that text left the page. The kit now measures the body a second time with a line break after every word to find the longest one. A `qm.fit(body, width:, height:, lines:)` in the helper, or a paragraph in "Warn that a value does not fit" naming this trap, would have saved it; every quill with a display line writes this function again.
