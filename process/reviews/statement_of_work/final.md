# statement_of_work: final review

Exact where it was contradictory before; the example's money and dates all hold. Must fix 0, Should fix 4, Polish 4. (K) marks a finding in the frozen report kit. Own documents, all in `/home/user/scratch/final/fp/src/`: `sow1.md` (a clinic's website, standalone, email for an address), `sow2.md` (German and Japanese parties, monthly fee in yen, A4), and four probes `sow3.md` to `sow6.md`.

## Must fix

None.

## Should fix

1. **A contract with no fee and no services is offered for signature, with no warning.** `sow3.md`: a master agreement, two companies, nothing else. The page prints Contract, then Signatures with both sets of lines; the form says nothing. `plate.typ` asks about a blank fee only where milestones exist (`open` and the `fees.value` warning), and never about blank `services`. A model that drops one key produces this. Warn at `fees.value` and `services` once the document is started; whether to withhold the lines too is the supervisor's call, since a master agreement might hold the fee.
2. **A fee is silently rounded to another amount.** `sow5.md`: `monthly_fee: 1234.567` prints "$1,234.57 a month". `sow2.md`: 6,250.5 in yen prints "¥6,251 a month". The brief says the page never corrects a number, and only the hourly rate is printed as typed. It can also invent a dispute: `sow4.md`, a yen fee of 1,000.4 with milestones of 333.5, 333.5 and 333.4, which add up to it, prints "not ready to sign" because the rounded parts make 1,001. Warn where a stated amount has more decimals than its currency.
3. **(K) A signer's name or title of two lines touches the caption above it.** "Vice President of Operations and Patient Services", 49 characters where 80 are allowed, prints directly under "Name" (`sow6.md`; also `sow2.md` and `maximal` page 19). `kit.signatures`, `kits/report/package/kit.typ:1362`. On the one block that is signed, it looks like a fault.
4. **(K) A table's total can fall alone on the next page.** Seen in `project_proposal` `maximal` page 18, through the `data-table` that sets the milestones here. Not seen in this quill's own fixtures.

## Polish

1. A statement that takes effect on February 1, 2027 under an agreement dated March 1, 2027 draws no warning (`sow3.md`). The other date slips do.
2. The brief says two bounds are wider than in `services_agreement`. A third is: `notice_address` takes 240 characters here and 200 there. The signer is titled "Signer's Name" here and "Print name" there, while the brief says the title is the same. (That quill is being changed as this is written.)
3. The brief calls the example "the proposal's dates with a test for each". The six transfer points are due March 14 in the proposal and March 19 here, for a good reason (five weekdays of measurement) that the brief should give.
4. The catalogue description ends in a full stop; those of the other two quills do not.

## Checked and right

- **Sums**, recomputed: example 26,880 + 25,500 + 23,500 + 28,000 + 12,000 = 115,880, the proposal's price. `maximal` CHF 4,138,703.40. `other-fee` 8,200. `unsettled` 1,750 against 2,000, 250 apart. Mine 8,400.
- **Dates**: M3, M4 and M5 fall ten days after D1, D3 and D4 are due, as the rejection period has it.
- Each branch reads as one contract: "made under" with either order, "Requirements" where nothing is accepted, milestones without amounts under an hourly fee, one test or none. A lone "None" for a duty prints nothing.
- Warnings met in my documents and in `unsettled` name the right field, and their advice works.
- **Schema**: filled from the schema alone, the nested choices included, with no wrong guess. "The name of the signed agreement, as its title page gives it" is enough to avoid a doubled "the".
- **Text** read back from the PDFs is as typed; no zero-width character. The page is a layout with its own wording; no lawyer's reading was done, and I checked no point of law.
- **Code and papers**: no dead code found; provenance is true.
- **Word** (LibreOffice): three pages, the same document.
- **Gate**: `check` passes with the notes of `unsettled`; `references` says `same`.

## Looked at

My six documents, the example, blank and all six fixtures. `maximal` and `a4` were viewed reduced, with several pages to a sheet. The whole form; Word pages at 60 ppi.

## Against round 1 (read after the findings above)

Its six Must fix have not come back. Must fix 6 was settled for the hourly rate alone, and Should fix 2 above is the same fault in the other fees. Its Should fix 10 (a blank fee) was settled only where there are milestones, see Should fix 1. Its Polish 6 is Should fix 3 here, still open in the kit; Polish 4 (effective after the work starts) now warns.

## For the page-design review

- Page 1 of my `sow1.md` ends a quarter short, since the deliverables move whole to page 2.
- "(CUSTOMER)" falls to a second line in the example's signature block, while "(PROVIDER)" stays on the first.
