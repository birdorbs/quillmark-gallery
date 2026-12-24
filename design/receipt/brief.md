# Receipt

## The document's job

A receipt proves one payment. The business that was paid writes it; the payer files it, claims it or shows it to an accountant. They look for how much was received, on what day, from whom, for what, and whether anything is still owed. The band answers all but "for what".

## Convention

Tax offices ask much the same of a receipt everywhere: who was paid, the date, the amount, what it was for, and the tax. A business that takes deposits needs two more things, the invoice the money goes toward and the balance left, or a part payment reads as a whole one.

## Fields

Shared with the invoice, key for key: `number`, `items`, `currency`, `discount_rate`, `tax_label`, `tax_rate`, `paper`, `bill_to` (titled "Received from"), `from`.

| Field | Type | Why |
| --- | --- | --- |
| `received` | date, default `today` | The day the money arrived. It takes the place of `issued`: a receipt is dated by its payment. |
| `method` | text | How it was paid. Open text, since the list differs by country and trade. |
| `payment_reference` | text | The transfer, check or card's last four digits. The help says never to type a full card number. |
| `invoice_number` | text | The invoice paid. The same key as on the credit note. |
| `paid_earlier` | number ≥ 0 | What came before this payment. The invoice calls this `amount_paid`; here that name would read as this payment, and a person or a model would put the wrong figure in it. |
| `amount_received` | number?, blank by default | What this payment came to. It stands third in the form, beside the day, because it is the figure the receipt exists to state. Blank means "all that was owed", which is most receipts, and the page computes it; the help says to type it for a deposit or a part payment. With neither an amount nor items, the field warns once the payer is named. |
| `received_by` | text | Who took the money, wanted on a cash receipt. |

Left out on purpose: a due date and payment details (nothing is asked for); a list of all payments (that is the statement of account); a tip (a line item); a refund (the credit note); a line to sign (most receipts are sent, not handed over; the name is enough to ask).

## What the plate computes

The total through the kit; this payment, where it is not typed; the balance. "Paid earlier", "This payment" and the balance print only when there is an earlier payment or a balance, so a shop's receipt ends at its total. An earlier payment with no line items to count against warns, and so does one that covers the whole total and leaves nothing for this payment: the usual slip is to count this payment in it. With a payment and no items the page is a receipt on account: the amount and the note, no table. A discount and a tax apply to line items, so they do not print there, and each warns; a deposit that should show its tax is one line item. A receipt that comes to nothing warns.

## Design

The kit's page turned from asking to confirming. The large figure is the amount **received**, not the total, and the green PAID · IN FULL stamp hangs under it whenever nothing is left to pay. The stamp follows from the figures and is never a choice of its own. A part payment has no stamp and says what is "left to pay" under the amount; an overpayment says what is "in credit", and its stamp says PAID alone. The one way to a false stamp is to leave the amount of a part payment blank, which the field's help warns of and the plate cannot detect. The band keeps room for the stamp, so it never touches the table under a short address.

The blank is a **document**: the word and today's date.

## Fonts and scripts

The kit's Figtree and Instrument Serif cover the Latin of western, central and northern Europe; "Łukasz Żółć & Ærøskøbing Straße" sets whole. Tested in a name and an address: Greek prints in part: the engine falls back to Noto Sans Math, so it looks foreign beside Figtree and takes no semibold, and a word that begins with an accented letter (Άννα, Έλλη) draws empty boxes. Cyrillic and Japanese draw empty boxes throughout. The render warns of every empty box with `typst::missing_glyph`. English only for now, as for every quill but the calendar.

## What Word cannot hold

- `docx::spacing_dropped`: the foot is pushed to the bottom of the page with `v(1fr)`; in Word it follows the closing, and its rule sits close under the line above.
- `docx::font_weight_flattened`: medium weight becomes regular.
- Rows. The PDF never splits a row; through LibreOffice a long document can split one between its first line and its detail.
- `docx::rasterized`: the tilted stamp is carried as a picture. Through LibreOffice it sits higher than on the page and touches the "in credit" note of an overpayment.

Everything else, the band, the table with its repeating header, the totals and the page count, is Word's own. Looked at through LibreOffice, not Word itself.

## Fields no click reaches

In the example, `discount_rate` (0 prints no line) and `paper` (it sets the page).

## Showcase

`showcase.md` is the example with its organisation's logo, which an example document cannot hold.

## Fixtures

`minimal` (a shop sale); `maximal` (35 rows, three pages); `a4` (GBP); `part` (the job's deposit, with its balance); `on_account` (a payment and no items); `overpaid` (a credit balance); `unbroken` (long tokens in every short field).
