# receipt 0.1.0: critic review, round 2

## Verdict

Ready to merge as it stands. The receipt now puts the figure it exists to state third in the form, says in the band what a part payment leaves owing, and tells the same story as its siblings to the cent. The arithmetic is right on every page I recomputed, nothing overlaps or strands from 1 to 40 rows, and the blank is clean. Every round 1 finding is fixed or recorded with a sound reason. Two small things deserve a fix, before or soon after the merge. A writer who counts this payment as "paid earlier" gets a receipt for $0.00 and no warning. And the brief's sentence on Greek is only partly true: some common Greek names print as empty boxes. Neither needs a redesign, and neither shows on the example.

Counts: 0 must fix, 2 should fix, 4 polish. Kit: 1 should fix, 1 polish, both carried over from round 1 and not counted against the quill.

## Must fix

None.

## Should fix

1. **Counting this payment as an earlier one makes a receipt for nothing, in silence.** `plate.typ`, the `received` binding, clamps the computed amount at zero. One item of $2,400.00 with `paid_earlier: 2400` and the amount left blank prints "Amount received $0.00", no stamp and "Balance left $0.00" (`h/h1.png`). With `paid_earlier: 3000` it prints $0.00 beside "Credit balance $600.00" (`h/h2.png`). Neither warns. This is a likely slip, since the invoice's `amount_paid` does mean everything paid so far, and a person or a model carrying an invoice over will put the whole sum here. The plate already warns in the two neighbouring cases (no amount and no items; an earlier payment and no items). Warn here too, where `amount_received` is blank, there is an earlier payment and the computed amount is 0. For example: "What was paid before covers the whole total, so nothing is left for this payment. Do not count this payment here." I tried it in a scratch copy: it fires on `h1`, `check --strict` still passes, and the example is pixel-identical.
2. **The brief's claim that Greek prints is not true of every name.** `design/receipt/brief.md`, Fonts and scripts. "Παπαδοπούλου", "Δημήτρης" and "Μαρία" print in the fallback face, as it says. A word that begins with an accented letter prints wholly as empty boxes: "Άννα", "Έλλη" and "Όθων" are lost, though the same accents print inside a word, so "Άννα Παπαδοπούλου" loses the first name (`h/g.png`, `h/greek.png`, `h/greek2.png`, `h/g8.png`). The engine does warn with `typst::missing_glyph`. The brief lists that warning for Cyrillic and Japanese only. Suggested wording: "Greek prints in part: … a word that begins with an accented letter (Άννα, Έλλη) draws empty boxes, and warns." The same sentence stands in the briefs of the quote, purchase order, packing slip, credit note, statement and timesheet. The kit's README, which says Greek draws empty boxes, is nearer the truth.

## Polish

1. **An overpayment is not mentioned in the band.** `overpaid.png`: "$2,100.00" and PAID · IN FULL at the top, and the $100.00 in credit only in the last row of the totals. The brief says the band answers whether anything is still owed; what the business owes back deserves the same line. A note of "$100.00 in credit" fits above the stamp without touching it (`try/over.png`).
2. **One figure has two names, and on a deposit the first is too strong.** The band says "$12,534.10 still owed" and the totals say "Balance left $12,534.10" (`part.png`). That page is dated 26 January, three weeks before the invoice, and its own note says the balance is due when the work is done. "$12,534.10 left to pay" or "Balance left $12,534.10" would be true in both cases and match the totals.
3. **The stamp overhangs the band by a sliver.** On the example and `minimal`, its lower left corner crosses the cream edge by about 3 pt; on `a4`, `maximal` and `unbroken` it sits inside. A sliver looks like a near miss. One more `kit.unit` in `stamp-room` would hold it inside the band on every page.
4. **The brief overstates one warning.** "With neither an amount nor items, the field warns" holds only once the payer is named (`plate.typ`, the first `qm.warn`). A receipt with a number, a method and a sender but no payer states no amount and is silent (`h/nopayer.png`). The condition is right, since it keeps the blank quiet; add "once the payer is named".

## Earlier findings, retested

