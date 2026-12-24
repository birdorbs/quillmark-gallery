---
area: cli
severity: papercut
quill: event_ticket
title: A width family such as "Barlow Condensed" is unknown by its own name, and the hint says to add a file that is already there
---
`assets/fonts/BarlowCondensed-SemiBold.ttf` (Google Fonts, family name "Barlow Condensed" in `fc-query`) is in the quill. `text(font: "Barlow Condensed")` warns:

```
warning: unknown font family: barlow condensed (typst::compile)
  hint: put the font's files in quills/event_ticket/0.1.0/assets/fonts/
```

Typst folds the width into the family, so the face is "Barlow" at `stretch: 75%`, which works. The hint sent me to check a file that was already in place. Expected: where a loaded face's own name matches the requested family, a hint naming the family and stretch (or weight) to use instead, such as "Barlow Condensed is loaded as Barlow with stretch: 75%". The Fonts section of the Typst backend page could say the same in one line.
