# The billing kit

One design for a business's paperwork, from quote to receipt: Instrument Serif with Figtree, an evergreen accent on a cream band, tracked small-cap labels and hairlines. The quills in `kit.yaml` share it, so their pages read as one business's documents.

The kit is a Typst package, `billing-kit`, under `package/`. `npm run kits` copies it into each member quill at `packages/billing-kit/`; a quill joins by writing `kit: billing` in its `provenance.yaml`. Edit the kit here, never the copy.

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit
```

The fonts travel inside the package (`package/fonts/`), so a member quill carries no `assets/fonts/` of its own.

The cast for every example is Lumen & Pine Studio, a small design studio in Portland, Maine, billing Harbor Light Coffee Co. of Boston.

## A page, top to bottom

```typst
#let d = qm.data
#let money = kit.money.with(currency: d.currency)
#let amounts = kit.line-amounts(d.items, currency: d.currency)

#show: kit.sheet.with(paper: d.paper, title: "Quote", sender: qm.ink(d, "from.name"), running-title: [Quote])

#kit.band({
  kit.masthead("Quote", number: qm.ink(d, "number"), name: qm.ink(d, "from.name"),
    initials: kit.initials(qm.str(d.from.name)), details: qm.ink(d, "from.address"))
  kit.facts(
    kit.fact[Prepared for][#qm.ink(d, "bill_to.name")],
    kit.fact[Issued][#qm.ink(d, "issued")],
  )
})

