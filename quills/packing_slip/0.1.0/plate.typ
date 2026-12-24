#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit

#let d = qm.data

#let tick = 10.5pt
#let tick-column = 0.35in
#let count-columns = (ordered: 0.7in, sent_earlier: 0.95in, quantity: 0.7in, following: 0.85in)
#let measure-width = 5.4in
// The band's first column, of a fixed width so that a blank fact moves none of the others off the grid.
#let party-column = kit.tracks.party-fixed

// A row with nothing in the parcel and no count ordered cannot say what is to follow.
#let unknown(row) = row.ordered == none and row.quantity == 0
#let sent(row) = if row.sent_earlier != none { row.sent_earlier } else { 0 }
#let ordered(row) = if row.ordered != none { row.ordered } else if not unknown(row) { sent(row) + row.quantity }
// Below zero where the row ships more than the order still called for.
#let left(row) = if unknown(row) { 0 } else { calc.round(ordered(row) - sent(row) - row.quantity, digits: 6) }
#let following(row) = calc.max(0, left(row))
#let count(of) = kit.quantity(d.items.map(of).filter(number => number != none).sum(default: 0))

#let listed = d.items.len() > 0
#let coded = d.items.any(row => row.sku != "")
#let counted = d.items.any(row => row.ordered != none)
#let resumed = d.items.any(row => sent(row) > 0)
#let short = d.items.any(row => following(row) > 0)

#for row in d.items.filter(unknown) {
  qm.warn(row.at("$path") + "ordered", "Type how many were ordered, so the page can say what is to follow.")
}

#for row in d.items.filter(row => left(row) < 0) {
  qm.warn(row.at("$path") + "quantity", "This is more than was left of the order. Type only what is in this shipment, or leave it if you sent extra.")
}

#let sender = qm.str(d.from.name)

#show: kit.sheet.with(
  paper: d.paper,
  title: if d.number != "" { "Packing slip " + qm.str(d.number) } else { "Packing slip" },
  author: sender,
  sender: qm.ink(d, "from.name"),
  running-title: if d.number != "" [Packing slip #qm.ink(d, "number")] else [Packing slip],
)

#kit.band({
  kit.masthead(
    "Packing slip",
    number: qm.ink(d, "number"),
    name: qm.ink(d, "from.name"),
    initials: kit.initials(sender),
    mark: qm.image.with(d.from, "logo", decorative: true),
    details: qm.ink(d, "from.address"),
  )
  kit.facts(
    columns: (party-column, kit.tracks.fact, 1fr),
    kit.fact[Ship to][#kit.party(d.ship_to)],
    kit.fact[Shipped on][#qm.ink(d, "shipped", kit.dates.short)],
    kit.fact[Order][#qm.region("reference", qm.ink(d, "reference"))],
    figure: if listed and d.parcels > 0 { kit.headline("Parcels", qm.region("parcels", kit.quantity(d.parcels))) },
  )
  let buyer = kit.fact[Ordered by][#kit.party(d.bill_to)]
  let carrier = kit.fact[Carrier][#qm.region("carrier", qm.ink(d, "carrier"))]
  let tracking = kit.fact[Tracking number][#qm.region("tracking", qm.ink(d, "tracking"))]
  kit.facts(
    columns: (kit.tracks.party, kit.aside),
    // Without a buyer the carrier keeps its place on the right.
    if buyer != none { buyer } else if carrier != none or tracking != none { box() },
    kit.stacked(carrier, tracking),
  )
})

#let contact = kit.lines(qm.ink(d, "from.email"), qm.ink(d, "from.phone"), qm.ink(d, "from.website"))
#let described = kit.description-column()
#let note = d.at("$body", default: "")
#let received = if d.sign_for_receipt and listed {
  qm.region("sign_for_receipt", kit.signature("Received by", open: true, labels: (name: "Name and signature")))
}
#let numbers(heading, key, of) = kit.column(
  heading,
  width: count-columns.at(key),
  align: right,
  (row, i) => kit.claim(row, key, kit.quantity(of(row))),
)
#let columns = (
  // A row with nothing in the parcel has no box, and is as tall as the rest.
  kit.column("Check", width: tick-column, (row, i) => {
    kit.claim(row, "quantity", box(width: tick, height: tick, stroke: if row.quantity > 0 { kit.rule.signature }))
  }),
  kit.column("Item", width: 1fr, (row, i) => pad(right: 2 * kit.unit, (described.cell)(row, i))),
  if coded { kit.description-column(heading: "Code", key: "sku", detail: "", width: 0.58fr) },
  if counted { numbers("Ordered", "ordered", ordered) },
  if resumed { numbers("Sent earlier", "sent_earlier", row => row.sent_earlier) },
  numbers("Shipped", "quantity", row => row.quantity),
  if short {
    kit.column("To follow", width: count-columns.following, align: right, (row, i) => if following(row) > 0 {
      text(weight: "semibold", fill: kit.palette.accent, kit.claim(row, "ordered", kit.quantity(following(row))))
    })
  },
)
#let summary = (
  [],
  [Total],
  if coded { [] },
  if counted { count(ordered) },
  if resumed { count(sent) },
  count(row => row.quantity),
  if short { count(following) },
)
#let printed(cells) = cells.filter(cell => cell != none)

#kit.items-table(
  d.items,
  ..printed(columns),
  summary: printed(summary),
  closing: kit.closing(note: if note != "" { block(width: measure-width, note) }),
  foot: kit.foot(
    // Alone in the foot, the line to sign keeps its place on the right.
    if contact != none or d.problems != "" {
      kit.stacked(kit.fact[If something is wrong][#qm.ink(d, "problems")], kit.fact[Questions][#contact])
    } else if received != none { box() },
    received,
  ),
)
