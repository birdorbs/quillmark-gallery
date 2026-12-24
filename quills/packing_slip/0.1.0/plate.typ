#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit

#let d = qm.data

#let tick = 9pt
#let tick-column = 0.35in
#let count-column = 0.85in
#let measure-width = 5.4in

#let ordered(row) = if row.ordered != none { row.ordered } else { row.quantity }
#let following(row) = calc.max(0, ordered(row) - row.quantity)
#let count(of) = kit.quantity(d.items.map(of).sum(default: 0))

#let listed = d.items.len() > 0
#let coded = d.items.any(row => row.sku != "")
#let counted = d.items.any(row => row.ordered != none)
#let short = d.items.any(row => following(row) > 0)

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
    columns: (kit.tracks.party, kit.tracks.fact, kit.tracks.fact),
    kit.fact[Ship to][#kit.party(d.ship_to)],
    kit.stacked(
      kit.fact[Shipped][#qm.ink(d, "shipped", kit.dates.short)],
      kit.fact[Order][#qm.ink(d, "reference")],
    ),
    kit.fact[Parcels][#if listed and d.parcels > 0 { qm.ink(d, "parcels") }],
    figure: if listed {
      kit.headline("Units shipped", qm.region("items", count(row => row.quantity)))
    },
  )
  kit.facts(
    columns: (kit.tracks.party, kit.tracks.fact, kit.aside),
    kit.fact[Ordered by][#kit.party(d.bill_to)],
    kit.fact[Carrier][#qm.ink(d, "carrier")],
    kit.fact[Tracking number][#qm.ink(d, "tracking")],
  )
})

#let contact = kit.lines(qm.ink(d, "from.email"), qm.ink(d, "from.phone"), qm.ink(d, "from.website"))
#let described = kit.description-column()
#let note = d.at("$body", default: "")
#let columns = (
  kit.column("Check", width: tick-column, (row, i) => if row.quantity > 0 {
    kit.claim(row, "quantity", box(width: tick, height: tick, stroke: kit.rule.signature))
  }),
  kit.column("Item", width: 1fr, (row, i) => pad(right: 2 * kit.unit, (described.cell)(row, i))),
  if coded { kit.description-column(heading: "Code", key: "sku", detail: "", width: 0.48fr) },
  if counted {
    kit.column("Ordered", width: count-column, align: right, (row, i) => kit.claim(row, "ordered", kit.quantity(ordered(row))))
  },
  kit.quantity-column(heading: "Shipped", width: count-column),
  if short {
    kit.column("To follow", width: count-column, align: right, (row, i) => if following(row) > 0 {
      text(weight: "semibold", fill: kit.palette.accent, kit.claim(row, "ordered", kit.quantity(following(row))))
    })
  },
)
#let summary = (
  none,
  [Total],
  if coded { [] },
  if counted { count(ordered) },
  count(row => row.quantity),
  if short { count(following) },
)
#let shown = (true, true, coded, counted, true, short)
#let kept(cells) = cells.zip(shown).filter(pair => pair.last()).map(pair => pair.first())

#kit.items-table(
  d.items,
  ..kept(columns),
  summary: kept(summary),
  closing: kit.closing(note: if note != "" { block(width: measure-width, note) }),
  foot: kit.foot(..if d.sign_for_receipt and listed {
    (
      kit.stacked(kit.fact[If something is wrong][#qm.ink(d, "problems")], kit.fact[Questions][#contact]),
      qm.region("sign_for_receipt", block(width: kit.aside, kit.signature("Received by", open: true))),
    )
  } else {
    (kit.fact[If something is wrong][#qm.ink(d, "problems")], kit.fact[Questions][#contact])
  }),
)
