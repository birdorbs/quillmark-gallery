# statement_of_account 0.1.0: final review

**Must fix 1, Should fix 1, Polish 1.**

## Must fix

1. **The amounts under "How late it is" print over each other.** The last three ages stand in columns fixed at a third of `kit.aside` (about 74 pt), with no gutter, and nothing shrinks or widens for a longer amount (`plate.typ`, `strip`). Seen in `scratch/final/statement_of_account/`:
   - `t3.md`, SEK 1,234,567.89 in each age: the three amounts run together with no space between them.
   - `t2.md`, INR 12,345,678.90 in each: they overprint, and the last passes the right margin.
   - `awkward.md`, ZAR in the billions: the figures cannot be read.
   - `t6.md`, seven ages of CHF 1,234,567.89, already in the small size: about 4 px apart at 110 ppi, so they read as one run.

   Dollars hold to eight figures before the point (`t4.md`). Currencies printed by their code (CHF, SEK, NOK, DKK, PLN, INR) fail sooner, at sums a business in those countries does reach. No fixture shows it: `unbroken` has large amounts but no terms, so no ages. The table above widens for the same values without trouble. Suggestion: give the grid a gutter, measure the widest amount, and use equal columns over the whole width, then a smaller size, where it does not fit. Add the case to a fixture.

## Should fix

1. **The ages leave the page's line as soon as the money columns widen.** The totals and the foot follow the widened table; the ages stay on the unwidened `aside`. In `maximal` the totals and "Questions" start at 1443 px and the ages at 1465 px, two edges about 14 pt apart, one under the other; in `t2.md` they are about 50 pt apart. The brief describes this, but it is plain to the eye on the page meant to show the quill at full stretch. The kit keeps the live width in a private state (`_aside`), so aligning them needs either a small public reader in `kits/billing` or the plate's own measure. Best settled together with the Must fix.

## Polish

1. The `maximal` fixture says "itemised" 18 times, in a US document from a Maine studio; elsewhere the spelling is American.

## What was checked

- Two new documents: a dog walker's month in pounds with an opening balance explained by two invoices and entries out of order (`ordinary.md`), and 66 entries over a year with an opening credit, an undated entry and one after the statement date (`awkward.md`, six pages). The ordinary one was right in every figure.
- Example, blank and all eight fixtures, every page. The text of each PDF holds everything typed, apart from unsupported scripts, which warn.
- Running balance of the example by hand: 1,240; 0; -5,000; 12,534.10; 18,695.30; 6,161.20; 4,789.70; 8,482.20. Feb 23 plus 30 days is March 25, as the note says, so 4,789.70 is six days late on March 31.
- Ages by hand for `late`, `carried` and `held`: right. In `maximal` the ages add up to 1,263,494.14, the balance.
- INV-2026-016 is 36.5 h × 160 plus 5.5% = 6,161.20, which agrees with the example timesheet; CN-2026-002 agrees with the example credit note.
- The warnings name the right row and the advice works.
- A note of three pages runs on without covering the foot (`long.md`).
- Word through LibreOffice, and the editor form: sound.
- Shared fields agree with the invoice in key, type and bounds.
- `provenance.yaml` is true. `npm run check` passes; `npm run references` says `same`.
- No earlier review of this quill exists to compare with.

## For the page-design review

- None.
