# project_proposal, round 1

**Verdict: not ready.** The first page is very good: price, dates, deadline and deliverables in one box, found in seconds, plainly of the report family. The arithmetic of a fully priced proposal is right (example 51,000 + 26,880 + 9,200 + 28,800 = 115,880, options 21,900, together 137,780; `tax` 69,448.25 at 19% = 13,195.17, total 82,643.42). It fails the finance reader as soon as the pricing is incomplete or taxed: an unpriced line vanishes silently into a confident headline price that the client then signs for, unpriced tables total "$0", and the acceptance sentence adds before-tax options to a with-tax price. The schedule header can also overprint. `npm run check` passes with one note (fields no click reaches), which the brief explains.

Line numbers are in `quills/project_proposal/0.1.0/`.

## Must fix (4)

1. **A missing price is hidden from the client, who signs for the partial total.** `plate.typ` 24, 32, 86, 264. With Design at 5,000 and Build unpriced (`h-missing`), page 1 prints "$5,000" as the price, the table prints a dash and "Total price $5,000", and Acceptance says "at a price of **$5,000**". Only the form warns; a PDF made by code carries nothing. `statement_of_work` prints a mismatch in red; the sibling that is signed first should be as honest. Suggest: while any item has no rate, print "Not yet priced" in the row, call the total "Total of the priced lines", say "1 line not yet priced" under the headline figure, and leave the amount out of the acceptance sentence.
2. **A table with no prices totals $0.** `plate.typ` 223-243. `h-allmissing` prints two dashes and "Total price $0"; `h-missing` prints two unpriced options and "All options $0". That reads as free, which is the confusion `rate: number?` exists to prevent. Drop the foot when nothing is priced, and apply finding 1 to a partly priced options table.
3. **With tax, the price being signed is ambiguous.** `plate.typ` 264. `h-taxopt` says "at a price of £1,940.99 plus each option ticked in Section 4". The £1,940.99 includes VAT; the ticked line reads £300.00 without it. The client may think they owe £2,240.99 when it is £2,300.99. No with-tax figure exists for a single option, only for all of them. The `tax` fixture escapes notice because it has one option. Suggest "plus each option ticked in Section 4, with VAT 20% added", and head the options column "Amount before tax" when a rate is set.
4. **The month labels overprint each other and leave the page's text block.** `plate.typ` 190-213, `h-huge` page 2. An unbreakable stage name (a long German compound) squeezes the 1.35fr calendar to about 0.2 in. The labels are zero-width boxes, so five of them print on top of one another past the right margin. The share test at line 204 looks at the fraction of the span, never at the width. Give the calendar a fixed or minimum width and let the stage wrap or hyphenate; keep a label only where it fits the measured width.

## Should fix (10)

1. **The calendar gives no year.** `plate.typ` 204. `tax` reads "Nov Feb May Aug Nov" over 2026 to 2028, and `maximal` "Jan May Sep Jan May". Add the year on the first label and at each January or change of year ("Jan 2028"), and tick the month starts faintly. `maximal`'s last label, "May", also overhangs the right rule slightly.
2. **The example hides its real deadline.** `Quill.yaml` 273. Page 1 says "Accept by January 8", but the terms on page 4 say March 14 holds only if the client releases a $26,880 order by December 18, one week after issue. A client deciding from page 1 loses the promised date, and no line on the page lets them release that order. For an exemplar whose claim is "price, date and what they get without hunting", this is the wrong story. Move `valid_until` or remove the earlier decision, and keep the cast consistent.
3. **Nothing says whether tax is in the price when `tax_rate` is 0.** The `rate` help says "before tax", but `minimal` prints a bare "$4,200". A finance reader needs to know. Where the rate is 0 and `price_note` is blank, warn, or have the `price_note` help ask for it directly.
4. **"Weeks" rounds up.** `plate.typ` 82-85. January 4 to 18, 15 days, prints "3 weeks" (`h-taxopt`). Round to the nearest week, or say "about 2 weeks", or print days up to a month.
5. **Options without items leave the document incoherent.** `h-optonly` prints "None of these is in the price" when there is no price, prints no currency code anywhere although it is AUD shown as "$", and Acceptance does not mention the ticked options at all, so the client's choice is not in what they sign. `quote` allows options alone; support it here too: the code in the options heading, and "accepts ... and each option ticked in Section 3".
6. **The currency code appears only on the first page.** The price table, options and signing sentence print "$" for CAD, AUD, SGD and others. Put the code in the total row or the acceptance sentence, since that is the page that gets filed.
7. **Shared vocabulary with `quote` has drifted.** Both are priced offers with options and a tick box, yet `valid_until` is a date here and `valid_for` a number of days there; `price_note` against `conditions`; `terms` is richtext here and an enum there; `to` against `bill_to`; an unpriced option prints a dash and warns here, but "On request" there; an option may have a negative quantity or rate here and may not there. Different types under the one key `terms` is the worst: data moved from a quote breaks. Align what can move; record a reason in the brief for the rest. "On request" for an unpriced option is better on its merits. A negative option should be refused with `min: 0`.
8. **Proposal data does not move into the `statement_of_work`.** `to.name`/`signer`/`signer_title`/`address` become `customer.company`/`name`/`title`/`notice_address`. The brief for the second quill says it follows this one; `name` even changes meaning, from the company to the signer. State the mapping in both briefs at least.
9. **`issued` defaults to `today`, and the signature refers to it.** `Quill.yaml` 278, `plate.typ` 264. Rendered again next week, "this proposal of ..." names another day. The `statement_of_work` brief rejects `today` for this reason. The kit's convention may win, but the help should then say to write the day itself once it is sent.
10. **A team without details prints as a stub.** `plate.typ` 217-221. `h-optonly` shows a table as wide as "Ann Lee" under a full-width heading. Give the first column `1fr` when there is no second.

## Polish (6)

1. No warning when a stage starts before the offer closes or before it was issued, or when a deliverable is due after the last stage. The box then promises dates that contradict the table.
2. A free pilot reads "$0" in the largest type, with "Included" in the row above it (`h-zero`). "No charge" would be warmer and clearer.
3. "MwSt. 19%" and "VAT 20%" repeat well, but the page never gives the sender's `tax_id`, which `quote` carries. With a tax line, a client's finance team looks for it.
4. The example's page 2 and page 3 each end about a sixth short because tables are kept whole, and `cover` ends with the signatures alone on page 6. Acceptable, but the acceptance page would read better if the price total or terms came with it.
5. The brief's "a pale tint" and mulberry bars are well judged; the only weak note on page 1 is that "In brief" repeats the title, subtitle and box in the example. Let the sample sentence say what riders get.
6. In Word the price and options tables run a little wider than the text and the team table narrower (LibreOffice). Record it in the brief; it now says only that semibold changes.

## Form

Order, labels and tables read well. Two things a stranger will trip on: the client and sender are collapsed chips at the very end, though they are the first thing a writer knows; and the Approach is an unlabelled block under them. Both follow from the engine's order, so note them as feedback if not already done.

## Provenance

Complete and true as far as I can see: original, both kits listed, fonts in the kit with licence texts, fictional names and `.example` addresses.

## Renders looked at

Example (4 pages, 110 and 200 ppi), blank, `minimal`, `maximal` (20, as reduced contact sheets), `a4` (4), `cover` (6), `cover-a4` (5), `tax` (2); my own `h-missing`, `h-allmissing`, `h-optonly`, `h-taxopt`, `h-zero`, `h-huge` (sources in `/home/user/scratch/project_proposal/critic/src/`); Word through LibreOffice (4); `form-full.png`.
