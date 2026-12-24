# w4, round 1

**Verdict.** A good quill, close to done. The edition is the current one (irs.gov's `fw4.pdf`, downloaded today, is the 2027 form created 12/17/26, byte-identical to `design/w4/source/fw4.pdf`), all 98 of the IRS's boxes are present, and putting Steps 1(c) to 4 under `withholding` is an elegant way to make the exemption rule hold: choosing it empties those steps and warns about anything left there. Two things keep it from shipping: a count of children typed where an amount belongs prints as "$2" without a word, which `min` can stop today, and the employment date prints as 2027-01-04 on a United States form.

## Must fix

1. **A count passes as an amount.** `Quill.yaml`, `credits.qualifying_children` and `credits.other_dependents`, both `min: 0`. The key reads as a count, and `qualifying_children: 2` prints "$ 2" on line 3(a) silently, costing the employee thousands in over-withholding. Set `min: 2300` and `min: 500`: I tried the first in a scratch copy and `2` is refused with "the least is 2300". Say "leave blank for none" in both, since 0 is then refused, and consider the keys `qualifying_children_amount` and `other_dependents_amount`, because a model reads the key first.
2. **The date prints ISO.** `employer.first_date_of_employment`, bottom of page 1: "2027-01-04", with a description that admits it. The W-4 prescribes no format, but no United States payroll office writes a date so, and the `i9` beside it prints 01/04/2027. Use the same `text` in mm/dd/yyyy as `i9`, or hold for the engine's date format (already in feedback). Whichever is chosen, both forms should do the same.

## Should fix

1. **Nothing checks Step 3's total.** `qualifying_children: 2`, `other_dependents: 499`, `total: 100` renders with no warning. The brief is honest that the engine cannot add; the main description also says so. Beyond that, `total`'s description should lead with the consequence ("Not added up for you"), since a stranger reads the field and not the form's header.
2. **Step 4(a) leaves out self-employment.** `other_income.description` lists "interest, dividends and retirement income"; the form's list begins with self-employment. Restore it.
3. **Step 2(c) omits when it suits.** The form says the box is generally more accurate than 2(b) if the lower paying job pays more than half of the higher, and otherwise 2(b) is. That is the fact by which a person chooses; quote it in `two_jobs_total.description`.
4. **Nonresident aliens are not mentioned.** Page 3 tells them to see Notice 1392 before completing the form. One sentence in the main description, in the form's words, is enough.
5. **The worksheets go to the employer by default.** The brief says that whoever fills them should remove those pages before handing the form over. The schema's description says only that they are "kept for the employee's own records". Tell the reader plainly: give the employer page 1, not the filled worksheets.
6. **Line 3(b) prints visibly smaller than 3(a)** in pdfium, Chrome's PDF library. `Form.yaml`, `other_dependents`, `h: 11`. At `h: 11.6` it matched 3(a) when I tried it, and the cell has room. Some 30 worksheet boxes share `h: 11` and need the same.
7. **Names outside Windows-1252 are damaged in print** (a missing or `?` letter; shown on `w9` and `i9`, which use the same boxes). The name must match the social security card. Engine feedback, a line in the brief, and a word in the name fields' descriptions.
8. **An incomplete identity passes.** SSN `12-345` and `000456789` without hyphens, a blank address and a blank filing status all render silently. Engine limits, except that the brief should list them.

## Polish

1. Amounts print without separators: "$ 1250000" in `maximal`. `4,600` is what a person would write. Belongs in the same engine request as the date format.
2. The child must be under 17 "as of December 31" and have the required social security number. The description says only "under age 17".
3. The employer's name and address print noticeably larger than everything else on the page in the engine's picture, and about half that size in pdfium at maximal length. A shallower box would even it out.
4. `withholding` reads oddly as a label over Steps 1(c) to 4. "Withhold tax or claim exemption" would say what is being chosen.
5. `recheck: quarterly` is looser than the form's yearly change each December. State the month in `provenance.yaml` as the brief does.
6. The fields follow the form except the SSN, which precedes the address. That matches the printed reading order; no change needed.

## Checked and sound

`npm run check -- w4` passes; `form-mapping.mjs w4` reports identical pages and every box on its line. Arithmetic by hand: 2 × 2,300 + 1 × 500 = 5,100 in the example; 9 × 2,300 + 5 × 500 = 23,200 in `maximal`; 3 × 2,300 = 6,900 in mine. The two exemption conditions, the February 15, 2028 date, the $200,000 and $400,000 limits, and worksheet lines 4, 15 and 16 agree with the form's text. A negative amount, cents and an impossible date are all refused. Sample SSN area 000 and EIN prefix 00 cannot be real. The signature stays blank. The exemption tick lands in its box.

## Renders looked at

Page 1 of: example (engine and form screenshot), blank, minimal, exempt, maximal; my own married worker with two jobs and three children, an exemption claimed over leftover answers, and a wrong form. A further wrong form was refused, as it should be. Pages 2–8 through the mapping script's pixel comparison, not by eye; I did not fill the worksheet boxes, only confirmed that they cover the IRS's. Files in `/home/user/scratch/w4/critic/` and `/home/user/scratch/tax-critic/`.
