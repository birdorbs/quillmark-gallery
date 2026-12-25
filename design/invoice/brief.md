# Invoice

## The document's job

An invoice asks a client to pay for work done or goods sold. A freelancer or a small business fills it in; the client's accounts-payable desk reads it, usually looking for five things in this order: who is asking, how much, by when, what for, and how to pay. The letterhead and the list under it answer the first three, the table the fourth, and the lines under the totals the fifth.

## Convention

There is no governing standard for a general invoice in the United States, so the quill follows what tax authorities and accounts desks commonly expect of one: the word "Invoice", a unique number, the issue date, the seller's and buyer's names and addresses, a description of each item with quantity and unit price, the tax rate and amount, the total, the payment terms and the payment details. The seller's tax registration prints under the seller's address, where a reader looks for it. A VAT invoice asks for a few things more, set out in [Article 226 of Directive 2006/112/EC](https://eur-lex.europa.eu/eli/dir/2006/112/oj): the date of supply, the customer's VAT number for some sales, the taxable amount and the tax for each rate, and the reason where no VAT is charged. Each is an optional field here, so one invoice serves both and a plain one looks no different. The seller has to know which apply: the page checks nothing against tax law.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `number` | text | The invoice's own number. |
| `issued` | date, default `today` | The due date counts from it. |
| `terms` | enum, default `net_30`; `other` carries `days` | The terms in real use as a closed set (on receipt, net 7, 10, 14, 15, 30, 45, 60, 90), and `other` with a count of days for the rest (net 21). The plate computes the due date, so there is no `due` field to disagree with it. End-of-month terms and a fixed agreed date are left out: the first needs a calendar rule a count of days cannot say, and the second is a stored due date. |
| `reference` | text | The buyer's PO number or reference. Many accounts desks reject an invoice without it. Typed with its own label ("PO BP-2291") so it serves a contract or job number equally. |
| `items` | rows of `description`, `detail`, `quantity`, `rate`, `tax_rate` | The gallery's shared line-item shape. `description` is `text`, not `richtext`: a product name holding `*` or `_` must print as typed, and the same rows move unchanged to the other billing quills. `quantity` defaults to 1. Rates may be negative, which covers a fixed discount or a credit line without another field. `quantity` and `rate` are bounded at a thousand million either way, so a pasted long number is refused at the field instead of printing nonsense. No cap on rows: the table runs on to as many pages as it needs. |
| `currency` | enum of 19 ISO 4217 codes, default `USD` | The kit holds each currency's symbol and decimal places (JPY has none). A symbol shared by several currencies prints bare, and the code prints once beside the amount due. |
| `discount_rate` | number 0–100 | A percentage off the subtotal before tax. A fixed amount is a negative line item. |
| `tax_label`, `tax_rate` | text, number 0–100 | One tax on the discounted subtotal, called what it is called locally. |
| `tax_rate` in a row | number? 0–100 | A rate for that line alone. Blank takes the invoice's rate, so a document made without it computes as it always did, and a written 0 is a line with no tax. |
| `amount_paid` | number ≥ 0 | A deposit or part payment, taken off the total. Bounded at a thousand million, as a rate is. |
| `status` | enum `draft`, `sent`, `paid`; `paid` carries `paid_on` | Prints the word under the invoice's number. A paid invoice with its day is the client's record of payment, so the gallery has no separate receipt. `paid` zeroes the balance without the writer retyping the total. Default `sent`, so a document made by code that never mentions status prints clean. |
| `payment_details` | richtext, lines | How to pay. Free lines, since bank details differ by country. |
| `paper` | enum `us_letter`, `a4` | Declared last among the ungrouped fields; the engine warns (`quill::field_after_object`) when an ungrouped field follows a group, so it cannot be the very last key. |
| `bill_to` | object: `name`, `attention`, `address`, `tax_id` | The client. `tax_id` is typed with its own label, as the seller's is, and prints under the address. |
| `from` | object: `name`, `logo`, `address`, `email`, `phone`, `website`, `tax_id` | The seller, the shared party shape. `logo` is an `image` that stands beside the name. |
| `tax_details` | object: `supplied`, `note` | What only some tax rules ask for, in a group of its own at the end of the form, where most writers leave it closed. `supplied` is the day the supply was made; `note` is the reason a sale carries no tax or a reduced one, in the writer's words. |
| body | richtext | A note to the client, beside the totals. |

`bill_to` is declared before `from` because it changes with every invoice and `from` does not. It still sits below `paper` in the form, collapsed, because of the field-after-object rule above. Wrapping the first fields in a group would let it rise, and would turn `number` into `details.number` in every stored document and break the vocabulary the kit's quills share, so the order stays and the engine has the feedback entry. The body editor carries no label in the form: `body` takes no `title` (feedback filed).

Left out on purpose: a stored due date, subtotal or total (computed); a second tax on the same line; shipping (a line item); a ship-to address (the purchase order's); late-fee wording (the note); a number style and a language choice; a payment code and a payment slip, which follow one country's banking standard (the SEPA code, the Swiss QR-bill); warnings of what a tax law requires, which differs by country and by sale.

## What the plate computes

Each line's amount (quantity × rate, rounded to the currency's minor unit), the subtotal, the discount, the tax on the discounted subtotal, the total, the balance, and the due date from `issued` and `terms`. Where the lines come to more than one tax rate, the discount comes off each rate's lines and the tax is worked out once on each rate's sum. All of it is the kit's (`line-amounts`, `sums`, `sums-by-rate`, `due-date`), so every billing quill computes alike. Rounding is half away from zero at each step, so the column adds up as printed. The totals block prints only the rows that say something: a subtotal only when a discount or a tax follows it, a balance only when something has been paid.

A rate and a quantity print to as many decimal places as they have, up to six, so the factors a reader multiplies are the factors the page multiplied. A balance below zero, from credits or an overpayment, is labelled "Credit balance" and printed without its sign, in the list at the top and in the totals, and no due date prints, since nothing is owed. "Paid in full" prints only under a balance of exactly zero. A paid invoice whose deposit exceeds its total says "Paid" over the credit balance: the word is the writer's own answer to `status`, and hiding it would lose that answer.

## Design

An invoice from an engineer or a lawyer is a letter with a table in it: a letterhead, whom it is for, a short list of facts ending in the amount, the work, the sums, how to pay. The page is that, near-black, and lives in the billing kit. The example's sender is a design studio, so the page is also a piece of its work: the character comes from the studio's own cream and green, used once each, and from the grid. All the type is one family at ordinary sizes.

What it takes from real ones: an [engineering firm's sample invoice](https://www.epa.gov/system/files/documents/2026-05/anytown-engineering-invoice-watermarked-1.pdf) published by the EPA puts date, project, number and the invoice total in one list at the head, opposite the client; Stripe's invoices ([docs.stripe.com](https://docs.stripe.com/invoicing/customize)) carry a small logo, up to four label-and-value facts in the head, and the memo and legal lines after the sums; a [guide to a law firm's bill](https://www.mycase.com/blog/law-firm-financial-management/sample-billing-statement/) runs firm and client, date, itemised work, sums, due date, ways to pay. All were read as text, not seen as pages. Seen as pages: designers' own invoices, among them [Matias Gallipoli's](https://www.canva.com/learn/invoice-design-with-samples/), whose head stands on a pale tint with the total in it and whose work stands on white. That division is this page's.

The grid. Margins are 1 in at both sides. Letterhead, table and rules run the full 6.5 in. One line stands 2.75 in from the right margin, the width of the three number columns: the facts, the totals and the foot's second cell start on it, and every amount ends on the right margin.

- The letterhead, the client and the facts stand on a band of the studio's cream that runs to the paper's edges, so who, how much and by when read as one part. The work and the sums stand on white.
- The letterhead holds the logo at 36 pt, the sender in 13 pt semibold and the address in 9 pt; opposite, on the facts' line, "Invoice" in 20 pt semibold and evergreen, over the number. Space closes it, with no rule. Without a logo the name stands on the margin.
- The facts are a list, label left and value right: date, reference, terms, due date, and last the amount due with its currency, 15 pt semibold under a hairline. It is the largest figure on the page, and smaller than the document's word.
- Status is a word under the invoice's number, "Paid Mar 2, 2026" or "Draft". Beside an address of two lines it takes no height. It and the document's word are the only evergreen on the page.
- The balance due closes the totals under the strong rule, and the total it comes from stands above it under a hairline. Where nothing has been paid, or nothing is left, the total takes that place.
- Tax details change the page only where they are filled. The supply date joins the facts under the invoice date. Lines at unlike rates add a narrow column with each line's rate, under the tax's own name, and between the subtotal and the total a small table of each rate with its taxable amount and its tax. Lines that all come to one rate print as a plain invoice, wherever the rate was typed. The tax note stands over the client's note, under the tax's name.
- Payment details and contacts follow the totals, 24 pt under them, so a client who has read the balance reads next where to send it. What room is left stands at the bottom of the page. Only the one-line running foot is pinned.
- Quantities align on the decimal mark, so 6 stands over the 4 of 14.5 and not over its .5.
- Two text sizes, 9 (labels, headings of the table, second lines, the running foot) and 10 (text), and three semibold sizes, 13, 15 and 20, each named in the kit. Labels are in sentence case.
- Capacity: with the example's furniture (address, tax ID, attention line, reference, note, tax, deposit, three payment lines) one US Letter page holds ten rows with detail lines; `fixtures/full-page.md` is that page. Marking such a full invoice paid can add a row to its totals and move them to a second page.
- A logo wider than twice its height is a wordmark, which already says the name, so the name is not printed beside it; it still prints in the footer, the running head and the PDF's title.
- A heading typed in the note prints as a semibold line of text. Only the word "Invoice" is drawn as a title.
- Figures are tabular in the table and the totals and proportional in running text.
- A long invoice gets a header from page two (the sender, the invoice number, a hairline), the table repeats its headings, no row splits, and the footer counts pages only when there is more than one. The sender and the running title in the header and footer are held to one line and scaled down when long.
- A reference, an item or a link with no space in it, longer than its column, breaks across lines. The break adds no character, so a number copied from the PDF is the number typed.
- The last row, the totals, the note and the foot always share a page, so no page holds a total or a foot alone.
- Number columns grow when a cell is wider than the column, the totals and the foot follow them, the amount due shrinks to its cell, and a long sender name wraps without touching the address.

The blank is a **document**: with nothing typed, the page prints the word "Invoice" and the facts its defaults determine (date, terms and due date) in their place on the right, and no table, total or foot. The kit's `particular` prints no label over a blank value, a claimed one included, so "Due date" and "Terms" go while `terms` is `other` with no `days`, which warns at `terms.days`, and the rule holds without a guard in the plate.

Print. The band is a tint of about 5 per cent, and the greys are 5:1 or better on it and on white, so an office laser loses the tint and nothing else.

## Fonts and scripts

Figtree covers the Latin of western, central and northern Europe. Greek prints in part: the engine falls back to Noto Sans Math, so it looks foreign beside Figtree and takes no semibold, and a word that begins with an accented letter (Άννα, Έλλη) draws empty boxes. Cyrillic and CJK draw empty boxes throughout. The render warns of every empty box with `typst::missing_glyph`, and of nothing for the Greek that prints. INR prints its code; CHF has no symbol and prints its code; the kronor and the złoty print their code before the number in the English style (`SEK 1,234.50`), where `kr` and `zł` are only ever written after it.

## What Word cannot hold

- `docx::font_weight_flattened`: medium weight becomes regular.
- Rows. The PDF never splits a row across pages. A reviewer saw LibreOffice split two rows of `maximal.docx` between a description and its detail line; the fixer's LibreOffice render of the same fixture kept every row whole. Word proper has not been tried, so a long invoice bound for Word should be looked at there.

Everything else, the foot under the totals included, is Word's own.

## Fields no click reaches

In the example, `discount_rate` (0 prints no discount line), `status` (`sent` prints no word), `tax_details` (blank) and `paper` (it sets the page) print nothing to click. Each is reachable in a document where it prints: the discount line, the status.

## Showcase

`showcase.md` is the example with its organisation's logo, which an example document cannot hold.

## Fixtures

`minimal`, `maximal` (35 rows over three pages, paid), `paid`, `draft` (JPY, a discount), `a4` (GBP), `logo` (a square mark), `wordmark` (a wide logo, `terms: other`, a heading in the note), `credit` (a net credit in SEK), `tax-details` (EUR, two rates, a supply date, both tax numbers and a note), `reverse-charge` (no tax, and the note that says why), `tax-long` (five rates in SEK with a discount, paid, a long name for the tax and a long note), `full-page` (ten detailed rows on one Letter page), `unbroken` (long tokens in the reference and the items, and `terms: other` with no days yet, which warns on purpose).

## Check notes

`npm run check -- invoice` prints the Word notes, the regions note above and the warning `unbroken` draws on purpose, and nothing else.