#kit.items-table(
  d.items,
  kit.description-column(),
  kit.quantity-column(),
  kit.money-column("Rate", "rate", money),
  kit.amount-column(amounts, money),
  after: align(right, kit.totals(kit.total-row(kind: "total")[Total][#money(amounts.sum(default: 0))])),
  foot: kit.foot(kit.fact[Questions][#qm.ink(d, "from.email")]),
)
```

## Constants

| Name | Holds |
| --- | --- |
| `ink`, `accent`, `cream`, `muted`, `hairline` | The palette |
| `serif`, `sans` | The two families |
| `size` | The type scale: `label` 7 pt, `small` 8.5, `body` 9.5, `total` 15, `name` 21, `figure` 26, `word` 44 |
| `unit` | 6 pt; every vertical space is a multiple of it |
| `rule` | `strong` and `light`, the two strokes |
| `margins`, `papers` | The page margins, and the `paper` enum's ids mapped to Typst's names |
| `currencies` | Each ISO 4217 code's `symbol` and `decimals` |
| `styles` | The number styles: `en`, `continental`, `swiss` |

## Page

**`sheet(paper: "us_letter", title: none, author: none, lang: "en", sender: none, running-title: none, margin: (:), body)`** sets the page, the text and the PDF's title. `sender` and `running-title` print in every page's footer and, from the second page, in a header. The footer counts pages only when there is more than one. `margin` overrides any side of `kit.margins`, for a DIN 5008 left margin or room for a payment slip.

```typst
#show: kit.sheet.with(paper: "a4", margin: (left: 25mm), title: "Rechnung 2026-031", lang: "de")
```

**`band(body)`** is the cream field that opens the first page. It bleeds to the top and side edges by the page's own margins, so it follows a `margin` override.

**`masthead(word, number: none, name: none, initials: "", mark: none, details: none)`** prints the sender on the left and the document's word, a level-1 heading, with its number on the right. The monogram is drawn from `initials`; `mark` replaces it with a logo.

```typst
#kit.masthead("Receipt", number: qm.ink(d, "number"), name: qm.ink(d, "from.name"),
  initials: kit.initials(qm.str(d.from.name)),
  mark: qm.image(d.from, "logo", decorative: true, height: 5 * kit.unit))
```

## Labels and facts

**`label(body)`** is the tracked small-cap label.

**`fact(name, body)`** is a label over its value.

**`facts(..cells, columns: auto)`** sets cells in a row. With `columns`, a `none` cell leaves its column empty, which keeps the others in place on a half-filled form; without, the cells that exist share the width.

```typst
#kit.facts(
  columns: (1.4fr, 1fr, 1fr),
  if d.ship_to.name != "" { kit.fact[Ship to][#qm.ink(d, "ship_to.name")] },
  kit.fact[Shipped][#qm.ink(d, "shipped", "[day] [month repr:short] [year]")],
  kit.fact[Carrier][#qm.ink(d, "carrier")],
)
```

**`lines(..parts)`** joins the parts that exist with line breaks and drops the break a `lines` field ends in. **`fit(body)`** scales a figure down when it is wider than its cell. **`initials(name)`** gives the first letters of a name's first two words.

## Money and quantities

**`money(x, currency: "USD", style: "en", exact: false, symbol: true)`** returns a string.

| Call | Prints |
| --- | --- |
| `money(1234.5)` | `$1,234.50` |
| `money(1234.5, currency: "EUR", style: "continental")` | `1.234,50 €` |
| `money(1234.5, currency: "CHF", style: "swiss")` | `CHF 1’234.50` |
| `money(1234.5, currency: "JPY")` | `¥1,235` |
| `money(-80)` | `−$80.00` |
| `money(0.125, exact: true)` | `$0.125` |
| `money(1234.5, symbol: false)` | `1,234.50` |

Bind the document's currency and style once: `#let money = kit.money.with(currency: d.currency, style: "continental")`.

**`quantity(x, style: "en")`** prints a whole number whole and a fraction to at most three places: `14.5`, or `14,5`. **`percent(x, style: "en")`** prints `8.875%`, or `19 %`.

**`round-money(x, currency: "USD")`** rounds to the currency's minor unit, half away from zero. **`line-amounts(rows, currency: "USD")`** gives each row's `quantity × rate`, rounded. Round at each step, so a column adds up as printed.

## Line items

**`items-table(rows, ..columns, after: none, foot: none)`** draws the table. It repeats its headings on every page, never splits a row, and keeps `after` on one page with the last row, so totals never sit alone. `foot` is pinned to the bottom of that page. With no rows it draws only `after` and `foot`.

A column is **`column(heading, cell, width: auto, align: left)`**, where `cell` is a function of `(row, index)`. A `width` in `fr` is a share of the space left; a length is where the column starts, and it grows when a cell is wider. Four are ready-made for the shared `items` rows:

| Column | Prints |
| --- | --- |
| `description-column(heading: "Description", width: 1fr)` | `description`, with `detail` beneath |
| `quantity-column(heading: "Qty", key: "quantity", style: "en", width: 0.7in)` | The number at `key` |
| `money-column(heading, key, format, width: 1in)` | The amount at `key`, through a `money.with(..)` |
| `amount-column(amounts, format, heading: "Amount", claim: "rate", width: 1.1in)` | `amounts.at(index)`, computed by the plate |

A packing slip takes two of them; a timesheet or a statement writes its own:

```typst
#kit.items-table(d.items, kit.description-column(heading: "Item"), kit.quantity-column(heading: "Shipped"))

#kit.items-table(
  d.entries,
  kit.column("Date", (row, i) => qm.ink(row, "date", "[day] [month repr:short]"), width: 0.9in),
  kit.column("Entry", (row, i) => qm.ink(row, "description"), width: 1fr),
  kit.money-column("Amount", "amount", money),
  kit.amount-column(running, money, heading: "Balance", claim: "amount"),
)
```

## Totals, stamp and foot

**`totals(..rows, width: 2.8in)`** stacks **`total-row(name, value, kind: "plain")`** rows. `kind` is `plain`, `credit` (in the accent, for a discount or a payment), `total` (the sum, in the serif under a strong rule) or `due` (what is owed, under a hairline). A `none` row is left out.

```typst
#kit.totals(
  kit.total-row[Subtotal][#money(subtotal)],
  if tax != 0 { kit.total-row[VAT (#kit.percent(20))][#money(tax)] },
  kit.total-row(kind: "total")[Total][#money(total)],
)
```

**`stamp(word, detail: none, tone: accent)`** is a tilted rubber stamp: `kit.stamp("Paid", detail: "Mar 2 2026")`, `kit.stamp("Draft", tone: kit.muted)`.

**`foot(..cells, columns: auto)`** is the row of facts under a short accent rule that closes the last page. `none` cells are left out, and with no cell there is no foot.

## Clicks

The ready-made columns print with `qm.ink` or claim their cell with `qm.region`, from the row's own `$path`, so they work on a table at any key. Content a plate passes in keeps whatever links it carries.

## Fonts

| Family | Files | Licence |
| --- | --- | --- |
| Figtree 2.001 | Regular, Italic, Medium, SemiBold, Bold | OFL 1.1, `package/fonts/OFL-Figtree.txt` |
| Instrument Serif 1.000 | Regular, Italic | OFL 1.1, `package/fonts/OFL-InstrumentSerif.txt` |

Both carry `$`, `€`, `£` and `¥`. Instrument Serif has no `₹`, so INR prints its code.
