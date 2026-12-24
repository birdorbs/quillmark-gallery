# credit_note 0.1.0: final review

**Must fix 0, Should fix 1, Polish 1.**

## Must fix

None.

## Should fix

1. **The brief gives a reason that is no longer true.** `design/credit_note/brief.md`, "What the plate computes", accepts that a refund can move a page break because the kit's `closing(room: ..)` "lets a long note print over the foot, the worse fault". The kit README now says a note taller than the room makes the block taller and never prints over the foot. Either pass `room` as the invoice does, so that marking a credit refunded moves no page break, or restate the reason. I did not test `room` in this plate.

## Polish

1. An `invoice_issued` later than `issued` prints without a word (`partial.md`: invoice of Feb 1, 2026, credited Jan 1, 2026). It can only be a typing slip; the statement warns about dates of this kind. A `qm.warn` on `invoice_issued` would match it.

## What was checked

- Two new documents: a plumber's card refund with a discount and tax (`ordinary.md`), and 24 yen rows with six-decimal rates, a 120-character German reason, no number and a 14-sentence note (`awkward.md`, A4, two pages). No overlap or clipping.
- Example, blank and all six fixtures, every page. The text of each PDF holds everything typed.
- Sums by hand: the example, 900 + 400 = 1,300, tax 71.50, total 1,371.50; `ordinary`, 734.95 - 36.75 = 698.20, tax 50.62, total 748.82; `awkward`, 74,074,079,472 less 9,259,259,934 plus 5,250,000,383 = 70,064,819,921; `maximal`, 58,790.58 - 4,409.29 + 2,990.97 = 57,372.26; `a4`, 145.50 + 29.10 = 174.60.
- The story holds across the family: INV-2026-014 was paid in full on March 2, so a credit of March 10 is held on account, and the statement subtracts the same 1,371.50.
- The brief's statement that EU VAT law wants a specific and unambiguous reference to the invoice was not checked against its source.
- Word through LibreOffice, and the editor form: sound. The stamp in Word was not rendered again.
- Shared fields agree with the invoice in key, type and bounds, apart from `min: 0` on `quantity` and `rate`, which the help explains.
- `provenance.yaml` is true. `npm run check` passes; `npm run references` says `same`.
- No earlier review of this quill exists to compare with.

## For the page-design review

- On a refunded note "Credit remaining $0.00" is always zero, and the stamp, the "Refunded" row and the foot already say so.
