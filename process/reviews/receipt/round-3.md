# receipt 0.1.0: critic review, round 3

## Verdict

Ready to merge as it stands. The band now answers its question in every state: a part payment says "left to pay", an overpayment "in credit", and a settled receipt wears a stamp that sits wholly inside the band, on the shortest band as on the longest. The new warning fires where round 2 asked for it. It misses the same slip when the writer also types the amount, and that page is the worse of the two, because it promises the payer a credit that does not exist. That is a change to one condition, and worth making before the pull request; it does not touch the example or any fixture. Everything else holds.

Counts: 0 must fix, 1 should fix, 1 polish. Kit: nothing new.

## Must fix

None.

## Should fix

1. **The warning on `paid_earlier` is silent when the amount is typed.** `plate.typ`: `#if earlier > 0 and d.amount_received == none and received == 0`. Take the example, put the invoice's whole $17,534.10 in "Paid earlier" (the slip the warning is for) and type the $12,534.10 that arrived. The page prints "$12,534.10 in credit" in the band, PAID · IN FULL under it, and "Credit balance $12,534.10", with no warning (`hr/ex_double.png`). A model filling every field it has a figure for will do this more often than leave the amount blank. An earlier payment that covers the whole total leaves nothing for this one, whether the amount is typed or not. Test that instead:

   ```typst
   #if itemised and earlier > 0 and earlier >= sums.total {
   ```

   Tried in a scratch copy: it warns on this document and still on the one where the amount is blank, and it stays quiet on the example, the blank and all seven fixtures, `overpaid` included.

## Polish

1. **In Word the stamp touches the new "in credit" note.** Through LibreOffice, `overpaid.docx` puts the stamp's upper edge against the last letters of "$100.00 in credit" (`wz.png`, left). It stays readable, and the example's stamp clears its amount. The credit note's brief records the same habit; one clause in this one would do. I could not test Word itself.

## Earlier findings, retested

| Round 2 | Result | How tested |
| --- | --- | --- |
| Should 1, this payment counted as an earlier one | Fixed where the amount is blank | `earlier_eq`, `earlier_more`: warns at `paid_earlier`. Not where it is typed: Should fix 1 |
| Should 2, the brief on Greek | Fixed, and true | "Παπαδοπούλου" prints, "Άννα" and "Έλλη" are boxes, Cyrillic and Japanese are boxes, all with the warning; "Łukasz Żółć & Ærøskøbing Straße" is whole (tested in the credit note, same kit and fonts) |
| Polish 1, overpayment not in the band | Fixed | `overpaid`, `short_over`: the note clears both the amount and the stamp |
| Polish 2, "still owed" against "Balance left" | Fixed | "left to pay" |
| Polish 3, stamp over the band's edge | Fixed | Inside the cream by about 2 to 3 pt on the shortest band I could make, with and without the note |
| Polish 4, the brief on the amount warning | Fixed | "once the payer is named"; silent without a payer, warns with one |

## What was tried

- **The band**: seventeen documents with the shortest possible band, US Letter and A4, a nine-figure amount in SEK that is scaled down, a payer of eight lines, no payer, no number, a part payment, an overpayment. Nothing touched and the stamp never left the band.
- **The figures**: an earlier payment equal to, above and one cent below the total; a typed zero; a zero total, with and without an earlier payment; a negative total. No stamp where no money came. `overpaid`: 2,400 − 400 − 2,100 = 100.00 in credit. 3 × 0.335 with 5.5% tax comes to $1.07, less $1.01 leaves $0.06.
- **Totals** recomputed in decimals for the example and every fixture; all agree. The date, amount, method, invoice and deposit agree with the invoice's and the statement's examples.
- No invisible character in the text of the example or `unbroken`. `npm run check -- receipt` passes with the notes the brief lists, `npm run references -- receipt` says `same`, and the preview equals a fresh render.

## Renders looked at

Under `/home/claude/scratch/critic-receipt-3/`: `f/`, the example, blank and all seven fixtures at 110 ppi, every page; `hr/`, the hostile documents, with `c.png` for the stamp enlarged; `m4.png` and `wz.png`, the example, `overpaid` and `maximal` as Word through LibreOffice. Not done: the form on screen, Word proper, a real print.
