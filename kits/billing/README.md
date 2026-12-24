# The billing kit

One design for a business's paperwork, from quote to receipt: Instrument Serif with Figtree, an evergreen accent on a cream band, tracked small-cap labels and hairlines. The quills in `kit.yaml` share it, so their pages read as one business's documents.

The kit is a Typst package, `billing-kit`, under `package/`. `npm run kits` copies it into each member quill at `packages/billing-kit/`; a quill joins by writing `kit: billing` in its `provenance.yaml`. Edit the kit here, never the copy. The fonts travel inside the package (`package/fonts/`), so a member quill carries no `assets/fonts/` of its own. It uses the [money kit](../money/README.md) for every number and hands on that kit's four functions, so a plate imports this kit alone; `npm run kits` brings both.

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit
```

Import it under a name, never with `*`. A name that opens with an underscore is the kit's own; everything else is listed on this page and will not change its name or its arguments.

## Starting a sibling

1. Read `quills/invoice/0.1.0/` and `design/invoice/brief.md`. The invoice is the kit's reference member.
2. Copy from the invoice's `Quill.yaml`, key for key and description for description, every field your document shares with it: `number`, `issued`, `items` (rows of `description`, `detail`, `quantity`, `rate`), `currency`, `discount_rate`, `tax_label`, `tax_rate`, `terms`, `paper`, `bill_to` and `from`. Data moves between the kit's quills only while these agree. Rename a title where the document calls the thing something else ("Receipt number"); never the key.
3. Fill every example from the cast below.
4. Write the plate from the worked example at the end of this page, replacing parts, and keep to the rules under [Blank forms](#blank-forms) and [Clicks](#clicks).
5. `npm run kits`, then `npm run check -- <name>`.

What the kit does not supply, and a sibling writes itself: its schema; its own computed figures (a statement's running balance, a timesheet's hours); tax by line or by rate (`eu_invoice`); the contents of a payment slip (`swiss_qr_invoice` draws the QR code and the receipt inside `slip`); and any wording in a language other than English, which every component takes as an argument.

## The cast

<p>
<img src="https://raw.githubusercontent.com/birdorbs/quillmark/main/crates/fixtures/resources/birdorbs/design-studio.svg" height="64" alt="Birdorbs Design Studio">
<img src="https://raw.githubusercontent.com/birdorbs/quillmark/main/crates/fixtures/resources/birdorbs/paper-company.svg" height="64" alt="Birdorbs Paper Company">
</p>

Every example in the kit is the paperwork of one business, held in full in `kit.yaml` under `cast`. Use its values as they are.

| Part | Value |
| --- | --- |
| Seller, `from` | Birdorbs Design Studio, 214 Baseline Street, Suite 3, Serifton, PA. `accounts@design.birdorbs.example`, (570) 555-0142, `design.birdorbs.example`, EIN 00-5550142 |
| Seller's legal name and bank | Birdorbs Design Studio LLC, First Birdorbs Savings & Loan, routing 000 000 000, account 0000 5550 142 |
| Buyer, `bill_to` | Birdorbs Paper Company, attention Kerning Malone, Accounting, 12 Kestrel Business Park, Serifton, PA |
| The job | The Birdorbs rebrand: purchase order PO BP-2291, quoted in January 2026, invoiced as INV-2026-014 on 16 February 2026 for $17,617.20, a $5,000.00 deposit paid, the balance of $12,617.20 due 18 March |
| Services | Brand identity system, 1 × $8,400; Logo suite, 1 × $3,200; Ream wrapper design, 6 × $450; Art direction, 14.5 h × $160; sales tax 6% |
| Numbers | `QUO-2026-009`, `INV-2026-014`, `RCT-2026-031`, `CN-2026-002`, `ST-2026-03`, the client's `PO BP-2291` |

The streets, the bank and the people are invented. Addresses in other countries (the EU and Swiss members) are in `kit.yaml` too.

## The page's grid

| Name | Holds |
| --- | --- |
| `palette` | `text`, `accent`, `cream`, `muted`, `hairline` |
| `font` | The two families, `font.serif` and `font.sans` |
| `size` | The type scale, seven sizes: `label` 7.5 pt, `small` 8.5, `body` 9.5, `lead` 15, `name` 21, `word` 28, `figure` 38 |
| `unit` | 6 pt, of which every vertical space is a multiple; two of them stand between columns |
| `rule` | `strong`, `light` and `signature`, the three strokes |
| `widths` | Where a column starts: `date` 0.9 in, `quantity` 0.7 in, `rate` 1.1 in, `amount` 1.3 in, `fact` 1.2 in |
| `aside` | 3.1 in, the three number columns together. The totals, the foot's second cell and the band's facts start on its left edge, so the page has one line down its right half |
| `tracks` | The band's columns on that grid: `party` (the space left), `fact`, `figure`. `party-fixed` is the width `party` has beside a figure, for a row of facts without one |
| `dates` | Date patterns, below |

Use a size, a colour or a measure by name. A plate that writes `9pt` or `rgb(..)` has left the design.

## Dates

Print every date through `kit.dates`, so ten documents date themselves one way.

| Pattern | Prints | Use |
| --- | --- | --- |
| `dates.short` | Feb 16, 2026 | A fact in the band, a stamp, a totals row |
| `dates.long` | February 16, 2026 | A date in a sentence |
| `dates.ledger` | Feb 16 | A date column |
| `dates.numeric` | 16.02.2026 | A page not in English: Typst writes month names in English only |
| `dates.iso` | 2026-02-16 | Where a standard asks for it |

```typst
#qm.ink(d, "issued", kit.dates.short)
#due.display(kit.dates.short)
```

## Page

**`sheet(paper: "us_letter", title: none, author: none, lang: "en", sender: none, running-title: none, page-label: (n, total) => [Page #n of #total], footer: true, margin: (:), body)`** sets the page, the text and the PDF's title. Use it as `#show: kit.sheet.with(..)`. `sender` and `running-title` print in every page's footer and, from the second page, in a header; each is held to one line and scaled down when long. The page count prints only when there is a second page, worded by `page-label`; on a page that ends in a `slip`, and so has no footer, it stands in the header. `footer: false` prints no footer. The margins are 0.8 in at the sides, 0.7 in at the top and 0.65 in at the bottom, and `margin` overrides any of them. Keep `top` at 0.7 in or more, since it holds the running head clear of the edge an office printer leaves blank. A heading in a `richtext` body prints as a semibold line of body text; only `masthead` draws the title.

```typst
#show: kit.sheet.with(paper: "a4", margin: (left: 25mm, right: 20mm), lang: "de",
  title: "Rechnung 2026-031", page-label: (n, total) => [Seite #n von #total])
```

**`band(body)`** is the cream field that opens the first page. It bleeds to the top and side edges by the page's own margins, so it follows a `margin` override.

**`masthead(word, number: none, name: none, initials: "", mark: none, details: none)`** prints a mark and the sender's name on the left, the document's word (the page's one level-1 heading) and its number on the right, and `details` beneath on the left margin. The monogram is drawn from `initials`. `mark` replaces it with a logo: pass a function that takes `image`'s size arguments, and the masthead holds the logo inside 30 pt by 120 pt. A logo wider than two and a half times its height is a wordmark, which already says the name, so the name is not printed beside it. A page that is not a document of any such kind passes `none` for `word`, and prints no heading. A name with a word too long for its place prints smaller, down to `size.body`, and breaks where even that is too wide; `details` breaks a long run in the same way. Neither reaches the document's word.

```typst
#kit.masthead("Receipt", number: qm.ink(d, "number"), name: qm.ink(d, "from.name"),
  initials: kit.initials(qm.str(d.from.name)),
  mark: qm.image.with(d.from, "logo", decorative: true),
  details: kit.lines(qm.ink(d, "from.address"), qm.ink(d, "from.tax_id")))
```

**`initials(name)`** gives the first letters of a name's first two words, from a `str`. Particles count as words: van der Berg gives `VD`.

**`window-head(head, address, return-line: none, beside: none, window: (:), field: "bill_to.address", placed-band: false)`** is the head of a page that travels in a window envelope, in place of `band`. The band is cut off level with the window and holds `head`, a `masthead`; the address sits where the window shows it under `return-line`; `beside` is a `facts` or a `stacked`, set from the `aside` line to the right margin and never nearer the window than a column's gap. `window` overrides any measure of the window of DIN 5008 form B (`top` 45 mm, `left` 20 mm, `width` 85 mm, `height` 45 mm, `inset` 5 mm, `lead` 17.7 mm), each taken from the paper's edges. An address too tall for the window is set smaller, down to seven tenths of its size; one that is still too tall prints whole, pushes the page down and warns at `field`. `placed-band: true` prints the same page, and in Word keeps the band at the top of the sheet, where otherwise it starts lower and lies under the address. Keep the masthead to the name and at most one line of `details`, and print the sender's address in the `foot`, since the band above a DIN window is 45 mm deep.

```typst
#kit.window-head(
  kit.masthead("Rechnung", number: qm.ink(d, "number"), name: qm.ink(d, "from.name")),
  kit.party(d.bill_to, tone: kit.palette.text),
  return-line: [Birdorbs Design Studio GmbH · Hafenweg 3 · 20457 Hamburg],
  beside: kit.facts(
    kit.stacked(kit.fact[Datum][#qm.ink(d, "issued", kit.dates.numeric)], kit.fact[Fällig][#due.display(kit.dates.numeric)]),
    figure: kit.amount-due(sums.balance, money, labels: (due: "Betrag")),
  ),
)
```

**`slip(height, body)`** is a block at the bottom of the last page, `height` tall from the paper's bottom edge and as wide as the paper, for a payment slip. `body` is laid out in that box from its top left corner. The page it lands on prints no footer, and no other page loses any room. Pass it to `items-table` as `slip`; on a page without a table, write `#v(1fr)` and then the slip.

```typst
#kit.items-table(d.items, .., slip: kit.slip(105mm, payment-part))
```

## Labels and facts

**`caps(body)`** is the tracked small-cap label.

**`fact(name, body)`** is a label over its value. It is `none` when the value is blank. A run of characters too long for its cell, such as an order number with no space in it, breaks across lines, here and in `description-column`: after a hyphen or another mark of its own, and anywhere in a part that is still too long. It still opens its field on a click and copies out as typed: the break is offered by an empty box, never by an added character. **`breaking(body)`** does the same for a cell of the plate's own.

**`stacked(..cells)`** sets facts one under another in a single cell.

**`facts(..cells, columns: auto, figure: none, stamp: none)`** sets cells in a row. A blank cell is left out with its column, and the rest close up to the left margin. Without `columns` the cells share the width. `figure` is set flush right in a last column on the grid, for a `headline`. `stamp` hangs beneath the figure and takes no room in the flow, so a status never changes where a page breaks.

```typst
#kit.facts(
  columns: (kit.tracks.party, kit.tracks.fact, kit.tracks.fact),
  kit.fact[Billed to][#kit.party(d.bill_to)],
  kit.stacked(kit.fact[Issued][#qm.ink(d, "issued", kit.dates.short)], kit.fact[Reference][#qm.ink(d, "reference")]),
  kit.fact[Terms][#qm.region("terms", kit.terms-words(d.terms))],
  figure: kit.amount-due(sums.balance, money, currency: currency),
  stamp: if paid { kit.stamp("Paid") },
)
```

**`party(record, keys: ("attention", "address", "tax_id"), tone: palette.muted)`** prints a `bill_to`, `ship_to` or `from` record: the name in semibold, then each of `keys` the record has and that is filled, the address in `tone`. In a window, pass `tone: kit.palette.text`, so a sorting machine reads it in full black. A closing newline in the address leaves no gap before what follows it. `none` when all are blank.

**`headline(name, body, note: none)`** is the page's one large figure: a label over an amount in the serif, scaled down where its cell is narrower, with a line of small type beneath. **`amount-due(balance, format, currency: none, settled: false, labels: (:), claims: (:))`** is the headline for what is owed: a balance below zero prints as "Credit balance" without its sign, and `settled: true` adds "Paid in full" under a balance of exactly zero. `labels` replaces `due`, `credit` or `settled`. `claims` names the fields a click opens, `amount` (default `"items"`) and `currency` (default `"currency"`); pass `none` for one your schema lacks.

**`stamp(word, detail: none, tone: palette.accent)`** is a tilted rubber stamp: `kit.stamp("Paid", detail: "Mar 2, 2026")`, `kit.stamp("Draft", tone: kit.palette.muted)`. Give it to `facts` as `stamp`, so it stays out of the flow.

**`lines(..parts)`** joins the parts that exist with line breaks and drops the break a `lines` field ends in.

## Money and quantities

**`money`**, **`quantity`**, **`percent`** and **`round-money`** are the money kit's, handed on under the same names: `kit.money(1234.5)` is `$1,234.50`, `kit.quantity(14.5)` is `14.5`, `kit.percent(5.5)` is `5.5%`, each a string, and `kit.round-money(2.675)` is the number `2.68`. The nineteen currencies, the number styles (`en`, `continental`, `swiss`, `plain` or a dictionary) and the arguments are in [its README](../money/README.md). Each returns `none` for a blank `number?`.

Bind the document's currency and style once: `#let money = kit.money.with(currency: d.currency, style: "continental")`. A symbol several currencies share (`$`, `¥`) prints bare, so name the code once beside the headline, as `amount-due` does. Bound `rate` and `quantity` in the schema as the invoice does.

**A number outside a table** is a string the plate made, so claim it for its field with `qm.region`. `qm.ink(d, "rate")` prints the bare number, `160`.

```typst
#qm.region("rate", money(d.rate))
#kit.fact[Hourly rate][#qm.region("rate", money(d.rate))]
#kit.total-row([#qm.region("items", kit.quantity(hours)) hours at #qm.region("rate", money(d.rate))], money(sums.total))
```

**`line-amounts(rows, currency: "USD", quantity: "quantity", rate: "rate")`** gives each row's product, rounded, and `none` where either number is blank; a timesheet passes `quantity: "hours"`.

**`sums(amounts, currency: "USD", discount-rate: 0, tax-rate: 0, paid: 0, settled: false)`** computes what a document comes to and returns a dictionary: `subtotal`, `discount-rate`, `discount`, `tax-rate`, `tax`, `total`, `paid`, `settlement`, `balance`. The discount is taken off the subtotal, the tax is on what remains, and each figure is rounded as it prints, so the block adds up. `settled: true` says the rest was paid: `settlement` is that final payment and `balance` is zero. `balance` is below zero where more was paid than charged.

**`sums-by-rate(amounts, rates, currency: "USD", discount-rate: 0, paid: 0)`** is `sums` for a document whose lines are taxed at several rates. `rates` names each line's rate in the order of `amounts`: a percentage, or a string of the plate's own, such as `"exempt"`, for a supply no tax is added to. The discount comes off each rate's amounts, and each rate's tax is computed once, on that rate's sum, and rounded. It returns `groups`, one record for each rate, the percentages from the highest down and then the strings in the order they first occur (`rate`, `gross`, `discount`, `base`, `tax`), with `subtotal`, `discount-rate`, `discount`, `base`, `tax`, `total`, `paid` and `balance` for the whole document. Print it with [`taxed-totals`](#totals-and-the-closing).

### Signs

The writer types what the document is about as positive figures, and the document's word says which way the money goes. A credit note for two of six bags is two bags at $450.00, a credit of $900.00: positive rows, a positive total and a positive headline, with the wording carried by labels. A minus sign means "less" within one document, on every member alike: a discount, a payment already made, a row that takes something back.

```typst
// credit_note
figure: kit.amount-due(sums.balance, money, currency: currency, labels: (due: "Credit")),
kit.totals(..kit.sum-rows(sums, money, labels: (total: "Total credit", paid: "Refunded", balance: "Credit remaining")))
```

Say so in the field's description ("The price credited for one unit, as a positive number"), and give the credit note's `rate` a `min: 0`. A statement of account subtracts a credit note's total; it never expects the note to hold a negative one. On an invoice a balance below zero prints unsigned as "Credit balance".

## Account numbers

**`iban(value)`** reads an IBAN from a string (`kit.iban(qm.str(d.payment.iban))`), typed with or without spaces: `text` without them, `printed` in groups of four, `country`, and `valid`, whether its shape and check digits are right. It is `none` where nothing was typed. It knows no country's length; a plate that takes a few countries checks that itself.

**`mod-97(value)`** is the remainder behind that check, for a string of digits and capital letters, and `none` where the string holds anything else. An ISO 11649 creditor reference is right where `kit.mod-97(ref.slice(4) + ref.slice(0, 4)) == 1`.

## Terms and the due date

**`terms-words(term, receipt: "Due on receipt", net: days => "Net " + str(days))`** and **`due-date(issued, term)`** read the shared `terms` field. A term is an id (`due_on_receipt`, `net_7`, `net_10`, `net_14`, `net_15`, `net_30`, `net_45`, `net_60`, `net_90`), a count of days, or the field's own value where its `other` variant carries `days`. Each is `none` while the answer is blank. Never store a due date beside the terms. `other` with no `days` prints neither, so a plate that has the field warns of it.

```typst
#let due = kit.due-date(d.issued, d.terms)
#kit.fact[Due][#qm.region("terms", if due != none { due.display(kit.dates.short) })]
#if d.terms.value == "other" and d.terms.days == none {
  qm.warn("terms.days", "Type the number of days, or the page prints no due date.")
}
```

## Line items

**`items-table(rows, ..columns, summary: none, closing: none, foot: none, slip: none, airy: auto)`** draws the table. It repeats its headings on every page, never splits a row, and keeps `closing` on one page with the last row, so totals never sit alone. `foot` and `slip` are pinned to the bottom of that page. With no rows it draws only `closing`, `foot` and `slip`. A table of six rows or fewer on a page without a `slip` sets its rows wider apart, so a short document fills its sheet; pass `airy: false` where the page holds more than the table, as a quote with extras does. `summary` is a last row under a strong rule, one cell for each column, for a sum under its own column:

```typst
#kit.items-table(d.days, kit.date-column(), kit.description-column(key: "task", detail: "note"),
  kit.quantity-column(heading: "Hours", key: "hours"),
  summary: (none, [Total], kit.quantity(d.days.map(day => day.hours).sum(default: 0))))
```

A column is **`column(heading, cell, width: auto, align: left, figure: none)`**, where `cell` is a function of `(row, index)`. `heading` is a string or content. A cell function may return `none` for an empty cell. A `width` in `fr` is a share of the space left, for text; a length is where the column starts, and it grows when a cell or a word of the heading is wider; `auto` grows from nothing. `figure` is a function of `(row, index)` that gives the number a cell prints; a column that has one aligns on the decimal mark, its `summary` cell included, which is then a string from `quantity` in the English style. `quantity-column` has one. Five are ready-made:

| Column | Prints |
| --- | --- |
| `description-column(heading: "Description", key: "description", detail: "detail", width: 1fr)` | The text at `key`, with the text at `detail` beneath |
| `date-column(heading: "Date", key: "date", format: dates.ledger, width: widths.date)` | The day at `key` |
| `quantity-column(heading: "Qty", key: "quantity", style: "en", width: widths.quantity)` | The number at `key`; a blank `number?`, such as a quantity back-ordered, prints nothing |
| `money-column(heading, key, format, exact: false, width: widths.rate)` | The amount at `key` through `format`; `exact: true` for a unit rate |
| `amount-column(amounts, format, heading: "Amount", opens: "rate", width: widths.amount)` | `amounts.at(index)`, computed by the plate; a click opens the row's `opens` |

A column of your own prints a field with `qm.ink(row, "key")`. Where it prints something computed, wrap it in **`claim(row, key, body)`**, which is `qm.region(row.at("$path") + key, body)`: every row carries its own address under `$path`, and the claim is what makes a click on the cell open the row's field.

```typst
kit.column("Charge", align: right, width: kit.widths.rate,
  (row, i) => if row.amount >= 0 { kit.claim(row, "amount", money(row.amount)) })
```

## Totals and the closing

**`totals(..rows, width: auto)`** stacks **`total-row(name, value, kind: "plain")`** rows. `kind` is `plain`, `credit` (in the accent, for a discount or a payment), `sum` (a sum on the way to another, under a hairline), `total` (the figure the block comes to, in the serif under a strong rule) or `due` (what is owed, under a hairline). A `none` row is left out. The block is `aside` wide, and follows the table's number columns when they grow. Under a table that ends in more than three number columns, such as a timesheet's days, it counts the last three, so the totals and the foot keep to the right half of the page; `width` sets it by hand. **`on-aside(draw)`** calls `draw` with that width, for a part of the plate's own that stands on the same line; put it in the table's `closing`.

**`sum-rows(sums, format, style: "en", labels: (:), claims: (:))`** returns the rows for what `sums` returned, and prints only those that say something: a subtotal where a discount or a tax follows, a balance where something was paid, "Credit balance" where the balance is below zero. The figure the document asks for stands in the serif: the balance where one is left, else the total. A `balance` label of `none` leaves a balance out. `labels` replaces any of `subtotal`, `discount`, `tax`, `total`, `paid`, `settled`, `balance`, `credit`. `claims` names the field a click on each row opens: `amounts` (default `"items"`), `discount` (`"discount_rate"`), `tax` (`"tax_rate"`), `paid` (`"amount_paid"`), `settled` (`"status"`); pass `none` for one your schema lacks.

```typst
#kit.totals(..kit.sum-rows(sums, money, labels: (tax: qm.ink(d, "tax_label"))))

#kit.totals(
  kit.total-row[Opening balance][#money(opening)],
  kit.total-row(kind: "total")[Closing balance][#money(closing)],
)
```

**`taxed-totals(sums, format, ..rows, style: "en", label: auto, none-taxed: "–", headings: (:), labels: (:), claims: (:))`** draws the totals for what `sums-by-rate` returned: the subtotal and the discount where there is one, a small table of each rate with its taxable amount and its tax, summed where there are several, then the total and what was paid. `label` is a function of a group that prints its rate, for a plate that names an untaxed supply; `none-taxed` stands in that supply's tax column. `headings` words the three columns (`rate`, `base`, `tax`), and its `sum` labels the row that adds up several rates, which has no label without it; `labels` and `claims` are those of `sum-rows`. Any `total-row`s passed as `..rows` follow the rest.

```typst
#let owed = kit.sums-by-rate(amounts, d.items.map(row => row.vat_rate), currency: "CHF")
#kit.taxed-totals(owed, money, headings: (rate: "VAT rate", tax: "VAT"))
```

**`closing(note: none, totals: none, note-title: "Notes", room: none)`** is what follows the last row: a note on the left under its label, the totals on the right. Pass it to `items-table` as `closing`. A blank note prints no label. `room` is a second `totals`, never printed, whose height the block keeps free: pass the tallest the totals could become, as the invoice passes its paid totals, and a change of status moves no page break. A note taller than the room makes the block taller, and one longer than a page runs on to the next, so it never prints over the foot.

**`foot(..cells, columns: auto, ruled: true)`** is the row of facts under a strong rule that closes the last page. `ruled: false` leaves the rule out, where the lines above it are there to write on. Blank cells are left out, each with its column, and with no cell there is no foot. Two cells sit on the grid, the second on the `aside` line. Three share the width; where the third is a QR code, pass `columns: (1fr, 1fr, auto)` to set it on the right margin.

**`signature(label, name: none, title: none, date: none, open: false, labels: (:))`** is a line to sign on under a label: a rule for the signature beside a rule for the day, with the signer's `name` and `title` beneath. It fills its cell; give it to `foot`, or set two side by side in a `foot` of two cells. A `date` prints on its rule; without one the rule is left to be written on. `labels` replaces the two captions, `name` and `date`.

```typst
#kit.foot(
  kit.fact[Questions][#qm.ink(d, "from.email")],
  kit.signature("Approved by", name: qm.ink(d, "approver"), open: d.items.len() > 0),
)
```

A signature line prints only where there is a signer or something to sign. With `name` and `title` both blank it is `none`, so the blank form prints no line. Where the writer cannot know who will sign, pass `open:` as whether the document has anything to sign, usually `d.items.len() > 0`; the line then prints over the captions "Name" and "Date". Never pass a bare `open: true` on a document whose blank prints nothing.

## Blank forms

Every member's blank is a **document** blank unless its brief says otherwise: with nothing typed, the page prints nothing the writer did not type, so no label stands over an empty space. The kit carries the rule, provided the plate keeps to three habits.

1. Print every labelled value through `fact`, `party`, `headline` or `amount-due`. Each is `none` when its value is blank, and `facts`, `stacked`, `foot` and `closing` close up around a `none`. `kit.fact[Reference][#qm.ink(d, "reference")]` needs no `if`, and neither does a `qm.region` round a `none`. A drawn line counts as a value, so a line to sign on is `signature`, never a `line` inside a `fact`.
2. Guard what is computed. A sum over no rows is a real `0.00`, so print a figure only when there are rows: `figure: if d.items.len() > 0 { .. }`. `due-date` and `terms-words` are already `none` while their field is blank.
3. Read a variant's fields only inside the branch that selects it: `qm.ink(d, "status.paid_on", ..)` stops the render unless `status` is `paid`.

Then render `--blank` and look at it. The blank receipt below prints the word, the day it was received (its default is today) and nothing else.

## Clicks

Print a field with `qm.ink` and it opens on a click. The kit's columns, `party`, `amount-due` and `sum-rows` do so, or claim what they compute with `qm.region`. Their claims default to the shared field names, so a plate whose schema lacks one (`items`, `currency`, `discount_rate`, `tax_rate`, `amount_paid`, `status`) renames it through `claims`, or passes `none`; a claim on a field the schema does not declare stops the render. Content a plate passes in keeps whatever links it carries. `quillmark check --regions` lists what no click reaches.

## A complete sibling

A receipt, whole: the schema takes its shared fields from the invoice, and the plate is forty-odd lines. It passes `quillmark check --strict`, its blank prints no orphan label, and every filled field opens on a click.

`Quill.yaml`:

```yaml
quill:
  name: receipt
  version: "0.1.0"
  backend: typst
  description: A receipt for a payment, itemised, with the tax and the total computed
  author: Quillmark Gallery
  license: Apache-2.0
  requires: ">=0.154"

schema:
  main:
    title: Receipt
    description: One receipt for a payment received. Write what was paid for; the page computes each amount, the tax and the total.
    fields:
      number:
        type: text
        title: Receipt number
        max: 24
        example: RCT-2026-031
        description: Your own number for this receipt, such as RCT-2026-031.
      received:
        type: date
        default: today
        example: 2026-03-02
        description: The day the payment arrived, as YYYY-MM-DD, or today.
      method:
        type: text
        title: Paid by
        max: 40
        example: Bank transfer
        description: How the payment was made, such as Bank transfer, Card or Cash. Leave blank to print none.
      items:
        type: array
        title: Line items
        description: What was paid for, one row each. A row's amount is its quantity times its rate.
        max: 40
        ui:
          layout: table
        items:
          type: object
          properties:
            description:
              type: text
              max: 120
              description: What was sold, in a few words.
            detail:
              type: text
              max: 160
              default: ""
              description: A second, smaller line under the description. Leave blank for none.
            quantity:
              type: number
              default: 1
              description: How many units, hours or days.
            rate:
              type: number
              description: The price of one unit, before tax.
        example:
          - { description: Holiday gift box, detail: Structural design and artwork, quantity: 1, rate: 2400 }
          - { description: Gift tag set, detail: Four designs, quantity: 4, rate: 85 }
      currency:
        type: enum
        values: [USD, EUR, GBP, CAD, AUD, NZD, CHF, JPY, CNY, INR, SGD, HKD, MXN, BRL, SEK, NOK, DKK, PLN, ZAR]
        default: USD
        description: The ISO 4217 code of the currency every amount is in.
      tax_rate:
        type: number
        title: Tax rate (%)
        min: 0
        max: 100
        default: 0
        example: 6
        description: A percentage added to the subtotal, such as 6. Leave at 0 for no tax line.
      paper:
        type: enum
        values: [us_letter, a4]
        default: us_letter
        description: The paper size the receipt is printed on.
      bill_to:
        type: object
        title: Received from
        description: Who paid.
        properties:
          name:
            type: text
            max: 80
            example: Birdorbs Paper Company
            description: The payer's business or personal name.
          address:
            type: text
            shape: lines
            max: 240
            description: The payer's address, one line each.
            example: |
              12 Kestrel Business Park
              Serifton, PA
      from:
        type: object
        title: From
        description: Your business.
        properties:
          name:
            type: text
            max: 60
            example: Birdorbs Design Studio
            description: Your business or personal name. Its initials draw the monogram.
          address:
            type: text
            shape: lines
            max: 240
            description: Your address, one line each.
            example: |
              214 Baseline Street, Suite 3
              Serifton, PA
          email:
            type: text
            max: 80
            example: accounts@design.birdorbs.example
            description: Where the payer sends questions.
```

`plate.typ`:

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit

#let d = qm.data

#let currency = if d.currency != "" { d.currency } else { "USD" }
#let money = kit.money.with(currency: currency)
#let amounts = kit.line-amounts(d.items, currency: currency)
#let sums = kit.sums(amounts, currency: currency, tax-rate: d.tax_rate)
#let itemised = d.items.len() > 0

#show: kit.sheet.with(
  paper: d.paper,
  title: if d.number != "" { "Receipt " + qm.str(d.number) } else { "Receipt" },
  author: qm.str(d.from.name),
  sender: qm.ink(d, "from.name"),
  running-title: if d.number != "" [Receipt #qm.ink(d, "number")] else [Receipt],
)

#kit.band({
  kit.masthead(
    "Receipt",
    number: qm.ink(d, "number"),
    name: qm.ink(d, "from.name"),
    initials: kit.initials(qm.str(d.from.name)),
    details: qm.ink(d, "from.address"),
  )
  kit.facts(
    columns: (kit.tracks.party, kit.tracks.fact, kit.tracks.fact),
    kit.fact[Received from][#kit.party(d.bill_to)],
    kit.fact[Received][#qm.ink(d, "received", kit.dates.short)],
    kit.fact[Paid by][#qm.ink(d, "method")],
    figure: if itemised {
      kit.headline[Amount paid · #qm.region("currency", currency)][#qm.region("items", money(sums.total))]
    },
  )
})

#kit.items-table(
  d.items,
  kit.description-column(),
  kit.quantity-column(),
  kit.money-column("Rate", "rate", money, exact: true),
  kit.amount-column(amounts, money),
  closing: kit.closing(
    totals: if itemised { kit.totals(..kit.sum-rows(sums, money, labels: (total: "Total paid"))) },
  ),
  foot: kit.foot(kit.fact[Questions][#qm.ink(d, "from.email")]),
)
```

`provenance.yaml` names the kit, and `npm run kits` brings the package:

```yaml
origin: original
kit: billing
blank: document
licence:
  layout: Apache-2.0
  example: MIT-0
third_party_files: []
fonts: []
packages:
  - { name: money-kit, version: 0.1.0, licence: Apache-2.0, source: kits/money/package }
  - { name: billing-kit, version: 0.1.0, licence: Apache-2.0, source: kits/billing/package }
recheck: none
```

## Word

Word keeps the band, the table with its repeating header, the totals and the page count. It moves the `foot` up under the closing, since nothing in Word pins a block to the bottom of a page, carries a `stamp` as a picture, and shows medium weight as regular. The two rules of a `signature` meet in one line. A `slip` and a `window-head` are placed by measure and belong to the PDF.

## Fonts

| Family | Files | Licence |
| --- | --- | --- |
| Figtree 2.001 | Regular, Italic, Medium, SemiBold, Bold | OFL 1.1, `package/fonts/OFL-Figtree.txt` |
| Instrument Serif 1.000 | Regular, Italic | OFL 1.1, `package/fonts/OFL-InstrumentSerif.txt` |

Both carry `$`, `€`, `£` and `¥`, and the Latin of western, central and northern Europe (German, French, Polish, Czech and the Nordic languages render whole). Neither carries Greek, Cyrillic or CJK. Cyrillic and CJK draw empty boxes. Greek prints from the engine's fallback face, Noto Sans Math, which looks foreign beside Figtree and has no semibold, except that a word opening with an accented letter (Άννα, Έλλη) draws empty boxes. The engine warns of every empty box with `typst::missing_glyph`, naming the characters; Greek that prints in the fallback face raises no warning, so look at the page.
