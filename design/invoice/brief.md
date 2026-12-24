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
| `terms` | enum, default `net_30`; `other` carries `days` | The terms in real use as a closed set (on receipt, net 7, 10, 14, 15, 30, 45, 60, 90), and `other` with a count of days for the rest (net 21). The plate computes the due date, so there is no `due` field to disagree with it. End-of-month terms and a fixed agreed date are left out: the first needs a calendar rule a count of days cannot say, and the second is a stored due date. |
| `reference` | text | The buyer's PO number or reference. Many accounts desks reject an invoice without it. Typed with its own label ("PO BP-2291") so it serves a contract or job number equally. |
| `items` | rows of `description`, `detail`, `quantity`, `rate` | The gallery's shared line-item shape. `description` is `text`, not `richtext`: a product name holding `*` or `_` must print as typed, and the same rows move unchanged to the other billing quills. `quantity` defaults to 1. Rates may be negative, which covers a fixed discount or a credit line without another field. `quantity` and `rate` are bounded at a thousand million either way, so a pasted long number is refused at the field instead of printing nonsense. Capped at 40 rows, about three pages. |
| `currency` | enum of 19 ISO 4217 codes, default `USD` | The kit holds each currency's symbol and decimal places (JPY has none). A symbol shared by several currencies prints bare, and the code prints once beside the amount due. |
| `discount_rate` | number 0–100 | A percentage off the subtotal before tax. A fixed amount is a negative line item. |
| `tax_label`, `tax_rate` | text, number 0–100 | One tax on the discounted subtotal, called what it is called locally. Per-line tax belongs to `eu_invoice`. |
| `amount_paid` | number ≥ 0 | A deposit or part payment, taken off the total. Bounded at a thousand million, as a rate is. |
| `status` | enum `draft`, `sent`, `paid`; `paid` carries `paid_on` | Drives the stamp. `paid` zeroes the balance without the writer retyping the total. Default `sent`, so a document made by code that never mentions status prints clean. |
| `payment_details` | richtext, lines | How to pay. Free lines, since bank details differ by country. |
| `paper` | enum `us_letter`, `a4` | Declared last among the ungrouped fields; the engine warns (`quill::field_after_object`) when an ungrouped field follows a group, so it cannot be the very last key. |
| `bill_to` | object: `name`, `attention`, `address` | The client. |
| `from` | object: `name`, `logo`, `address`, `email`, `phone`, `website`, `tax_id` | The seller, the shared party shape. `logo` is an `image` that replaces the monogram drawn from the name's initials. |
| body | richtext | A note to the client, beside the totals. |

`bill_to` is declared before `from` because it changes with every invoice and `from` does not. It still sits below `paper` in the form, collapsed, because of the field-after-object rule above. Wrapping the first fields in a group would let it rise, and would turn `number` into `details.number` in every stored document and break the vocabulary the kit's ten quills share, so the order stays and the engine has the feedback entry. The body editor carries no label in the form: `body` takes no `title` (feedback filed).

Left out on purpose: a stored due date, subtotal or total (computed); per-line tax and a second tax; shipping (a line item); a ship-to address (`packing_slip`); late-fee wording (the note); a number style choice (the continental and Swiss styles belong to `eu_invoice` and `swiss_qr_invoice`).

## What the plate computes

Each line's amount (quantity × rate, rounded to the currency's minor unit), the subtotal, the discount, the tax on the discounted subtotal, the total, the balance, and the due date from `issued` and `terms`. All of it is the kit's (`line-amounts`, `sums`, `due-date`), so every billing quill computes alike. Rounding is half away from zero at each step, so the column adds up as printed. The totals block prints only the rows that say something: a subtotal only when a discount or a tax follows it, a balance only when something has been paid.

A rate and a quantity print to as many decimal places as they have, up to six, so the factors a reader multiplies are the factors the page multiplied. A balance below zero, from credits or an overpayment, is labelled "Credit balance" and printed without its sign, in the band and in the totals, and no due date prints, since nothing is owed. "Paid in full" prints only under a balance of exactly zero. A paid invoice whose deposit exceeds its total prints the PAID stamp beside the credit balance: the stamp is the writer's own answer to `status`, and hiding it would lose that answer.

## Design

Kept from the playground invoice this quill grew from: Instrument Serif for the sender, the word and the figures that matter, Figtree for everything else; one evergreen accent; a cream band across the head of the first page; tracked small-cap labels; hairlines. All of it now lives in the billing kit.

The grid. The page has one left edge, the margin: the monogram, the sender's address under it, the client, the table and the foot all start there. It has one line down its right half, 3.1 in from the right margin, which is the width of the three number columns: the due date and terms in the band, the totals and the foot's second cell start on it. Every amount, the word "Invoice", the number under it and the amount due end on the right margin.

