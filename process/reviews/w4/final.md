# w4, final review

**Must fix 0. Should fix 0 of its own (two shared ones are in `w9/final.md`). Polish 3.** The edition is current: `fw4.pdf` downloaded from irs.gov on 2026-12-24 is the 2027 form, created 12/17/26, byte-identical to `design/w4/source/fw4.pdf`; the IRS's page for the form lists no recent development.

## Must fix

None.

## Should fix

None of its own. Shared, in `/home/user/reviews/w9/final.md`: 2 (the main description never shows in the editor; here it holds "sign and date Step 5 by hand", "give the employer page 1" and the nonresident alien notice) and 3 (the catalogue's "checked fields").

## Polish

1. **A zero stops the whole document.** `qualifying_children_amount: 0` is an error ("the least is 2300"), not a warning, so no page renders. A payroll export or a model will send 0 for an employee with no children. The bound earns its keep by refusing a count, and "Leave blank for none" is in the help; "Leave blank, not 0, for none" in the three credit fields would prevent the case.
2. `maximal.md` is an impossible filer: other income of 1,250,000 beside credits that Step 3 allows only up to $200,000 of income for a head of household. A shorter true figure would test the box as well, or leave the credits to a smaller income.
3. In the example, the employer's name and address print larger than every other entry on the page. The box is 24 pt high for two lines and the engine fills it. Cosmetic.

## Checked and sound

- **Documents.** `a`: a head of household with one child and two other dependents, and $40 extra a paycheck. `b`: a 51-character last name, a 99-character address, eight-figure amounts, 0 extra withholding, an SSN and EIN without hyphens. `c`: an exemption claimed over leftover answers. All fell in their boxes at a readable size; `c` kept Steps 1(c) to 4 off the page and warned for each leftover. Cents, `1,200` and a count of 2 are refused by name.
- **Pages.** Page 1 of the example, `minimal`, `maximal`, `exempt`, and my three. Pages 2 to 8 by the mapping script.
- **Sums.** Example 2 × 2,300 + 500 = 5,100. `maximal` 9 × 2,300 + 5 × 500 = 23,200. The first days of work, 01/04/2027 and 12/28/2027, are a Monday and a Tuesday.
- **Facts.** The $2,300 and $500 credits, the $200,000 and $400,000 limits, the age and number rules for a child, the choice between 2(b) and 2(c), the two exemption conditions, February 15, 2028, Notice 1392, and worksheet lines 4, 15 and 16 agree with the form. Both quotations from Publication 15-T (2027) in `provenance.yaml` stand in it.
- **Gate.** `npm run check` passes, `npm run references` says `same`, `form-mapping.mjs` says every box answers its line.
- **Round 1.** Nothing has come back. Its remark on the size of the employer's address is Polish 3.

## For the page-design review

None: the page is the IRS's.
