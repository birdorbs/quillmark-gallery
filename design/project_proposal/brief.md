# Project proposal

## The document's job

A proposal asks a client to say yes to a piece of work at a price. Its writer is a freelancer, a studio or a consultancy, or code and models working for one. Its reader is comparing it with others, or showing it to someone who was not in the meeting. That reader has three questions before any other: what does it cost, when is it done, and what do we get. The first page answers all three in one box, the pages after it make the case, and the last page is where the client accepts by signing. It sells, so it speaks to the client as "you".

## Convention

No standard governs it. The parts are those that proposals have in common: the problem, the approach, deliverables, a schedule, the people, the price, options, terms with an end date, and lines to sign. The plate writes and numbers the headings, so nobody forgets a part and a signature can point at "Section 7".

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `title`, `subtitle`, `summary` | the report's | `summary` is titled "The offer in brief" and stops at 1,200 characters. The box beside it already carries the figures. |
| `problem` | richtext blocks | A field and not part of the body, since it has a fixed place before the approach, and a writer who is asked for it writes it. A quotation from the client is ordinary Markdown. |
| body | Markdown | The approach, the one part whose shape is the writer's own. |
| `deliverables` | rows of `name`, `detail`, `due` | The names are repeated in the box on the first page. |
| `schedule` | rows of `stage`, `starts`, `ends` | The plate draws the bars and takes the first and last day for the box. One date alone is an event and prints as a diamond. |
| `team` | rows of `name`, `role`, `detail` | `detail` asks what the person does for this client, which is what a reader wants from a biography. |
| `items` | the gallery's line items | `rate` is `number?` here. In a price, "nobody has filled this in" and "free" must not look alike: a blank prints "Not yet priced", warns, and takes the total off the first page and out of the signing sentence; a written 0 prints "Included". |
| `options` | rows of the same shape, `quote`'s field and cap | Apart from `items`, so nothing optional can be counted in the price by a slip. No amount is negative. A blank rate prints "On request" with no box, so nobody ticks an amount the page does not know. A proposal may have options and no price of its own. |
| `currency`, `tax_label`, `tax_rate` | the invoice's | |
| `price_note` | richtext lines | What the price covers. With a tax rate of 0 the plate warns until it is filled, since nothing else says whether tax is in the price. |
| `conditions` | richtext blocks | `quote`'s field, titled "Terms" as on the page. `terms` is an enum of payment terms in every billing quill, so the key is not used here. |
| `issued`, `valid_until` | date | `issued` is the kit's, `today` included. A client signs for the proposal of that day, so the help says to write the day itself once it is sent. Both print again in the sentence above the signatures. |
| `number`, `version`, `marking`, `authors`, `cover_page`, `table_of_contents`, `paper` | the report's | `authors` is titled "Prepared by": whom to ask. |
| `to`, `from` | objects of `name`, `address`, `signer`, `signer_title`, with `phone` and `tax_id` in `from` | The gallery's names for the two sides, in the shape the kit's `signatures` takes. The kit's other quills print a client as `prepared_for`, a line of text, but two parties who sign need an address and a signer each. |

Where this quill and its neighbours differ:

- **`quote`.** `items`, `options`, `currency`, `tax_label`, `tax_rate`, `issued`, `number`, `conditions` and the shared keys of `from` carry over as they are; `items.rate` alone is wider here, as `number?` holds every `number`. `valid_until` is the date a tender or a client names, where a quote counts days in `valid_for`. A quote's client is `bill_to`, whom the invoice follows; here it is `to`, the kit's receiver, who signs.
- **`statement_of_work`** takes its two parties from `services_agreement`, whose words a contract uses. `to.name` becomes `customer.company`, `to.address` `customer.notice_address`, `to.signer` `customer.name` and `to.signer_title` `customer.title`; `from` goes to `provider` in the same way. The first and last day of `schedule` become `sow_term`, `deliverables.name` and `.due` keep their keys, and `conditions` divides into `invoicing`, `payment_days` and `change_control`.

Left out, with the reason:

- **A `chosen` switch on an option.** The writer makes the offer and the client makes the choice, on paper, with a pen. Once it is known, the row moves to `items`.
- **A payment schedule with amounts.** That is the statement of work's, which checks it against the fee. Here the terms say it in a sentence.
- **`status`.** A proposal in the client's hands has none. A draft says so in `marking`.
- **A logo.** The kit is typographic.

