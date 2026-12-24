# invoice 0.1.0: final review

Counts: 0 must fix, 1 should fix, 5 polish. My documents and renders are in `/home/user/scratch/final/invoice/`.

## Must fix

None.

## Should fix

1. **An invoice can go out with no due date and nothing says so.** With `terms: other` and `days` left blank, Due and Terms both vanish from the band, and the render gives no warning (`big.md`, and the `unbroken` fixture). It is the state the form is in as soon as a writer picks Other. Leaving the labels out is right for a blank; on an invoice with line items the plate should `qm.warn("terms.days", ..)`, such as "Type the number of days, or no due date prints." Check that the path resolves to the field. Then `unbroken` warns on purpose, and the brief should say so.

## Polish

1. **A row with a name and no rate prints 0.00 without a word** (`awk.md`, "Gratis rådgivning"). A free line is legitimate here, so a warning may be too much; the `rate` help could say "Leave at 0 for a line at no charge". `purchase_order` does warn.
2. **`amount_paid` has no upper bound.** 1e20 prints "$100,000,000,000,000,000,000.00" and squeezes the totals labels onto two lines (`big.md`). The brief gives the reason `rate` and `quantity` are bounded, and `receipt.paid_earlier` has `max: 1000000000`; this field should too.
3. **A credit balance still prints a due date** (`credit` fixture, `t-over.md`): "Due Jan 22, 2027" stands beside "Credit balance $4,800.00", which nobody owes.
4. **Fixtures that contradict themselves.** `logo.md` says "Received with thanks." over an unpaid $2,740.00. `draft.md` and `full-page.md` carry the same number, INV-2026-021.
5. **`maximal.md` is a US invoice in British spelling** ("Colour", "licence", "Digitised", "harbourside", "programme"); the quote, receipt and order made from the same rows use American spelling.

## Seen across the family (invoice, quote, receipt, purchase_order)

- Side by side the four examples share one grid, one vocabulary and one order of fields. Shared keys carry the same bounds and defaults, and descriptions that differ only in naming the document, and `quote` → `purchase_order` → `receipt` (deposit) → `invoice` → `receipt` agree on every figure and date of the job.
- **`terms: other` with no `days` is silent** in the three quills that have `terms`. One fix, worded alike, in all three plates (or a kit helper that adds a new function).
- **Kit, polish.** A number too long for its fact column breaks at any character and not at its own hyphen: `INV-2026-014-REV-B` prints as "INV-2026-014-R / EV-B" (`receipt` maximal). `_breaking` offers a break after every character with equal weight. Changing it would redraw existing pages, so it needs the kit owner.
- **Kit, polish.** Where the headline has a note under it, the comma of the figure comes within about a point of the note (`receipt` overpaid and part, at 200 ppi).

## Checked and sound

- **Sums.** Every fixture, the example and my documents were recomputed in decimal arithmetic by script: each line amount, discount, tax, total and due date is right, including DKK rows of 1,234.125 × 1,187.355 and 60 days across a year end. Only at 10^18, past what a float holds, do figures drift, as the brief says.
- **Text.** Everything typed in the example, the fixtures and my documents comes back from the PDF, letter for letter apart from line breaks. A logo's alternative text does not appear in the extracted text, which is expected.
- **Page.** Example, blank, all ten fixtures and my documents looked at, at 110 ppi: no overlap, clipping or stranded total, with fields filled to their limits with capital Ws as well.
- **Schema.** I filled it from the help alone and was not misled.
- **Contrast.** Muted text on the cream is 5.3:1, so the brief's "4.5:1 or better" holds.
- **Papers.** Provenance, both licence files and the description are true. Every bundled face has a use; Figtree Bold serves only the stamp.
- **Word** (LibreOffice): opens as the same document; the foot follows the totals, as the brief records.
- **Gate.** `check`: pass, with the notes the brief lists. `references`: same.
- **Earlier reviews.** Nothing in round 1 or 2 has come back; heading in the note, wide logo, long reference, running head and paid-status page count hold.

Not checked: Word itself, a real printer, and the brief's general statement of what tax offices expect of an invoice.

## For the page-design review

- A short invoice leaves about half the sheet empty between the totals and the foot. It is orderly, but every one-item document in the family has the same gap.
