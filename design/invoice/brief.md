# Invoice

## The document's job

An invoice asks a client to pay for work done or goods sold. A freelancer or a small business fills it in; the client's accounts-payable desk reads it, usually looking for five things in this order: who is asking, how much, by when, what for, and how to pay. The page answers the first three in the cream band at the top, the fourth in the table, and the fifth in the foot.

## Convention

There is no governing standard for a general invoice in the United States, so the quill follows what tax authorities and accounts desks commonly expect of one: the word "Invoice", a unique number, the issue date, the seller's and buyer's names and addresses, a description of each item with quantity and unit price, the tax rate and amount, the total, the payment terms and the payment details. The seller's tax registration prints under the seller's address, where a reader looks for it. Jurisdictions with a prescribed invoice (EU VAT, the Swiss QR-bill) have their own quills in the billing kit.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `number` | text | The invoice's own number. |
| `issued` | date, default `today` | The due date counts from it. |
| `terms` | enum, default `net_30` | A closed set of the terms in real use. The plate computes the due date, so there is no `due` field to disagree with it. |
| `reference` | text | The buyer's PO number or reference. Many accounts desks reject an invoice without it. Typed with its own label ("PO HL-2291") so it serves a contract or job number equally. |
| `items` | rows of `description`, `detail`, `quantity`, `rate` | The gallery's shared line-item shape. `description` is `text`, not `richtext`: a product name holding `*` or `_` must print as typed, and the same rows move unchanged to the other billing quills. `quantity` defaults to 1. Rates may be negative, which covers a fixed discount or a credit line without another field. Capped at 40 rows, about three pages. |
| `currency` | enum of 19 ISO 4217 codes, default `USD` | The kit holds each currency's symbol and decimal places (JPY has none). A symbol shared by several currencies prints bare, and the code prints once beside the amount due. |
| `discount_rate` | number 0–100 | A percentage off the subtotal before tax. A fixed amount is a negative line item. |
| `tax_label`, `tax_rate` | text, number 0–100 | One tax on the discounted subtotal, called what it is called locally. Per-line tax belongs to `eu_invoice`. |
| `amount_paid` | number ≥ 0 | A deposit or part payment, taken off the total. |
| `status` | enum `draft`, `sent`, `paid`; `paid` carries `paid_on` | Drives the stamp. `paid` zeroes the balance without the writer retyping the total. Default `sent`, so a document made by code that never mentions status prints clean. |
| `payment_details` | richtext, lines | How to pay. Free lines, since bank details differ by country. |
| `paper` | enum `us_letter`, `a4` | Declared last among the ungrouped fields; the engine warns (`quill::field_after_object`) when an ungrouped field follows a group, so it cannot be the very last key. |
| `bill_to` | object: `name`, `attention`, `address` | The client. |
| `from` | object: `name`, `logo`, `address`, `email`, `phone`, `website`, `tax_id` | The seller, the shared party shape. `logo` is an `image` that replaces the monogram drawn from the name's initials. |
| body | richtext | A note to the client, beside the totals. |

`bill_to` is declared before `from` because it changes with every invoice and `from` does not.

Left out on purpose: a stored due date, subtotal or total (computed); per-line tax and a second tax; shipping (a line item); a ship-to address (`packing_slip`); late-fee wording (the note); a number style choice (the continental and Swiss styles belong to `eu_invoice` and `swiss_qr_invoice`).

## What the plate computes

Each line's amount (quantity × rate, rounded to the currency's minor unit), the subtotal, the discount, the tax on the discounted subtotal, the total, the balance, and the due date from `issued` and `terms`. Rounding is half away from zero at each step, so the column adds up as printed. The totals block prints only the rows that say something: a subtotal only when a discount or a tax follows it, a balance only when something has been paid.

## Design

Kept from the playground invoice this quill grew from: Instrument Serif for the sender, the word and the figures that matter, Figtree for everything else; one evergreen accent; a cream band across the head of the first page; tracked small-cap labels; hairlines. All of it now lives in the billing kit.

Refined:

- The sender's address sits directly under the name on one left edge, with the tax ID as its last line, in place of a detached block.
- The band carries two rows of facts beside the client's address (issued and reference, due and terms), so adding the reference did not make it taller. The terms printed twice on the playground page; the foot now carries only payment details and contact.
- Vertical space is a multiple of 6 pt throughout, and the totals block is as wide as the table's three number columns.
- Figures are tabular in the table and the totals and proportional in running text.
- The label colour was darkened to clear 4.5:1 on the cream.
- A long invoice gets a header from page two (the sender in the serif, the invoice number, a hairline), the table repeats its headings, no row splits, and the footer counts pages only when there is more than one.
- The last row, the totals, the note and the foot always share a page, so no page holds a total or a foot alone.
- The stamp sits in the flow under the totals, so it can never land on the foot.
- Number columns grow when a cell is wider than the column, the amount due shrinks to its cell, and a long sender name wraps without touching the address.

The blank is a **document**: with nothing typed, the page prints the word "Invoice" and the two facts its defaults determine (issued, due and terms), and no table, total or foot.

## Fonts and scripts

Figtree and Instrument Serif cover Latin. A name in another script draws the engine's `typst::missing_glyph` warning. Currencies whose symbol either face lacks (INR, CHF, the kronor, PLN) print their code or letters.

## What Word cannot hold

- `docx::spacing_dropped`: the foot is pushed to the bottom of the page with `v(1fr)`; in Word it follows the totals.
- `docx::rasterized`: the tilted stamp is carried as a picture (paid and draft invoices only).
- Semibold and medium weights become Word's bold and regular.

Everything else, including the band, the table with its repeating header and the page count, is Word's own.

## Fields no click reaches

In the example, `discount_rate` (0 prints no discount line), `status` (`sent` prints no stamp) and `paper` (it sets the page) print nothing to click. Each is reachable in a document where it prints: the discount line, the stamp.

## Check notes

`npm run check -- invoice` prints the Word note and the regions note above and nothing else.
