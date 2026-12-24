# Credit note

## The document's job

A credit note takes back all or part of an invoice already sent. The seller writes it, because an issued invoice is never edited. The client's accounts desk reads it to answer three questions: which invoice, how much, and what happens to the money.

## Convention

Tax rules ask that it carry its own number and date, both parties, and a clear reference to the invoice it changes; EU VAT law asks that it refer specifically and unambiguously to that invoice. A credit note takes tax off in the same proportion as the invoice charged it, so its rate and discount are the invoice's.

**Amounts are positive**, as the kit settles for all its members: the title says which way the money goes, and a minus sign would leave a reader wondering whether the credit was itself reversed. `quantity` and `rate` take no number below 0, and their help says so.

## Fields

Shared with the invoice, key for key: `number`, `issued`, `items`, `currency`, `discount_rate`, `tax_label`, `tax_rate`, `paper`, `bill_to` (titled "Credit to"), `from`.

| Field | Type | Why |
| --- | --- | --- |
| `invoice_number` | text | The invoice credited. The same key as on the receipt. |
| `invoice_issued` | date | Its date, which finds an invoice when a number is mistyped. |
| `reason` | text, one line | Why. Clients and auditors ask first. |
| `settlement` | enum `on_account`, `off_invoice`, `refunded`; `refunded` carries `refunded_on` and `method` | What happens to the money is a closed set, and only a refund has a date. Default `on_account`, which promises the least. |

Left out on purpose: a refund of only part of the credit (issue two notes, or record the refund on the statement); a stored total; restocking fees (a row on a new invoice, since a credit is never negative).

## What the plate computes

Each line's credit, the discount, the tax and the total credit. A refund adds "Refunded" and "Credit remaining" to the totals, and the closing keeps room for them always, so marking a note refunded moves no page break.

## Design

The kit's page, led by **the reason**: one line in the serif over the table, where the quote has the project's name. The amount column is headed "Credit", the large figure is the total credit, and the foot says in a sentence what happens to it. A refunded note wears the kit's stamp, with its date; the band keeps room for it.

The blank is a **document**: the word and today's date.

## Fonts and scripts

The kit's Figtree and Instrument Serif cover the Latin of western, central and northern Europe; "Łukasz Żółć & Ærøskøbing Straße" sets whole. Tested in a name and an address: Greek prints, but in the Noto Sans Math the engine falls back to, so it looks foreign beside Figtree and takes no semibold. Cyrillic and Japanese draw empty boxes, and the render warns with `typst::missing_glyph`. English only for now, as for every quill but the calendar.

## What Word cannot hold

- `docx::spacing_dropped`: the foot is pushed to the bottom of the page with `v(1fr)`; in Word it follows the closing, and its short accent rule sits close under the line above.
- `docx::font_weight_flattened`: medium weight becomes regular.
- `docx::rasterized`: the tilted stamp is carried as a picture (refunded notes only).

Everything else, the band, the table with its repeating header, the totals and the page count, is Word's own. Looked at through LibreOffice, not Word itself.

## Fields no click reaches

In the example, `discount_rate` (0 prints no line) and `paper` (it sets the page).

## Fixtures

`minimal`; `maximal` (35 rows, three pages, refunded); `a4` (GBP, off the invoice); `refunded`; `unbroken` (long tokens, a refund with no date or method).
