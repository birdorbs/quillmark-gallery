#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit

#let d = qm.data

// Kept under the amount, so the stamp clears the table where the band is short.
#let stamp-room = 6 * kit.unit

#let currency = if d.currency != "" { d.currency } else { "USD" }
#let money = kit.money.with(currency: currency)
#let round = kit.round-money.with(currency: currency)

#let itemised = d.items.len() > 0
#let amounts = kit.line-amounts(d.items, currency: currency)
#let sums = kit.sums(amounts, currency: currency, discount-rate: d.discount_rate, tax-rate: d.tax_rate)

#let earlier = round(d.paid_earlier)
#let received = if d.amount_received != none { round(d.amount_received) } else if itemised { calc.max(0, round(sums.total - earlier)) }
#let balance = if itemised { round(sums.total - earlier - received) }
#if received == none and d.bill_to.name != "" {
  qm.warn("amount_received", "Type the amount received, or list what was paid for.")
}
#let covered = itemised and earlier > 0 and earlier >= sums.total
#if received == 0 and not covered {
  qm.warn("amount_received", "The amount received comes to nothing. Type what was paid, or check the line items.")
}
#if not itemised {
  for (field, name) in (tax_rate: "tax", discount_rate: "discount") {
    if d.at(field) > 0 {
      qm.warn(field, "The " + name + " applies to line items, and there are none. List what was paid for to print it.")
    }
  }
}
#if earlier > 0 and not itemised {
  qm.warn("paid_earlier", "An earlier payment counts against the line items, and there are none.")
}
#if covered {
  qm.warn("paid_earlier", "What was paid before covers the whole total, so nothing was left for this payment. Do not count this payment here.")
}
#let settled = itemised and balance <= 0 and received > 0

#let sender = qm.str(d.from.name)

#show: kit.sheet.with(
  paper: d.paper,
  title: if d.number != "" { "Receipt " + qm.str(d.number) } else { "Receipt" },
  author: sender,
  sender: qm.ink(d, "from.name"),
  running-title: if d.number != "" [Receipt #qm.ink(d, "number")] else [Receipt],
)

#kit.band({
  kit.masthead(
    "Receipt",
    number: qm.ink(d, "number"),
    name: qm.ink(d, "from.name"),
    initials: kit.initials(sender),
    mark: qm.image.with(d.from, "logo", decorative: true),
    details: kit.lines(qm.ink(d, "from.address"), qm.ink(d, "from.tax_id")),
  )
  kit.facts(
    columns: (kit.tracks.party, kit.tracks.fact, kit.tracks.fact),
    kit.fact[Received from][#kit.party(d.bill_to)],
    kit.stacked(
      kit.fact[Received on][#qm.ink(d, "received", kit.dates.short)],
      kit.fact[For invoice][#qm.region("invoice_number", qm.ink(d, "invoice_number"))],
    ),
    kit.stacked(
      kit.fact[Method][#qm.region("method", qm.ink(d, "method"))],
      kit.fact[Payment ref.][#qm.region("payment_reference", qm.ink(d, "payment_reference"))],
    ),
    figure: if received != none {
      kit.headline(
        [Amount received · #qm.region("currency", currency)],
        qm.region("amount_received", money(received)),
        note: if itemised and balance != 0 {
          qm.region("items")[#money(calc.abs(balance)) #if balance > 0 [left to pay] else [in credit]]
        },
      )
      if settled { v(stamp-room) }
    },
    stamp: if settled { move(dy: -stamp-room, qm.region("amount_received", kit.stamp("Paid", detail: if balance == 0 { "In full" }))) },
  )
})

#let totals = kit.totals(
  ..kit.sum-rows(sums, money, labels: (tax: if d.tax_label != "" { qm.ink(d, "tax_label") } else { "Tax" })),
  ..if itemised and (earlier > 0 or balance != 0) {
    (
      if earlier > 0 { kit.total-row(kind: "credit")[Paid earlier][#qm.region("paid_earlier", money(-earlier))] },
      kit.total-row(kind: "credit")[This payment][#qm.region("amount_received", money(-received))],
      kit.total-row(kind: "due", if balance < 0 [Credit balance] else [Balance left], qm.region("items", money(calc.abs(balance)))),
    )
  },
)

#kit.items-table(
  d.items,
  kit.description-column(),
  kit.quantity-column(),
  kit.money-column("Rate", "rate", money, exact: true),
  kit.amount-column(amounts, money),
  closing: kit.closing(note: d.at("$body", default: ""), totals: if itemised { totals }),
  foot: kit.foot(
    kit.fact[Received by][#qm.ink(d, "received_by")],
    kit.fact[Questions][#kit.lines(qm.ink(d, "from.email"), qm.ink(d, "from.phone"), qm.ink(d, "from.website"))],
  ),
)
