#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit

#let d = qm.data

// Kept under the credit, so the stamp clears the table where the band is short.
#let stamp-room = 7 * kit.unit

#let currency = if d.currency != "" { d.currency } else { "USD" }
#let money = kit.money.with(currency: currency)
#let refunded = d.settlement.value == "refunded"

#let amounts = kit.line-amounts(d.items, currency: currency)
#let sums(settled) = kit.sums(
  amounts,
  currency: currency,
  discount-rate: d.discount_rate,
  tax-rate: d.tax_rate,
  settled: settled,
)
#let credit = sums(refunded)

#if d.issued != none and d.invoice_issued != none and d.invoice_issued > d.issued {
  qm.warn("invoice_issued", "This day is after the credit note is issued.")
}

#let sender = qm.str(d.from.name)
#let itemised = d.items.len() > 0

#show: kit.sheet.with(
  paper: d.paper,
  title: if d.number != "" { "Credit note " + qm.str(d.number) } else { "Credit note" },
  author: sender,
  sender: qm.ink(d, "from.name"),
  running-title: if d.number != "" [Credit note #qm.ink(d, "number")] else [Credit note],
)

#let credited = {
  qm.region("invoice_number", qm.ink(d, "invoice_number"))
  let day = qm.ink(d, "invoice_issued", kit.dates.short)
  if d.invoice_number != "" and d.invoice_issued != none [ #box[of #day]] else { day }
}

#kit.band({
  kit.masthead(
    "Credit note",
    number: qm.ink(d, "number"),
    name: qm.ink(d, "from.name"),
    initials: kit.initials(sender),
    mark: qm.image.with(d.from, "logo", decorative: true),
    details: kit.lines(qm.ink(d, "from.address"), qm.ink(d, "from.tax_id")),
  )
  kit.facts(
    columns: (kit.tracks.party, 2 * kit.tracks.fact + 2 * kit.unit),
    kit.fact[Credit to][#kit.party(d.bill_to)],
    kit.stacked(
      kit.fact[For invoice][#credited],
      kit.fact[Issued][#qm.ink(d, "issued", kit.dates.short)],
    ),
    figure: if itemised {
      kit.headline(
        [Total credit · #qm.region("currency", currency)],
        qm.region("items", money(credit.total)),
        note: qm.region("settlement", if d.settlement.value == "on_account" [Held on your account] else if d.settlement.value == "off_invoice" [Taken off the invoice]),
      )
      if refunded { v(stamp-room) }
    },
    stamp: if refunded and itemised {
      move(dy: -stamp-room, qm.region("settlement", kit.stamp("Refunded", detail: if d.settlement.refunded_on != none {
        d.settlement.refunded_on.display(kit.dates.short)
      })))
    },
  )
})

#let totals(sums) = kit.totals(..kit.sum-rows(sums, money, claims: (settled: "settlement"), labels: (
  tax: if d.tax_label != "" { qm.ink(d, "tax_label") } else { "Tax" },
  total: "Total credit",
  settled: "Refunded",
  balance: "Credit remaining",
)))

#let given = if itemised {
  if d.settlement.value == "on_account" [Held on your account, to set against what you owe.]
  else if d.settlement.value == "off_invoice" [
    Taken off what you still owe on #if d.invoice_number != "" [invoice #qm.ink(d, "invoice_number")] else [the invoice].
  ]
  else if refunded [
    Sent back to you#if d.settlement.refunded_on != none [ on #qm.ink(d, "settlement.refunded_on", kit.dates.long)]#if d.settlement.method != "" [ (#qm.ink(d, "settlement.method"))].
  ]
}

#if d.reason != "" { block(below: 4 * kit.unit, kit.fact[Reason][#text(font: kit.font.serif, size: kit.size.lead, qm.ink(d, "reason"))]) }

#kit.items-table(
  d.items,
  kit.description-column(),
  kit.quantity-column(),
  kit.money-column("Rate", "rate", money, exact: true),
  kit.amount-column(amounts, money, heading: "Credit"),
  closing: kit.closing(
    note: d.at("$body", default: ""),
    totals: if itemised { totals(credit) },
    room: if itemised { totals(sums(true)) },
  ),
  foot: kit.foot(
    kit.fact[How the credit is given][#qm.region("settlement", given)],
    kit.fact[Questions][#kit.lines(qm.ink(d, "from.email"), qm.ink(d, "from.phone"), qm.ink(d, "from.website"))],
  ),
)
