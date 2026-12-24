# packing_slip 0.1.0: critic review, round 1

## Verdict

A good page, close to finished. It reads as a checklist at a glance: a box to tick beside everything that is in the parcel and nothing that is not, what is still to come in its own column, no prices, and columns that disappear when nobody needs them. The arithmetic is right, the blank is clean, and no fixture or hostile document made anything overlap or fall off the page. Two things must change first. The example ships goods against an order that did not order them, and its siblings show it. And an item marked "0 shipped", typed as that field's own help says, can print as "Ordered 0" with nothing to follow and no warning, which is the one mistake a packing slip must not make. After those, the main weaknesses are the second row of the band, a column headed "Ordered" that is not the order on a second shipment, and a large figure that adds boxes to boards. All are small changes; none needs a redesign.

Counts: 2 must fix, 5 should fix, 8 polish. Kit: 1 should fix, 1 polish.

## Must fix

1. **The example contradicts the purchase order it cites.** `Quill.yaml:43` gives the order as PO HL-2291. The purchase order's own example, PO HL-2291, orders four services (brand identity, logo suite, packaging design, art direction) and no menu boards, window vinyl or loyalty cards. The timesheet books café signage and menu boards to **PO HL-2304**, and the statement bills "Launch signage and menu boards" separately, as INV-2026-019 on March 16. The date is off too: HL-2291 asks for delivery by February 13, and this parcel leaves on February 27.
   *Suggestion:* cite PO HL-2304. The boards, the vinyl, the ship date and the March 6 remainder then all agree with the timesheet and the statement. The bag proofs are the one row that belongs to HL-2291 (its note asks for printed proofs at the roastery), so swap that row for café signage. The quote offers the loyalty card only as "Design and print-ready files", so four boxes of printed cards also need a home; HL-2304 can be it. Add HL-2304 to the cast in `kit.yaml`, which does not list it.
2. **A row with 0 shipped and Ordered left blank prints a false statement.** The help for Shipped says "Use 0 for an item that follows later" (`Quill.yaml:115`) and does not mention Ordered. `plate.typ:11` then reads the blank as "the same as shipped", which is 0.
   - Where no row has an order count, the item prints "Shipped 0" with no tick box, no To follow column and no explanation (`zero.png`).
   - Where another row has one, it prints "Ordered 0, Shipped 0" (`zero2.png`).

   Both render without a warning, and the receiver is told nothing is missing.
   *Suggestion:* when `quantity` is 0 and `ordered` is blank, leave the Ordered cell empty and call `qm.warn` on the row's `ordered`: "Type how many were ordered, so the page can show what is to follow." Add "and type the number ordered" to the help for Shipped.

## Should fix

1. **"Ordered" is not what was ordered once there is a second shipment.** The help asks for "How many were ordered, less any sent before" (`Quill.yaml:107`). When the last three boards ship on March 6, the slip will read Ordered 3 against an order for 9, and a receiver holding the order sees a mismatch.
   *Suggestion:* an optional `sent_before` number in the row, with its own column only where some row has one, and To follow computed as ordered less sent before less shipped. If that is one column too many, head the column "Due" or "Outstanding" so the word is true.
2. **The band's second row wastes its width and leaves the grid.** Carrier gets the 1.04 in fact column (`plate.typ:51-56`), so "Tidewater Express, ground" and "Merrow Couriers, next day" both break over two lines. With Ordered by blank, which its help recommends when buyer and receiver are the same, Carrier moves to the left margin but keeps that width, and Tracking number starts 2 in from the paper's edge, on no line the page uses (`a4.png`, `carrier.png`). The right two thirds of the row are then empty.
   *Suggestion:* when `bill_to` is blank, give Carrier the party column and leave Tracking on the `aside` line. When it is filled, stack Carrier and Tracking in the `aside` column.
3. **The signature stops short of the right margin when the counts are large.** In `unbroken.png` the Date rule ends about 16 pt inside the margin that everything else ends on. The foot's second cell grows with the number columns, but `plate.typ:97` fixes the signature at `kit.aside`. The fixed width is needed only when the signature is alone in the foot (`carrier.png`).
   *Suggestion:* let it fill its cell when there is anything in the left cell, and fix the width only when there is not. `quote` (line 88) and `purchase_order` (line 72) use the same block; I did not test them.
4. **The largest figure answers the least useful question.** "Units shipped 19" adds 4 boxes of cards, 6 boards and 2 panes; `simple.png` announces "6.5". The brief itself says parcels are "the first thing a receiver counts", yet Parcels is 9.5 pt text beside it. The unit total is already in the table's Total row.
   *Suggestion:* make Parcels the headline and drop Units shipped from the band. That also frees a fact column, which helps item 2.
