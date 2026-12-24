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
| `items` | the gallery's line items | `rate` is `number?` here. In a price, "nobody has filled this in" and "free" must not look alike: a blank prints a dash and warns, and a written 0 prints "Included". |
| `options` | rows of the same shape | Apart from `items`, so nothing optional can be counted in the price by a slip. |
| `currency`, `tax_label`, `tax_rate` | the invoice's | |
| `price_note`, `terms` | richtext | |
| `issued`, `valid_until` | date | `issued` is the kit's. Both print again in the sentence above the signatures. |
| `number`, `version`, `marking`, `authors`, `cover_page`, `table_of_contents`, `paper` | the report's | `authors` is titled "Prepared by": whom to ask. |
| `to`, `from` | objects of `name`, `address`, `signer`, `signer_title`, with `phone` in `from` | The gallery's names for the two sides, in the shape the kit's `signatures` takes. The kit's other quills print a client as `prepared_for`, a line of text, but two parties who sign need an address and a signer each. |

Left out, with the reason:

- **A `chosen` switch on an option.** The writer makes the offer and the client makes the choice, on paper, with a pen. Once it is known, the row moves to `items`.
- **A payment schedule with amounts.** That is the statement of work's, which checks it against the fee. Here the terms say it in a sentence.
- **`status`.** A proposal in the client's hands has none. A draft says so in `marking`.
- **A logo.** The kit is typographic.

## What the plate computes

Each amount, the total, the tax, the total of the options, the price with every option, the first and last day of the work and its length in weeks, the bars and their calendar, the section numbers, and the sentence the client signs under. Amounts drop their decimal places only where every amount in the document is whole.

It warns when a line has no price, when a stage ends before it starts, and when the offer closes before it is made.

## Design

**The offer is one box.** Price, dates and deliverables stand together under a heavy rule on the first page, on a pale tint, with the price the largest figure in the document. The accent is a mulberry that the kit's other quills do not use and that no status colour resembles; it marks the price, the bars and the section numbers. It prints as a dark grey on a laser printer, and the tint all but vanishes.

A price of many digits takes a line of its own above the dates. The options have a section of their own with a box to tick on each line, never a second column beside the price.

With `cover_page` the title and the two parties take the cover, and the box opens the second page.

The blank is a **document**: the word "Proposal" and today's date. The lines to sign print once the client has a name or a signer. If the sender is blank, only the client's do.

## The example

The proposal of December 11, 2026 that follows the kit's report: six more transfer points for $115,880. Its dates and people agree with the status report of the same day.

## Fixtures

| Fixture | Shows |
| --- | --- |
| `minimal` | One line item, two names and two sentences, on one page |
| `maximal` | Every field near its bound: 40 items, 20 options, 20 deliverables, 16 stages over two years, a price of nine figures |
| `a4` | The example on A4 |
| `cover`, `cover-a4` | The cover on each paper, one with the contents |
| `tax` | Tax, a discount, a line at no charge, fractions of a unit, a schedule over three calendar years, no sender |

## Known limits

- The page's own words are English, with American dates and `$1,234.50` figures. Another language needs a copy of the quill.
- A price above about a million billion runs past the edge of its box.

## What Word cannot hold

Checked through LibreOffice. The example keeps its four pages, the box, the bars and the signature lines. Semibold becomes bold.

## Fields no click reaches

`cover_page`, `table_of_contents` and `paper` switch the layout and print nothing. `tax_label` and `tax_rate` print nothing in the example, whose rate is 0; in `tax` a click reaches both.
