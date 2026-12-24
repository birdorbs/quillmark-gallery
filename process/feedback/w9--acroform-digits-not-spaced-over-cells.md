---
area: engine
severity: blocker
quill: w9
title: Form.yaml cannot make a comb field, so digits do not sit in the cells a form prints for them
---
The W-9's taxpayer number and the I-9's social security number are printed as one cell per digit. The issuers' own files use the PDF comb field for them: the `Comb` flag, bit position 25 of a text field's `/Ff`, with `/MaxLen` (ISO 32000-1, 12.7.4.3, Table 228). The viewer then divides the box into `MaxLen` equal positions and sets one character in each. `quillmark adopt` strips these fields and `Form.yaml` has no way to ask for them back.

Smallest reproduction: a `text` field with `max: 7` and value `1234567`, bound to a box 100.8 pt wide over seven printed cells of 14.4 pt. The digits print as one run 47 pt wide from the left of the box.

Tried on engine 0.154.2: binding part of a value (`number.0`, `number[0]`, `number.0..3`) is refused as `acroform::dangling_binding`; `comb:`, `align:` and `font_size:` on a box are ignored without a warning; the size is capped at 12 pt, where a digit is 6.7 pt wide; a list of one-digit fields fits the cells and is unusable as a form.

Did instead: boxes placed so that the cell dividers fall between digits at 12 pt, two digits to a cell. The number is split into the printed groups (3, 2 and 4 digits; 2 and 7), so the schema has five fields where it should have two.

Request, in order of worth:

1. `comb: true` on a bound or unbound text box. Valid only with a `max:` on the schema field (or `comb: 7`), refused on a multi-line box, as the specification requires. Write the flag and `/MaxLen`, and draw the same in the baked appearance and the canvas: each character centred in `w / max`.
2. A slice of a field, `chars: [0, 3]`, so one social security number fills three groups of cells. Digits only, or the hyphens skipped.
3. `align: center` (`/Q 1`) and `font_size:` for boxes that are not combs. The stamping crate already carries a size.
4. A warning for an unknown key in `Form.yaml`, since `comb: 7` passes `check` today and does nothing.