- The band answers who, how much and by when in two rows: the masthead, then the client (the space left, about 2.4 in on Letter), issued over reference, due over terms, and the amount due flush right. Dates in the band are short ("Feb 16, 2026") so each fact column is 1.2 in and the client gets the width a legal name needs.
- The amount due is the largest thing on the page (38 pt). The word "Invoice" (28 pt) stands on the baseline of the sender's name (21 pt), so the head of the page is one line and the amount is what a reader sees first.
- The balance due closes the totals in the serif under the strong rule, and the total it comes from is a semibold line above it, so the band and the totals end on the same figure. Where nothing has been paid, or nothing is left, the total takes that place.
- Quantities align on the decimal mark, so 6 stands over the 4 of 14.5 and not over its .5.
- The foot opens under a rule of the same weight as the table's, across the whole measure, so the page has a floor. The running foot under it has no rule of its own.
- Seven type sizes, each named in the kit: 7.5 (labels, footer), 8.5 (detail lines), 9.5 (text), 15 (the last figure of the totals, the monogram, the stamp, the running head), 21 (the sender), 28 (the word), 38 (the amount due).
- Vertical space is a multiple of 6 pt. Rows are inset 7.5 pt, and a row with a detail line is about 0.45 in. Six rows or fewer are inset 10.5 pt, so a short invoice does not leave half its sheet empty.
- Capacity: with the example's furniture (address, tax ID, attention line, reference, note, tax, deposit, three payment lines) one US Letter page holds ten rows with detail lines; `fixtures/full-page.md` is that page. Measured over 1 to 40 rows: one page to ten rows, two to 30, three to 40.
- The stamp hangs under the amount due, out of the flow, over the band's lower edge. The band keeps 12 pt for it at every status, so it clears the table's headings under a short client address. Status is next to the figure it qualifies, and marking an invoice paid or draft never adds a page. A paid invoice gains a "Paid" row in the totals, and the closing keeps room for it at every status (`closing(room: ..)`), so the page breaks are the same for `draft`, `sent` and `paid`.
- A logo is held inside 30 pt by 120 pt. A wordmark (wider than two and a half times its height) already says the name, so the name is not printed beside it; it still prints in the footer, the running head and the PDF's title.
- A heading typed in the note prints as a semibold line of text. Only the word "Invoice" is drawn as a title.
- Figures are tabular in the table and the totals and proportional in running text.
- A long invoice gets a header from page two (the sender in the serif, the invoice number, a hairline), the table repeats its headings, no row splits, and the footer counts pages only when there is more than one. The sender and the running title in the header and footer are held to one line and scaled down when long. The top margin is 0.7 in on every page, so the running head keeps 0.3 in of clear paper above it, more than an office laser leaves unprinted.
- A reference, an item or a link with no space in it, longer than its column, breaks across lines. The break adds no character, so a number copied from the PDF is the number typed.
- The last row, the totals, the note and the foot always share a page, so no page holds a total or a foot alone.
- Number columns grow when a cell is wider than the column, the totals and the foot follow them, the amount due shrinks to its cell, and a long sender name wraps without touching the address.

The blank is a **document**: with nothing typed, the page prints the word "Invoice" and the facts its defaults determine (issued, due and terms) at the left margin, and no table, total or foot. The kit's `fact` prints no label over a blank value, a claimed one included, so "Due" and "Terms" go while `terms` is `other` with no `days`, which warns at `terms.days`, and the rule holds without a guard in the plate.

Print. The band is a pale tint and prints as a faint grey or as white on an office laser printer; nothing depends on it, since the labels and the muted address are dark enough (4.5:1 or better on the cream) to read on white. The example was checked converted to grey; it has not been run through a real printer.

## Fonts and scripts

Figtree and Instrument Serif cover the Latin of western, central and northern Europe. Greek prints in part: the engine falls back to Noto Sans Math, so it looks foreign beside Figtree and takes no semibold, and a word that begins with an accented letter (Άννα, Έλλη) draws empty boxes. Cyrillic and CJK draw empty boxes throughout. The render warns of every empty box with `typst::missing_glyph`, and of nothing for the Greek that prints. INR prints its code because Instrument Serif has no `₹`; CHF has no symbol and prints its code; the kronor and the złoty print their code before the number in the English style (`SEK 1,234.50`), where `kr` and `zł` are only ever written after it.

## What Word cannot hold

- `docx::spacing_dropped`: the foot is pushed to the bottom of the page with `v(1fr)`; in Word it follows the totals.
- `docx::rasterized`: the tilted stamp is carried as a picture (paid and draft invoices only).
- `docx::font_weight_flattened`: semibold and medium weights become Word's bold and regular.
- Rows. The PDF never splits a row across pages. A reviewer saw LibreOffice split two rows of `maximal.docx` between a description and its detail line; the fixer's LibreOffice render of the same fixture kept every row whole. Word proper has not been tried, so a long invoice bound for Word should be looked at there.

Everything else, including the band, the table with its repeating header and the page count, is Word's own.

## Fields no click reaches

In the example, `discount_rate` (0 prints no discount line), `status` (`sent` prints no stamp) and `paper` (it sets the page) print nothing to click. Each is reachable in a document where it prints: the discount line, the stamp.

## Showcase

`showcase.md` is the example with its organisation's logo, which an example document cannot hold.

## Fixtures

`minimal`, `maximal` (35 rows over three pages, paid), `paid`, `draft` (JPY, a discount), `a4` (GBP), `logo` (a square mark), `wordmark` (a wide logo, `terms: other`, a heading in the note), `credit` (a net credit in SEK), `full-page` (ten detailed rows on one Letter page), `unbroken` (long tokens in the reference and the items, and `terms: other` with no days yet, which warns on purpose).

## Check notes

`npm run check -- invoice` prints the Word notes, the regions note above and the warning `unbroken` draws on purpose, and nothing else.
