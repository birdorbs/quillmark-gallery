#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit

#let d = qm.data

#let currency = if d.currency != "" { d.currency } else { "USD" }
#let money = kit.money.with(currency: currency)
#let paid = d.status.value == "paid"

#let amounts = kit.line-amounts(d.items, currency: currency)
#let sums(settled) = kit.sums(
  amounts,
  currency: currency,
  discount-rate: d.discount_rate,
  tax-rate: d.tax_rate,
  paid: d.amount_paid,
  settled: settled,
)
#let owed = sums(paid)
#let credited = owed.balance < 0
#let due = if not credited { kit.due-date(d.issued, d.terms) }
#if d.terms.value == "other" and d.terms.days == none {
  qm.warn("terms.days", "Type the number of days, or the page prints no due date.")
}

// Kept under the amount at every status, so a stamp clears the table and moves nothing.
#let stamp-room = 2 * kit.unit

#let sender = qm.str(d.from.name)
#let itemised = d.items.len() > 0

#show: kit.sheet.with(
  paper: d.paper,
  title: if d.number != "" { "Invoice " + qm.str(d.number) } else { "Invoice" },
  author: sender,
  sender: qm.ink(d, "from.name"),
  running-title: if d.number != "" [Invoice #qm.ink(d, "number")] else [Invoice],
)

#let mark = if paid {
  kit.stamp("Paid", detail: if d.status.paid_on != none { d.status.paid_on.display(kit.dates.short) })
} else if d.status.value == "draft" {
  kit.stamp("Draft", tone: kit.palette.muted)
}

#kit.band({
  kit.masthead(
    "Invoice",
    number: qm.ink(d, "number"),
    name: qm.ink(d, "from.name"),
    initials: kit.initials(sender),
    mark: qm.image.with(d.from, "logo", decorative: true),
    details: kit.lines(qm.ink(d, "from.address"), qm.ink(d, "from.tax_id")),
  )
  kit.facts(
    columns: (kit.tracks.party, kit.tracks.fact, kit.tracks.fact),
    kit.fact[Billed to][#kit.party(d.bill_to)],
    kit.stacked(
      kit.fact[Issued][#qm.ink(d, "issued", kit.dates.short)],
      kit.fact[Reference][#qm.ink(d, "reference")],
    ),
    kit.stacked(
      kit.fact[Due][#qm.region("terms", if due != none { due.display(kit.dates.short) })],
      kit.fact[Terms][#qm.region("terms", kit.terms-words(d.terms))],
    ),
    figure: if itemised {
      let settled = owed.paid != 0 and mark == none
      kit.amount-due(owed.balance, money, currency: currency, settled: settled)
      if not settled or owed.balance != 0 { v(stamp-room) }
    },
    stamp: if mark != none { move(dy: -stamp-room - kit.unit / 2, qm.region("status", mark)) },
  )
})

#let totals(sums) = kit.totals(..kit.sum-rows(sums, money, labels: (
  tax: if d.tax_label != "" { qm.ink(d, "tax_label") } else { "Tax" },
  settled: if paid [Paid #qm.ink(d, "status.paid_on", kit.dates.short)] else [Paid],
)))

#let contact = kit.lines(qm.ink(d, "from.email"), qm.ink(d, "from.phone"), qm.ink(d, "from.website"))

#kit.items-table(
  d.items,
  kit.description-column(),
  kit.quantity-column(),
  kit.money-column("Rate", "rate", money, exact: true),
  kit.amount-column(amounts, money),
  closing: kit.closing(
    note: d.at("$body", default: ""),
    totals: if itemised { totals(owed) },
    room: if itemised { totals(sums(true)) },
  ),
  foot: kit.foot(
    kit.fact[Payment details][#qm.ink(d, "payment_details")],
    kit.fact[Questions][#contact],
  ),
)
