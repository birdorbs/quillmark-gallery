---
area: engine
severity: blocker
quill: w9
title: A letter outside Windows-1252 is lost from a name on a filled form
---
Smallest reproduction, on `w9` (the same on `w4` and `i9`):

```
~~~
$quill: w9@0.1
$kind: main
name: Łukasz Nguyễn
~~~
```

- The engine's picture, which Quillmark App shows: `?ukasz Nguy?n`, with the warning `acroform::unencodable_text`.
- pdfium (through pypdfium2, without Chrome): the `ễ` is gone and the `Ł` comes from another face, `Łukasz Nguyn`.
- poppler: both letters are gone, `ukasz Nguyn`.

The warning's hint says that "a viewer that redraws the field (Acrobat, Chrome, pdf.js) shows it". pdfium does not here; what it does depends on the fonts of the machine. Acrobat and Chrome itself were not tried.

The value in `/V` is whole. What fails is the drawing: the field names a base-14 Helvetica that is not embedded and has a one-byte encoding. These forms ask for a legal name, and Polish, Czech, Turkish, Romanian and Vietnamese names are common on them.

Did instead: the name fields' descriptions tell the writer to check the page.

Would help: embedding a font with Latin Extended (a Type 0 font with Identity-H) and drawing the baked appearance with it whenever a value needs it, and not setting `/NeedAppearances` for such a document, so that viewers show the drawing. Failing that, a hint that says the letter may be missing in print.