5. **Word splits rows, and the brief says otherwise.** In `maximal.docx` through LibreOffice, two rows break across pages: "Shelf label: First Light Breakfast" (pages 2 to 3) and "Printed bag, 2 lb: Gull Island Single Origin" (3 to 4), whose detail line stands alone under the repeated header. The file marks only 7 of its 50 table rows as unsplittable. The brief says the table is "Word's own" and lists no such loss; the invoice's brief records it.
   *Suggestion:* record it in the brief. The cure, if there is one, is in the kit or the engine. Word itself is untested.

## Polish

1. **"Shipped" means a date in the band and a count in the table.** The field is already titled "Shipped on"; print that label (`plate.typ:43`).
2. **Parcels prints "1248"** beside "36,000" in `maximal-1.png`. Print it through `kit.quantity`, claimed for `parcels`. Its help should also say that 0 prints none, since the plate does that (`plate.typ:46`).
3. **The item code is as heavy as the item's name.** `description-column` sets both in medium weight (`plate.typ:67`), and `detail: ""` is passed only to switch off a feature. A plain `kit.column` in regular weight would rank the code below the name.
4. **The Code column starts on no line of the page.** It is at 282 pt, between the band's 245 and 331. Worth trying at 245 or, if the names need the room, leaving as it is.
5. **The tick box is 9 pt**, about 3.2 mm, small for someone standing at a bench with a pen. 11 pt still fits a row of one line.
6. **The table is assembled by two mechanisms at once.** Optional columns are `none` through an `if`, and then `shown` and `kept` filter the same columns by a second list (`plate.typ:61-87`). Use `[]` for the summary's empty first cell and filter both arrays on `none`; `shown` and `kept` go away.
7. **"Line to sign for it"** is an odd label. "Signature line" says it at once.
8. **The `maximal` note contradicts its rows.** It says the shelf labels "that go with" the four delayed bags follow, but the two delayed labels are for Breakwater and Tidepool, neither of them among those four roasts. It also tells the receiver not to open the winter reserve cartons, of which none were shipped.

## Kit

- **Should fix: Word rows can split**, as in Should fix 5. It affects every member with a long table.
- **Polish: one row alone on the last page.** With the sender, a detail line in each row, a short note and a signature, 14 to 18 rows all give a last page of a single row above the total. At 14 rows, page one has space left for about four more. Sending the last two or three rows over together would read better. A packing slip runs longer than a bill, so it will meet this more often than its siblings.

## Checked and right

- **Sums.** Example 22 ordered, 19 shipped, 3 to follow. `maximal` 45,000, 36,000 and 9,000, and its ten To follow figures add up to 9,000. Decimal traps print clean: 0.3 − 0.1 = 0.2, 1.1 − 1 = 0.1, 2.675 − 1.005 = 1.67.
- **More shipped than ordered** prints nothing to follow, not a negative number. A negative count is refused with a clear message.
- **Scripts.** The brief's claim is true: Greek prints in Noto Sans Math without semibold, Cyrillic and Japanese draw empty boxes with `typst::missing_glyph`, and the Polish, Danish and German name sets whole.
- **Long names** wrap at full size and do not shrink (`maximal-1.png`, `names.png`).
- **Invisible characters.** None in the text of the `unbroken` PDF, the example PDF or the example Word file.
- **Story, apart from Must fix 1.** Four launch roasts agrees with the credit note, which drops two of six. The roastery, Dock 2 and the contacts agree with the purchase order.
- **Schema.** Shared keys match the siblings I compared (`reference`, `bill_to`, `from`, `ship_to`, row keys). The kit copy is identical to the kit. English only.
- **Provenance** is complete and, as far as I can tell from the files, true.

## Renders looked at

All under `/home/claude/scratch/critic-packing_slip-1/`.

- `r/`: example at 200 ppi; blank, `minimal`, `simple`, `a4`, `unbroken` and `maximal` 1 to 4 at 110 ppi
- `r/docx/`: example, and `maximal` pages 3 and 4, through LibreOffice. Pages 1 and 2 of `maximal` read as text only
- `h/`: `zero`, `zero2` (0 shipped, order blank), `float`, `code`, `carrier`, `blankrow`, `names`, `scripts`; `neg` (refused). Sweep `s01` to `s40` by page count, with `s14` and `s18` looked at
- `npm run check -- packing_slip`: pass, with the two Word notes and the `main.paper` note the brief lists

Not done: the form in the app (no browser here; judged from the JSON Schema and field order), Word proper, a printed page, and a logo or wordmark in this quill.
