# purchase_order 0.1.0: critic review, round 3

## Verdict

**Ready to merge as it stands.** The one Should fix of round 2 is cured: with a quote or an issue date, which is to say on every ordinary order, the band's facts now start on the page's own lines whichever of them are blank, on both papers. The lone signature lands on the totals' line even when a number column has grown, and the three warnings say the right thing at the right field. Fresh eyes on the example, the blank, the fixtures and the Word file found nothing wrong or careless. One rare combination of blanks still leaves the grid, and is Polish.

Counts: 0 must fix, 0 should fix, 1 polish. Kit: nothing new.

## Must fix

None.

## Should fix

None.

## Polish

1. **With neither a quote nor an issue date, "Terms" leaves its line.** `plate.typ:46` gives the wide first column to the quote or the issue date only. When both are blank, "Deliver by" takes a narrow column at the left margin and "Terms" starts at 144.0 pt, under nothing, where "Deliver to" stands at 244.8 (`b-us_letter-0011.png`, and the same on A4). The issue date defaults to today, so the writer has to clear it to get here; an undated order is a poor order anyway. It is worth the few words only because the comment above the line ("The first fact there is takes the wide column") and the brief ("a blank fact never moves another off its line") both promise more than the code does. In a scratch copy this third column puts "Terms" at 244.8:

   ```typst
   if d.quote_number != "" or d.issued != none { kit.tracks.fact } else { party-column },
   ```

   The comment on line 7 also says "moves none of the others". Facts to the right of a blank one do close up, to the next line; "moves none of the others off the grid" would be true.

## Earlier findings, retested

| Round 2 | Result | How tested |
| --- | --- | --- |
| Should 1, facts row loses its columns | Fixed, but for Polish 1 | All 16 combinations of quote, issue date, delivery date and terms, and each party blank or both, on Letter and A4: 38 renders. In 36 every fact starts on a line of the grid |
| Polish 1, facts without a quote nearly line up | Fixed | `fx-a4.png`, `fx-minimal.png`: "Issued" stands under "Supplier", the next fact under "Deliver to" |
| Polish 2, lone signature misses the totals | Fixed | `sig-a4long.png`: rate $1,234,567.891234, quantity a million, no contact. Totals and signature start together, and a two-line approver wraps under the rule |
| Polish 3, item code and unit unexplained | Fixed | In the brief's "Left out on purpose" |
| Polish 4, an order of nothing or less is silent | Fixed | See the warnings below |
| Polish 5, very long instructions | Decided in the brief | True: `long-1.png` to `long-3.png` run on in the left half, with nothing lost |

## What I checked and found right

- **Warnings.** A rate of 0 warns at that row's `rate`. A total of −$30.00 and a 100% discount warn at `items`. Delivery the day before issue warns at `deliver_by`; delivery on the same day does not. A blank form, and a line with a price, say nothing.
- **Arithmetic.** 16,620.00 + 914.10 = 17,534.10, the figure on the invoice and the statement. `maximal` 63,790.58 − 4,784.29 + 3,687.89 = 62,694.18; `a4` 6,486.37 + 1,297.27 = 7,783.64.
- **Signature.** Alone with a name, alone without, with no lines, and beside a contact: always on the right half, and none on the blank.
- **Pages.** Twenty and forty lines break cleanly, and the totals travel with the last line.
- **The brief.** Scripts, Word losses, fixtures and the two fields no click reaches are as it says. No invisible characters in the text of the `unbroken` PDF.
- **Story.** Deposit of January 26, quote, roastery, dock and approver agree with the siblings.
- **Gate.** `npm run check` passes with the notes the brief records; the references say `same`.

## Renders looked at

In `/home/claude/scratch/critic-purchase_order-3/`: the example at 110 and 200 ppi; the blank and all five fixtures, every page; `band-us_letter.png` and `band-a4.png` (the 38 bands); `sig-*`, `w-neg`, `long`, `many`, `scripts`; the example and `maximal` in Word through LibreOffice, every page (`word.png`). Of the other `w-*` documents I read the warnings only. Not done: the form in the app (no browser; judged from the schema), Word itself.
