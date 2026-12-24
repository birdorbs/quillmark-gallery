---
area: typst-helper
severity: papercut
quill: services_agreement
title: An enum reads as a str or a dictionary depending on whether any choice has fields
---
Six choice fields print through one plate function that draws the checkbox and claims the region. Five have `variants:`, one (`third_party_materials`) has none, so its value is a `str` at `third_party_materials` while the others are at `<field>.value`. The first render stopped with "cannot access fields on type string", and the function now tests `type(held) == dictionary` to pick both the value and the region's address.

It also means that giving one choice its first field later changes how the plate reads every choice of that enum.

Would have helped: a helper such as `qm.choice(dict, key)` returning the chosen id and its address for either shape.
