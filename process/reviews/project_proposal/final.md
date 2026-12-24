# project_proposal: final review

The first page answers price, dates and result at a glance, and every sum is right. Must fix 0, Should fix 4, Polish 6. (K) marks a finding in the frozen report kit. Own documents, all in `/home/user/scratch/final/fp/src/`: `pp1.md` (a kitchen garden, A4, pounds, VAT, three options), `pp2.md` (Greek, German, Vietnamese and Japanese names, 1,284,377 records at CHF 0.0375), four probes `pp3.md` to `pp6.md`, and a second round, `pp7.md` (oral histories for a library, 8.875% sales tax), `pp8.md` (Spanish on A4, yen, cover and contents), `pp9.md` (a free pilot) and `pp10.md`.

## Must fix

None.

## Should fix

1. **(K) The total of a table can stand alone on the next page.** `maximal` page 18: the repeated header, then only "All options in USD $82,179.50 $89,472.95", with all twelve options on the pages before. Nothing keeps `data-table`'s `foot` (`kits/report/package/kit.typ:1237`) with the last row. The same call sets the price total here and the milestone total in `statement_of_work`. Keep the last row or two with the foot.
2. **(K) A signer's name or title of two lines touches the caption above it.** `maximal` page 20: "Name" sits directly on "Commissioner for Passenger Information". It needs no extreme: a 53-character title does it, where the field allows 80 (`statement_of_work` probe `sow6.md`). `kit.signatures`, line 1362. Round 1 of the statement of work listed it for the kit; it is still there.
3. **The calendar can lose its scale.** `pp2.md`, June 1, 2027 to February 28, 2028: one label, "Jul 2027", over nine months. `pp5.md`, June 7 to February 25: "Jul 2027" and "Oct", and nothing for 2028, where the last stage lies. The label that would name the new year is dropped when its words overrun the column (`plate.typ`, `months`, the `labels.pop()` line). The quill's own `tax` fixture runs to January 31, 2028 and never names 2028. It also happens inside one year: `pp7.md`, April 5 to August 20, has Apr, May, Jun, Jul and neither word nor tick for August, where the last stage lies. Keep its tick, or set the last label to the left of it. The brief says the calendar names every second, third or sixth month and that a change of year is named.
4. **A long word in a deliverable's name runs out of the box on the first page.** `pp10.md`: "Lohnsteuerbescheinigungsdatenbankschnittstelle", 46 letters, crosses the edge of the tint into the margin; 52 letters in `pp8.md` nearly reach the edge of the A4 sheet. No warning. The plate already guards stage names against this (`stage-name`), and the same guard would serve the names under "What you get".

## Polish

1. A stage with a name and no date prints a row with no date and no bar, and nothing warns (`pp2.md`, `pp3.md`).
2. A price below zero prints as "−$400" in the largest type, and the client signs "at a price of −$400" with no warning (`pp4.md`). It is most likely a mistyped discount.
3. The proposal number prints under "Issued" with no label, and at the foot of the page. The example's BW-PR-2026-022 explains itself; a plain "41" reads as a mystery there and as a page number at the foot (`pp1.md`). `statement_of_work` labels its number.
4. The sentence the client signs breaks its date over two lines, "December / 11, 2026", in the example, `a4` and `cover`; `tax` breaks "MwSt. / 19%". A no-break space in the date would hold it.
5. `maximal`: the deliverables' dates start again at January 28, 2027 after December 28, 2027 (rows 13 to 20). A developer will copy this fixture; they should run into 2028.
6. A British proposal on A4 dates itself "January 18, 2027" (`pp1.md`). The brief lists this as a limit, but `offer_letter` writes 18 January on A4, so the gallery gives two answers. One decision for the report kit's members.

## Checked and right

- **Sums**, recomputed in decimal: example 115,880, options 21,900, together 137,780. `maximal` 111,818,475.20 + 9,923,889.67 = 121,742,364.87, options 89,472.95 with tax, together 121,831,837.82. `tax` 82,643.42 and 3,492.06. `options` 9,360. Mine: 7,848.00 + 696.51 = 8,544.51, with options 10,007.79; ¥5,654,997 + ¥565,500 = ¥6,220,497; 7,302.80 + 1,460.56 = 8,763.36, and CHF 93,864.11.
- **Dates**: 12, 38, 39, 65 and 77 weeks are right; eight weeks from December 18 is February 12, before fitting starts.
- An unpriced line, options alone, free and on-request options all print and sign honestly. A deliverable after the last stage and missing glyphs warn at the right field.
- **Schema**: filled from the schema alone with no wrong guess. The form reads in the page's order, save that the client and sender come last, as the engine requires.
- **Text** read back from the PDFs is as typed, with no zero-width character.
- **Code and papers**: no dead code or untrue comment found; provenance, packages and the catalogue line agree with what is there.
- **Word** (LibreOffice): four pages, the same document, table widths as the brief says.
- **Gate**: `check` passes with the notes the brief explains; `references` says `same`.

## Beside statement_of_work

`title`, `number`, `version`, `marking`, `paper`, `currency` and `deliverables` with `name` and `due` agree in name and type. The parties are `to` and `from` here, `customer` and `provider` there, where `name` is the signer and not the company; both briefs give the mapping. `currency` defaults to USD here and to nothing there, with a reason.

## Looked at

My ten documents, the example, blank and all eight fixtures, rendered twice, the second time after every kit change so far. `maximal`, `a4` and the covers were viewed reduced, with several pages to a sheet. The whole form; Word pages at 60 ppi.

## Against round 1 (read after the findings above)

Its four Must fix have not come back: an unpriced line is named everywhere, no table totals $0, the tax basis is one, and no label overprints. Should fix 1 (the calendar gives no year) returns in part, as Should fix 3 above. Polish 1 and 2 are settled for the cases it gave.

## For the page-design review

- Pages 2 and 3 of the example end short because each table is kept whole; my `pp1.md` leaves a third of page 2 empty.
- The digits in "March 14, 2027" are spaced wider than the month beside them, in the "Ready by" column.
