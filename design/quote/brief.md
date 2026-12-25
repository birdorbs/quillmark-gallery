# Quote

## The document's job

A quote tells a client what a job would cost and lets them say yes. The person selling writes it; the client reads it, often beside two others, for four things: what they get, what it costs, until when the price holds, and how to accept. The list at the top answers the second and third, the offer and the table the first, and the signature stands under the last table.

## Convention

A quote has no governing standard. The page carries what a client expects of one: the word, a number, the date, an expiry, both parties, the priced lines, tax, a total, payment terms, what the price leaves out, and somewhere to sign. "Quote" covers a fixed price and an estimate alike; a writer who means an estimate says so in the offer.

## Fields

Shared with the invoice, key for key: `number`, `issued`, `reference`, `items`, `currency`, `discount_rate`, `tax_label`, `tax_rate`, `terms`, `paper`, `bill_to`, `from`. An accepted quote's `items` become the invoice's.

| Field | Type | Why |
| --- | --- | --- |
| `valid_for` | integer days, 0 to 365, default 30 | The page computes the last day, as the invoice computes its due date from its terms, so the date cannot disagree with the issue date. 0 prints none, the kit's habit for "leave at 0 for no line". |
| `project` | text | What the job is called. A quote sells one thing, and its name is the heading over the offer. |
| body | richtext | The offer in prose, above the prices, where a reader wants it. |
| `options` | rows, the shape of `items`, at most 12 | Extras the client may add. They are priced and never counted, so the total stays the price of the job as offered. Rates and quantities start at 0: an extra that lowers the price is a discount, which is a line item. A blank rate prints "On request", so an unpriced extra never reads as free. No discount applies to an extra, and the line over the table says so when there is one. With no line items for it to apply to, a discount warns at its field. |
| `deposit` | number, an amount, at most a thousand million | What is due on accepting. An amount and not a percentage, since it becomes the invoice's `amount_paid` unchanged. |
| `terms` | enum, default `net_30` | How long the client has to pay the invoices that follow. No due date prints, since nothing is due yet. |
| `conditions` | richtext, blocks | What the price rests on: exclusions and what changes it. Beside the total, because it qualifies the total. |

Left out on purpose: an expiry date to type (computed); a status (a quote is open until it is signed, and an accepted one is a signed copy); a name under "Accepted by" (the writer rarely knows who signs); ticked options that add themselves to the total (the tick is the client's, made on the page).

## What the plate computes

Each amount, the subtotal, discount, tax and total through the kit; each extra's amount; the last day the price holds; the balance after the deposit. A deposit larger than the total warns at the field and prints no negative balance. A percentage typed by mistake (30 for 30%) cannot be told from a small deposit, so the field's help and the printed amount are the guard. A line item with no price warns, since the client signs for the total, and so does `terms: other` with no days.

## Design

The kit's letterhead, table and foot, with one device of its own: **the page is made to be answered**. The offer sits under the project's name, set in the display face at 20 pt; the extras' heading is a 12 pt line of text, so the page has one title. The extras follow the total in a second table whose first column is a box to tick, with a line that says they are not in the total, what tax is still to come and whether a discount applies. The line to sign says what is being signed, "Accepted at $17,534.10 plus extras ticked", so it stands on a second page as well as on the first, and the contact beside it is for "Questions and signed copies". It starts on the totals' line, unless one of the two tables has a sum that widens its number columns and the other has not.

- The offer runs the full 6.5 in, the measure of a business letter, on the same edges as the table under it.
- The total stands last in the list at the top, 26 pt in the display face, and the same figure closes the table.
- The table, the total, the extras and the line to sign follow one another closely, and what room is left stands at the bottom.
- With no `options` the first table carries the foot; with them the second does, so the signature is always last.
- A quote may be options alone: the second table is headed "Options", there is no total, the line over the table names the currency, the deposit and the conditions follow the options, and the line to sign reads "Accepted by".
- An extra "On request" has no price to sign for. The offer says how it will be settled, as `options_only` does; the page promises nothing the writer did not.
- With no contact beside it, the signature keeps its place and width at the right.
- Capacity: the example fills its US Letter page. One more row, in either table, moves the extras and the signature to a second page together: while the extras need less than 6 in they are kept with the signature, so the boxes ticked are on the sheet that is signed. Longer lists break between rows, and so do options with no line items before them, which would leave page 1 empty. Rates from a million up can widen the number columns enough to part a table that only just fitted.
- A project name of 80 capital Ws with no space, or a run of 150 characters in the offer, prints past the margin.

The blank is a **document**: the word, today's date, the last day of thirty and the default terms.

## Fonts and scripts

The kit's Figtree covers the Latin of western, central and northern Europe; "Łukasz Żółć & Ærøskøbing Straße" sets whole. Tested in a name and an address: Greek prints in part: the engine falls back to Noto Sans Math, so it looks foreign beside Figtree and takes no semibold, and a word that begins with an accented letter (Άννα, Έλλη) draws empty boxes. Cyrillic and Japanese draw empty boxes throughout. The render warns of every empty box with `typst::missing_glyph`. English only for now, as for every quill but the calendar.

## What Word cannot hold

- `docx::font_weight_flattened`: medium weight becomes regular.
- The two rules of a signature meet in one line.
- Rows. The PDF never splits a row; through LibreOffice a long document can split one between its first line and its detail.
- The extras and the signature are not kept on one page: Word breaks where it likes.

Everything else, the letterhead, the table with its repeating header, the totals, the foot under them and the page count, is Word's own. Looked at through LibreOffice, not Word itself.

## Fields no click reaches

In the example, `discount_rate` (0 prints no line) and `paper` (it sets the page). A discount above 0 is reachable.

## Showcase

`showcase.md` is the example with its organisation's logo, which an example document cannot hold.

## Fixtures

`minimal`; `maximal` (35 rows, 12 extras, four pages); `a4` (GBP, no extras or conditions); `plain` (JPY, no expiry, a reduction, no offer); `options_only` (no line items, a deposit, an extra priced on request, and a discount with nothing to apply to, which warns on purpose); `unbroken` (long tokens, `terms: other` with no days and a deposit above the total, which both warn on purpose).
