# packing_slip 0.1.0: critic review, round 3

## Verdict

**Ready to merge as it stands**; nothing here is wrong or embarrassing. The three Should fix findings of round 2 are cured where it counts: the headings of a second shipment read as separate words, fractions no longer leave a green "0" to follow, and the Ordered total agrees with the cells above it. The checklist is the best idea in the kit and it holds up, with a box beside exactly the rows that have something in the parcel. One thing is left over from round 2 and worth one number in the plate before release, since a published version never changes: in the widest table the quill's own example code still breaks, now as "LP-COUNTER-5" over "7".

Counts: 0 must fix, 1 should fix, 2 polish. Kit: 1 polish.

## Must fix

None.

## Should fix

1. **In a second shipment, a code as long as the example's loses its last digit to a second line.** `plate.typ:83` gives Code `0.48fr`. With all four count columns printed that is a little less than LP-COUNTER-57 needs (75.6 pt), so Letter prints "LP-COUNTER-5 / 7" (`five.png`) and A4 "LP-COUNTER- / 57". Narrower count columns, taken after round 2, helped but did not reach. The receiver matches the code against a label, so it is the last thing that should break, and a lone "7" below the line reads as another item's.
   *Suggestion:* `width: 0.58fr`. Tried in a scratch copy: the code stays on one line on both papers, `maximal` is still five pages, and in the example only the Code column moves, about 13 pt to the left. 0.55 is enough on Letter but not on A4.

## Polish

1. **With parcels set to 0, "Shipped on" and "Order" leave the grid.** The help offers 0 "to print none". `plate.typ:50` gives the first cell `kit.tracks.party`, a `1fr`, which then takes the figure's space: "Shipped on" starts at 393.6 pt and "Order" at 480.0, over a second row that starts at 331.2 (`p0.png`). With no order either, "Shipped on" starts at 480.0. This is the fault the purchase order has just cured. The same cure works here, tried in the scratch copy: both cells go back to 244.8 and 331.2, and the example's band does not change by a pixel.

   ```typst
   #let party-column = 100% - kit.aside - kit.widths.fact - 2 * kit.unit
   columns: (party-column, kit.tracks.fact, 1fr),
   ```

2. **A Word loss the brief does not list.** When Word breaks pages elsewhere than the PDF, the table's headings can print a second time in the middle of a page: `maximal` through LibreOffice, page 4, above the last row (`word.png`). The kit starts the last row under fresh headings when the PDF puts it on a new page. "What Word cannot hold" should say so.

## Kit

Not counted above.

- **Polish: the second heading in Word**, as in Polish 2. Any member whose last row falls alone on a page can meet it.

## Earlier findings, retested

| Round 2 | Result | How tested |
| --- | --- | --- |
| Should 1, "Ordered" runs into "Sent earlier" | Fixed | 11.9 pt between the two headings against 3.4 pt between "Sent" and "earlier", on both papers. The code still breaks: Should fix 1 |
| Should 2, "To follow 0" after fractions | Fixed | `frac-*.png`: 0.3 less 0.1 less 0.2 leaves the cell empty; so does 1.0000004 less 1 |
| Should 3, Ordered total against its column | Fixed | `unk-*.png`, `remainder`: an unknown row is blank and adds nothing |
| Polish 1, two row heights | Fixed | The empty cell now holds an undrawn box of the same height (`plate.typ`, `follow-nosku.png`) |
| Polish 2, weight of the code | Unchanged | Reads well enough |
| Polish 3, `maximal` with nothing sent earlier | Fixed | 3,150 sent earlier, on four of its five pages |
| Polish 4, order number in the help | Fixed | PO HL-2304 in both |
| Polish 5, long line and nested foot | Fixed | `received` and `numbers` are named above the table |

## Arithmetic, by hand

- **Fractions**, six rows. Ordered 0.3 + 1 + 10.1 + 2.675 + 0.000003 + 1.0000004 prints 15.075003; sent 4.133333; shipped 8.838334; to follow 0.333334 + 0.1 + 1.67 + 0.000002 = 2.103336. The page agrees on each.
- **Unknown counts**, seven rows. Ordered 9 + 6 + 0 + 3 + 7 = 25, the 6 being a blank count read as 2 sent and 4 here; to follow 1 + 7 = 8, with more shipped than ordered never below zero. The two unknown rows warn at `ordered`, a row ordered at 0 does not.
- Example 24, 21, 3. `maximal` 45,000 = 3,150 + 33,600 + 8,250. `remainder` 9, 6, 2, 1. Six rows of a billion with quarters: columns grow, nothing meets.

## Also right

The tick column: a box beside every row with something shipped, a fraction included, and no other. The four count columns in each combination I tried, on Letter and A4. The blank, and a signature asked for with no items (none prints). The brief's claims on scripts, fixtures and clicks. No invisible characters in the `unbroken` PDF. The example agrees with the timesheet, the statement and the cast. `npm run check` passes and the references say `same`.

## Renders looked at

In `/home/claude/scratch/critic-packing_slip-3/`: the example at 110 and 200 ppi; the blank and all six fixtures, every page; `s4.png` (`frac`, `unk` and `big` on both papers, `allunk`, `sentonly`, `follow-nosku`, `sign-noitems`, `bigtot`); `five`, `p0`, `scripts`; the example and `maximal` in Word through LibreOffice, every page. `q-0.58/` is the scratch copy with both suggestions. Not done: the form in the app (no browser; judged from the schema), Word itself.