## What the plate computes

Each amount, the total, the tax, the price of each option with its tax, the total of the options, the price with every option, the first and last day of the work and its length to the nearest week, the bars and their calendar, the section numbers, and the sentence the client signs under. Amounts drop their decimal places only where every amount in the document is whole.

**A price with a line missing is not a price.** The first page then reads "Not yet complete" over the sum so far, the table totals "the priced lines", nothing compares the options with it, and the signing sentence names no amount and says why.

**One tax basis.** With a tax rate the headline, the last column of the options and the signing sentence are all with tax, and each option carries its own tax, rounded, so that the ticked ones add up with the price to the cent.

The currency's code prints beside the headline, in the last row of both tables and in the signing sentence, since the last page is the one that gets filed.

It warns when a line has no price, when the price comes to less than nothing, when nothing says how tax stands, when a stage has no date beside others that do, when a stage ends before it starts, when the work starts before the offer closes, when a deliverable is due after the last stage, and when the offer closes before it is made.

## Design

**The offer is one box.** Price, dates and deliverables stand together under a heavy rule on the first page, on a pale tint, with the price the largest figure in the document. The tint stands out past the text on both sides, so that the words in it keep the page's left edge. The first page is read in one order: the title at up to 40 pt, the offer, the brief in lead type, and last, at the foot, who it is for and from. The plate draws that opening itself, since the kit's `title-block` puts the parties above whatever follows it. The accent is a mulberry that the kit's other quills do not use and that no status colour resembles; it marks the price, the bars and the section numbers. It prints as a dark grey on a laser printer, and the tint all but vanishes.

The price has a line to itself, at the largest of five sizes that holds it, and the dates and deliverables stand under it in the two halves of the page, which the parties below keep to. The first page names up to ten deliverables; of more it names nine and says how many follow in their section. A brief of more than 420 characters is set as body text. The margins are an inch at the head and foot, narrower than the kit's, so that a proposal of one line item still takes one page with its lines to sign.

The calendar over the bars has a fixed width. It names the months while they fit, then every second, third or sixth, then the years, each with a tick on its first day; a last month too short for its name keeps the tick alone. January carries the year in place of the month, and where the last year has only begun the calendar runs on past the work to leave its name room. A schedule within one year carries the year in the heading of its dates. The options have a section of their own with a box to tick on each line, never a second column beside the price.

With `cover_page` the title and the two parties take the cover, and the box opens the second page.

The blank is a **document**: the word "Proposal" and today's date. The lines to sign print once the client has a name or a signer. If the sender is blank, only the client's do.

## The example

The proposal of December 11, 2026 that follows the kit's report: six more transfer points for $115,880. It closes on December 18, the day the consoles have to be ordered for March 14, as the status report of the same day has it. The one date on the first page is therefore the one the promise rests on.

## Fixtures

| Fixture | Shows |
| --- | --- |
| `minimal` | One line item, its note and two names, on one page |
| `maximal` | Every field near its bound: 40 items, 12 options, 20 deliverables, 16 stages over two years, a price of nine figures |
| `a4` | The example on A4 |
| `cover`, `cover-a4` | The cover on each paper, one with the contents |
| `tax` | Tax, a discount, a line at no charge, fractions of a unit, a schedule over three calendar years, options with tax, one free and one on request |
| `unpriced` | One line without a price: no total anywhere, and the page says so. It warns on every run of the gate, which is what it shows |
| `options` | Options and no price of its own, a team without details, Australian dollars |

## Known limits

- The page's own words are English, with `$1,234.50` figures and the kit's dates, American on US Letter and day first on A4. Another language needs a copy of the quill.
- The lines to sign keep to one page with their sentence, so a document that fills its last page puts them alone on the next.
- A price above about a million billion runs past the edge of its box.

## What Word cannot hold

Checked through LibreOffice. The example keeps its four pages, the box, the bars and the signature lines. Semibold becomes bold. In LibreOffice the tables of prices run a point or two wider than the text and the team's a little narrower, as their columns are measured in the page's own type.

## Fields no click reaches

`cover_page`, `table_of_contents` and `paper` switch the layout and print nothing. `tax_label` and `tax_rate` print nothing in the example, whose rate is 0; in `tax` a click reaches both.
