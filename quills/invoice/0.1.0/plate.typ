#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit

#let d = qm.data

#let long-date = "[month repr:long] [day padding:none], [year]"
#let stamp-date = "[month repr:short] [day padding:none] [year]"
#let term-days = (due_on_receipt: 0, net_7: 7, net_14: 14, net_15: 15, net_30: 30, net_45: 45, net_60: 60, net_90: 90)
#let term-words(id) = if id == "due_on_receipt" { "Due on receipt" } else { "Net " + str(term-days.at(id)) }

#let currency = if d.currency != "" { d.currency } else { "USD" }
#let money = kit.money.with(currency: currency)
#let round = kit.round-money.with(currency: currency)

#let amounts = kit.line-amounts(d.items, currency: currency)
#let subtotal = round(amounts.sum(default: 0))
#let discount = round(subtotal * d.discount_rate / 100)
#let tax = round((subtotal - discount) * d.tax_rate / 100)
#let total = round(subtotal - discount + tax)
#let paid = d.status.value == "paid"
#let settled = if paid { calc.max(0, round(total - d.amount_paid)) } else { 0 }
#let balance = round(total - d.amount_paid - settled)
#let due = if d.issued != none and d.terms != "" { d.issued + duration(days: term-days.at(d.terms)) }

#let sender = qm.str(d.from.name)
#let billed = d.bill_to.name != "" or d.bill_to.attention != "" or d.bill_to.address != ""
#let itemised = d.items.len() > 0
#let noted = d.at("$body", default: "") != ""

#show: kit.sheet.with(
  paper: d.paper,
  title: if d.number != "" { "Invoice " + qm.str(d.number) } else { "Invoice" },
  author: sender,
  sender: qm.ink(d, "from.name"),
  running-title: if d.number != "" [Invoice #qm.ink(d, "number")] else [Invoice],
)

#kit.band({
  kit.masthead(
    "Invoice",
    number: qm.ink(d, "number"),
    name: qm.ink(d, "from.name"),
    initials: kit.initials(sender),
    mark: qm.image(d.from, "logo", decorative: true, height: 5 * kit.unit),
    details: kit.lines(qm.ink(d, "from.address"), qm.ink(d, "from.tax_id")),
  )
  kit.facts(
    columns: (1.4fr, 1fr, 1fr, 1.5fr),
    if billed {
      kit.fact[Billed to][
        #set par(leading: 0.55em)
        #kit.lines(
          if d.bill_to.name != "" { text(weight: "semibold", qm.ink(d, "bill_to.name")) },
          qm.ink(d, "bill_to.attention"),
          if d.bill_to.address != "" { text(fill: kit.muted, qm.ink(d, "bill_to.address")) },
        )
      ]
    },
    stack(
      spacing: 2 * kit.unit,
      ..if d.issued != none { (kit.fact[Issued][#qm.ink(d, "issued", long-date)],) },
      ..if d.reference != "" { (kit.fact[Reference][#qm.ink(d, "reference")],) },
    ),
    stack(
      spacing: 2 * kit.unit,
      ..if due != none { (kit.fact[Due][#qm.region("terms", due.display(long-date))],) },
      ..if d.terms != "" { (kit.fact[Terms][#qm.region("terms", term-words(d.terms))],) },
    ),
    if itemised {
      kit.fact[Amount due · #qm.region("currency", currency)][
        #kit.fit(qm.region("items", text(font: kit.serif, size: kit.size.figure, fill: kit.accent, money(balance))))
        #if paid { block(above: kit.unit, text(size: kit.size.small, fill: kit.muted)[Paid in full]) }
      ]
    },
  )
})

#let adjusted = d.discount_rate != 0 or d.tax_rate != 0
#let received = d.amount_paid != 0 or settled != 0

#let summary = kit.totals(
  if adjusted { kit.total-row[Subtotal][#qm.region("items", money(subtotal))] },
  if d.discount_rate != 0 {
    kit.total-row(kind: "credit")[Discount (#qm.region("discount_rate", kit.percent(d.discount_rate)))][#qm.region("discount_rate", money(-discount))]
  },
  if d.tax_rate != 0 {
    kit.total-row[#if d.tax_label != "" { qm.ink(d, "tax_label") } else [Tax] (#qm.region("tax_rate", kit.percent(d.tax_rate)))][#qm.region("tax_rate", money(tax))]
  },
  kit.total-row(kind: "total")[Total][#qm.region("items", money(total))],
  if d.amount_paid != 0 {
    kit.total-row(kind: "credit")[Paid to date][#qm.region("amount_paid", money(-d.amount_paid))]
  },
  if paid and settled != 0 {
    kit.total-row(kind: "credit")[Paid #qm.ink(d, "status.paid_on", long-date)][#qm.region("status", money(-settled))]
  },
  if received { kit.total-row(kind: "due")[Balance due][#qm.region("items", money(balance))] },
)

#let mark = if paid {
  kit.stamp("Paid", detail: if d.status.paid_on != none { d.status.paid_on.display(stamp-date) })
} else if d.status.value == "draft" {
  kit.stamp("Draft", tone: kit.muted)
}

#let contact = kit.lines(qm.ink(d, "from.email"), qm.ink(d, "from.phone"), qm.ink(d, "from.website"))

#kit.items-table(
  d.items,
  kit.description-column(),
  kit.quantity-column(),
  kit.money-column("Rate", "rate", money),
  kit.amount-column(amounts, money),
  after: grid(
    columns: (1fr, auto),
    column-gutter: 6 * kit.unit,
    if noted {
      kit.fact[Notes][
        #set text(size: 9pt)
        #d.at("$body")
      ]
    },
    {
      if itemised { summary }
      if mark != none { align(right, pad(top: 3 * kit.unit, right: kit.unit, qm.region("status", mark))) }
    },
  ),
  foot: kit.foot(
    if d.payment_details != "" { kit.fact[Payment details][#qm.ink(d, "payment_details")] },
    if contact != none { kit.fact[Questions][#contact] },
  ),
)
