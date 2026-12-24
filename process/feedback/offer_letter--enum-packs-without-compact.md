---
area: docs
severity: papercut
quill: offer_letter
title: An enum with no `ui.compact` shares a row with a compact neighbour
---
`work_arrangement` (an enum with no `ui`) came before `pay`, `pay_period`, `currency` and `pay_schedule`, all `compact: true`. The form paired Work arrangement with Pay and Pay period with Currency, splitting the amount from its period. The reference describes `compact` as `true` asks to share a row and `false` asks for a row of its own, and does not say what an unset one does, nor that pairing runs greedily through neighbours. `compact: false` on the enum fixed it.

One sentence giving the default per type would have helped. So would a way to say that two fields belong on one row.
