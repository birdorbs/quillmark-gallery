# packing_slip 0.1.0: final review

**Must fix 0, Should fix 1, Polish 1.**

## Must fix

None.

## Should fix

1. **A row that ships more than is left of the order passes without a warning, and the totals then disagree.** `ordered: 10, sent_earlier: 6, quantity: 6` prints 10, 6 and 6 with nothing to follow; with a second row of 4, 4 and 0 the Total row reads Ordered 14, Sent earlier 14, Shipped 6 (`scratch/final/packing_slip/typo.png`). The likely cause is a writer who typed the count still outstanding, or left an old `quantity` in a copied slip. The plate already warns on the other impossible row (`unknown`). Add a `qm.warn` on the row's `quantity` where `sent + quantity > ordered`, such as "This is more than is left of the order." `unbroken` (3 ordered, 5 shipped) would then warn; an honest over-shipment still prints.

## Polish

1. The help of `parcels` and `sign_for_receipt` does not say that neither prints until there is a row in `items`. Someone who fills the form from the top types 3 parcels and sees nothing. Low cost either way.

## What was checked

- Two new documents: an apiary's collected order (`ordinary.md`), and 38 rows with long codes, a billion units, six decimals, names of 80 characters, Greek, Cyrillic and Japanese (`awkward.md`, A4, five pages). No overlap or clipping. Scripts the fonts lack draw boxes and warn, as the brief says.
- Example, blank and all six fixtures, every page. The text of each PDF holds everything typed, with no invisible characters. The only absences are unsupported Greek letters.
- Sums: example 24 = 21 + 3; `maximal` 45,000 - 3,150 - 33,600 = 8,250; `remainder` 9 - 6 - 2 = 1.
- March 6, 2026 in the note agrees with `remainder`'s date and with the statement's invoice of March 16.
- Word through LibreOffice, and the editor form: sound. Differences are those the brief lists.
- Shared fields agree with the invoice in key, type and bounds, apart from `quantity`, which has `min: 0` on purpose.
- `provenance.yaml` is true; the kit copy equals the kit. `npm run check` passes; `npm run references` says `same`.
- No earlier review of this quill exists to compare with.

## For the page-design review

- Without `bill_to`, the carrier moves from the right half to the left under "Ship to", so the same fact has two places on two slips of one business (`remainder` against the example).
