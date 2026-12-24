# statement_of_account 0.1.0: critic review, round 2

## Verdict

Ready to merge as it stands; nothing in it would embarrass the gallery. The one Must fix of round 1 is cured in the right way: old debt now keeps its age through `opening_invoices`, and whatever nobody dated is called "Brought forward" and never late or current. Every age, running balance and total I worked out by hand or in a separate decimal script matches the page to the cent, on seven documents of my own and all six dated fixtures. The page is still a good ledger: one figure at the top, credits findable at a glance, and the ages now on the same lines as the totals and the foot. One fault is worth the one-line change before release. When the opening invoices come to more than the opening balance, which is what an unallocated credit looks like, the ages add up to more than the balance, and the page can say "$1,500.00 is past due" under a balance of $1,200.00. The form warns, but the page still prints it. The rest is polish.

Counts: 0 must fix, 1 should fix, 4 polish. Kit: nothing new.

## Must fix

None.

## Should fix

1. **The ages can come to more than the balance.** `plate.typ:46` starts the clearing from the credits and an opening balance below zero, but not from the part of `opening_invoices` that exceeds the opening balance.
   - `over.md`: opening 1,000.00, one opening invoice of 1,500.00, one new invoice of 200.00. Printed: balance due $1,200.00, "$1,500.00 is past due", ages adding up to $1,700.00.
   - `negopen.md`: opening −200.00, an opening invoice of 300.00, a new one of 400.00. Balance $200.00, ages $500.00.
   - `zeroopen.md`: opening left at 0, an opening invoice of 300.00, a new one of 400.00. Balance $400.00, ages $700.00.

   The first is a real account, not a typing slip: a client with a 1,500.00 invoice open and 500.00 on account owes 1,000.00 net. The warning ("These come to more than the opening balance they are part of") reaches only the writer, and gives a writer whose figures are true nothing to correct. The client gets a page that contradicts itself.

   The excess is credit already on the account, so it should clear the oldest like any other. One line does it, and covers a negative opening too:

   ```typst
   let cleared = credited + calc.max(0, explained - opening)
   ```

   I tried this in a scratch copy. `over` then prints $1,000.00 past due and $200.00 not yet due, `negopen` $200.00 and `zeroopen` $400.00, each equal to its balance; `partA`, `partB` and `cred2` do not change. Keep the warning, since the third case is usually a forgotten opening balance, but word it for both: "These come to more than the opening balance. The difference is taken as credit already on the account." A fixture would hold it.

## Polish

1. **Seven ages are tight.** When an amount is brought forward and another has no date, the strip has seven columns. On A4 "Brought forward" and "Not yet due" then stand about 2 pt apart at any amount, and amounts of $12,345,678.90 touch or overprint their neighbours (`w3a47`); on Letter that starts at $123,456,789.01 (`w4us7`). Five and six columns hold on both papers up to that figure. The state always carries a warning about the missing date, so few clients will see it. Splitting the full width evenly when there are seven columns would give each about 71 pt on Letter and 69 pt on A4, against 68 and 64 now in the first four.
2. **An invoice listed in both places counts twice without a word.** `undopen.md` has the February 10 invoice of 400.00 in `opening_invoices` and in `entries`, and the page calls 800.00 past due. An opening invoice dated on or after `period_start` cannot be from before the period, so a warning at its row, like the one entries have, would catch it.
3. **An entry dated after the statement date still passes silently** (`pre.md`: issued February 15, a payment of March 20 taken off the balance). It is round 1's Polish 4, and the brief gives no reason for leaving it. The period check beside it could cover it.
4. **`opening_invoices` shows no one what a row looks like.** The field, its `date` and its `amount` have no `example`, though every other value the writer types here has one, so the JSON Schema gives a model no sample for the newest idea in the form. The example document rightly leaves the table empty, since its opening balance is paid. An example on each of the two row fields, as `entries` has, would help if it leaves the example document alone; I have not tested that. Also, the brief calls `carried` "the month after `late`", but `late` ends with 740.00 brought forward and 1,100.00 on the May invoice, while `carried` opens with 1,240.00 unexplained and 600.00 on it. The result is the same after the payment. Rows of 1,100, 1,500, 1,300 and 900 would make the two read as one account.

## Ageing, by hand

**`partA`**, an opening balance partly explained. Net 30, to March 31. Opening 3,000.00, of which 800.00 dates from November 15 and 1,200.00 from December 20, so 1,000.00 is unexplained. Then 500.00 on January 10, 2,000.55 on February 14, a charge of 45.00 on March 1, an undated 100.00, a payment of 1,300.00 and a credit note of 250.00.

- Balance: 3,000.00 + 2,645.55 − 1,550.00 = 4,095.55.
- The 1,550.00 clears the unexplained 1,000.00, then 550.00 of November's, leaving 250.00.

| Amount left | Due | Days late | Age |
| --- | --- | --- | --- |
| 250.00 | December 15 | 106 | Over 90 |
| 1,200.00 | January 19 | 71 | 61 to 90 |
| 500.00 | February 9 | 50 | 31 to 60 |
| 2,000.55 | March 16 | 15 | 1 to 30 |
| 45.00 | March 31 | 0 | Not yet due |
| 100.00 | unknown | | No date |

Sum 4,095.55; past due 3,950.55. The page agrees on every figure.

