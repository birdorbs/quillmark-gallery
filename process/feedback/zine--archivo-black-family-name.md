---
area: cli
severity: papercut
quill: zine
title: "unknown font family: archivo black" when the file is in assets/fonts, because Typst files it as Archivo, weight black
---
`assets/fonts/ArchivoBlack-Regular.ttf` (Google Fonts, name ID 1 "Archivo Black", no ID 16) is indexed by Typst under the family `Archivo` at weight black, since Typst trims weight words from a family name. `#set text(font: "Archivo Black")` then warns:

```
warning: unknown font family: archivo black (typst::compile)
  hint: put the font's files in quills/zine/0.1.0/assets/fonts/
```

The hint sends you to do what you already did. I found the answer by rendering `text(font: "Archivo", weight: "black")` on a guess.

What would help: when a family is unknown, list the families the quill's own font files provide (or the nearest one: "assets/fonts has Archivo (black); did you mean font: \"Archivo\", weight: \"black\"?"). The same will bite Roboto Black, Inter Black, Source Sans Black and every other display face named for its weight.
