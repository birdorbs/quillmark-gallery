# statement_of_account 0.1.0: critic review, round 1

## Verdict

The page is good: a ledger anyone in accounts would recognise, one clear figure at the top, the credits column readable at a glance, and arithmetic that is right to the cent on every document I recomputed. The blank is sound and `check` passes. It is not ready, for one reason that goes to the document's purpose. A balance brought forward is dated the day before the period, so each new statement forgets how late the old debt was. I took the quill's own `late` fixture, which reports $1,840.00 as over 90 days late on August 31, and wrote September's statement from its closing balance: all $5,540.00 now reads "1 to 30 days late". The brief knows the assumption but the form does not mention it, and the brief's way round it raises a warning on every row. Behind that are smaller cases where the page states something it does not know (an undated amount is "Not yet due", an entry with its kind cleared is taken off the balance), a long unbroken token that prints over the amounts, one contradiction with the timesheet's example, and a rule that underlines a figure in Word.

Counts: 1 must fix, 5 should fix, 6 polish. Kit: 1 suggestion, not counted.

## Must fix

1. **Old debt turns young on the next statement.** `plate.typ:39` dates the whole opening balance the day before `period_start`. On a monthly statement, which the brief calls the usual one, that means money carried forward can never show as more than about 30 days late, and often shows as not late at all.
   - `september.md`: the `late` fixture carried on one month, opening at its closing 5,540.00, terms due on receipt. Printed: 1 to 30 days, $5,540.00, every other age zero. From the entries of `late.md` it should be 31 to 60: 900.00; 61 to 90: 1,300.00; over 90: 3,340.00.
   - `open45.md`: opening 5,000.00, period March, terms Net 45. Printed: "Not yet due $5,800.00", and no "past due" line under the headline, however old the 5,000.00 is.

   "How much is late" is one of the three things the brief says a reader looks for, and a statement goes out as a demand for payment. Never overstating is a fair principle, but the page does not say it is guessing. `opening_balance`'s description does not say so either, and points the writer straight at the fault ("the closing balance of the last statement"). The way round it in the brief, listing the old invoices as entries, warns "This date falls outside the period" on each one (`workaround.md`), and moves them out of the opening balance into the period's charges.

   Suggestion: let the writer say how old the opening balance is, by copying the five figures the last statement printed, or as rows of `date` and `amount` that add up to it. The rows age exactly and are the smaller idea to explain. While they are blank, do not sort the opening balance into an age: print it as its own column, "Brought forward", or leave the ages off. Add a fixture that carries `late` into the following month.

## Should fix

1. **An amount with no date is called "Not yet due".** `plate.typ:46` treats an unknown due date as zero days late. An undated invoice of 800.00 lands there (`undated.md`). So does an opening balance with no `period_start` and no dated entry (`noperiod.md`). With `period_start` blank and one payment on March 20, the opening 5,000.00 is dated March 19 and also prints as not yet due (`noperiod2.md`), because line 37 falls back to the first entry's date. The page makes a claim it cannot support, silently. Call `qm.warn` on the blank date, and do not count the amount as current; or withhold the ages until every amount owed has a date.
2. **An entry with its kind cleared reduces the balance.** `adds` is false for anything not in `adding`, so `kind: ""`, which the JSON Schema allows, prints "Entry X-9" in the Credits column and takes 800.00 off what is owed, with no warning (`kind.md`; `null` and a missing key correctly read as invoice). Treat a blank as the default, invoice, or leave it out of the sums and warn.
3. **A long unbroken token in `detail` prints over the amounts.** A 58-character transfer reference, inside `max: 160`, runs under the Charges figure (`token.md`); 90 W's run off the paper (`names.md`). The kit cures this in `description-column`; the plate's own Entry column (lines 137 to 148) does without it. The breaking helper is private, so either build the cell so that `description-column` can print it, or give the kit an optional way to pass a custom lead. The brief's `unbroken` fixture misses this, since its link has slashes and hyphens to break at.
4. **The example disagrees with the timesheet's.** `timesheet` shows a week of February 9 under PO HL-2304: 36.5 hours on café signage, menu boards, press checks and launch posts, $5,840.00 before tax. This statement claims every invoice to March 31, and the only one for that work is INV-2026-019, "Launch signage and menu boards", at 3,692.50, which is 3,500.00 plus 5.5% tax. No invoice accounts for the rest. Making INV-2026-019 6,161.20 (5,840.00 plus 5.5%) ties the two together; the balance becomes 7,269.70, with 1,108.50 still past due. The note beside the totals stays true.
5. **In Word the foot's accent rule underlines "$3,692.50".** Through LibreOffice the green rule sits a point or two under the first age, exactly as wide as an emphasis mark (`w/zc.png`), and under "$0.00" in `maximal`. The brief records that it "sits close under the line above", but on this quill what is above is a figure, so it reads as marking the amount not yet due. Leave a few points of paragraph space under the strip that Word will keep, or end the strip on its own hairline. I have not tested either cure, nor Word itself.

## Polish

