# credit_note 0.1.0: critic review, round 3

## Verdict

Ready to merge as it stands. All three states now say in the band what happens to the money, the invoice's date moves to a second line whole instead of splitting, and the stamp has the room it lacked. Nothing I wrote overlapped, clipped or lost a value in the PDF, the arithmetic is right, and the example agrees with the invoice, the receipt and the statement. Three small points are left, two of them in the words around the quill and none on the example.

Counts: 0 must fix, 0 should fix, 3 polish. Kit: one round 2 fault fixed, one note carried over.

## Must fix

None.

## Should fix

None.

## Polish

1. **The stamp's corner still rests on the band's edge.** `refunded.png` at 200 ppi (`z.png`): with a date on it, the lower left corner of REFUNDED ends on the line where the cream stops, over it by less than a point. It was 6 pt over in round 2. The receipt's narrower stamp sits clearly inside with the same `stamp-room`. At `7 * kit.unit` this one does too (`try/k.png`). That costs 6 pt of page, on refunded notes only.
2. **The dates tell of a refund that had not happened yet.** `refunded` is for a credit that "has been sent back", but the schema's example for `refunded_on` is March 12 on a note issued March 10, and `maximal` is issued April 20 and stamped APR 22. A model that copies the examples writes a note dated two days before the refund it reports. Give `refunded_on` the example 2026-03-10, and `maximal` one date for both, as `refunded.md` already has.
3. **In Word the stamp covers part of the amount; the brief says it "touches" it.** Through LibreOffice, `refunded.docx` draws the stamp over about the lowest quarter of "$170.00" (`try/cmp.png`, top right). The figure is still legible and repeats in the totals. `maximal.docx` is clear. More `stamp-room` does not cure it, and neither does putting the stamp in the flow; I tried both. Say "covers the foot of the amount on a short band". Worth one look in Word itself.

## Earlier findings, retested

| Round 2 | Result | How tested |
| --- | --- | --- |
| Polish 1, the date splits | Fixed | Six numbers of 16 to 24 characters, US Letter and A4, with a long date: "of Dec 28, 2026" always stays on one line, beside the number or under it |
| Polish 2, `off_invoice` silent in the band | Fixed | `a4`: "Taken off the invoice"; also with no invoice number |
| Polish 3, stamp over the edge | Nearly | Polish 1 above |
| Polish 4, row count and the naming contradiction | Fixed | 32 rows counted; the first row now reads "Visual language and applications" |
| Kit 1, large whole numbers stop the render | Fixed | 10⁸ × 10⁹ and 10⁹ × 10⁹ both print |
| Kit 2, the README on Greek | Open | Line 463 still says Greek draws empty boxes. The brief is right and the README is not |

## Also checked

- **The brief.** Greek prints in part, "Άννα" and "Έλλη" as boxes; Cyrillic and Japanese as boxes, all with the warning; the Latin sample is whole. A number of 24 ordinary characters keeps to one line; 24 capital Ws do not.
- **The band** with every settlement: with no invoice number, with only its date, refunded with no date or method, a nine-figure SEK credit, no items. No orphan label and no overlap.
- **Totals** recomputed in decimals for the example and all six fixtures; all agree. The $1,371.50 of March 10 is on the statement.
- No invisible character in the text of the example or `unbroken`. `npm run check -- credit_note` passes with the notes the brief lists, `npm run references -- credit_note` says `same`, and the preview equals a fresh render.

## Renders looked at

Under `/home/claude/scratch/critic-credit_note-3/`: `f/`, the example, blank and all six fixtures at 110 ppi, every page; `hr/`, twenty-one hostile documents; `z.png`, the stamp at 200 ppi; `m4.png`, the example, `refunded` and `maximal` as Word through LibreOffice; `try/`, scratch copies behind Polish 1 and 3. Not done: the form on screen, Word proper, a real print.
