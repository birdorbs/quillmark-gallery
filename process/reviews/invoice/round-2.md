# invoice 0.1.0 and the billing kit: critic review, round 2

## Verdict

A large improvement, and close: the page is now economical, well aligned and convincing as an exemplar, the arithmetic is right, and every round 1 finding is fixed or recorded, apart from the running head (invoice Should 4), which was fixed for wrapping but still sits against the paper's edge. The kit let me build a weekly timesheet from the README that passed the check on its first compile. It is not finished. Four defects show on ordinary pages: the header on pages 2 and up sits 0.08 in from the paper's edge, where office printers do not print; the Due and Terms labels print over nothing when the terms are unanswered, through a pattern the README teaches; a long unbroken purchase order number prints over the terms; and in the kit, a word with a descender ("Receipt", "Rechnung", "Packing slip") almost touches the number under it. Three more would bite siblings: column headings overprint, `window-head` right-aligns its facts, and it silently cuts off a long client address. All are small changes. None needs a redesign.

Counts: invoice 3 must fix, 1 should fix, 4 polish. Kit 5 must fix (two are the source of invoice items 1 and 2), 6 should fix, 4 polish.

## Invoice

### Must fix

1. **The running head is off the printable area.** `maximal-2.png`, `maximal-3.png` and `h4-2.png`: the sender's name starts about 0.08 in from the top edge and its rule is at 0.30 in. Office lasers typically leave about 0.17 in unprinted, so the top of the sender's name is lost on every invoice longer than a page. See kit Must fix 1.
2. **"Due" and "Terms" print over empty space.** With `terms: other` and no `days`, or `terms: ""`, both labels stand alone (`h5.png`, `k1.png`). The first is the state the form is in the moment a writer picks "other". `plate.typ:55-56` puts `qm.region` round a `none`, and the resulting markers count as content. The brief's claim that the rule holds "without a guard in the plate" is untrue here. See kit Must fix 2.
3. **A long unbroken reference prints over the terms.** `reference: 4500018273645/0010-HL-2291` is 26 characters, inside `max: 32`, and overprints "Net 30" (`k2.png`). Anything over roughly 14 unbroken characters overruns the 1.04 in column. Let long tokens break (a zero-width break after `/`, `-` and every few characters of a run longer than the cell), or scale the line with `fit`. A lone `max` would refuse legitimate references.

### Should fix

1. **An item description made of one long unbroken token runs across the number columns.** Sixty W's do it (`h1.png`, third row). Real part numbers and URLs with hyphens or slashes wrap correctly (`k1.png`, `k2.png`), so this is rare, but the same token-breaking helper would cure it.

### Polish

1. The Total row sits closer to "Paid to date" than to its own rule, so the largest figure in the block has the least air. Add about 3 pt under it.
2. A paid invoice whose deposit exceeds the total prints a PAID stamp under "Credit balance $4,900.00" (`h2.png`). Defensible, but the stamp then answers a different question from the figure.
3. Two fixtures use real places: Neal Street, London WC2H 9LY (`a4.md`) and 2-14-5 Jingumae (`draft.md`). The example and cast are now invented; these should be too.
4. In Word through LibreOffice the foot's accent rule touches the last line of a long note (`word.png`, last page). A few points of spacing before `foot` would survive the export.

## Round 1 findings, retested

| Round 1 | Result | How tested |
| --- | --- | --- |
| Must 1, heading in the note | Fixed | `# Terms` and `## Sub` print as semibold text, one title only (`h1.png`) |
| Must 2, page capacity and status | Fixed | Sweep of 1 to 40 detailed rows, odd counts paid: 10 rows on one page, 11 on two, three pages from 31. The stamp is out of the flow |
| Must 3, wide logo | Fixed | `wordmark.png` |
| Should 1, band grid | Fixed | Due, totals and the foot's second cell share one left edge at 200 ppi; amounts end on the margin |
| Should 2, client column | Fixed | "Harbor Light Coffee Japan K.K." on one line |
| Should 3, negative balance | Fixed | `credit.png`, `h2.png` say "Credit balance", unsigned; "Paid in full" only at zero (`h4-1.png`) |
| Should 4, footer and header wrap | Wrapping fixed; header still too near the edge | `h1.png`, `maximal-2.png`; Must fix 1 above |
| Should 5, unbounded rate | Fixed | Bounds in the schema; 10^9 × 10^9 renders (`h5.png`) |
| Should 6, printed factors | Fixed | 100,000 × 0.00125 prints as such |
| Should 7, Word row split | Recorded in the brief; not reproduced by me | `maximal.docx` through LibreOffice kept every row whole. Word proper untested |
| Should 8, provenance | Fixed | `origin: derived` with its source |
| Should 9, real addresses | Fixed in the example and cast | See Polish 3 for fixtures |
| Kit Must 1, 2, 4, 5, 6 | Fixed | Heading scope, `exact`, `page-label`, `slip` (105 mm measured, footer dropped, right on one and two pages), `plain` style (`1 234.50`) |
| Kit Must 3, blank rule | Mostly fixed | Holds for `qm.ink`; fails for `qm.region` round a `none` (Kit must 2) |
| Kit Should 1 to 10 | Fixed, except 4 in part | The address window lands at 63.8 mm, correct for DIN 5008 B, but has two faults (Kit must 4, 5) |

