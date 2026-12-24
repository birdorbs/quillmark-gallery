# credit_note 0.1.0: critic review, round 1

## Verdict

A good sibling, and close. The page is recognisably a credit note, the reason line gives it a voice of its own, every figure is positive and right, the blank is clean, and the schema reads well. It is not finished. A note of five ordinary sentences under nine rows prints straight through "How the credit is given", and the plate opts in to that fault. The example tells the client the credit comes off the *next* invoice, while the kit's own statement puts it against an invoice that was already open. The refunded state is the weakest part: its foot is three fragments where the brief promises a sentence, and marking a note refunded does move page breaks, which the brief says it does not. An invoice number of 15 characters is cut in two mid-number, on the one document whose job is to name that invoice. All are small changes to the plate, the help and the fixtures. None needs a redesign.

Counts: 1 must fix, 6 should fix, 2 polish. Kit, not counted: 4.

## Must fix

1. **A note taller than the totals prints over the foot.** Nine rows with details, the example's sender, no tax, and a five-sentence note (nine lines): the last two lines run through the accent rule and the label "How the credit is given" (`h/note-9-5.png`, bottom left). Eight rows with seven sentences does the same (`h/note-8-7.png`), and a very long note runs through the footer and off the paper (`h/longnote.png`). The field's help invites "a few sentences", so this is ordinary input, and nothing warns.
   - Cause: `plate.typ:91` passes `room`, and the kit's `closing` then fixes the row's height to the taller of the two totals and never measures the note. The page is not broken because the note's height is not counted.
   - The plate can avoid it. With the `room` line deleted, in a scratch copy, the same document breaks to a second page and nothing overlaps (`h/v-noroom-1.png`, `h/v-noroom-2.png`). `room` can be dropped, or passed only where there is no note. Best is the kit fix (Kit 1), if it is allowed.
   - Add a fixture with a full page of rows and a note longer than the totals. None of the five has one.

## Should fix

1. **The example contradicts the statement of account.** The page says "Held on your account and taken off your next invoice" (`example.png`, foot; `plate.typ:71`). The next invoice after March 10 is INV-2026-019 of March 16. `statement_of_account`'s note says the credit "has gone toward the February photography invoice", INV-2026-016 of February 23, which was already open when the note was issued. The sentence is also too strong in general: a client with an open invoice will have the credit set against that. Print something true in both cases, such as "Held on your account, to set against what you owe us", and reword the help for `on_account` ("to hold the credit for the client's next invoice") to match.
2. **A refund is reported in fragments.** The foot prints "Sent back to you." / "Card" / "March 12, 2026" (`refunded.png`; `plate.typ:76`). The brief says it "says in a sentence what happens". The bare "Card" does not say what it is, and the date does not say of what. One line would do it: "Sent back to you on March 12, 2026 (Card)", with each part left out when blank. With only a method it now reads "Sent back to you. / Card" (`h/refnodate.png`).
3. **Marking a note refunded does move a page break.** The brief says it moves none and that "the band keeps room" for the stamp. Two things grow only when `settlement` is `refunded`: `stamp-room` is added to the figure (`plate.typ:53`), and the foot goes from one line to three. The same document, on account and then refunded, goes from one page to two:

   | Document (rows with a detail line) | On account | Refunded |
   | --- | --- | --- |
   | The example's sender and client, tax | 1 page at 9 rows | 2 pages |
   | Sender with an email only, no tax | 1 page at 11 rows | 2 pages |
   | The same, with a discount and a tax | 1 page at 9 rows | 2 pages |
   | Short band: no addresses, reason or invoice date | 1 page at 12 and 13 rows | 2 pages |

   The short band is 163 pt on account and 193 pt refunded. Put the foot on one line (Should 2) and keep the stamp's room at every status, or correct the brief and drop the promise. `room` in `closing` buys nothing while this is so.
4. **An invoice number over 14 characters is cut mid-number.** `INV-2026-000145` prints as "INV-2026-0001" over "45" (`h/inv15.png`), `2026/03/HL-00145` as "2026/03/HL-001" over "45" (`h/invus.png`), and the quill's own `maximal` prints "INV-2026-014-R" over "EV-B" (`maximal-1.png`). The field takes 24 characters. An accounts desk reads this number first, and the brief says it must be unambiguous. No character is inserted, but text copied from the PDF comes out as two lines. The column is about 74 pt wide and sits between a date column with room under it and a figure column with room to spare. Widen the column when the number needs it, or give the number its own wider place, such as the line above the reason. If it must break, break it after a hyphen or a slash (Kit 2).
5. **An invoice with a reduction row cannot be credited in full, and the maximal fixture gets it wrong.** The invoice's help says "A fixed discount or a credit is a row with a negative rate". Here a negative rate is refused ("the least is 0"), which is the owner's rule, but nothing tells the writer what to do with such a row.
   - `maximal.md` copies the invoice fixture's 35 rows and turns "Returning client credit, −500" into "Returning client programme, 500". It gives back $63,227.51 where the invoice's rows come to $62,251.64, so $975.87 too much. The brief's own rule is that a credit gives back no more than was charged.
   - Add to the help of `rate` or `items`: "If the invoice took a fixed amount off, credit the price after that reduction." Then fix the fixture's row.
   - The same fixture contradicts itself. The note says the client keeps "the brand strategy and the naming work, which are finished and paid for", and the reason says only items "not yet started" are credited, but the first two rows credit both in full ($5,500.00).