**`partB`**, the same with a payment of 150.00. The credits of 400.00 leave 600.00 brought forward and November's 800.00 whole. Balance 5,245.55, "$4,500.55 or more is past due". Right.

**`cred1`**, in credit. −500.00 + 300.00 − 100.00 = −300.00. The page prints "Credit balance" and $300.00 unsigned, with no ages and no past-due line. Right.

**`cred2`**, opening in credit and closing owed. −500.00 + 300.00 + 900.00 + a refund of 120.00 = 820.00. The credit clears the 300.00 and 200.00 of the 900.00, leaving 700.00, due February 19 and 40 days late, and the refund, not yet due. Right.

**`bounds`**, due on receipt, one amount on each side of each boundary: 0 days is not yet due; 1 and 30, 31 and 60, 61 and 90 pair up; 91 is over 90. Right.

**`days`** (Net 21: 21 days is not yet due, 22 is late) and **`ob`** (an opening balance wholly explained, no entries) are right too.

**Example:** 1,240.00 + 27,387.80 − 20,145.60 = 8,482.20. The credits clear the opening balance, INV-2026-014 and 1,371.50 of INV-2026-016, leaving 4,789.70, due March 25 and 6 days late, and 3,692.50 not due until April 15. The note says the same.

**Fixtures:** `late`, `carried`, `maximal`, `a4`, `minimal` and `credit` match the script (`age.py`), `maximal` to $1,247,567.64 over 90 days.

## Earlier findings, retested

| Round 1 | Result | How tested |
| --- | --- | --- |
| Must 1, old debt turns young | Fixed | `carried`: 900.00, 1,300.00 and 1,340.00 in the last three ages, right by hand. Without rows the balance is "Brought forward" and the headline says "or more" |
| Should 1, no date read as not yet due | Fixed | `partA`, `unbroken`: its own "No date" column, and a warning at the row |
| Should 2, a cleared kind reduces the balance | Fixed | `kind.md`: read as an invoice, in Charges |
| Should 3, long token over the amounts | Fixed | `unbroken`: 98 characters wrap inside the column. The text of `tok.pdf` holds no invisible character |
| Should 4, disagrees with the timesheet | Fixed | INV-2026-016 is 36.5 h × $160 = 5,840.00, plus 5.5% = 6,161.20 |
| Should 5, Word's rule underlines a figure | Fixed | Example, `late`, `maximal` through LibreOffice: the strip ends on a hairline and the accent rule sits on it |
| Polish 1, roomy ledger | Stands | Eight detailed entries fit with a note and bank details; the ninth goes to page 2 with the totals. It is the kit's row, and acceptable |
| Polish 2, ages off the grid | Fixed | At 200 ppi "31 to 60 days" shares the `aside` line with the totals and Questions |
| Polish 3, cleared account | Fixed | `zero.md`: "Nothing is owed" |
| Polish 4, entry after the statement date | Stands | `pre.md`; Polish 3 above |
| Polish 5, monthly or quarterly; INV-2026-016's price | Fixed | Brief, and the arithmetic above |
| Polish 6, refunds on the invoice's terms | Fixed | Said in the description of `terms` |

## Also checked and found right

- **Siblings.** The deposit of 5,000.00 on January 26 is the purchase order's date and the quote's deposit. RCT-2026-031 is 12,534.10 on March 2. CN-2026-002 is 900.00 + 400.00, plus 5.5% = 1,371.50, dated March 10 and kept on account, which is how the note here uses it. INV-2026-019 (3,500.00 plus tax) names goods the packing slip ships. I found no contradiction.
- **Scripts.** The brief is true: Greek prints in a fallback face with no semibold, Cyrillic and Japanese draw boxes and warn.
- **Names.** A 60-character sender wraps to two lines at full size, and an 80-character client to three.
- **Signs and bounds.** `amount: -5` is refused with a clear message. 0.10 + 0.20 − 0.30 prints $0.00, and yen round to whole units.
- **Pages.** 7 to 16 entries and 120: of those I looked at, none splits a row or strands the totals. A twelve-paragraph note runs on to page 2.
- **Blank and form.** The blank prints the word, the date and the terms. The field order and help read well from the schema, and the `opening_invoices` description says the two things a writer would get wrong: the rows are already in the balance, and are left out once paid.
- **Provenance and packages.** Complete; both vendored kits are identical to their sources.

## Renders looked at

All under `/home/claude/scratch/critic-statement_of_account-2/`.

- The example at 110 ppi, and its head and closing at 200; the blank; all seven fixtures, every page of `maximal`
- `h/`, as pictures: `partA`, `big`, `long`, `script`, `n08`, `n09`, `n11`, `n120`, `longnote`, and the ages of the sixteen `w` documents (four sizes of amount, six and seven columns, both papers)
- `h/`, by their text only: `partB`, `cred1`, `cred2`, `over`, `negopen`, `zeroopen`, `bounds`, `noperiod`, `pre`, `float`, `jpy`, `swap`, `ob`, `days`, `refund`, `kind`, `zero`, `undopen`, `futopen`, `notermsold`, `notermscred`, `tok`; the rest of the `n` series by page count
- `patched/`: a scratch copy of the quill with the Should fix applied, read as text
- Word through LibreOffice: the example, `late`, and pages 3 and 4 of `maximal`
- `npm run check -- statement_of_account`: pass, with the notes the brief records

Not done: Word itself, and a screenshot of the form.
