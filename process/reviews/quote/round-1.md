# quote 0.1.0: critic review, round 1

## Verdict

A good page, and a real sibling of the invoice rather than a copy of it: the offer above the prices, the tick boxes and the signature give it a job of its own, the arithmetic is right everywhere I checked it, and the gate passes. It is not finished, because the one idea it is built on, a page made to be answered, fails in ordinary use. A quote made only of options has boxes to tick, no line to sign, and swallows its deposit without a word. One more row than the example pushes the signature onto a second sheet that shows no total. The signature itself asks for a name, and the page never says where to send it back. The deposit warning describes a mistake it cannot catch. The rest is small. Nothing needs a redesign.

Counts: 1 must fix, 8 should fix, 6 polish. Kit: 2 notes. Siblings: 1 note.

## Must fix

1. **A quote made only of options cannot be accepted, and loses its deposit.** With `options` filled and `items` empty, which is a "pick what you need" quote, the page prints the tick boxes and the foot, but no "Accepted by" (`h1_optonly.png`). The caption still says "Not in the total, and before tax", though no total or tax prints. I typed `deposit: 500` and it neither printed nor warned. Cause: `plate.typ:88` opens the signature on `itemised` alone, line 70 warns only when `itemised`, and lines 109-111 word the caption for a page that has a total. Open the signature when there are items or options, word the caption for a page without a total ("Prices before tax. Tick what you would like."), and print the deposit or warn that it needs line items. Add a fixture: none covers this.

## Should fix

1. **One row more than the example puts the signature on a sheet with no total.** The example with a fifth line item, or a third extra, runs to two Letter pages. The second holds one extra, white space and the signature (`e1_item-1.png`, `e1_item-2.png`, `e2_opt-1.png`, `e2_opt-2.png`). The client signs a sheet that shows neither the total nor the client's name, and the brief promises that they return "one sheet". On A4 the third extra still fits (`e4_a4opt.png`). Two changes would help. Win back a row on Letter: the offer block is followed by 22 pt, the extras heading is preceded by 22 pt, and the website could leave the foot. And name the amount beside the signature whenever it could stand alone, for example "Accepted by" over "QUO-2026-009, $17,534.10 plus any extras ticked". Record the capacity in the brief, as the invoice does; it does not say that the example fills its page.
2. **The signature stops short of the margin when an amount is wide.** `plate.typ:88` fixes it at `kit.aside`, but the foot's second cell grows with the number columns. In the quill's own `unbroken` fixture the date rule ends at 805 px where the page ends at 847 (110 ppi). Ordinary amounts do it too: at SEK 84,000.00 the rule ends about 5 pt short, just enough to look like a mistake (`t1_sek.png`). The fixed width is only needed when the signature is alone in the foot, so apply it only when the contact is blank.
3. **The line to sign on is captioned "Name".** The brief calls an accepted quote "a signed copy", but the page asks for a name and has no place for a signature as such. `kit.signature` takes `labels`, so `labels: (name: "Name and signature")` cures it without touching the kit.
4. **The page never says how to accept.** The help for `from.email` promises "Where the client sends questions and the signed quote" (`Quill.yaml:286`), but the page prints the address under "Questions" only. The brief lists "how to accept" as one of the four things the client looks for. Label it "Questions and signed copies", or put a line by the signature: "Sign and return by Feb 18, 2026". The second also puts the expiry where it matters.
5. **The deposit warning describes the wrong mistake.** It fires when the deposit exceeds the total and says "Type an amount, not a percentage" (`plate.typ:71`); the brief gives the same reason. A percentage typed by mistake is at most 100, so it is nearly always below the total. `deposit: 30` on a total of $7,650.90 prints "Deposit to start $30.00" with no warning (`dep30.pdf`). When it does fire, the cause is an amount that is too large. Say "The deposit is more than the total.", and correct the brief.
6. **The extras caption is silent about a discount.** With `discount_rate: 10` the total is discounted, the extras are not, and the caption says only "Not in the total" (`h10_disc.png`). A client who ticks a $320 extra cannot tell whether they owe $320 or $288. Say which, as the plate already does for tax, and say it in the field's description too.
7. **The schema invites an estimate and the page prints "Quote".** `Quill.yaml:15` opens with "One quote, estimate or fixed-price offer". A writer, or a model reading the schema, would use it for an estimate and get a page headed "Quote" with a line to accept a fixed total. The brief's answer, that the writer says so in the offer, is not in the schema. Drop "estimate" from the description, or tell the writer there to say in the offer that the figures are an estimate.
8. **"Licences" in an American studio's example.** `Quill.yaml:228` says "font licences". The studio is in Portland, Maine, the client in Boston, the currency USD and the dates American, and `packing_slip` writes "color". This is the page people judge the quill by. Write "licenses". `maximal.md` has the same slip several times ("Colour", "One-colour", "Digitised", "harbourside", "Agreed on 9 January").

## Polish

