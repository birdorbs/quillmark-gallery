# purchase_order 0.1.0: critic review, round 2

## Verdict

**Ready to merge as it stands: nothing here is wrong or embarrassing, so there is no Must fix.** All five Should fix findings of round 1 are cured, and the page is better for it: the supplier and the delivery address now stand side by side over one row of facts, the band is half an inch shallower, and the example tells the deposit's story in step with the quote and the statement. The arithmetic is right, forty row counts page cleanly, long names wrap, and the plate stays short. One finding is worth taking before the merge, because it shows on ordinary orders and in one of the quill's own fixtures: the row of facts keeps its columns only when all four are filled. Leave out the delivery date, or pick `other` for the terms, and "Issued" jumps one to two inches to the right, off the "Deliver to" line it was drawn on. The cure is two column widths, tried in a scratch copy; the example does not change by a pixel.

Counts: 0 must fix, 1 should fix, 5 polish. Kit, not counted: 5.

## Must fix

None.

## Should fix

1. **The facts row loses its columns when a fact is blank.** `plate.typ:43` gives the quote `kit.tracks.party`, which is `1fr`. `kit.facts` drops a blank cell with its column, so the `1fr` swallows the width that is freed and pushes what remains to the right. "Issued" should start under "Deliver to", 244.8 pt from the left edge.

   | Blank | "Issued" starts at | Render |
   | --- | --- | --- |
   | none | 244.8 pt, on the line | `example.png` |
   | `deliver_by`, which the help says to leave blank where none was agreed | 331.2 pt, 1.2 in to the right, on the totals' line | `h/nodeliver.png` |
   | `terms: other` with no days yet, the state of the form the moment it is picked | 393.6 pt, 2.1 in to the right, on no line of the page | `r/unbroken.png`, `h/noterms.png` |
   | both | 480 pt, 3.3 in to the right | `h/onlynumbers.png` |

   The row above does the same before there are lines (`plate.typ:35`): with no total, "Deliver to" starts well to the right and jumps left when the first item is typed (`h/draftonly.png`).

   *Suggestion:* fix the first column's length and let the slack fall on the right:

   ```typst
   #let party-column = 100% - kit.aside - kit.widths.fact - 2 * kit.unit
   columns: (party-column, 1fr),                                                     // the addresses
   columns: (party-column, kit.tracks.fact, kit.tracks.fact, kit.tracks.figure),     // the facts
   ```

   In the scratch copy the example, `maximal` page 1 and `a4` are identical to the pixel, and the four cases above stay on the line (`t/m.png`, `t/n2.png`).

## Polish

1. **Without a quote, the facts nearly line up and do not.** The three facts close up to the left at 1.2 in steps. On A4 "Terms" then starts 2.3 pt to the right of "Deliver to" directly above it (230.4 pt against 228.1), which reads as a slip (`r/a4.png`); on Letter the gap is 14 pt. An order with no quote is common. Giving the wide first column to whichever fact comes first would put "Issued" under "Supplier" and "Deliver by" under "Deliver to". Not tried.
2. **A signature standing alone misses the totals when a number column has grown.** `plate.typ:86` sets it at the fixed `kit.aside`, so with no email and no phone and a rate of $1,234,567.891234 the "Order total" starts at 303.8 pt and "Authorized by" at 331.2 (`h/wide-nocontact.png`). The brief says the signature is "on the totals' line". `foot` already follows the table when it has two cells, so an empty first cell does the job and takes the nested `align` out of the plate: `if contact != none { kit.fact[..] } else if approval != none { box() }`, then `approval` alone. Tried; it lands on the line, and the blank stays blank.
3. **The supplier's item code has no field, and the brief does not say why.** An order for goods nearly always carries one. The packing slip in this kit has `sku`, "Item code", on its rows; here the help sends the code to `detail`, so it is lost when rows move between the two. One column more would crowd this table, so `detail` may well be right. Then add the code and the unit of measure to "Left out on purpose".
4. **An order that comes to nothing or less prints without a word.** A $0.00 rate warns, but a quantity of 0 and a total of −$100.00 do not (`h/neg.png`, `h/credit.png`), and the brief's own reason, "a commitment nobody meant", covers them too. One more `qm.warn` on `items` where `sums.total <= 0` would do.
5. **Very long instructions still run on with no word to the writer** (round 1, Polish 6). Forty-five sentences fill the left half of a second page, the right half blank (`h/longnote-2.png`). Nothing breaks, and the help asks for short ones. If that is the decision, the brief should say so.

## Kit

Not counted above, and nothing the plate should work around, except the first.

1. **The README's promise for `facts` is not kept with a `1fr` column.** It says "the rest close up to the left margin". That holds when the `1fr` cell is the blank one; when a fixed cell is blank and there is no `figure`, the rest move right. This is the source of Should fix 1. Say so in the README, with the fixed-length first column as the recipe.
2. **A sender's name made of one very long word prints over the title.** "Straßenverkehrsgenossenschaftsverwaltungen GmbH & Co", 43 letters in its first word, overprints the first letters of "Purchase order" (`h/oneword.png`). `masthead` wraps a name but does not break a word, and this title is among the kit's widest. By measure it takes about 35 letters without a space, so it is rare; the same name breaks correctly in the "Supplier" and "Deliver to" cells.
3. **`_breaking` still breaks between any two letters rather than after the hyphen just before** (round 1, Kit 2): "Featherstonehaug / h-Cholmondeley", "harborlightcoffeero / asters.example" (`h/names.png`).
4. **In Word the foot's accent rule sits right under the last line of the instructions**, where it reads as an underline of "where" (`w/solo/ex-1.png`). The brief records it as "close under the line above". A few points of space before `foot` that survive the export would cure every member.
5. With no contact, `foot` draws its accent rule at the left margin over nothing, a line away from the only cell it has (`r/minimal.png`).