6. **The form does not say that `refunded` means all of it.** Choosing it prints "Refunded −$170.00", "Credit remaining $0.00" and a stamp. The brief leaves part refunds out on purpose and says what to do instead (two notes), but the writer and a model see only "refunded once the money has been sent back". Someone who sent back half would print a false record. Say "once the whole credit has been sent back", and where a part refund goes.

## Polish

1. **The third question is answered furthest from the second.** The brief says a client asks which invoice, how much, and what happens to the money. The first two are answered in the band. The third is in 9.5 pt at the foot, about 4 in below the total on the example. `kit.headline` takes a `note` that prints under the figure: "Held on your account", "Off invoice INV-2026-014". The foot could keep the full sentence.
2. **The brief's Word section leaves out what Word loses here.** Through LibreOffice, the stamp in `refunded.docx` prints across the lower half of "$170.00" (`z.png`, top), and `maximal.docx` splits the row "First Light Breakfast" from its detail line across pages 1 and 2 (`z.png`, bottom). The brief says everything beyond its three notes "is Word's own". Record both, as the invoice's brief does for the row. The overlap is not the plate's `move`: it stays with that removed (`docx/v-nomove-1.png`).

## Kit

1. **`closing(room: ..)` ignores the note's height**, so any note taller than the totals overflows its row. The invoice has the same fault: ten rows and a seven-sentence note run through "Payment details" (`h/inv-note10.png`). The row should be at least `room` tall, not exactly that: put an invisible block of that height in the totals cell and leave the row `auto`. Documents whose note fits keep their layout.
2. **`_breaking` breaks after any character** once a run is wider than its cell, so a number with hyphens is cut in the middle of a group. Trying the separators first, and single characters only for a group that is itself too long, would keep "INV-2026-" over "000145". This changes what existing calls draw, so it needs an optional parameter or a decision.
3. **A stamp in Word sits higher than on the page.** On the credit note it covers part of the amount. On the invoice's `paid` fixture it only touches it. LibreOffice only; Word itself untested.
4. **The README is wrong about Greek.** It says a Greek name "draws empty boxes and the engine's `typst::missing_glyph` warning". Greek prints, with no warning, in Noto Sans Math. This quill's brief has it right.

## Checked and sound

- **Arithmetic by hand.** Example: 900.00 + 400.00 = 1,300.00; tax 71.50; total 1,371.50, the figure on the statement. Maximal: 64,790.58 − 4,859.29 = 59,931.29; tax 3,296.22; total 63,227.51. A4: 145.50 + 29.10 = 174.60. Unbroken: 1,975,308,643.00 + 0.01 (0.005 rounded up). JPY 3 × 0.5 prints ¥2.
- **The story.** Rates, tax, dates, client and numbers agree with the invoice. The invoice was paid on March 2, so a credit on account on March 10 makes sense. Two of six bags dropped leaves the "launch roasts" the packing slip counts as four. The `refunded` and `a4` fixtures match rows of the invoice's `paid` and `a4` fixtures. Should 1 is the only contradiction found in the example.
- **Scripts.** The brief is true. Greek prints in Noto Sans Math (confirmed in the PDF's fonts), without semibold and with no warning. Cyrillic and Japanese draw empty boxes with `typst::missing_glyph`. "Łukasz Żółć & Ærøskøbing Straße" sets whole.
- **No invisible characters.** The text of the PDFs and Word files of `example`, `maximal` and `unbroken` holds no zero-width, soft-hyphen or no-break character. The 23-character invoice number is one run in the Word file.
- **Long names wrap.** A 58-character sender takes two lines at full size beside the title, and an 82-character client three. Neither shrinks.
- **States.** Blank, no items, a blank `settlement`, `off_invoice` with no invoice number, a refund with no date or no method, and a wordmark logo print no stray label.
- **Schema.** Shared keys match the invoice and the receipt. Order, bounds, defaults and examples are sound, and the positive-number rule is stated on the document, the rows, the quantity and the rate.
- **Plate and provenance.** The plate reads in page order, uses the kit throughout and has no dead code. Provenance has the same form as the kit's worked example, and the package copies match the invoice's.
- `npm run check -- credit_note`: pass, with the two Word notes and the regions note the brief lists. The text of the stored references for `example`, `maximal` and `refunded` matches a fresh render.

## Renders looked at

All under `/home/claude/scratch/critic-credit_note-1/`.

- The example at 110 and 200 ppi; the blank and all five fixtures at 110 ppi, every page
- `h/`: `short-on`, `short-re` (short band, two statuses), `names` (long names, zero and 10^18 amounts, 100% discount, CHF), `scripts`, `sc-gr`, `sc-cy`, `sc-ja`, `blankset`, `noitems`, `offnone`, `inv14`, `inv15`, `invus`, `refnodate`, `refnomethod`, `jpy`, `longnote`, `note-6-5`, `note-8-5`, `note-8-7`, `note-9-5`, `rows20`, `reason-off` (wordmark, no reason), and `inv-note`, `inv-note10` (the invoice, for the kit fault). `neg` was refused, as it should be
- `h/v-noroom` and `docx/v-nomove`: scratch copies of the quill with one line changed, to find causes
- `sw/`: 60 PDFs, four documents at two statuses, by page count only
- `docx/`: example, refunded and maximal through LibreOffice, and the invoice's `paid`

Not done: Word itself, a form screenshot (no Chromium here; the form was judged from the schema), and a print on paper.
