# purchase_order 0.1.0: critic review, round 1

## Verdict

Sound and close to done. The arithmetic is right, every fixture and all but one of my hostile documents render without overlap, clipping or a split row, the blank is clean, the plate is short and uses the kit as intended, and the schema would be filled correctly first time. Nothing is broken, so there is no Must fix. What holds it back is the band. "Deliver to" stands alone on a second row, so the cream field takes 35% of the first page (the invoice's takes 26%) with an empty quadrant at its lower right, on the one page of the kit whose job is where and when. The signature also misses the right margin as soon as a number column grows, which 250,000 labels at $0.0425 is enough to do. And the example accepts a quote that asks for a $5,000 deposit without saying a word about it. All are small changes; I tried the first two in a scratch copy and both work.

Counts: 0 must fix, 5 should fix, 7 polish. Kit, not counted: 3.

## Must fix

None.

## Should fix

1. **The band is too deep, and its lower right is empty.** `example.png`: the cream ends 3.88 in down an 11 in page. "Deliver to" (`plate.typ:49`) is a row of its own with nothing beside it, so everything right of "Harbor Light Roastery" and under the total is blank, and "Deliver by" is a row away from the address it goes with. The packing slip uses the same second row but fills it. The depth costs lines too: with a detail under each, eight fit on page 1 and the ninth goes to page 2 alone with the totals (`s08`, `s09`).
   *Suggestion:* put the two addresses side by side, "Supplier" on the left and "Deliver to" on the `fact` line across both fact columns, with the total at the right; then one row of single-line facts: quote, issued, deliver by, terms. I rendered this from kit components alone (`alt/m.png`). The band loses about half an inch, nine lines fit on one page, and the 28-character quote number in `unbroken` sits on one line instead of breaking into three. Check it with `ship_to` blank and with the long names of `maximal`, which I did not try.
2. **The signature stops short of the right margin when a number column grows.** `plate.typ:72` fixes the block at `kit.aside`, while the totals and the foot's second cell follow the table. In `unbroken.png` the date rule ends about 0.4 in inside the "Order total" rule above it. It takes no odd input: 250,000 × $0.0425 (`q2`), a $1,250,000.00 rate (`q4`) and 2,500,000 pieces (`q7`) all show it.
   *Suggestion:* use the fixed width only when the signature is the foot's one cell, and `100%` when the contact stands beside it. That brought it back to the margin in the scratch copy. `quote` (`plate.typ:88`) and `packing_slip` (`plate.typ:97`) carry the same line.
3. **The example accepts a quote and leaves out its deposit.** The order names QUO-2026-009 as "Your quote" at the same total. That quote asks for $5,000.00 to start; the statement of account shows it paid on January 26, the day this order is issued. The page says only "Net 30", so read alone it offers thirty days on the whole $17,534.10.
   *Suggestion:* say it in the instructions, for example "Our $5,000.00 deposit goes out today; please take it off your invoice." If a deposit stays out of the schema, add it to the brief's "Left out on purpose" list, which does not mention it.
4. **`services` will collide with the packing slip once that one is mended.** The packing slip ships loyalty cards, menu boards, window vinyl and guidelines against PO HL-2291, and none of these is on this order. That is the packing slip's fault, and its own review and the quote's both propose citing PO HL-2304. But `services.md` here *is* PO HL-2304, and it orders one line, 160 hours of launch support, delivered nowhere. The timesheet agrees with that rate and week, but the boards and cards would have no order under either number.
   *Suggestion:* settle the second order once, in `kit.yaml`. Either give the packing slip a number of its own, or let HL-2304 carry the hours and the goods and give this fixture another number.
5. **`maximal` points at the wrong line.** Its instructions say "**Do not start line 13** until we confirm the winter blend's name". Line 13 is "Shipping carton artwork"; the Winter Reserve bag is line 12 (`maximal-2.png`). The brief's reason for numbered lines is that both sides can speak of "line 3", so the one document that does so should get it right.

## Polish

1. With no email and no phone the signature moves to the left margin, away from the totals it approves (`minimal.png`). Set it flush right when it stands alone.
2. "authorised" in `Quill.yaml:6`, "Authorized by" in `Quill.yaml:217` and on the page. Use the American spelling in the listing too.
3. `from.tax_id` gives "such as EIN 01-5550142" in its help. That is the *supplier's* number in this story, and the field's own example is EIN 02-5550118. Copied from the invoice; use the buyer's.
4. A row with no `rate` orders at $0.00, in the row, the total and the headline, over a line to sign, with no warning (`q5`). On an order that is a commitment. A `qm.warn` on the row, or a sentence in the help on what to write when a price is still to be agreed, would do.
5. A `deliver_by` earlier than `issued` prints without a word (`h3`: issued Jan 26, deliver by Jan 2). It is always a slip; `qm.warn("deliver_by", ..)` is one line. The quote already warns this way about its deposit.
6. The instructions have no bound. Two very long paragraphs run three more pages down the left half with the right half blank (`h5`). The help says to keep them short, but nothing tells the writer they have not.
7. `maximal` is dated January 26 and says it "replaces PO HL-2291 of January 26". Date the amendment later.

## Kit

Not counted above.

1. **Two whole numbers inside the schema's bounds can stop the render.** 1,000,000,000 × 1,000,000,000 fails with "value is too large" (`money-kit/lib.typ:58`), as does 1,000,000,000 × 100,000,000; 1,000,000,000 × 90,000,000 renders. The invoice does the same, though its round 2 review recorded this case as rendering. The guard on that line overflows before it can compare. No real order gets there.
2. **`_breaking` breaks between any two characters, not after the hyphen or slash just before.** The quote number in `unbroken` reads `450001827364 / 5/0010-HL-229 / 1-B`, and a long email splits as `invoices@h / arborlightcoffee.example` (`h1`). Trying the separators first would keep the parts readable.
3. The first page is left with room for several more rows when a table goes over by one: at nine lines only the ninth moves, and page 2 is nearly empty. Known behaviour, and better than totals standing alone.

## What I checked and found right

- **Arithmetic, computed apart from the plate.** Example: 16,620.00 + 914.10 = 17,534.10, equal to the quote and the invoice. `maximal`: 63,790.58 − 4,784.29 + 3,687.89 = 62,694.18. `a4`: 6,486.37 + 1,297.27 = 7,783.64. `unbroken`: 2,469,135.78 + 0.01.
- **Paging.** One to forty lines: one page to 8, two from 9, three from 30. I looked at 8, 9, 28, 29 and 30: totals always travel with the last line.
- **Typed values.** No zero-width character or soft hyphen in the text extracted from `unbroken`; the breaks are layout only.
- **Long names.** A 60-character Polish name wraps to two lines at full size beside "Purchase order", an 80-character supplier wraps in its column, and 80 unbroken W's break.
- **Scripts.** The brief is true. Greek prints in Noto Sans Math (confirmed in the PDF's font list) and takes no semibold; Cyrillic and Japanese draw empty boxes and warn with `typst::missing_glyph`. "Ærøskøbing Straßenbau Żółć" and "Łukasz" set whole.
- **Blanks.** The blank form prints the word, today and Net 30. `terms: ""` and `other` with no days print no label. No items prints no total and no signature.
- **Logos.** The invoice's square and wide marks both sit correctly. No fixture here covers one; the kit's do.
- **Word.** Reads as the same document through LibreOffice, one page and three, with the losses the brief lists. Word itself untested.
- **Schema and form.** Field order follows the task, help text is specific, and the shared keys match the invoice's. `to` in place of `bill_to` is explained and right. Judged from the schema; I took no form screenshot.
- **Gate and references.** `npm run check -- purchase_order` passes with the notes the brief records. All seven references match a fresh render, word for word and position for position. Provenance is complete, and the vendored kit is identical to `kits/billing/package`.

## Renders looked at

All under `/home/claude/scratch/critic-purchase_order-1/`.

- `r/`: the example at 110 and 200 ppi; the blank and all five fixtures at 110 ppi, every page.
- `h/`: `h1` (twenty lines, long names, long tokens, discount), `h2` (JPY, a negative quantity, 10^9 units), `h3` (a negative total, blank terms, dates reversed), `h5` (very long instructions), `h6` (sender and supplier unnamed, nothing to deliver), `h7` (no lines), `h8` (an oversized delivery address), `s_g`, `s_c`, `s_j` (Greek, Cyrillic, Japanese), `q1` to `q8` (wide numbers, no rate, a 100% discount), the two logos, and `s08`, `s09`, `s28`, `s29`, `s30` from the row sweep. `h4` is the document that does not render (Kit 1).
- `w/`: the example and the last page of `maximal`, from Word through LibreOffice.
- `alt/m.png`: the example and `unbroken` with the changes suggested in Should fix 1 and 2.
- `previews/quote.png` and `previews/packing_slip.png`, for comparison.
