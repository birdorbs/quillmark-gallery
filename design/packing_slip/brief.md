# Packing slip

## The document's job

A packing slip travels in the box. The person packing fills it; whoever opens the box checks the goods against it, item by item, often standing at a bench with a pen. They ask: is this mine, is it all here, what is still coming, and whom do I tell if something is broken. It carries no prices, since the person at the dock is seldom the person who pays, and the parcel may be a gift.

## Convention

Ship-to address, order number, date, carrier, and a row for each item with the number ordered, the number shipped and the number back-ordered. The word "back-ordered" is a warehouse's; the page says "To follow", which a receiver understands.

## Fields

Shared with the invoice, key for key: `number`, `reference` (titled "Order"), `paper`, `bill_to` (titled "Ordered by"), `from`, and in each row `description`, `detail` and `quantity`. `from` has no `tax_id`: a packing slip is not a tax document.

| Field | Type | Why |
| --- | --- | --- |
| `shipped` | date, default `today` | The day the parcel leaves, in place of `issued`. |
| `parcels` | integer, default 1 | The first thing a receiver counts, so it is the page's large figure. |
| `carrier`, `tracking` | text | Open text; carriers differ everywhere. They print on the right half, with or without a buyer beside them. |
| `items` | rows of `description`, `detail`, `sku`, `ordered`, `sent_earlier`, `quantity` | `quantity` is what is in the box, titled "Shipped", so rows copied from an invoice or an order mean what they say. `ordered` is what the order called for in all, so it agrees with the order the receiver holds; blank is "all of it is here". `sent_earlier` keeps a second shipment's count true. No `rate`. Capped at 80, since a shipment runs longer than a bill. |
| `problems` | richtext, lines | What to do about loss or damage, and by when. |
| `sign_for_receipt` | boolean, default false | Turns the slip into a delivery note, with a line to sign. |
| `ship_to` | object: `name`, `attention`, `address` | The same key and shape as on the purchase order. |

Left out on purpose: prices and totals of money; a "to follow" number to type (computed); weights and customs codes (a commercial invoice).

## What the plate computes

What is to follow (ordered less sent earlier less shipped, never below zero), and the total of each number column. A row with no count ordered and nothing shipped adds nothing to the Ordered total. The code, ordered, sent-earlier and to-follow columns print only where some row has something for them, so a simple parcel is a two-column list. A row with nothing shipped and no count ordered cannot say what is to follow, so it leaves the cell empty and warns. A row that ships more than was left of the order prints as typed, since extra goods are sometimes sent, and warns, since the usual cause is a count typed in the wrong column.

## Design

**A checklist.** The first column is a box to tick, and it stands beside every row that has something in the parcel, and no other. What is still to come is the one number column in the accent, so a short shipment shows at arm's length. The large figure is the number of parcels, where the kit's other pages have money: it is what the receiver checks before opening anything. Units are not added up there, since boxes of cards and panes of vinyl do not make a sum anyone needs large.

- The body, which says when the rest arrives, sits under the list at 5.4 in.
- What to do if something is wrong comes with whom to ask, in the foot.

The blank is a **document**: the word and today's date.

## Fonts and scripts

The kit's Figtree and Instrument Serif cover the Latin of western, central and northern Europe; "Łukasz Żółć & Ærøskøbing Straße" sets whole. Tested in a name and an address: Greek prints in part: the engine falls back to Noto Sans Math, so it looks foreign beside Figtree and takes no semibold, and a word that begins with an accented letter (Άννα, Έλλη) draws empty boxes. Cyrillic and Japanese draw empty boxes throughout. The render warns of every empty box with `typst::missing_glyph`. English only for now, as for every quill but the calendar.

## What Word cannot hold

- `docx::spacing_dropped`: the foot is pushed to the bottom of the page with `v(1fr)`; in Word it follows the closing, and its rule sits close under the line above.
- `docx::font_weight_flattened`: medium weight becomes regular.
- The two rules of a signature meet in one line.
- Rows. The PDF never splits a row; through LibreOffice a long document can split one between its first line and its detail.
- Word draws the tick box with a heavier rule.
- Where Word breaks a page elsewhere than the PDF, the table's headings can print a second time in the middle of a page, over the last row.

Everything else, the band, the table with its repeating header, the totals and the page count, is Word's own. Looked at through LibreOffice, not Word itself.

## Fields no click reaches

In the example, `paper` (it sets the page).

## Showcase

`showcase.md` is the example with its organisation's logo, which an example document cannot hold.

## Fixtures

`minimal`; `maximal` (40 rows over five pages, some sent earlier, some to follow); `a4`; `simple` (no codes, no orders, a fraction); `remainder` (a second shipment, and an item with no count ordered, which warns on purpose); `unbroken` (long tokens and very large counts, more shipped than ordered, which warns on purpose).
