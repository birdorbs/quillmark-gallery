# i9, round 1

**Verdict.** The strongest of the three in structure: four groups named for who fills them, List A or Lists B and C as one choice, and the anti-discrimination rules stated where the employer will read them. The edition is current (uscis.gov lists 01/20/25, and today's download, expiring 05/31/2027, is byte-identical to `design/i9/source/i-9.pdf`). Only the nine signature lines of the source's 130 boxes have no counterpart, and the brief explains why. What holds it back is Supplement B, whose descriptions leave out whom an employer should not reverify and how to add a rehire to a form already signed; the numbers in items 3 and 4, which print tiny in Chrome's renderer; and dates that accept anything at all.

## Must fix

1. **Supplement B does not say who should not be reverified.** `Quill.yaml`, `supplement_b.description` and `document_title`. The instructions (page 5) say: "You should not reverify the employment authorization of U.S. citizens and noncitizen nationals, or lawful permanent residents (including conditional residents) who presented a Permanent Resident Card (Form I-551) or other employment authorization documentation that is not subject to reverification", and that reverification does not apply to List B documents. The group now says only that it is for someone "whose work authorization must be verified again". An employer or model filling a rehired citizen's entry may ask for documents the instructions say not to ask for. Quote it.

## Should fix

1. **The numbers of items 3 and 4 are tiny.** `Form.yaml`, `resident_a_number`, `uscis_a_number`, `i94_admission_number`, `foreign_passport`, all `h: 11.16`. In pdfium, Chrome's PDF library, they print at about two thirds of the size of the text around them, at any length. At `h: 11.6` in a scratch copy they came out at normal size and stayed inside the cell. Easy, and well worth it.
2. **Any text passes as a date.** Birth date `13/45/2030`, authorization `13/45/2020`, a passport expired in 2001 and a first day of employment of `Tuesday` all render without a warning. Choosing `text` to get the form's mm/dd/yyyy is the right trade today, and the brief and feedback say so; but the main description should tell the user that dates are not checked. Move to `date` as soon as the engine can print the format.
3. **How to use it for a rehire or reverification is not explained.** I filled only the employee's name and one Supplement B entry, and page 4 came out right, but page 1 also came out, bearing the name on an otherwise unsigned Section 1. Say in `supplement_b.description`: for a form already signed, fill only the employee's name in Section 1, print page 4 and attach it to the completed form.
4. **Item 4's "one of these" is not enforced.** All three numbers together, or none, pass silently. The brief records this for three; add that none also passes. The I-94 description says "Eleven characters" where the instructions say 11 digits: use the issuer's word, or say where the wider rule comes from.
5. **Short hires are missed.** The main description gives Section 2 three business days. The instructions add that for a job of less than three business days it must be done no later than the first day. Employers of day labour need that clause.
6. **Names outside Windows-1252 are damaged.** `Łukasz Đ Nguyễn` prints as `?ukasz`, `?`, `Nguy?n` in the engine's picture. Poppler drops the letters outright, and on `w9` so did pdfium. On this form of all forms such names are common, and it asks for the current legal name. The engine warns, but its hint that viewers show the full text did not hold for these two. Engine feedback, a line in the brief, and advice in the name fields to check the print.
7. **The instructions are not mentioned.** The form says that employers must make them available to the employee. The quill ships only the form. One sentence with the address in the main description would do it.

## Polish

1. The social security number sits as one block across about four and a half of nine cells. The dividers are faint, so it reads well, but it shares the `w9` problem and its cure (a comb setting).
2. `additional_information` prints larger than any other entry on the page (about 12 pt against 9). Cosmetic; the engine offers no size.
3. No List A field has an `example`, so the JSON Schema shows none for the passport case; titles are covered in prose, issuing authority is not. Add "such as U.S. Department of State" to its description.
4. A receipt shown in place of a document has no guidance on where its title goes beyond `additional_information`'s "a receipt later replaced". Point to the Lists page and the M-274.
5. `maximal.md` is a list of maximal strings rather than a person: the same preparer four times, and three rehires a month apart.
6. The employee's name prints on both supplements even when unused. The brief says so; the section descriptions should add that unused supplements need not be printed.

## Checked and sound

`npm run check -- i9` passes; `form-mapping.mjs i9` finds every box on its line and only the 39 edge pixels that `provenance.yaml` declares. Entering List B or C documents while List A is chosen warns and keeps them off the page. A fourth reverification, a hyphenated SSN and a ZIP+4 all warn. The one-name rule, the N/A rule for refugees and asylees, conditional residents, the SSN's voluntary status and the ITIN ban agree with the instructions. Sample numbers are zeros and cannot be real. Signatures have no box, and the signing dates are left for the signer. Ticks are centred.

## Renders looked at

Page 1 of: example (engine, 200 ppi), blank, minimal, list-a, maximal; my own citizen with a passport, permanent resident with List B and C documents (engine, 200 ppi), and a wrong form. Page 3 of: example, blank, maximal. Page 4 of: blank, maximal, and my own rehire. Page 2 in the form screenshot and by the mapping script's comparison. Files in `/home/user/scratch/i9/critic/` and `/home/user/scratch/tax-critic/`.