Arithmetic by hand: example 16,620.00 + 914.10 = 17,534.10, less 5,000.00 = 12,534.10. Draft 798,875 − 79,888 = 718,987, tax 71,899, total 790,886. Credit 420 − 600 = −180, less 250 paid = 430 credit. Due dates 16 Feb + 30 = 18 Mar, and 23 Dec 2026 + 30 = 22 Jan 2027. The float traps (3 × 0.335, 1.005, 2.675, −1.005, −0.004, JPY 0.5) all round correctly.

## Kit

### What I built

A **weekly timesheet**, from the README alone: jobs as rows, Monday to Sunday as columns with their dates, hours per row, per day and in total, an optional price and an approval line (`timesheet/`). I judged it harder than a credit note, because it abandons the quantity, rate and amount columns the kit was drawn around. It passed `check` on its first compile and looks like a sibling (`timesheet/ex.png`). `summary` and `claim` did exactly what the README says. I then made quick probes from the invoice's schema: a credit note with negative amounts, a German A4 page with `window-head`, and a Swiss page with `slip`. The README's receipt, pasted verbatim, passes and its blank is clean.

What was awkward:

- The totals block and the foot's second cell grew to 4.1 in, because `items-table` adds up every right-aligned column at the end of the table: here, all eight. The totals start under Monday and the note is squeezed (Should fix 1).
- There is no signature line. I drew one inside `fact`, which then printed "Approved by" on the blank, because a drawn rule counts as content (Should fix 2).
- `qm.ink` on a money field prints a bare `160`. The README never says that a number outside a table needs `qm.region("rate", money(d.rate))` (Should fix 4).
- The README does not say that a heading may be content, or that a cell function may return `none` for an empty cell. Both work.
- `quantity` and `quantity-column` cannot take a blank `number?`, which a timesheet needs. I wrote a column and a `none` guard myself.

### Must fix before the freeze

1. **`sheet`'s header prints at the paper's edge** (`lib.typ`, `header-ascent: 3 * unit` under a 0.55 in top margin). It cannot be cured in a plate, and a fix moves page capacity, so it must come before nine siblings settle their fixtures. Raise `margins.top` to about 0.85 in and have `band` pull its content up by the difference, so page 1 is unchanged; or keep the margin, set the header at `size.small` and reduce the ascent. Aim for at least 0.3 in of clear paper.
2. **`fact` does not see that `qm.region(field, none)` is blank.** It returns two `metadata` markers, and `_blank` has no case for them. The README teaches this very pattern more than once (under `facts` and the due date), and "Blank forms" says no guard is needed, so every sibling with terms will print orphan labels. Treat `metadata` as blank in `_blank`, and add a fixture with `terms: ""`.
3. **`masthead` leaves no room for a descender.** `row-gutter: 1.5 * unit` was tuned on "Invoice", which has none. "Receipt", "Rechnung" and "Packing slip" hang to within about a point of the number (`w/c.png`). Use about `2.25 * unit`, at the same time as item 1.
4. **`window-head` sets `beside` flush right.** The `place(top + right, ..)` alignment is inherited, so the labels and dates print ragged-left (`eu.png`: Datum, Fällig) instead of starting on the `aside` line the README promises. Wrap `beside` in `align(left, ..)`.
5. **`window-head` silently cuts off an address.** The box has `clip: true`. A two-line name, a two-line attention and five address lines lose the city and country, with half of the previous line showing, and no warning (`w/long-1.png`). AUTHORING rule 7 asks for `qm.warn`. Scale the address to the window as `fit` does, and warn when it is still too tall. A lost postcode is the worst thing this component can do.

### Should fix