1. **The ledger is roomy for a ledger.** With a detail line on each row, an opening balance and three lines of bank details, page 1 holds 8 entries. The ninth moves to page 2 with the totals and leaves about a quarter of page 1 empty (`s09.pdf`, `s10.pdf`). The example is one row from this. A month of trade is often 10 to 20 lines. Setting a short detail beside the number, or a tighter row, would keep most statements on one page.
2. **The five ages leave the grid.** Their columns start at 88, 244, 399, 555 and 710 px of 935 (110 ppi), while everything above and below shares 88, 374 and 506. The last figure also stops well short of the right margin the balance column ends on. Set the ages flush right in their columns, or make the third start on the `aside` line at 506.
3. **A cleared account says "Balance due $0.00"** twice and nothing else (`zero.md`). "Nothing owed", in the place where the past-due line goes, would tell the client in words.
4. **An entry dated after the statement date passes without a word** when it is inside the period: issued March 15, invoice of March 20 (`dup.md`). The period check next to it could cover this.
5. **The brief says "usually monthly", and the example is a quarter numbered ST-2026-03.** Covering January to March is what keeps the Must fix out of sight. INV-2026-016 at 2,480.00 is also the only 2026 invoice that does not divide into a round price plus the 5.5% tax the cast charges (it is 15.5 hours at $160 with no tax); 2,616.40 would.
6. **A refund ages like an invoice**, on Net 30 from the day it was paid (`ageA.md`, 50.00 on June 11 shown as not yet due). Defensible, and rare, but neither the `kind` nor the `terms` description says that charges and refunds fall due on the invoice's terms. A clause would settle it.

## Kit (not counted against the quill)

1. The plate calls `headline` and words "Credit balance" itself (lines 96 to 100) because `amount-due` takes no line beneath the figure. An optional `note` on `amount-due`, `none` by default, would let this and any reminder letter use the component.

## What I checked and found right

**Ageing, by hand.** Two documents of my own, then the fixtures through a separate script in decimal arithmetic (`age.py`).

- `ageA` (Net 30, to June 30): owed 700.10 + 1,000.05 + 2,000.33 + 300.70 + 410.00 + 55.55 + 99.99 + 50.00 = 4,616.72. Credits 2,500.00 + 123.45 = 2,623.45. Closing 1,993.27. The credits clear the opening balance, A1 and 923.30 of A2, leaving 1,077.03, due March 30 and 92 days late: over 90. A3 and A4 (due May 1 and May 30, 60 and 31 days): 710.70. A5 (due May 31, 30 days): 55.55. A6 and the refund: 149.99 not due. Sum 1,993.27, past due 1,843.28. The page agrees on every figure.
- `ageB` (Net 14, JPY, opening in credit by 50, one invoice on each side of each boundary): 0 days late is not yet due, 1 and 30 fall in the first age, 31 and 60 in the second, 61 in the third. Credits of 90 clear 1, 10 and 79 of the 100. Printed ¥5, ¥1,100,000, ¥11,000, ¥21, ¥0, total ¥1,111,026: right. The same page without its credits (`ageC`) puts 90 days in the third age and 91 in the last.
- Example: 1,240.00 + 23,706.60 − 20,145.60 = 4,801.00. The credits clear the opening balance and INV-2026-014 and leave 1,108.50 of INV-2026-016, due March 25, 6 days late. The note says the same.
- `a4`, `late`, `maximal` and `minimal` all match the script, `maximal` to $1,247,567.64 over 90 days.

**The rest.**

- Siblings: the deposit, the payment of 12,534.10, INV-2026-014's total and date, and the credit note (900.00 + 400.00, plus 5.5% = 1,371.50) agree with the invoice, receipt and credit note.
- Amounts are typed positive; `amount: -800` is refused with a clear message.
- Scripts: the brief is true. Greek falls back to Noto Sans Math without a semibold, Cyrillic and Japanese draw boxes and warn, and "Łukasz Żółć & Ærøskøbing Straße" sets whole.
- A long sender's name wraps to two lines at full size.
- Typed values: the text of `unbroken` as a PDF holds no invisible character.
- Pages: 1 to 40 entries and 120 (seven pages). On those I looked at, the totals never stand without a row, headings repeat and no row splits. A note of twelve sections runs on to page 2 cleanly.
- The form, from the schema: the order follows the task, the help is plain, and "Type no balances" is the right sentence in the right place. `terms` and `kind` would be filled correctly from the JSON Schema alone; `opening_balance` is Must fix 1.
- Provenance is complete, and the vendored billing kit is identical to the source.

## Renders looked at

All under `/home/claude/scratch/critic-statement_of_account-1/`.

- The example at 110 and 200 ppi; the blank; all six fixtures at 110 ppi, every page of `maximal`
- `h/`: `september`, `open30`, `open45`, `workaround`, `undated`, `noperiod`, `noperiod2`, `zero`, `kind`, `nokind`, `ageA`, `ageB`, `names`, `cyr`, `jp`, `token`, `dup`, `longnote`, and pages 1, 6 and 7 of `n120`. The sweep `s01` to `s40` by page count, with 7 to 10, 29 and 30 looked at
- `w/`: the example and `maximal` as Word files through LibreOffice
- `ts.png`: the timesheet's example
- `npm run check -- statement_of_account`: pass, with the two Word notes and the `paper` note

Not looked at as pictures: `greek` and `ageC` (text and fonts only) and pages 2 to 5 of `n120`. Not done: a screenshot of the form, and Word itself.
