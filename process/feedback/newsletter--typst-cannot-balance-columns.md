---
area: engine
severity: idea
quill: newsletter
title: A newsletter's last page needs balanced columns, and a plate cannot build them reliably
---
Typst fills column one to the foot of the page before starting column two, so a newsletter's last page often has a full left column and a few lines on the right. The gallery's owner flagged this as where newsletters look unfinished.

I tried balancing from the plate under `set page(columns: 2)`: a `metadata` marker at the start and the end of the flow, and at the end a `context` block that reads them, works out the height the last page holds, and places an empty `place(bottom, float: true, scope: "parent", block(height: s))` to shorten both columns there, with `s` quantised to the line pitch and the previous `s` read back from a labelled `metadata` inside the float. It balanced some lengths well. For others the float landed alone on a new page, or the layout never settled ("document did not converge within five attempts"), which `check --strict` rightly calls a warning. A quill shipped to strangers cannot carry that, so the quill accepts unbalanced last pages and ends the flow with the contact box.

What would help: a helper (`qm.balanced-columns(n, gutter, body)`), or Typst's own balancing if it arrives; and in Word, where a continuous section break balances the columns above it for free, the export could emit one at the end of a `columns()` call.
