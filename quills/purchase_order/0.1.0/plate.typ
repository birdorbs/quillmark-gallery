#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit

#let d = qm.data

#let line-column = 0.35in
// The band's first column, of a fixed width so that a blank fact moves none of the others off the grid.
#let party-column = kit.tracks.party-fixed

#let currency = if d.currency != "" { d.currency } else { "USD" }
#let money = kit.money.with(currency: currency)

#let amounts = kit.line-amounts(d.items, currency: currency)
#let sums = kit.sums(amounts, currency: currency, discount-rate: d.discount_rate, tax-rate: d.tax_rate)

#let sender = qm.str(d.from.name)
#let itemised = d.items.len() > 0

#show: kit.sheet.with(
  paper: d.paper,
  title: if d.number != "" { "Purchase order " + qm.str(d.number) } else { "Purchase order" },
  author: sender,
  sender: qm.ink(d, "from.name"),
  running-title: if d.number != "" [Purchase order #qm.ink(d, "number")] else [Purchase order],
)

#kit.band({
  kit.masthead(
    "Purchase order",
    number: qm.ink(d, "number"),
    name: qm.ink(d, "from.name"),
    initials: kit.initials(sender),
    mark: qm.image.with(d.from, "logo", decorative: true),
    details: kit.lines(qm.ink(d, "from.address"), qm.ink(d, "from.tax_id")),
  )
  kit.facts(
    columns: (party-column, 1fr),
    kit.fact[Supplier][#kit.party(d.to)],
    kit.fact[Deliver to][#kit.party(d.ship_to)],
    figure: if itemised {
      kit.headline[Order total · #qm.region("currency", currency)][#qm.region("items", money(sums.total))]
    },
  )
  kit.facts(
    // The first fact there is takes the wide column, so the next stands under "Deliver to".
    columns: (
      party-column,
      if d.quote_number != "" { kit.tracks.fact } else { party-column },
      if d.quote_number != "" or d.issued != none { kit.tracks.fact } else { party-column },
      kit.tracks.figure,
    ),
    kit.fact[Your quote][#qm.region("quote_number", qm.ink(d, "quote_number"))],
    kit.fact[Issued][#qm.ink(d, "issued", kit.dates.short)],
    kit.fact[Deliver by][#qm.ink(d, "deliver_by", kit.dates.short)],
    kit.fact[Terms][#qm.region("terms", kit.terms-words(d.terms))],
  )
})

#if d.terms.value == "other" and d.terms.days == none {
  qm.warn("terms.days", "Type the number of days, or the page prints no terms.")
}
#if d.issued != none and d.deliver_by != none and d.deliver_by < d.issued {
  qm.warn("deliver_by", "This day is before the order is issued.")
}
#for row in d.items.filter(row => row.rate == 0) {
  qm.warn(row.at("$path") + "rate", "This line is ordered at no price. Type the agreed price of one unit, or leave it if the line is free.")
}
#if itemised and sums.total <= 0 and d.items.all(row => row.rate != 0) {
  qm.warn("items", "The order comes to nothing or less. Check the quantities and the reductions.")
}

#let contact = kit.lines(qm.ink(d, "from.email"), qm.ink(d, "from.phone"))
#let approval = kit.signature(
  "Authorized by",
  name: qm.ink(d, "approval.name"),
  title: qm.ink(d, "approval.title"),
  open: itemised,
  labels: (name: "Name and signature"),
)

#kit.items-table(
  d.items,
  kit.column("Line", width: line-column, (row, i) => kit.claim(row, "description", str(i + 1))),
  kit.description-column(),
  kit.quantity-column(),
  kit.money-column("Rate", "rate", money, exact: true),
  kit.amount-column(amounts, money),
  closing: kit.closing(
    note-title: "Instructions",
    note: d.at("$body", default: ""),
    totals: if itemised {
      kit.totals(..kit.sum-rows(sums, money, labels: (
        tax: if d.tax_label != "" { qm.ink(d, "tax_label") } else { "Tax" },
        total: "Order total",
      )))
    },
  ),
  foot: kit.foot(
    // Alone in the foot, the signature keeps its place on the totals' line.
    if contact != none { kit.fact[Invoices and questions][#contact] } else if approval != none { box() },
    approval,
  ),
)
