# quote 0.1.0: final review

Counts: 0 must fix, 3 should fix, 4 polish. My documents and renders are in `/home/user/scratch/final/quote/`. There is no earlier review of this quill on file.

## Must fix

None.

## Should fix

1. **A quote of options alone never names its currency.** The code prints only in the "Total" headline, which is left out when there are no line items. `cad.md`, in CAD, prints "$375.00" and nothing on the page says which dollars; the `options_only` fixture has the same gap. The field's help promises "its code beside the total", and the money kit asks for the code once on every page. Put it in the line over the options, such as "Prices in CAD. Before 13% tax. Tick what you would like."
2. **A line item with no rate is offered free, silently.** In `blankrate.md` the row "Survey" with its rate left blank prints "$0.00", counts as nothing, and the client signs "Accepted at $375.00". In the table below it a blank rate prints "On request". The same blank means opposite things on one page. Warn at the row's rate as `purchase_order` does, or say in the `rate` help what a blank does.
3. **`terms: other` with no `days` is silent**: Terms leaves the band with no warning (`blankrate.md`, the `unbroken` fixture).

## Polish

1. **`deposit` has no upper bound** (1e20 prints in full), while `rate` and `receipt`'s amounts stop at 1,000,000,000. The warning that it exceeds the total does fire.
2. **The brief is wrong about the signature's place.** It says the line to sign starts on the totals' line "unless an extra's amount is wider than any in the total". It also leaves that line when the line items' columns are the wider ones: in `awk.md` (SEK 1,250,000.55) the totals start at 4.30 in and the signature at 4.46 in.
3. **Without a headline figure the band leaves the grid.** In `options_only` the dates slide right, and "Valid until" starts at 6.7 in, on no line that anything under it uses.
4. **Extras that move to a second page start lower than a table does**: the heading keeps its space above, so it sits about twice as far under the running head (`t-5rows.md`, page 2).

## Seen across the family (invoice, quote, receipt, purchase_order)

- Side by side the four examples share one grid, one vocabulary and one order of fields. Shared keys carry the same bounds and defaults, and descriptions that differ only in naming the document, and `quote` → `purchase_order` → `receipt` (deposit) → `invoice` → `receipt` agree on every figure and date of the job.
- **`terms: other` with no `days` is silent** in the three quills that have `terms`. One fix, worded alike, in all three plates (or a kit helper that adds a new function).
- **Kit, polish.** A number too long for its fact column breaks at any character and not at its own hyphen: `INV-2026-014-REV-B` prints as "INV-2026-014-R / EV-B" (`receipt` maximal). `_breaking` offers a break after every character with equal weight. Changing it would redraw existing pages, so it needs the kit owner.
- **Kit, polish.** Where the headline has a note under it, the comma of the figure comes within about a point of the note (`receipt` overpaid and part, at 200 ppi).

## Checked and sound

- **Sums and dates.** Example, fixtures and my documents recomputed by script, all right: discount, tax, each extra, balance after deposit, and the last valid day, including 28 days from 1 February 2028 to the 29th.
- **Text.** Everything typed comes back from the PDF.
- **Page.** Example, blank, six fixtures and my documents looked at. Offer over a page long, 890 characters of conditions, twelve extras and eighty-character names all hold. Extras and signature move together to page 2, as the brief says.
- **Schema.** The help led me right on `valid_for`, `deposit` and `options`; "as an amount and not a percentage" is needed and there.
- **Warnings.** Deposit above the total and discount without line items both name the right field, and their advice works.
- **Papers.** Provenance and catalogue description are true.
- **Word** (LibreOffice): same document; the two signature rules join and the accent rule sits on the table's last line, both recorded in the brief.
- **Gate.** `check`: pass, with the two intended warnings. `references`: same.

Not checked: Word itself.

## For the page-design review

- With no contact details the accent rule in the foot stands over an empty cell (`minimal`, `awk.md`).
