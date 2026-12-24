# packing_slip 0.1.0: critic review, round 2

## Verdict

Ready to merge as it stands: I found nothing wrong enough to stop it. Both Must fix items from round 1 are cured, and the redesign that followed is better than what I would have asked for. The parcel count is now the large figure, the band's second row sits on the grid, and a second shipment finally counts against the order the receiver holds. The example agrees with its siblings, its sums are right, the blank is clean, and nothing overlapped or fell off the page in any fixture or in ordinary hostile input. What is left sits almost entirely in the new second-shipment table. Its headings run together, a complete shipment counted in fractions can show a green "0" to follow, and an Ordered total can disagree with the column above it. Each is a change of a line or two in the plate, and a published version never changes, so I would make all three before release.

Counts: 0 must fix, 3 should fix, 5 polish. Kit: 0 should fix, 3 polish.

## Must fix

None.

## Should fix

1. **"Ordered" and "Sent earlier" read as one heading.** `remainder.png`, table head. "ORDERED" ends 4.7 pt before "SENT EARLIER" begins, and the space between the two words "SENT" and "EARLIER" is 3.4 pt, so the eye gets "ORDERED SENT EARLIER". The other headings stand 12 pt or more apart. It is the same on A4, and it happens on every second shipment that gives an order count. `plate.typ:8` gives all four count columns 0.85 in (61.2 pt), and this heading alone is 56.5 pt wide.
   *Suggestion:* give Sent earlier its own width of about 0.95 in, and take it from Ordered and Shipped, whose headings are 37 and 34 pt wide. At 0.7 in each, the four columns together come to 3.2 in instead of 3.4, and the text columns gain the rest. They need it: with every column printed, the example's own code LP-COUNTER-57 breaks as "LP-COUNTER- / 57" on Letter (`five.png`) and as "LP-COUNTE / R-57" on A4 (`five4.png`). A code is there to be matched against a label, so it should break last. I did not test these widths.
2. **A complete shipment can print "To follow 0".** `plate.typ:15` subtracts binary fractions and `plate.typ:22,79` ask whether the result is above zero. Ordered 0.8, sent earlier 0.1, shipped 0.7 leaves about 10⁻¹⁶, so the column appears with a green semibold "0" and a total of 0 (`dec.png`, `float.png`). Nothing is short, yet the column that means "short" is on the page. I computed every pair of one-decimal amounts from 0.1 to 9.9: 2,487 of 9,801 complete shipments do this, one in four. It needs a fraction and something sent earlier. Whole and half units are safe.
   *Suggestion:* round in `following`, to the six places `kit.quantity` prints: `calc.round(.., digits: 6)`.
3. **The Ordered total can include a number the column does not show.** An item with 0 shipped, 2 sent earlier and no count ordered leaves its Ordered cell empty, as the brief says, but `ordered(row)` still returns 2 for the sum. The column reads 9, blank, Total 11 (`unksent.png`). The page warns the writer about the empty cell, not about the sum. The `remainder` fixture misses it because its Aprons row has nothing sent earlier.
   *Suggestion:* let `ordered` return 0 for the sum where `unknown(row)`, or return `none` and have `count` skip it. The second also removes the special case for `"ordered"` in the middle of the general `numbers` helper (`plate.typ:66`).

## Polish

1. **One-line rows come in two heights.** The tick box is taller than a line of text, so a row with a box is 25.5 pt high and one without is 21.7 pt (`allsent.png`). Drawing the box in a zero-height box, or giving the empty cell the same height, would even the rhythm. Rows with a detail line are not affected.
2. **The item code is as heavy as the item's name** (round 1, Polish 3). `plate.typ:74` uses `description-column`, which sets medium weight, with `detail: ""` passed only to switch a feature off. I can see why: it is the one public column that breaks a long code. See Kit, Polish 1.
3. **`maximal` calls itself the second of three shipments but has no row with anything sent earlier.** So no fixture carries the widest table, the one in Should fix 1, over more than one page. Give a dozen of its rows a `sent_earlier`.
4. **The help for Order names a different order from its example.** `Quill.yaml:44` says "such as PO HL-2291" over the example PO HL-2304. The timesheet, which bills the same order, changed both.
5. **Line 66 is about 145 characters long and lines 101 to 105 nest a signature, a condition and an alignment inside an argument.** This plate is there to be copied. Name the signature above the table, as `contact` and `note` already are.

## Earlier findings, retested

