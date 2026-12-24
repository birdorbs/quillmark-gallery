# credit_note 0.1.0: critic review, round 2

## Verdict

Ready to merge as it stands. The page answers a client's three questions in the band: which invoice, how much, and what happens to the money. The arithmetic is right, every amount is positive, the blank is clean, and the example agrees with every sibling, the statement included. The one must fix of round 1 is gone: a long note now breaks to a second page and no longer prints over the foot. The invoice number keeps to one line, and a refund reads as a sentence. No document I wrote overlapped, clipped or lost anything. What is left is four small points of finish, two of them in the brief and a fixture, which no user of the quill sees. One fault in the money kit stops the render on absurdly large whole numbers; it is shared with the invoice and is listed under Kit.

Counts: 0 must fix, 0 should fix, 4 polish. Kit, not counted: 3.

## Must fix

None.

## Should fix

None.

## Polish

1. **The invoice's date can split across two lines.** `maximal-1.png` prints "INV-2026-014-REV-B of Feb 16," over "2026", with an 18-character number. A 24-character number leaves "of" at the end of its line (`h/k5.png`). Put "of" and the date in one `box` in `credited` (`plate.typ`), so they move to the second line together. The date is printed by the plate, so nothing is inserted into typed text.
2. **`off_invoice` says nothing under the large figure.** `on_account` prints "Held on your account" there and `refunded` has the stamp, but `off_invoice` has a gap, and the answer is only in the foot (`a4.png`). A short note such as "Taken off the invoice" would make the three states match.
3. **The stamp just crosses the band's lower edge.** In `refunded.png` and in a short band (`h/k1.png`) its lower left corner hangs 6 to 6.5 pt below the cream. It touches no text. It looks like a near miss, though, and the brief says "the band keeps room for it". One more `unit` in `stamp-room` would nearly clear it, or the brief can say that the corner crosses.
4. **Two slips in the brief and the maximal fixture.** The brief says `maximal` has 35 rows; it has 32. The fixture's note says the client keeps "the *brand strategy* and the naming work", while its first row credits "Brand identity system: Strategy, naming and visual language" in full. Change that row's detail, for example to "Visual language and applications".

## Earlier findings, retested

| Round 1 | Result | How tested |
| --- | --- | --- |
| Must 1, long note over the foot | Fixed | `room` is gone from the plate. 6 to 11 rows with notes of 5 and 9 sentences, and one row with 45 sentences: page counts for all, five looked at (`sw.png`), no overlap. `long_note` is the fixture asked for |
| Should 1, example against the statement | Fixed | "Held on your account, to set against what you owe" is true of the statement, whose note puts the credit toward the February invoice for launch support |
| Should 2, refund in fragments | Fixed | `refunded.png`: "Sent back to you on March 12, 2026 (Card)." With neither date nor method, "Sent back to you." (`unbroken.png`, `h/k6.png`) |
| Should 3, a refund moves a page break | Accepted, and the brief now says so | 10 and 11 rows still go from one page to two when refunded; 6 to 9 rows do not. The reason holds: the other choice is the overprint of Must 1 |
| Should 4, invoice number cut | Fixed | `INV-2026-000145` (`long_note.png`) and a 24-character number (`h/k5.png`) stay whole. Only 24 capitals of the W and M kind still break (`h/m1.png`) |
| Should 5, reduction rows and the fixture | Fixed, with one remainder | The help on `items` covers a fixed reduction, and the fixture no longer credits the invoice's −500 row. The naming contradiction survives in one row: Polish 4 |
| Should 6, `refunded` means all of it | Fixed | The help says "the whole credit" and sends a part refund to a second note |
| Polish 1, what happens is far from how much | Fixed for two states of three | Polish 2 |
| Polish 2, what Word loses | Fixed | The brief records the row split and the stamp. In my export the stamp covers the lower part of "$170.00", a little more than the brief's "touches". No row split this time |

## Kit

1. **Large whole numbers stop the render, inside the schema's own bounds.** 100,000,000 × 1,000,000,000 gives "value is too large" at `money-kit/lib.typ:58` (`h/k3.md`). 10,000,000 × 1,000,000,000 renders (`h/k4.png`), and so does the first case with a quantity of 100,000,000.5 (`h/k8.png`), so the cause is integer overflow. The invoice fails in the same way at 10⁹ × 10⁹. No real credit note comes near it, but a schema that accepts a value should render it. Turning the amount into a float first in `round-money` changes no ordinary page.
2. **The README is still wrong about Greek.** It says Greek draws empty boxes. Greek prints, in Noto Sans Math.
3. **In Word, the foot's accent rule touches the last line of the example's note** ("the price we charged"), through LibreOffice. The invoice has the same fault, and this brief records it as "close under the line above".

## Checked and sound

- **Arithmetic, recomputed.** Example 900.00 + 400.00 = 1,300.00, tax 71.50, total 1,371.50, as on the statement. Maximal 58,790.58 − 4,409.29 = 54,381.29, tax 2,990.97, total 57,372.26. A4 145.50 + 29.10 = 174.60. 3 × 0.335 and 1.005 both print 1.01. JPY 3 × 333.5 prints ¥1,001, and with 10% off and 10% tax, ¥991.
- **The story.** Rates, tax, client, numbers and dates agree with the invoice. The receipt settles that invoice on March 2, so a credit held on account on March 10 is right. Two of six bags dropped leaves the "four launch roasts" on the packing slip. The `refunded` and `a4` fixtures match rows of the invoice's `paid` and `a4` fixtures.
- **Scripts.** The brief is true. Greek sets in Noto Sans Math (seen in the PDF's fonts), with no semibold; Cyrillic and Japanese draw boxes and warn with `typst::missing_glyph`; "Łukasz Żółć & Ærøskøbing Straße" sets whole.
- **No invisible characters** in the text of the `example`, `maximal`, `unbroken` and `long_note` PDFs, or in the Word files of `example`, `maximal` and `refunded`.
- **Long names wrap at full size**: a 61-character sender on two lines, a client of about 80 characters on three.
- **Bounds.** A negative quantity is refused with a clear message. A quantity of 0, a 100% discount, no items, a blank settlement, and no invoice number print no stray label.
- **Schema.** Compared line by line with the invoice: shared keys, types and order match, and the wording differs only where the document does. It reads well as JSON Schema.
- **Plate and provenance.** Page order, kit components throughout, no dead code; its one comment is true. Both package copies match the kits.
- `npm run check -- credit_note` passes with the two Word notes and the regions note the brief lists. `npm run references -- credit_note` says `same`.

## Renders looked at

All under `/home/claude/scratch/critic-credit_note-2/`.

- `r/`: the example at 200 ppi; the blank and all six fixtures at 110 ppi, every page, on contact sheets `m1` to `m3`. The example was not looked at separately at 110 ppi
- `h/`: `h1`, `h2`, `h4` to `h7`, `h9`, `k1` to `k7` without `k3`, and `m1` to `m4` (long and non-Latin names, 20 rows, tiny and huge amounts, a wordmark, blank groups, A4). `h3` and `k3` stopped on Kit 1, and `h8` was refused as it should be. `k8` was rendered but not looked at
- `sw/`: 26 PDFs by page count, five looked at
- `w/`: the example, `refunded` and `maximal` through LibreOffice. A few accented letters and one minus sign showed as boxes in `maximal`; the characters are right in the file, so I put this down to LibreOffice's PDF
- `inv.png`: the invoice's example, for comparison

Not done: Word itself, a form screenshot (no Chromium here; the form was judged from the schema), and a print on paper.
