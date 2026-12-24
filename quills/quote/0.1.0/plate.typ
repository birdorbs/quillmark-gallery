#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit

#let d = qm.data

#let tick = 9pt
#let tick-column = 0.3in
#let measure-width = 5.4in
#let together = 6in

#let currency = if d.currency != "" { d.currency } else { "USD" }
#let money = kit.money.with(currency: currency)

#let amounts = kit.line-amounts(d.items, currency: currency)
#let extras = kit.line-amounts(d.options, currency: currency)
#let sums = kit.sums(amounts, currency: currency, discount-rate: d.discount_rate, tax-rate: d.tax_rate)
#let deposit = kit.round-money(d.deposit, currency: currency)
#if d.terms.value == "other" and d.terms.days == none {
  qm.warn("terms.days", "Type the number of days, or the page prints no terms.")
}
#let until = if d.valid_for > 0 { kit.due-date(d.issued, d.valid_for) }

#let sender = qm.str(d.from.name)
#let itemised = d.items.len() > 0
#let offered = d.options.len() > 0

#show: kit.sheet.with(
  paper: d.paper,
  title: if d.number != "" { "Quote " + qm.str(d.number) } else { "Quote" },
  author: sender,
  sender: qm.ink(d, "from.name"),
  running-title: if d.number != "" [Quote #qm.ink(d, "number")] else [Quote],
)

#let section(body) = {
  show heading: set text(font: kit.font.serif, size: kit.size.lead, weight: "regular")
  show heading: set block(above: 0pt, below: 1.5 * kit.unit)
  heading(level: 2, body)
}

#kit.band({
  kit.masthead(
    "Quote",
    number: qm.ink(d, "number"),
    name: qm.ink(d, "from.name"),
    initials: kit.initials(sender),
    mark: qm.image.with(d.from, "logo", decorative: true),
    details: kit.lines(qm.ink(d, "from.address"), qm.ink(d, "from.tax_id")),
  )
  kit.facts(
    columns: (if itemised { kit.tracks.party } else { kit.tracks.party-fixed }, kit.tracks.fact, kit.tracks.fact),
    kit.fact[Prepared for][#kit.party(d.bill_to)],
    kit.stacked(
      kit.fact[Issued][#qm.ink(d, "issued", kit.dates.short)],
      kit.fact[Reference][#qm.region("reference", qm.ink(d, "reference"))],
    ),
    kit.stacked(
      kit.fact[Valid until][#qm.region("valid_for", if until != none { until.display(kit.dates.short) })],
      kit.fact[Terms][#qm.region("terms", kit.terms-words(d.terms))],
    ),
    figure: if itemised {
      kit.headline[Total · #qm.region("currency", currency)][#qm.region("items", money(sums.total))]
    },
  )
})

#let offer = d.at("$body", default: "")
#if d.project != "" or offer != "" {
  block(below: 3.5 * kit.unit, {
    if d.project != "" { section(qm.ink(d, "project")) }
    if offer != "" { block(width: measure-width, offer) }
  })
}

#if itemised and deposit > sums.total {
  qm.warn("deposit", "The deposit is more than the total. Lower it, or check the line items.")
}
#for row in d.items.filter(row => row.rate == 0) {
  qm.warn(row.at("$path") + "rate", "This line is offered at no price. Type the price of one unit, or leave it if the line is free.")
}
#if offered and not itemised and d.discount_rate > 0 {
  qm.warn("discount_rate", "The discount applies to line items, and there are none.")
}

#let totals = kit.totals(
  ..if itemised { kit.sum-rows(sums, money, labels: (tax: if d.tax_label != "" { qm.ink(d, "tax_label") } else { "Tax" })) },
  ..if deposit > 0 {
    (
      kit.total-row[Deposit to start][#qm.region("deposit", money(deposit))],
      if itemised and deposit <= sums.total {
        kit.total-row(kind: "due")[Balance after deposit][#qm.region("items", money(sums.total - deposit))]
      },
    )
  },
)

#let contact = kit.lines(qm.ink(d, "from.email"), qm.ink(d, "from.phone"), qm.ink(d, "from.website"))
#let acceptance = if itemised or offered {
  kit.signature(
    if not itemised [Accepted by] else [
      Accepted at #qm.region("items", money(sums.total))#if offered [ plus extras ticked]
    ],
    open: true,
    labels: (name: "Name and signature"),
  )
}

#let questions = kit.fact[Questions and signed copies][#contact]
#let foot = kit.foot(
  // Alone in the foot, the line to sign keeps its place on the right.
  if contact != none { questions } else if acceptance != none { box() },
  acceptance,
)
#let closing = kit.closing(note-title: "Conditions", note: qm.ink(d, "conditions"), totals: if itemised or deposit > 0 { totals })

#if itemised or not offered {
  kit.items-table(
    d.items,
    kit.description-column(),
    kit.quantity-column(),
    kit.money-column("Rate", "rate", money, exact: true),
    kit.amount-column(amounts, money),
    closing: closing,
    foot: if not offered { foot },
    airy: if offered { false } else { auto },
  )
}

#let part-gap = 3.5 * kit.unit
#let extras-part(above: part-gap) = {
  block(above: above, below: 2.5 * kit.unit, sticky: true, grid(
    columns: (auto, 1fr),
    column-gutter: 2 * kit.unit,
    align: bottom,
    section(if itemised [Optional extras] else [Options]),
    text(size: kit.size.small, fill: kit.palette.muted)[
      #if itemised [Not in the total.] else [Prices in #qm.region("currency", currency).]
      #if d.tax_rate > 0 [Before #qm.region("tax_rate", kit.percent(d.tax_rate)) tax.]
      #if itemised and d.discount_rate > 0 [The discount does not apply.]
      #if itemised [Tick any you would like to add.] else [Tick what you would like.]
    ],
  ))
  kit.items-table(
    d.options,
    kit.column("Add", width: tick-column, (row, i) => kit.claim(row, "description", box(width: tick, height: tick, stroke: kit.rule.signature))),
    kit.description-column(),
    kit.quantity-column(),
    kit.money-column("Rate", "rate", money, exact: true),
    kit.column("Amount", width: kit.widths.amount, align: right, (row, i) => kit.claim(
      row,
      "rate",
      if extras.at(i) == none [On request] else { money(extras.at(i)) },
    )),
    closing: if not itemised { closing },
    foot: foot,
    airy: false,
  )
}

// A short table of extras stays on one page with the line that signs for it. The space the two
// need is claimed first, in a block that cannot break, and then given back. It is added up from
// the parts, since measuring the table itself keeps the layout from settling.
#let claimed(width) = {
  let tall(body, width: width) = measure(width: width, body).height
  let described = kit.description-column().cell
  let column = width - tick-column - kit.aside - 4 * kit.unit
  let rows = d.options.enumerate().map(((i, row)) => tall(described(row, i), width: column) + 2.5 * kit.unit)
  let heads = tall(section[Extras]) + tall(kit.caps[Add]) + 4 * kit.unit
  heads + rows.sum() + 5.5 * kit.unit + calc.max(tall(questions, width: width - kit.aside), tall(acceptance, width: kit.aside))
}

#if offered and itemised {
  context {
    let height = claimed(page.width - (page.margin.left + page.margin.right).length)
    let kept = part-gap + height < together
    if kept {
      block(above: part-gap, below: 0pt, breakable: false, height: height)
      v(-height)
    }
    extras-part(above: if kept { 0pt } else { part-gap })
  }
} else if offered { extras-part() }