## Earlier findings, retested

| Round 1 | Result | How tested |
| --- | --- | --- |
| Should 1, band too deep, lower right empty | Fixed | Addresses side by side; the cream ends 3.38 in down, from 3.88. Nine detailed lines fit on page 1, from eight. The 28-character quote number is on one line. The new row brought Should fix 1 above |
| Should 2, signature short of the right margin | Fixed beside a contact | `unbroken.png`, `h/wide-contact.png`: the date rule ends on the margin. Alone, it now misses the totals' left edge instead: Polish 2 |
| Should 3, the deposit | Fixed | In the instructions and in the brief's "Left out on purpose". It agrees with the quote ($5,000.00), the statement (paid January 26, the day of this order) and the invoice |
| Should 4, `services` against the packing slip | Fixed | The fixture is PO HL-2310, dated April 2. PO HL-2304 is settled in `kit.yaml` and cited by the timesheet and the packing slip |
| Should 5, `maximal` names the wrong line | Fixed | It says line 12, which is the Winter Reserve bag |
| Polish 1, signature at the left margin | Fixed | `minimal.png` |
| Polish 2, "authorised" | Fixed | `Quill.yaml:6` |
| Polish 3, the supplier's tax ID in the help | Fixed | `EIN 02-5550118` in help and example |
| Polish 4, a line with no price | Fixed | Warns at the row's `rate` (`h/neg`) |
| Polish 5, delivery before issue | Fixed | Warns at `deliver_by` (`h/neg`) |
| Polish 6, instructions unbounded | Open | Polish 5 above |
| Polish 7, amendment dated the same day | Fixed | February 9, replacing the order of January 26 |
| Kit 1, 10^9 × 10^9 stops the render | Fixed | `h/huge.png` renders |
| Kit 2, breaks between any two characters | Open | Kit 3 above |
| Kit 3, one line over moves alone | As before, by design | `h/n10-1.png` |

## What I checked and found right

- **Arithmetic, computed apart from the plate.** Example 16,620.00 + 914.10 = 17,534.10, the figure of the quote and the invoice. `maximal` 63,790.58 − 4,784.29 + 3,687.89 = 62,694.18. `a4` 6,486.37 + 1,297.27 = 7,783.64. `services` 25,600.00. `unbroken` 2,469,135.78 + 0.01. JPY rounds to whole yen.
- **The story.** Quoted January 19, ordered and deposit paid January 26, delivery by February 13, invoiced February 16. The roastery, its dock and address match the packing slip; the approver matches the timesheet; items, rates and tax match the quote, invoice and receipt. No contradiction found.
- **Paging.** One to forty detailed lines: one page to 9, two to 30, three to 40. Totals, instructions and signature always travel with the last line.
- **Typed values.** The text taken from the PDF of `unbroken` holds no zero-width character, soft hyphen or other format character.
- **Long names.** A 61-character sender wraps to two lines at full size; an 80-character supplier and approver wrap in their cells.
- **Scripts.** The brief is true. Greek prints in Noto Sans Math (in the PDF's font list) without a semibold; Cyrillic and Japanese draw empty boxes and warn; "Łukasz Żółć & Ærøskøbing Straße" sets whole.
- **Blanks.** The blank form prints the word, today and Net 30. Blank terms print no label.
- **Word.** The same document through LibreOffice, one page and three, with the losses the brief lists, the split rows included. Word itself untested.
- **Schema.** A stranger or a model would fill it correctly first time. Field order follows the task and shared keys match the invoice's. Judged from the JSON Schema; no form screenshot taken.
- **Gate.** `npm run check -- purchase_order` passes with the notes the brief records, `npm run references` says `same`, the vendored kit matches its source, and the provenance is complete.

## Renders looked at

All under `/home/claude/scratch/critic-purchase_order-2/`.

- `r/`: the example at 110 and 200 ppi; the blank and all five fixtures at 110 ppi, every page.
- `h/`: at 80 ppi, `names`, `oneword`, `greek` (Greek, Cyrillic and Japanese), `neg`, `credit`, `huge`, `jpy`, `longnote`, `trail`, `wide-contact`, `wide-nocontact`, the facts row with one or more blank (`noquote`, `nodeliver`, `noterms`, `noship`, `onlynumbers`, `dateless`), `draftonly`, `emailonly`, `paperblank`, `n9`, `n10`, `n20`, `n40`, and the two logos. `h/s/`: the sweep of 1 to 40 by page count, with 15, 35 and 36 looked at.
- `w/solo/`: the example and `maximal`, from Word through LibreOffice, one file at a time. Converting several at once made it draw a box for the "·" beside "Order total"; that is LibreOffice's, not the quill's.
- `t/`: a scratch copy of the quill with the changes suggested in Should fix 1 and Polish 2.