| Round 1 | Result | How tested |
| --- | --- | --- |
| Must 1, example against its order | Fixed | Cites PO HL-2304, as the timesheet does; the order is now in the cast. The nine boards match the quote's option, the four roasts match the credit note, and INV-2026-019 of March 16 bills boards, cards and vinyl. The bag proofs are gone. The `remainder` fixture carries the March 6 shipment on truthfully |
| Must 2, 0 shipped with Ordered blank | Fixed | `remainder.png`, `allsent.png`: the cell is empty and the render warns at the row's `ordered`. The help for Shipped asks for the count. One leftover in the total, Should fix 3 |
| Should 1, "Ordered" on a second shipment | Fixed | `sent_earlier`: 9 ordered, 6 sent, 2 shipped, 1 to follow. Its column is crowded, Should fix 1 |
| Should 2, the band's second row | Fixed | With and without Ordered by, without a carrier, without both: `example`, `a4`, `single`, `zero`. Every cell starts on the left margin or the `aside` line, and both carriers fit on one line |
| Should 3, signature short of the margin | Fixed | `unbroken.png` ends on the margin; alone in the foot it sits on the `aside` line (`nofoot.png`) |
| Should 4, the large figure | Fixed | Parcels is the headline; Units shipped is gone |
| Should 5, Word splits rows | Recorded in the brief | Still true: `maximal.docx`, "Shipping carton: First Light Breakfast" over pages 2 and 3 |
| Polish 1, 2, 7 (labels, "1,248") | Fixed | `maximal-1.png` and the schema |
| Polish 3, weight of the code | Open | Polish 2 above |
| Polish 4, Code off the grid | Unchanged | Starts at 282 pt, between the band’s 245 and 331. Acceptable |
| Polish 5, small tick box | Fixed | 10.5 pt |
| Polish 6, two filtering mechanisms | Fixed | One `printed` filter |
| Polish 8, the `maximal` note | Fixed | It no longer contradicts its rows; but see Polish 3 |
| Kit Should, Word rows | As above | |
| Kit Polish, one row on the last page | Unchanged | Kit, Polish 2 |

## Kit

None of this counts against the quill.

- **Polish 1: a plate cannot get a breaking cell in regular weight.** The helper that breaks a long run is private, so a code column must borrow `description-column`. An optional `weight` there, defaulting to today's, would do.
- **Polish 2: one row alone on the last page.** With a detail line in each row, a short note, a signature and a full foot, 23 of the 80 lengths I swept end on a page with a single row: 10 to 14, 30 to 35, 51 to 56, 72 to 77. The repeated heading, the total and the foot keep it from looking stranded. At 10 rows, page one has room for four more.
- **Polish 3: a sender's name that is one very long word prints over the document's title.** Sixty unbroken letters in `from.name` run through "Packing slip" to the right margin (`ow.png`). By measure it starts at about 39 letters, so it is rare. Names with spaces wrap at full size, and `ship_to.name` breaks correctly.

## Checked and right

- **Sums.** Example 24 ordered, 21 shipped, 3 to follow. `maximal` 45,000, 36,000 and 9,000. `remainder` 9, 6, 2 and 1. `unbroken` 1,000,000,003, 1,000,000,004.5 and 0.5.
- **Scripts.** The brief's claim is true. Greek prints in Noto Sans Math (`pdffonts`) with no semibold, Cyrillic and Japanese draw empty boxes and warn with `typst::missing_glyph`, and the Polish, Danish and German names set whole.
- **Invisible characters.** None in the text of the `unbroken`, `example` or `remainder` PDFs, nor in the `example` and `unbroken` Word files.
- **Long names** wrap at full size: a 60-character sender, an 80-character receiver.
- **Edges.** A negative count is refused with a clear message. A row left empty, null counts, 0 parcels, a slip with no items, a note longer than a page, headings and lists in the note, a square logo and a wide wordmark all render soundly. A signature asked for on a blank prints none.
- **Pages.** 1 to 80 rows, no page without a row.
- **Schema.** `ship_to` matches the purchase order's key for key. A model reading only the JSON Schema has what it needs for a first and a second shipment. English only, no prices anywhere.
- **Kit copies** are identical to the kits. The references and the preview are present.
- **Provenance** is complete and, as far as the files show, true.

## Renders looked at

All under `/home/claude/scratch/critic-packing_slip-2/`.

- `r/`: example at 110 and 200 ppi; blank and all six fixtures at 110 ppi, every page; the head of the `remainder` table and the tick box enlarged
- `h/`: `float`, `dec`, `allsent`, `onlysent`, `unksent`, `long`, `scripts`, `latin`, `nofoot`, `probonly`, `signblank`, `noitems`, `null`, `zero`, `emptyrow`, `longnote`, `midnote`, `rich`, `single`, `twenty`, `logo1`, `logo2`, `five` (Letter), `five4` (A4), `ow`; `neg` (refused). Sweep `s01` to `s80` by page and row count only
- `w/`: example, `unbroken` and `maximal` in Word through LibreOffice, every page
- `npm run check -- packing_slip`: pass, with the `remainder` warning, the two Word notes and the `main.paper` note the brief lists

Not done: the form in the app (no browser here; judged from the JSON Schema and field order), Word proper, and a printed page.
