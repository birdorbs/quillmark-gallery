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
| `settlement` | enum `on_account`, `off_invoice`, `refunded`; `refunded` carries `refunded_on` and `method` | What happens to the money is a closed set, and only a refund has a date. Default `on_account`, which promises the least. `refunded` means the whole credit; the help sends a part refund to a second note. |

Left out on purpose: a refund of only part of the credit (issue two notes, or record the refund on the statement); a stored total; restocking fees (a row on a new invoice, since a credit is never negative); the fixed reductions an invoice can carry as a negative row (the help says to credit the price after the reduction).

## What the plate computes

Each line's credit, the discount, the tax and the total credit. A refund adds "Refunded" to the totals. What remains is then always zero, so no line says so. The closing keeps room for it at every settlement (`closing(room: ..)`), so recording a refund moves no page break. An invoice dated after the note warns.

## Design

The kit's page, led by **the reason**: one line in the serif over the table, where the quote has the project's name. The amount column is headed "Credit", the large figure is the total credit, with "Held on your account" or "Taken off the invoice" under it where that is so, and the foot says in a sentence what happens to it. The invoice's number and date print together, "INV-2026-014 of Feb 16, 2026", in a cell twice a fact's width, so a number of the full 24 characters keeps to one line. A refunded note wears the kit's stamp, with its date; the band keeps room for it.

The blank is a **document**: the word and today's date.

## Fonts and scripts

The kit's Figtree and Instrument Serif cover the Latin of western, central and northern Europe; "Łukasz Żółć & Ærøskøbing Straße" sets whole. Tested in a name and an address: Greek prints in part: the engine falls back to Noto Sans Math, so it looks foreign beside Figtree and takes no semibold, and a word that begins with an accented letter (Άννα, Έλλη) draws empty boxes. Cyrillic and Japanese draw empty boxes throughout. The render warns of every empty box with `typst::missing_glyph`. English only for now, as for every quill but the calendar.

## What Word cannot hold

- `docx::spacing_dropped`: the foot is pushed to the bottom of the page with `v(1fr)`; in Word it follows the closing, and its rule sits close under the line above.
- `docx::font_weight_flattened`: medium weight becomes regular.
- Rows. The PDF never splits a row; through LibreOffice a long document can split one between its first line and its detail.
- `docx::rasterized`: the tilted stamp is carried as a picture (refunded notes only). Through LibreOffice it sits higher than on the page and covers the foot of the amount.

Everything else, the band, the table with its repeating header, the totals and the page count, is Word's own. Looked at through LibreOffice, not Word itself.

## Fields no click reaches

In the example, `discount_rate` (0 prints no line) and `paper` (it sets the page).

## Showcase

`showcase.md` is the example with its organisation's logo, which an example document cannot hold.

## Fixtures

`minimal`; `maximal` (32 rows, three pages, refunded); `a4` (GBP, off the invoice); `refunded`; `long_note` (nine rows and a note taller than the totals); `unbroken` (long tokens, a refund with no date or method).
