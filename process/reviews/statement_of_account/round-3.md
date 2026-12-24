# statement_of_account 0.1.0: critic review, round 3

## Verdict

**Ready to merge as it stands.** The one Should fix of round 2 is cured, and thoroughly: the ages add up to the balance in every case I could make, 90 random accounts among them, 33 with opening invoices that exceed the opening balance. The new warnings fire where they should and read well, seven ages now share the width evenly on both papers, and `carried` really does continue `late`. The page remains what a statement should be: one figure at the top, credits findable at a glance, and an honest line about what is late. Two points of alignment and fit are left, both at sums few studios will meet.

Counts: 0 must fix, 0 should fix, 2 polish. Kit: nothing new.

## Must fix

None.

## Should fix

None.

## Polish

1. **Seven ages meet at nine figures.** `plate.typ:157` sets no gap between the columns. At $12,345,678.90 in all seven there are 2.3 pt between amounts on A4 and 4.7 on Letter. At $123,456,789.01 they overlap by 1.7 pt on A4 and stand 0.7 pt apart on Letter, so the row reads as one number (`sevenC-a4.png`). It takes an undated entry, which warns, an unexplained opening balance and sums of that size at once, so it is rare. Setting the amounts at `kit.size.small` when there are seven would give about 7 pt back; not tried.
2. **The ages part from the totals when the table grows.** The strip stands on the fixed `kit.aside`; the totals follow the table's number columns. In the quill's own `maximal`, page 4, "Opening balance" starts at 316.6 pt and "31 to 60 days" at 331.2. The brief says the last three ages sit under the money columns. The kit offers no public way to read the grown width, so the plate can hardly do better; the brief could say "until a sum of seven figures widens them".

## The ageing, worked again

**By program.** I wrote the ageing separately, in exact decimals and as a queue of debts paid oldest first, and compared it with the text of 90 rendered statements: random entries of all five kinds, some undated, some after the statement date, up to four opening invoices, opening balances equal to, above and below them, zero, and in credit, five terms, both papers. Every age, the closing balance, the past-due line and its "or more", the presence of the strip and the excess warning agreed: no mismatch.

**By hand.**

| Document | Working | Page |
| --- | --- | --- |
| `held` | Opening 1,000.00 against an invoice of 1,500.00, so 500.00 was on account. 1,000.00 left of April 20, due May 20, 41 days; 200.00 of June 22 not yet due | Agrees; $1,200.00, of which $1,000.00 past due |
| `credopen` | Opening −200.00 with an invoice of 300.00: 500.00 on account clears the 300.00 and 200.00 of the next 500.00 | $300.00 at 31 to 60 days, balance $300.00 |
| `carried` | Opening 5,540.00, invoices 4,800.00, so 740.00 brought forward. 2,000.00 clears it, then 1,100.00 and 160.00 of June's | 1,340.00, 1,300.00, 900.00 = 3,540.00 |
| `late` | 1,240.00 less 500.00 is 740.00 brought forward; the rest at 11, 52, 77 and 103 days | Agrees; 5,540.00, the opening of `carried` |
| Example | 6,161.20 less 1,371.50 is 4,789.70, due March 25, 6 days | Agrees |

## Earlier findings, retested

| Round 2 | Result | How tested |
| --- | --- | --- |
| Should 1, ages exceed the balance | Fixed | Above. The `held` fixture keeps it so |
| Polish 1, seven ages tight | Fixed to eight figures | `seven*`, `sevenM*`, `e8-*` on both papers. Beyond that, Polish 1 |
| Polish 2, an invoice in both places | Fixed | An opening invoice dated within the period warns at its row |
| Polish 3, an entry after the statement date | Fixed | Warns at its row, once for this and once for the period where both apply |
| Polish 4, no sample for `opening_invoices`; `carried` against `late` | Fixed | Both row fields have an example and the example document's table stays empty. The four invoices and 740.00 match |

## Also right

- **States.** Paid to zero ("Nothing is owed"), no entries, only an undated entry, a closing credit with no ages, whole yen, 120 entries over five pages with a long note beside the totals.
- **Warnings** for no date, outside the period, after the statement date, an opening invoice within the period, and the excess: each at the field it is about, and none on the example or the blank.
- **The brief** on scripts, Word, fixtures (49 entries, four pages) and clicks is true. No invisible characters in the `unbroken` PDF.
- **The story** agrees with the invoice, receipt, credit note, packing slip and purchase order.
- **Gate.** `npm run check` passes, with the warnings `held` and `unbroken` are there to give; the references say `same`.

## Renders looked at

In `/home/claude/scratch/critic-statement_of_account-3/`: the example at 110 and 200 ppi; the blank and all eight fixtures, every page; `h1.png` and `h2.png` (`seven`, `sevenM`, `sevenC` and `sixC` on both papers, `credopen`, `opsnoop`, `noentries`, `zero`, `future`, `undonly`, `jpy`); `long120`, `scripts`; the example and `maximal` in Word through LibreOffice, every page. The 90 in `rnd/` and the `e8-*` pair by their text only. Not done: the form in the app (no browser; judged from the schema), Word itself.
