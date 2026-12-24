---
area: engine
severity: friction
quill: business_cards
title: "unknown font family" for a condensed face that is in assets/fonts, with a hint to put it there
---
The quill carries `IBMPlexSansCondensed-Regular.ttf`, `-Medium.ttf` and `-SemiBold.ttf` from Google Fonts. Their name table says family "IBM Plex Sans Condensed" (name ID 1 or 16). The plate wrote `#set text(font: "IBM Plex Sans Condensed")` and the render warned:

```
warning: unknown font family: ibm plex sans condensed (typst::compile)
  hint: put the font's files in quills/business_cards/0.1.0/assets/fonts/
```

The files were already there. Typst strips the width word from the family and files the faces under "IBM Plex Sans" at `stretch: 75%`, so the working call is `text(font: "IBM Plex Sans", stretch: 75%)`. I found that only by guessing from Typst's own behaviour.

Expected: when a family is unknown but the quill carries a font whose name-table family matches it, the hint should say so and name the family and stretch Typst uses ("found as IBM Plex Sans, stretch 75%"). The Word export compounds the confusion: `docx::font_weight_flattened` says "Word shows IBM Plex Sans's regular weight as medium", naming a family the quill does not carry.
