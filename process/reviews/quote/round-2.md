# quote 0.1.0: critic review, round 2

## Verdict

Ready to merge as it stands: I found nothing wrong, broken or embarrassing on any ordinary page. The idea the page is built on, a quote made to be answered, now works. Options alone can be signed for, the deposit always prints or warns, the line to sign names the amount, and the contact beside it says where the signed copy goes. The arithmetic and dates are right, 240 generated documents broke across pages without a stranded heading or a lone total, and the blank is clean. Two things would still catch a careful eye. On a page of options alone, a typed discount prints "the discount does not apply" and no discount, so the client learns of a reduction that exists nowhere. And a quote one row longer than the example leaves some tick boxes on one sheet and the signature that covers them on the next, though they would fit together. Both are small changes in `plate.typ`; neither should hold the merge.

Counts: 0 must fix, 2 should fix, 7 polish. Kit: 3 notes, none new in kind.

## Must fix

None.

## Should fix

1. **Options alone, with a discount typed, tell the client about a discount the page never shows.** `plate.typ`, the caption beside "Options": it tests `d.discount_rate > 0` without testing `itemised`. With no line items there is no subtotal, no discount row and no rate, yet the page says "Before tax, and the discount does not apply" (the quill's own `options_only` fixture) or "The discount does not apply. Tick what you would like." (`u2.png`). The client's next question is "what discount?", and the writer gets no signal that the 10% they typed did nothing. Mention the discount only when `itemised`, and call `qm.warn("discount_rate", ..)` where a discount is typed with options and no items: "The discount applies to line items, and there are none."
2. **The boxes a client ticks and the signature that covers them part company.** The example with a fifth item or a third extra runs to two Letter pages: "Optional extras" and the first boxes stay on page 1, and page 2 holds one extra, white space and "Accepted at $17,534.10 plus extras ticked" (`t1item`, `t1opt`). In the sweep, 24 of the 160 documents with more than one extra ended on a page of exactly one extra and the signature. Two costs: the client must return both sheets for the answer to mean anything, and page 2 repeats the column headings but not "Not in the total. Before tax.", so the lone row reads as part of the price. The brief records the capacity, which is honest, but gives no reason for the split. When the extras and the foot together are shorter than, say, 6 in, reserve their height so they move as one. I tried this in a scratch copy, and it works:

   ```typst
   #context {
     let height = measure(width: page.width - 1.6in, extras-part).height + 3.5 * kit.unit
     if height < 6in { block(above: 0pt, below: 0pt, breakable: false, height: height); v(-height) }
     extras-part
   }
   ```

   The example is pixel for pixel unchanged, its Word file looks the same through LibreOffice, `maximal` still breaks as before, and both two-page cases put every box, the heading, the caption and the signature on page 2 (`probe/k.png`). The page it leaves behind ends cleanly on the balance. The fixed 1.6 in is the kit's side margins; the plate would want that named.

## Polish

1. The schema does not say that a quote may be options alone. The brief calls it a real use and there is a fixture, but `items` reads "What the price covers, one row each" and a model reading only the JSON Schema cannot learn that it may be empty. Add: "Leave empty for a quote of options alone."
2. In `options_only.png` "Deposit to start $250.00" floats by itself between the offer and the prices, under no rule and before anything it could be a deposit on. It would sit better after the options, or as a line in the caption.
3. "Before tax" does not say how much tax. "Before 5.5% sales tax" costs nothing, lets a client work out a ticked extra, and on a page of options alone would be the only place the rate prints. Today `tax_rate` and `tax_label` reach no such page.
4. A blank rate prints "On request" beside a box to tick, over "Accepted at $17,534.10 plus extras ticked". A client who ticks it signs for a price nobody has named. The caption could add "We will confirm any price on request before we start" when there is such a row.
5. A project name with no space in it still runs off the paper at 80 capital W's, as does a 150-character run in the offer (`t3w.png`). Contrived, and the fixture's 72 characters fit, but the brief should say so if it stays.
6. With no contact details the foot's accent rule stands over an empty left half, with the signature at the right (`minimal.png`, `u2.png`). Starting the signature at the left margin in that case, under the rule, would look intended.
7. `maximal.md` keeps two British spellings in an American studio's quote: "font licences" (line 208) and "catalogue" (line 187), against "Photography license" and "Wholesale catalog" higher up the same document.

## Earlier findings, retested

| Round 1 | Result | How tested |
| --- | --- | --- |
| Must 1, options alone cannot be accepted and lose the deposit | Fixed | `options_only`, `u2`: "Accepted by" and the deposit print. The caption no longer speaks of a total; it still speaks of a discount (Should 1) |
| Should 1, signature on a sheet with no total | Half fixed | The label now names the amount, the running head the number, and the brief records the capacity. The split itself remains (Should 2) |
| Should 2, signature short of the margin | Fixed | SEK 84,000 with a SEK 125,000 extra: the date rule ends at 846 px of a margin at 847 (110 ppi). `unbroken` too |
| Should 3, "Name" caption | Fixed | "Name and signature" |
| Should 4, how to accept | Fixed | "Questions and signed copies" |
| Should 5, deposit warning | Fixed | Fires at `main.deposit` with the right words; the brief is corrected. A deposit equal to the total prints a balance of $0.00 and does not warn |
| Should 6, extras and the discount | Fixed with line items | `maximal`, `t9disc`, `h2`; wrong without them (Should 1) |
| Should 7, "estimate" in the schema | Fixed | Description now says "a job at a fixed price" |
| Should 8, British spelling | Fixed in the example | Two left in `maximal.md` (Polish 7) |
| Polish 1, heading tight on its table | Improved | It now reads as a heading at 200 ppi |
| Polish 2, blank rate reads as free | Fixed | `number?`, "On request"; a typed 0 still prints $0.00 |
| Polish 3, unbroken project name | Open | Polish 5 |
| Polish 4, total below zero | Acceptable | "Lower it, or check the line items" now points at the cause (`h3`) |
| Polish 5, a ¥360 quote | Fixed | ¥360,000 |
| Polish 6, brief on the totals' line | Fixed | The exception is recorded, and is true (`u1.png`: the signature starts 9 px left of the totals at 110 ppi) |
| Sibling, packing slip under the wrong order | Fixed | It now cites PO HL-2304, as the timesheet does |

## What holds

- **Arithmetic**, recomputed in decimals: example 16,620.00 + 914.10 = 17,534.10, less 5,000.00 = 12,534.10. `a4` 6,486.37 + 1,297.27 = 7,783.64. `maximal` 63,790.58 − 4,784.29 + 3,245.35 = 62,251.64, less 25,000.00 = 37,251.64. CHF 999,999,999,499.49 less 12.345678% = 876,543,219,561.28.
- **Dates**: seven, including 28 Feb 2026 + 365 = 28 Feb 2027 and 23 Dec 2026 + 30 = 22 Jan 2027.
- **Page breaks**: 1 to 40 items against 0, 1, 2, 3, 6 and 12 extras. No page without a row, no stranded "Optional extras", totals always with an item, the signature always with a row.
- **Typed values**: the text extracted from `unbroken` holds no zero-width character, soft hyphen or word joiner.
- **Names**: a 60-character sender wraps to two lines at full size, and a 75-character client to three.
- **Scripts**: the brief is true. Greek prints from Noto Sans Math in regular weight (`pdffonts`), Cyrillic and Japanese draw boxes and warn, and "Łukasz Żółć & Ærøskøbing Straße" is whole.
- **Story**: the four services, the deposit and the total match the purchase order and the invoice; the order of 26 January and its deposit fall inside the offer, which ends 18 February; the nine menu boards reappear on the packing slip.
- **Blank**: the word, today, the last day and the terms. A blank `terms`, `valid_for: 0` and a blank `tax_label` leave no orphan label.
- **Clicks**: `discount_rate` and `paper` only, in the example. The `qm.region` round `reference` in the plate looks redundant but is not: without it a long reference loses its click.
- **Logo**: a square one replaces the monogram and a wide one the name.
- **Plate, schema, provenance**: no dead code, shared fields match the invoice key for key. The preview is pixel for pixel the current render, and `npm run references -- quote` says `same`.

## Kit

1. The kit's breaking of long tokens drops the click on what it breaks: in `unbroken` a click on a broken item description opens the whole table, and one broken option detail opens nothing. The invoice's fixture does the same, and loses `reference` altogether, which this plate avoids.
2. In Word through LibreOffice the foot's accent rule lands on the last hairline of the extras (`z3.png`). The brief has it "close under"; it touches. Reported in round 1.
3. In the same export the minus sign of `maximal`'s discount row draws as an empty box (`word.png`), as in round 1. Not tried in Word.

## Renders looked at

All under `/home/claude/scratch/critic-quote-2/`.

- `r/`: the example at 200 ppi; `blank`, `a4`, `maximal` (four pages), `minimal`, `options_only`, `plain` and `unbroken` at 110 ppi
- `h/`: `h1` to `h5` (scripts and long names, huge and tiny amounts, a negative total with headings and tables in the text, blank terms and tax label, no items), `t1item` to `t11free` (one more row, A4 with three extras, unbroken text, a huge deposit, long offers and conditions, logos, a 100% discount, unpriced extras), `u1` and `u2`
- `sweep/`: 240 PDFs read as text, three of them looked at
- `word.png`, `z3.png`: the example, `maximal` and `options_only` through LibreOffice
- `probe/`: the scratch copies behind Should 2 and the `reference` note
- `npm run check -- quote`: pass, with the notes the brief records

Not done: the form on screen (no browser here; judged from the schema and field order), Word proper, a real print.
