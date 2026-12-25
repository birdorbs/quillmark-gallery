# Purchase order

## The document's job

A purchase order commits a buyer to a supplier at an agreed price. The buyer writes it. The supplier's sales desk reads it for what to send, where and by when; their accounts desk quotes its number on the invoice; the buyer's own accounts desk matches the invoice against it. An authorized signature makes it an order.

## Convention

An order names both parties and the delivery address, carries a number the invoice must repeat, numbers its lines so both sides can speak of "line 3", states price, tax, delivery date and payment terms, and is signed by someone allowed to spend. It reads the other way round from the rest of the kit: the business at the top is the **buyer**, so the example is on Birdorbs Coffee's paper and Birdorbs Design Studio is the supplier.

## Fields

Shared with the invoice, key for key: `number`, `issued`, `items`, `currency`, `discount_rate`, `tax_label`, `tax_rate`, `terms`, `paper`, `from`. `from` has no `website`: the page prints what a supplier uses, an address, an email and a telephone number.

| Field | Type | Why |
| --- | --- | --- |
| `deliver_by` | date, no default | A promise with a day in it. Blank where none was agreed. |
| `quote_number` | text | The quote this order accepts. Printed as "Your quote", since the supplier reads it. |
| `to` | object: `name`, `attention`, `address` | The supplier. The gallery's receiver key and not `bill_to`: in an order the sender is the one who pays. An order's `from` is the invoice's `bill_to`, and its `to` the invoice's `from`. |
| `ship_to` | object, the same three | Where the goods go, often not the office. The same shape as `to`. |
| `approval` | object: `name`, `title` | Who signs. The same key and shape as on the timesheet. |
| body | richtext | Instructions to the supplier, under that label. |

Left out on purpose: line numbers to type (computed from the order of the rows); a shipping amount (a line item, as on the invoice); Incoterms and general terms of purchase (the instructions, or a contract); a column for the supplier's item code or the unit of measure (`detail` takes both, since one more column would crowd the table); a budget code (the buyer's own business, not the supplier's); a deposit (the example says it in the instructions, and the invoice takes it off).

## What the plate computes

The line numbers, each amount, the discount, the tax and the order total. A line with no price warns, since a signed order for $0.00 is a commitment nobody meant, and so do an order that comes to nothing or less, a delivery date before the issue date, and `terms: other` with no days.

## Design

The kit's page with the two things an order adds: **numbered lines** in a narrow first column, and two addresses side by side, the supplier and the door the goods go to. A strip between two hairlines under them holds the facts a supplier works from: the order date, the deadline, the payment terms, their quote and the currency. Blank ones close up. The order total stands once, under the strong rule at the end of the lines. Where the invoice goes and the authorized signature follow it, the signature on the totals' line.

That order of parts is a public buyer's: the University of Virginia's [sample purchase order](https://uvafinance.virginia.edu/sites/uvafinance/files/2021-12/SampleUVAPO_v3.pdf) has the number at the head, supplier and ship-to in blocks, one row of payment and delivery terms, numbered lines, the total and an authorized signature last; Oregon State's [sample](https://bid.oregonstate.edu/opportunity/viewFile/45971/Exhibit%203%20-%20Sample%20PO.pdf) runs the same way, with the note to the supplier after the totals. Both were read as text, not seen as pages.

The blank is a **document**: the word, today's date and the default terms. The signature prints once there is something to sign.

Instructions are meant to be short, and the help says so. Very long ones run on to a second page in the left half of the sheet, with no warning, since nothing is lost.

## Fonts and scripts

The kit's Figtree covers the Latin of western, central and northern Europe; "Łukasz Żółć & Ærøskøbing Straße" sets whole. Tested in a name and an address: Greek prints in part: the engine falls back to Noto Sans Math, so it looks foreign beside Figtree and takes no semibold, and a word that begins with an accented letter (Άννα, Έλλη) draws empty boxes. Cyrillic and Japanese draw empty boxes throughout. The render warns of every empty box with `typst::missing_glyph`. English only for now, as for every quill but the calendar.

## What Word cannot hold

- `docx::font_weight_flattened`: medium weight becomes regular.
- The two rules of a signature meet in one line.
- Rows. The PDF never splits a row; through LibreOffice a long document can split one between its first line and its detail.

Everything else, the letterhead, the table with its repeating header, the totals, the foot under them and the page count, is Word's own. Looked at through LibreOffice, not Word itself.

## Fields no click reaches

In the example, `discount_rate` (0 prints no line) and `paper` (it sets the page).

## Showcase

`showcase.md` is the example with its organisation's logo, which an example document cannot hold.

## Fixtures

`minimal`; `maximal` (35 lines, three pages); `a4` (GBP); `services` (no delivery address or date, an unnamed approver); `unbroken` (long tokens, and `terms: other` with no days, which warns on purpose).
