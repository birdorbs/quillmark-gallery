# w9, final review

**Must fix 0. Should fix 3 (two of them shared with `w4` and `i9`). Polish 1.** The edition is current: `fw9.pdf` downloaded from irs.gov on 2026-12-24 is Rev. March 2024 and byte-identical to `design/w9/source/fw9.pdf`; the IRS's page for the form lists no recent development.

## Must fix

None.

## Should fix

1. **Nothing says who may use the form.** `Quill.yaml`, `schema.main.description`. It says that the form gives a number to someone "that must report what it pays you". The form's own instructions (page 2) say "Use Form W-9 only if you are a U.S. person (including a resident alien)", and that a foreign person uses the appropriate Form W-8 or Form 8233. The words "U.S. person" appear nowhere in the quill. A foreign contractor, or a model filling the form for one, is led to certify item 3 under penalty of perjury. Add one sentence in the form's words. `w4` already does the like for nonresident aliens.
2. **Shared by `w9`, `w4`, `i9`: the advice that matters most is not in the editor.** "Sign and date by hand", "cross out item 2", "these print without a warning", "look for a newer form", "keep it private" and "not affiliated with the IRS" stand only in `schema.main.description`. The local editor (`quillmark serve`) never shows that text: on `i9` it is absent from the page's HTML on opening, on hovering a label and with a field focused (`forms-tools/help.mjs`), and it is not in the `w9` or `w4` screenshot (`form-full.png`). It does stand on the gallery page. The cure is in the editor: `/home/user/feedback/i9--main-description-not-shown-in-editor.md`. Until then repeat the two or three facts a filler must know where they are seen. For `w9`: that the digits are not checked, in `taxpayer_number`; that a code is needed when LLC is chosen already stands in `llc_tax_code`.
3. **Shared by `w9`, `w4`, `i9`: the catalogue promises checks the quills disclaim.** `gallery.yaml` line 47, and so `README.md` line 155: "Government PDF forms filled from typed, checked fields." The descriptions say that a blank line 1 or a missing digit prints "without a warning" (`w9`), that identification numbers "are not checked" (`w4`) and that "Dates and numbers are not checked" (`i9`). `t-empty-llc.md`, an LLC with no code, no address and no number, renders in silence. Drop "checked".

## Polish

1. `ein_last_7: "-123456"` (seven characters, my document `b`) prints with its hyphen in the digit cells and no warning. The descriptions say "digits only" and the brief records the gap. Only a pattern in the engine cures it.

## Checked and sound

- **Documents.** `a`: a photographer, sole proprietor with a business name, SSN and four-line requester. `b`: a 119-character trust name, Vietnamese, Polish and Japanese letters, Other with an 80-character classification, a six-line requester, seven account numbers. Every value falls on its line. The requester's 5 pt text and the letters lost to `?` all warned. Everything typed copies out of the PDF except the letters outside Windows-1252, as the brief says.
- **Pages.** Page 1 of the example, `minimal`, `maximal`, `applied-for`, `other`, and my two. Pages 2 to 6 by the mapping script.
- **Facts.** Lines 1 to 7, all 13 exempt payee codes, all 13 FATCA codes, the line 3b rule, the sole proprietor, disregarded LLC, ITIN and "Applied For" rules agree with the form's instructions. The quotation in `provenance.yaml` stands in the requester's instructions. The IRS's EIN prefix list holds no 00. That area 000 is never assigned in a social security number is unchecked.
- **Gate.** `npm run check` passes, `npm run references` says `same`, `form-mapping.mjs` says every box answers its line.
- **Round 1.** Nothing has come back. Three shapes for a social security number across the family, and digits side by side over the cells, remain as recorded engine limits.
- In poppler the tick is a small bar, not a tick, because this machine has no Dingbats font. It is not the quill's doing.

## For the page-design review

None: the page is the IRS's.
