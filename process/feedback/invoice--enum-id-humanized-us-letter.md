---
area: editor
severity: papercut
quill: invoice
title: The picker shows the `paper` choice `us_letter` as "Us letter", and an enum value takes no title
---
The gallery's shared vocabulary fixes the ids `us_letter` and `a4`. The editor humanizes them to "Us letter" and "A4". Likewise `net_30` reads well as "Net 30", but `due_on_receipt` only by luck, and ISO codes are fine. There is no key to give a value its own label, and `ui` hints do not reach the model's schema, so the only fix is to rename the id (`US_letter` is not snake_case).

I expected to be able to write `values: [{ id: us_letter, title: US Letter }, a4]` or a `titles:` map, as `matrix` members have (`id: Title`). I left it as it is.
