#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit

#let d = qm.data

#let currency = if d.currency != "" { d.currency } else { "USD" }
#let money = kit.money.with(currency: currency)
#let paid = d.status.value == "paid"

#let amounts = kit.line-amounts(d.items, currency: currency)

// A line with no rate of its own takes the invoice's. Lines that all come to one rate read as a
// plain invoice; unlike ones get a column for the rate and a sum for each.
#let rates = d.items.map(row => float(if row.tax_rate != none { row.tax_rate } else { d.tax_rate }))
#let mixed = rates.dedup().len() > 1
#let figured = (currency: currency, discount-rate: d.discount_rate, paid: d.amount_paid, settled: paid)
#let owed = if mixed { kit.sums-by-rate(amounts, rates, ..figured) } else {
  kit.sums(amounts, tax-rate: rates.at(0, default: 0), ..figured)
}
#let tax = if d.tax_label != "" { qm.ink(d, "tax_label") } else { "Tax" }
#let credited = owed.balance < 0
#let due = if not credited { kit.due-date(d.issued, d.terms) }
#if d.terms.value == "other" and d.terms.days == none {
  qm.warn("terms.days", "Type the number of days, or the page prints no due date.")
}

#let sender = qm.str(d.from.name)
#let itemised = d.items.len() > 0

#show: kit.sheet.with(
  paper: d.paper,
  title: if d.number != "" { "Invoice " + qm.str(d.number) } else { "Invoice" },
  author: sender,
  sender: qm.ink(d, "from.name"),
  running-title: if d.number != "" [Invoice #qm.ink(d, "number")] else [Invoice],
)

#let status = if paid {
  let day = d.status.paid_on
  [Paid#if day != none [ #day.display(kit.dates.short)]]
} else if d.status.value == "draft" [Draft] else if itemised and owed.paid != 0 and owed.balance == 0 [Paid in full]

#kit.head({
  kit.masthead(
    "Invoice",
    number: qm.ink(d, "number"),
    status: if status != none { qm.region("status", status) },
    name: qm.ink(d, "from.name"),
    mark: qm.image.with(d.from, "logo", decorative: true),
    details: kit.lines(qm.ink(d, "from.address"), qm.ink(d, "from.tax_id")),
  )
  kit.facts(
    kit.fact[Bill to][#kit.party(d.bill_to)],
    kit.particulars(
      kit.particular[Invoice date][#qm.ink(d, "issued", kit.dates.short)],
      kit.particular[Supply date][#qm.ink(d, "tax_details.supplied", kit.dates.short)],
      kit.particular[Reference][#qm.ink(d, "reference")],
      kit.particular[Terms][#qm.region("terms", kit.terms-words(d.terms))],
      kit.particular[Due date][#qm.region("terms", if due != none { due.display(kit.dates.short) })],
      if itemised { kit.amount-due(owed.balance, money, currency: currency) },
    ),
  )
})

#let contact = kit.lines(qm.ink(d, "from.email"), qm.ink(d, "from.phone"), qm.ink(d, "from.website"))

#kit.items-table(
  d.items,
  kit.description-column(),
  kit.quantity-column(),
  kit.money-column("Rate", "rate", money, exact: true),
  ..if mixed {
    (kit.column(tax, width: kit.widths.quantity, align: right, (row, i) => {
      kit.claim(row, "tax_rate", kit.percent(rates.at(i)))
    }),)
  },
  kit.amount-column(amounts, money),
  closing: kit.closing(
    remark: kit.fact(tax, qm.ink(d, "tax_details.note")),
    note: d.at("$body", default: ""),
    totals: if itemised {
      let labels = (tax: tax, settled: if paid [Paid #qm.ink(d, "status.paid_on", kit.dates.short)] else [Paid])
      if mixed {
        kit.taxed-totals(owed, money, headings: (rate: [#tax rate], tax: tax, sum: "All rates"), labels: labels)
      } else { kit.totals(..kit.sum-rows(owed, money, labels: labels)) }
    },
  ),
  foot: kit.foot(
    kit.fact[Payment details][#qm.ink(d, "payment_details")],
    kit.fact[Questions][#contact],
  ),
)