1. The "Optional extras" heading is tight on its table: 9 pt of clear space above the column labels (measured at 200 ppi), against 22 pt above the main table's. Heading, caption and labels read as one clump. About 4 pt more would separate them, if Should 1 leaves the room.
2. An extra whose rate is left blank prints $0.00 beside a box to tick, so "Price on request" reads as free (`h5_zeroopt.png`). AUTHORING schema rule 8 suggests `number?` for `options.rate`. I did not test how the table takes it.
3. A project name with no space in it is not broken and can run off the paper: 80 capital W's do (`h7_proj.png`), the fixture's 72 characters do not. A run of 150 x's in the offer does the same (`h7b_proj.png`), though a long web address with digits in it broke correctly (`t4_link.png`). Contrived, hence polish. The kit's breaking helper is private.
4. A total below zero with a deposit prints the deposit warning and a row that means nothing (`h3_neg.png`). A plain "The total is below zero" would help the writer more.
5. The `plain` fixture is a quote for ¥360, a few dollars, from Portland to Boston. It tests JPY, but plausible amounts would test the widths as well.
6. The brief says "Accepted by" stands on the totals' line. That fails when only an extra is wide: the totals keep their line and the signature moves left with the second table (`h2_wideopt.png`). It took an amount in the trillions; a $125,000.00 extra kept the line (`t3_sekopt.png`).

## What holds

- **Arithmetic**, recomputed in decimals: example 16,620.00 + 914.10 = 17,534.10, less 5,000.00 = 12,534.10. Maximal 63,790.58 − 4,784.29 + 3,245.35 = 62,251.64, less 25,000.00 = 37,251.64. The float traps (3 × 0.335, 1.005, 2.675) round correctly.
- **Dates**: 19 Jan + 30 = 18 Feb, + 45 = 5 Mar; 4 May + 14 = 18 May; 9 Mar + 30 = 8 Apr; 13 Apr + 30 = 13 May.
- **Page breaks**: I swept 1 to 16 items against 1, 2 and 5 extras for page counts and looked at eight of them. No split row and no stranded heading: "Optional extras" always moved with its first row.
- **Blank**: the word, the date, the last day and the terms, as the brief states. No orphan label, also with `terms: other` and no days, or with no parties at all.
- **Typed values**: the text extracted from `unbroken` holds no zero-width or other format character.
- **Long names** wrap at full size in the masthead and in "Prepared for" (`h9_long.png`).
- **Scripts**: the brief is true. Greek falls back to Noto Sans Math (confirmed with `pdffonts`) in regular weight, Cyrillic and Japanese draw boxes and warn, and "Łukasz Żółć & Ærøskøbing Straße" is whole.
- **Clicks**: `discount_rate` and `paper` are the only unreached fields, as recorded.
- **Schema**: the shared fields match the invoice, the bounds are sound, the descriptions are short and the order follows the task. Apart from Should 6 and 7 I would expect it to be filled correctly first time.
- **Plate**: reads top to bottom, uses the kit throughout, has no dead code. Provenance is complete.
- **Preview**: `previews/quote.png` is pixel for pixel the current render.

## Siblings

1. **The packing slip ships this quote's extras under the wrong order.** Here menu boards and loyalty cards are extras outside the total. PO HL-2291 orders only the four services, and the invoice bills only those. `packing_slip` then ships nine menu boards and loyalty cards against PO HL-2291 (`Quill.yaml:43`), while `timesheet` books the signage and menu boards to PO HL-2304 and the statement bills them on INV-2026-019. The packing slip should cite PO HL-2304. The quote needs no change. The purchase order's date, quote number and lines agree with the quote.

## Kit

1. In Word through LibreOffice the foot's accent rule lands on the last hairline of the extras table (`word.png`, first page). The brief records it as sitting "close under the line above"; it touches. The invoice review raised the same.
2. In the same export the minus sign of the discount row draws as an empty box, while an identical one in a line item draws correctly (`z1.png`). The XML of the two runs is the same but for the colour, so I take it for a LibreOffice fault. Worth one look in Word.

## Renders looked at

All under `/home/claude/scratch/critic-quote-1/`.

- `example.png` at 200 ppi (and the extras enlarged, `c1.png`); `blank`, `a4`, `minimal`, `plain`, `unbroken`, `maximal-1` to `-4` at 110 ppi; `scripts.png` from the owner's hostile document
- `h/`: fifteen hostile documents `h1` to `h12` (options only, wide amounts, negative and zero totals, blank terms and dates, zero-priced extras, headings and a table in the offer, unbroken text, Greek, long names, a discount with extras, no parties, float traps), `t1` to `t4`, and the example with one more row on both papers, `e1` to `e4`
- `h/m5.png`: eight documents of the page sweep
- `word.png`, `z1.png`: the example and `maximal` through LibreOffice
- `npm run check -- quote`: pass, with the notes the brief records

Not done: the form on screen (no browser here; judged from the schema and field order), Word proper, a real print, and a logo in place of the monogram.