1. **`aside` grows with any run of right-aligned columns.** Document that and give `foot` and `closing` a way out, or better, count only the last three number columns. `totals(width: kit.aside)` frees the totals but not the foot.
2. **Add a `signature(name, ..)` component.** Quote, purchase order and timesheet all want one, and it raises the blank question the kit otherwise answers. Say whether a signature line prints on a document blank.
3. **A column grows for its cells but not for its heading.** `widths()` measures cells only, so "Umsatzsteuersatz" at 0.5 in overprints its neighbour (`eu.png`). My case was extreme; German headings and day names are where it will happen. Measure the heading's longest word too. The API does not change.
4. **Say in the README how a number prints outside a table**: `qm.region("rate", money(d.rate))`.
5. **Settle the sign convention for `credit_note` in the README.** Negative amounts work, but the headline then says "Credit $15,780.69" while the total says "−$15,780.69", and the discount row turns positive (`credit.png`). I would have the writer type positive figures, print them positive, and let the word "Credit note" and `labels` carry the meaning.
6. **Let `quantity` and `quantity-column` accept `none`**, printing nothing. Packing slips (back-ordered) and timesheets both have blanks that differ from zero.

### Polish

1. `sums` loses the cents above about 9 × 10^13 with no signal (`h1.png`). Harmless in practice.
2. `amount-column(claim: "rate")` takes a string where the public function of the same name is `claim(..)`, and components take a `claims` dictionary. `opens:` would read better.
3. A `foot` of three cells leaves the grid. The EU page will want three (bank, contact, QR): `(1fr, 1fr, auto)` or a documented recipe would help.
4. `party` always mutes the address; in a DIN window it should print in full black for sorting machines. A `tone` argument would do.

### Is the public API too large?

It has 55 public names, not about 40. That is more than it needs, but the size is not the main risk: 24 or so are components each used by several siblings, and they are well named. The excess is in constants and lookups. Anything public now is frozen; a private name can be published later at no cost.

- **Make private (8):** `papers`, `margins`, `currencies`, `styles`, `din-window`, `terms`, `terms-days`, `fit`. All but `terms-days` and `fit` are reached through a component's argument, where a string id or a dictionary override already works; those two are helpers no plate or probe called. Keep the README's tables of ids and measures.
- **Merge (2 names saved):** `serif` and `sans` into `font: (serif:, sans:)`, matching `size`, `rule` and `palette`; `gutter` can go too, as `2 * unit`.
- **Consider:** `quantity-column` and `money-column` are one function, a number at a key through a format. Keeping both is defensible, since the names teach.
- **Keep, though they look removable:** `round-money` (running balances), `percent` (tax by line), `aside`, `widths`, `tracks`, `caps` and `claim`. I or the probes needed each.

That leaves 45.

### Is the kit ready to freeze?

**No, not yet.** Change these first, in this order:

1. Move the running head inside the printable area, and open the gap under the masthead's word (Must 1 and 3). They change page geometry, so do them together, then rerun the row sweep and refresh the references.
2. Make `_blank` see through `qm.region` round nothing (Must 2).
3. Left-align `beside` in `window-head`, and shrink or warn instead of clipping the address (Must 4 and 5).
4. Make the eight names private and merge the font names. This is the only item that is impossible after the freeze.
5. Decide the `aside` rule for tables with many number columns (Should 1), since it changes what siblings' pages look like.

With those five done and rendered once, freeze it; I see no reason for another full review. The remaining Should fix items add to the kit without breaking anything and can follow, though `signature` is best in before quote, purchase order and timesheet start.

## Renders looked at

All under `/home/user/scratch/invoice/critic2/`.

- `r/`: example at 200 ppi; blank and all nine fixtures at 110 ppi, every page. I did not render the example separately at 110 ppi
- `h/`: `h1` to `h5` hostile documents (long and non-ASCII names, 10^15 amounts, overpaid, zero total, a long note, a negative quantity), `k1` and `k2` (blank terms, long references and tokens); sweep `s01` to `s40` by page count, with `s14` and `s33` looked at
- `w/`: `word.png` and `ec.png` (example and maximal through LibreOffice), `form-full.png`, `c.png` (masthead and running head enlarged), `l.png` (window and slip over two pages with a long address)
- `timesheet/ex.png`, `timesheet/blank.png`, `receipt.png`, `receipt-b.png`, `credit.png`, `eu.png`, `swiss.png`, and `probe/p.pdf` (number formatting, read as text)
- `npm run check -- invoice`: pass, with the two Word notes and the regions note

Not done: a real laser print (the unprintable margin is from the usual specification, not a test), and Word proper.
