# purchase_order 0.1.0: final review

Counts: 0 must fix, 1 should fix, 2 polish. My documents and renders are in `/home/user/scratch/final/purchase_order/`. There is no earlier review of this quill on file.

## Must fix

None.

## Should fix

1. **`terms: other` with no `days` is silent.** Terms leaves the band and the order goes to be signed with no payment terms and no warning (`t-other.md`, where the delivery-date warning does fire, and the `unbroken` fixture). This plate already warns about a line with no price for the same reason.

## Polish

1. **A free line cannot be ordered without a warning.** A sample at 0.00 (`awk.md`, "Muster, kostenlos") warns "This line is ordered at no price. Type the agreed price of one unit." The warning is right for a slip, but its advice does not fit a sample. "Type the agreed price of one unit, or leave it if the line is free." would serve both.
2. **The running title doubles the abbreviation**: "Purchase order PO HL-2291" at the foot of every page and in the running head. It follows from the example's own numbering, not from a fault in the plate.

## Seen across the family (invoice, quote, receipt, purchase_order)

- Side by side the four examples share one grid, one vocabulary and one order of fields. Shared keys carry the same bounds and defaults, and descriptions that differ only in naming the document, and `quote` → `purchase_order` → `receipt` (deposit) → `invoice` → `receipt` agree on every figure and date of the job.
- **`terms: other` with no `days` is silent** in the three quills that have `terms`. One fix, worded alike, in all three plates (or a kit helper that adds a new function).
- **Kit, polish.** A number too long for its fact column breaks at any character and not at its own hyphen: `INV-2026-014-REV-B` prints as "INV-2026-014-R / EV-B" (`receipt` maximal). `_breaking` offers a break after every character with equal weight. Changing it would redraw existing pages, so it needs the kit owner.
- **Kit, polish.** Where the headline has a note under it, the comma of the figure comes within about a point of the note (`receipt` overpaid and part, at 200 ppi).

## Checked and sound

- **Sums.** Example, fixtures and my documents recomputed by script, all right, including 123,456.789 litres at 0.987654 and an order of 40 lines.
- **Text.** Everything typed comes back from the PDF.
- **Page.** Example, blank, five fixtures and my documents looked at. The band stays on its grid with the quote, the delivery address or the date missing. An 80-letter German company name breaks inside its column, and an 81-character approver's name over a long title still fits the foot. Forty lines run to two pages with headings repeated and none split.
- **Schema.** `to`, `ship_to`, `approval` and "Your business" under `from` make the reversed direction clear; I filled it right the first time. `from` has no `website`, which the brief explains.
- **Warnings.** Delivery before issue and a line with no price name the right field.
- **Papers.** Provenance, brief and catalogue description are true.
- **Word** (LibreOffice): same document. The foot's accent rule touches the last line of the instructions, as the brief records.
- **Gate.** `check`: pass, with the notes the brief lists. `references`: same.

Not checked: Word itself.

## For the page-design review

- With no contact details the accent rule in the foot stands over an empty cell (`minimal`).
