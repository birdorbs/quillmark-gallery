# receipt 0.1.0: final review

Counts: 0 must fix, 2 should fix, 2 polish. My documents and renders are in `/home/user/scratch/final/receipt/`. There is no earlier review of this quill on file.

## Must fix

None.

## Should fix

1. **Tax typed on a receipt without line items disappears.** `t-tax.md` is a deposit of $120.00 with `tax_rate: 20`, `tax_label: VAT` and `discount_rate: 5`. The page shows neither the tax nor the discount, and the render does not warn. The `items` help sends exactly this writer here ("Leave empty for a payment taken before there is anything to itemize"), and the brief names the tax as something a receipt is read for. `paid_earlier` warns in the same situation. Warn at `tax_rate` and `discount_rate` likewise, and tell the writer what works: one line item for the deposit.
2. **A receipt for nothing prints without a warning.** `amount_received: 0` gives "Amount received $0.00", with or without line items (`zero.md`, `awk.md`), and line items that add up to less than zero give "$0.00" and "$100.00 in credit" (`t-neg.md`). A model or a program that sends 0 for "not given" produces the first, where a blank would have meant "all that was owed". Warn at `amount_received` when what was received comes to 0 and the `paid_earlier` warning has not already fired.

## Polish

1. **Brief, "What the plate computes"** says "With a payment and no items the page is a receipt on account: the amount and the note, no table." It should add that discount and tax do not print there.
2. **An overpayment is stamped PAID · IN FULL beside "$50.00 in credit"** (`overpaid`, `t-shortover.md`). True, and recorded in the brief, but the reader gets two answers under one figure.

## Seen across the family (invoice, quote, receipt, purchase_order)

- Side by side the four examples share one grid, one vocabulary and one order of fields. Shared keys carry the same bounds and defaults, and descriptions that differ only in naming the document, and `quote` → `purchase_order` → `receipt` (deposit) → `invoice` → `receipt` agree on every figure and date of the job.
- **`terms: other` with no `days` is silent** in the three quills that have `terms`. One fix, worded alike, in all three plates (or a kit helper that adds a new function).
- **Kit, polish.** A number too long for its fact column breaks at any character and not at its own hyphen: `INV-2026-014-REV-B` prints as "INV-2026-014-R / EV-B" (`receipt` maximal). `_breaking` offers a break after every character with equal weight. Changing it would redraw existing pages, so it needs the kit owner.
- **Kit, polish.** Where the headline has a note under it, the comma of the figure comes within about a point of the note (`receipt` overpaid and part, at 200 ppi).

## Checked and sound

- **Sums.** Example, fixtures and my documents recomputed by script, all right: totals, this payment when left blank, balance and credit, including 3 × 19.995 less 33.333%.
- **The stamp** appears only when nothing is left to pay, never on a part payment, and clears the table under a one-line address.
- **Text.** Everything typed comes back from the PDF, apart from Cyrillic, which draws empty boxes and warns, as the brief says, and the tax label of Should fix 1.
- **Page.** Example, blank, seven fixtures and my documents looked at; nothing overlaps or is clipped.
- **Schema.** `amount_received` standing third, with its help, led me right for a part payment. The `paid_earlier` help and warning prevent the usual double count.
- **Warnings.** The three there are name the right field and their advice works.
- **Papers.** Provenance and catalogue description are true.
- **Word** (LibreOffice): same document, stamp as a picture.
- **Gate.** `check`: pass, with the notes the brief lists. `references`: same.

Not checked: Word itself, and the brief's statement of what tax offices ask of a receipt.

## For the page-design review

None.