| Round 1 | Result | How tested |
| --- | --- | --- |
| Must 1, `amount_received` hard to find, false stamp | Fixed as far as it can be | Third in the form, help reworded, `items` says it may be left empty, a warning where there is neither. `part.md` without its amount still prints $17,534.10 and PAID (`h/partblank.png`); the brief now says so and why the plate cannot detect it. I accept the reason |
| Should 1, part payment silent in the band | Fixed | `part.png`, `h/h11.png`: the balance stands under the amount |
| Should 2, `part.md` contradicts the story | Fixed | No invoice number, the cast's four services, balance $12,534.10 |
| Should 3, earlier payment vanishes without items | Fixed | `h/h4.png` warns at `paid_earlier` |
| Should 4, "Paid by" and bare "Received" | Fixed | "Payment method" in the form, "Method" and "Received on" in the band |
| Should 5, Word splits a row | Recorded | `maximal.docx` still splits "Stock illustration licenses" through LibreOffice; the brief says so |
| Polish 1, "Balance due $0.00" | Fixed | "Balance left" |
| Polish 2, payer and client mixed | Fixed | "Payer" throughout the schema |
| Polish 3, a line to sign | Recorded with a reason | Brief, "Left out on purpose" |
| Polish 4, `maximal.md` dates | Fixed | The deposit is now "paid in January" |
| Polish 5, unbounded amounts | Fixed | Both stop at a thousand million |
| Kit Should 1, a broken token loses its click | Avoided in the plate for the three band facts; still open in the kit | `check --regions` on `unbroken`: the band's facts open their fields, and a broken item description opens `items`, not its own cell |
| Kit Should 2, breaks ignore a nearby hyphen | Open | `maximal.png`: "INV-2026-014-R / EV-B" |

## Kit

Not counted above.

### Should fix

1. **A long token that breaks loses its own click** (round 1, Kit Should 1). The plate's `qm.region` round `qm.ink` in the band looks redundant beside the invoice's plate, but it is there for this. A cure in `_breaking` would let it go.

### Polish

1. **Breaks ignore a hyphen just before the edge** (round 1, Kit Should 2). It changes what a call draws, so it waits for the kit's next version.

## Checked and found right

- **Arithmetic.** By hand, the example: 16,620.00 + 914.10 = 17,534.10, less 5,000.00 and 12,534.10 = 0.00. `part`: 17,534.10 − 5,000.00 = 12,534.10. `a4`: 6,486.37 + 1,297.27 = 7,783.64. `overpaid`: 2,400 − 400 − 2,100 = 100.00 in credit. `maximal`, recomputed in decimal over its 35 rows: 63,790.58 − 4,784.29 + 3,245.35 = 62,251.64, less 12,500.00 = 49,751.64. `h8`: 20 × 123,456,789.00 − 999,999,999.99 = 1,469,135,780.01. JPY 3 × 10.5 rounds to ¥32.
- **The story.** Date, amount, method and invoice agree with the statement's entry for RCT-2026-031, and the items, tax and deposit with the invoice. `part` agrees with the statement's RCT-2026-015 and the purchase order's note that the deposit goes out on 26 January. `on_account` agrees with the statement's `credit` fixture. The credit note of 10 March follows the payment and does not contradict it.
- **Shared fields.** Compared by script with the invoice: every shared key has the same type, bounds, default and example (the number apart); only wording that names the document or the payer differs.
- **Page breaks.** 1 to 40 detailed rows with a note and a foot: one page to 10 rows, two to 31, three to 40.
- **Edges.** A zero payment, a zero total, a negative total, no payer, no sender and a one-letter sender print sensibly, with no stamp where no money came. A square logo and a wordmark both hold.
- **Long names.** A 62-character sender wraps to two lines at full size under the larger title, and a 74-character payer to three. Neither shrinks.
- **Typed values.** The text of `unbroken.pdf` holds no zero-width space, soft hyphen or word joiner.
- **Other scripts.** Cyrillic and Japanese draw boxes and warn, as the brief says; "Łukasz Żółć & Ærøskøbing Straße" sets whole. For Greek see Should fix 2.
- **Word.** The band, table, repeating header, totals and stamp come through. The stamp sits close under the amount without touching it.
- **Gate.** `npm run check -- receipt` passes with the notes the brief lists, `npm run references -- receipt` says `same`, the vendored kit matches its source, and the preview is pixel-identical to a fresh render.

## Renders looked at

All under `/home/claude/scratch/critic-receipt-2/`.

- The example at 110 and 200 ppi, the blank and all seven fixtures at 110 ppi, every page
- `h/`: `h1` to `h12` (prepaid, over-prepaid, zero received, earlier payment without items, negative total, zero total, no amount, long everything in SEK over two pages, JPY, one-letter sender, part payment, no parties), `g`, `g1` to `g8`, `c`, `j` and `lat` (scripts), `partblank`, `oa`, `nopayer`, `logo`, `wordmark`; the sweep `s01` to `s40` by page count only
- `w/`: the example, `overpaid`, `part` and `maximal` as Word through LibreOffice, and the stamp enlarged. LibreOffice's PDF of `maximal` draws one box in "cafés"; the .docx holds the right letter, so I count that against the converter
- `try/`: a scratch copy of the plate with the warning of Should fix 1 and the note of Polish 1

Not done: the form in the app (no Chromium here; judged from the schema, the field order and the help), Word proper, and a real printer.
