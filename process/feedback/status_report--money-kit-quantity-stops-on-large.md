---
area: docs
severity: papercut
quill: status_report
title: money-kit: quantity() stops the render above about 9e12
---
This is about the gallery's own money kit, not the engine. `money-kit.quantity(98765432109876)` fails with "value is too large" at `lib.typ:83`, while the README says a number too large prints with zeros "rather than stopping the render". That paragraph holds for `money`; `quantity` rounds to six places by multiplying by a million into an integer.

I bounded the fields at a million million either way. The README could name the limit for `quantity`, or `quantity` could guard as `money` does.

Resolved in the gallery: the kit now compares as floats, so `quantity` and `percent` print large numbers as `money` does.
