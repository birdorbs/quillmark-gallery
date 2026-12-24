# w9, round 1

**Verdict.** The foundation is right: the edition is current (irs.gov's `fw9.pdf`, downloaded today, is Rev. March 2024 and byte-identical to `design/w9/source/fw9.pdf`), all six pages match it, every one of the IRS's 23 boxes has one of ours over it, and the mapping puts each value on its line. The descriptions mostly use the form's own words and give no tax advice. It is not good enough yet in the one place a requester looks first: the taxpayer number is a small cluster straddling some of the printed cells, not one digit per cell. The schema also says nothing about sole proprietors and disregarded LLCs in the TIN field, where they most often go wrong, and most of what the instructions forbid passes in silence.

## Must fix

1. **The TIN does not sit in its cells.** Part I, lower right of page 1, every render. The EIN's last seven digits print inside the third to fifth of seven cells, with the outer cells empty and dividers touching the 2|3 and 5|6 pairs. The SSN's first three digits share the middle cell of three. All digits are legible, but it looks like a misprint, and this number is the form's whole purpose. `Form.yaml` lines 28–33.
   - `design/w9/brief.md` treats this as impossible. It is not quite: I bound a `text` array of seven one-character items to seven boxes (`taxpayer_number.ein_digits.0` … `.6`) in a scratch copy and each digit drew in its own column in pdfium. (My test's height was off; only the binding and horizontal placement are shown.)
   - The cost is a digit-by-digit list in the editor form, which is poor for a person. The proper cure is a comb setting in the engine (already in `/home/user/feedback/w9--acroform-digits-not-spaced-over-cells.md`), which would also allow a single SSN field and a single EIN field. Suggest treating that as what this quill waits for. If it must ship first, decide between the two compromises knowingly and correct the brief.

## Should fix

1. **`taxpayer_number` omits the cases the form singles out.** `Quill.yaml`, `taxpayer_number.description`. Part I says that for a "resident alien, sole proprietor, or disregarded entity" the instructions differ; only the resident alien is covered. The instructions say a sole proprietor with an EIN may enter either number, a disregarded single-member LLC enters its owner's SSN (or the owner's EIN), and an LLC taxed as a corporation or partnership enters the entity's EIN. A single-member LLC, or a model filling for one, will otherwise give the LLC's EIN beside the owner's name. Add those three facts in the IRS's words.
2. **Forbidden or incomplete input passes with no warning.** All of these rendered silently:
   - line 1 blank, though "an entry is required";
   - LLC with no tax code;
   - LLC with no code P and line 3b checked;
   - an individual, or an S corporation, with exempt payee code 5;
   - an EIN of `0` and `00-12`, and an SSN middle part of `AB`.

   The variants do warn when 3b or an LLC code is given to an individual, and `max` warns on a full SSN typed into the first box. The rest needs engine rules (required, pattern, cross-field). The brief lists three gaps; it should list blank line 1, the missing LLC code and short or non-digit numbers too, and the form's main description should tell the reader these are not checked.
3. **Names outside Windows-1252 are damaged on the page.** `Zoë Nguyễn-O’Brien` prints as `Nguy?n` in the engine's picture and as `Nguyn`, the letter simply gone, in pdfium (Chrome's PDF library, run here without a system fallback font) and poppler. The warning's hint says Chrome shows the full text; it did not here. Line 1 must match the tax return, and this affects real people. Not curable in the quill: file it as engine feedback, record it in the brief, and tell the writer in `name`'s description to check the printed name.
4. **The LLC code is set smaller than its neighbours in pdfium.** `Form.yaml`, `llc_tax_code`, `h: 11`. pdfium drops a size step below about 11.5 pt of box height (shown by test on the W-4 and I-9). Raise it to 11.6 and look again.
5. **Social security numbers take three shapes across the family**: three parts here, `000-12-3456` in `w4`, `000123456` in `i9`. Data cannot move between them, against AUTHORING rule 10. Settle one shape when the comb exists; until then say so in the briefs.

## Polish

1. `maximal.md` is an impossible filer: an LLC taxed as a partnership, named "Partnership LLP", with exempt code 13 and FATCA code M, both of which are for trusts. A stress document can be long and still true.
2. Line 4 lets a requester write "Not Applicable" for the FATCA code, and line 5 asks for "NEW" at the top when the address has changed. Neither can be entered. One sentence in the brief, under "Not fields", would explain it.
3. "Applied For" prints at about 7 pt beside the word "or". Clear enough, but larger would read as the answer it is.
4. `applied_for.wording` is a field whose only instruction is to leave it alone. Harmless; it exists because a box prints only a field. Say so in the brief.
5. In poppler-based viewers the text is resized to the box and descenders are cut at the rule ("Bindery", "Burlington,"). This comes from the engine asking viewers to redraw at automatic size; worth feedback.

## Checked and sound

`npm run check -- w9` passes; `form-mapping.mjs w9` reports identical pages and every box on its line. Sample numbers cannot be real: SSN area 000 is never assigned and 00 is not an EIN prefix. Ticks are centred and inside their boxes in the engine's picture and pdfium. (Poppler here drew a sliver instead of a tick because this machine has no Dingbats font.) Provenance matches what was downloaded. The word "Optional" is used where the form uses it. There is no Word export, as the backend has none.

## Renders looked at

Page 1 of: example (engine 300 ppi crop, pdfium and poppler 200 ppi), blank, minimal, applied-for, other, maximal; my own sole proprietor, LLC taxed as a partnership, and two deliberately wrong forms. The editor form screenshot and the committed preview. Pages 2–6 through the mapping script's pixel comparison, not by eye, except page 2 in the screenshot. Files in `/home/user/scratch/w9/critic/` and `/home/user/scratch/tax-critic/`.
