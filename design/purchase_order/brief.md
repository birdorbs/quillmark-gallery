# Purchase order

## The document's job

A purchase order commits a buyer to a supplier at an agreed price. The buyer writes it. The supplier's sales desk reads it for what to send, where and by when; their accounts desk quotes its number on the invoice; the buyer's own accounts desk matches the invoice against it. An authorized signature makes it an order.

## Convention

An order names both parties and the delivery address, carries a number the invoice must repeat, numbers its lines so both sides can speak of "line 3", states price, tax, delivery date and payment terms, and is signed by someone allowed to spend. It reads the other way round from the rest of the kit: the business at the top is the **buyer**, so the example is on Harbor Light Coffee's paper and Lumen & Pine is the supplier.

## Fields

Shared with the invoice, key for key: `number`, `issued`, `items`, `currency`, `discount_rate`, `tax_label`, `tax_rate`, `terms`, `paper`, `from`. `from` has no `website`: the page prints what a supplier uses, an address, an email and a telephone number.

| Field | Type | Why |
| --- | --- | --- |
| `deliver_by` | date, no default | A promise with a day in it. Blank where none was agreed. |
| `quote_number` | text | The quote this order accepts. Printed as "Your quote", since the supplier reads it. |
| `to` | object: `name`, `attention`, `address` | The supplier. The gallery's receiver key and not `bill_to`: in an order the sender is the one who pays. An order's `from` is the invoice's `bill_to`, and its `to` the invoice's `from`. |
| `ship_to` | object, the same three | Where the goods go, often not the office. The same key and shape as on the packing slip. |
| `approval` | object: `name`, `title` | Who signs. The same key and shape as on the timesheet. |
| body | richtext | Instructions to the supplier, under that label. |

Left out on purpose: line numbers to type (computed from the order of the rows); a shipping amount (a line item, as on the invoice); Incoterms and general terms of purchase (the instructions, or a contract); a budget code (the buyer's own business, not the supplier's); a deposit (the example says it in the instructions, and the invoice takes it off).

## What the plate computes

The line numbers, each amount, the discount, the tax and the order total. A line with no price warns, since a signed order for $0.00 is a commitment nobody meant, and so does a delivery date before the issue date.

## Design

The kit's page with the two things an order adds: **numbered lines** in a narrow first column, and two addresses side by side in the band, the supplier and the door the goods go to. One row under them holds the facts a supplier works from: their quote, the issue date, the deadline and the terms. The foot pairs where the invoice goes with the authorized signature on the totals' line.

The blank is a **document**: the word, today's date and the default terms. The signature prints once there is something to sign.

## Fonts and scripts

The kit's Figtree and Instrument Serif cover the Latin of western, central and northern Europe; "Łukasz Żółć & Ærøskøbing Straße" sets whole. Tested in a name and an address: Greek prints, but in the Noto Sans Math the engine falls back to, so it looks foreign beside Figtree and takes no semibold. Cyrillic and Japanese draw empty boxes, and the render warns with `typst::missing_glyph`. English only for now, as for every quill but the calendar.

## What Word cannot hold

- `docx::spacing_dropped`: the foot is pushed to the bottom of the page with `v(1fr)`; in Word it follows the closing, and its short accent rule sits close under the line above.
- `docx::font_weight_flattened`: medium weight becomes regular.
- The two rules of a signature meet in one line.
- Rows. The PDF never splits a row; through LibreOffice a long document can split one between its first line and its detail.

Everything else, the band, the table with its repeating header, the totals and the page count, is Word's own. Looked at through LibreOffice, not Word itself.

## Fields no click reaches

In the example, `discount_rate` (0 prints no line) and `paper` (it sets the page).

## Fixtures

`minimal`; `maximal` (35 lines, three pages); `a4` (GBP); `services` (no delivery address or date, an unnamed approver); `unbroken` (long tokens, `terms: other` with no days).
