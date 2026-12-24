#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/report-kit:0.1.0" as kit
#import "@local/money-kit:0.1.0" as money-kit

#let d = qm.data

#let accent = rgb("#7a2b4c")
#let tint = accent.lighten(94%)
#let bar-fill = accent.lighten(35%)
#let bar-height = 6pt
#let price-size = kit.size.title

#let long(day) = day.display(kit.dates.long)
#let round(x) = money-kit.round-money(x, currency: d.currency)
#let filled(value) = value not in ("", none)

// A row added in the form and not yet typed prints nothing. A quantity starts at 1, so it alone
// does not fill one.
#let used(rows) = rows.filter(row => row.pairs().any(((key, value)) => not key.starts-with("$") and key != "quantity" and filled(value)))
#let (deliverables, schedule, team, items, options) = (d.deliverables, d.schedule, d.team, d.items, d.options).map(used)

// Price

#let cost(row) = if row.rate == none { 0 } else { round(row.quantity * row.rate) }
#let total-of(rows) = {
  let net = round(rows.map(cost).sum(default: 0))
  let tax = round(net * d.tax_rate / 100)
  (net: net, tax: tax, gross: round(net + tax))
}
#let price = total-of(items)
#let extras = total-of(options)
#let priced(rows) = rows.any(row => row.rate != none)
#let whole = (items + options).map(cost).all(amount => calc.fract(amount) == 0) and (price, extras).all(sums => calc.fract(sums.tax) == 0)
#let money = money-kit.money.with(currency: d.currency, whole: whole)
#let taxed = d.tax_rate > 0
#let tax-words = [#if filled(d.tax_label) { qm.ink(d, "tax_label") } else [Tax] #qm.region("tax_rate", money-kit.percent(d.tax_rate))]

#for (key, rows) in (items: items, options: options) {
  for row in rows.filter(row => row.rate == none) {
    qm.warn(row.at("$path") + "rate", "This line has no price, so a dash prints and the total leaves it out. Write 0 if it is included at no charge.")
  }
}

// Dates

#let days = schedule.map(row => (row.starts, row.ends)).flatten().filter(day => day != none).sorted()
#let (first-day, last-day) = if days.len() > 0 { (days.first(), days.last()) } else { (none, none) }
#for row in schedule.filter(row => row.starts != none and row.ends != none and row.ends < row.starts) {
  qm.warn(row.at("$path") + "ends", "This stage ends before it starts. Its dates print in order; check that both are right.")
}
#if d.valid_until != none and d.issued != none and d.valid_until < d.issued {
  qm.warn("valid_until", "The offer closes before the day it is made. Check both dates.")
}

#let titled = d.title != ""
#show: kit.sheet.with(
  paper: d.paper,
  title: (if titled { (qm.str(d.title),) } + ("Proposal",)).join(": "),
  author: d.authors.map(author => qm.str(author.name)).filter(name => name != ""),
  accent: accent,
  running-title: qm.ink(d, "title"),
  running-note: qm.ink(d, "from.name"),
  marking: (qm.ink(d, "marking"), qm.ink(d, "number"), if d.version != "" [Version #qm.ink(d, "version")]).filter(part => part != none).join[ #sym.dot.c ],
)

#let small(body) = text(font: kit.sans, size: kit.size.small, fill: kit.muted, number-type: "lining", body)
#let strong-sans(body) = if filled(body) { text(weight: "semibold", body) }
// A line in full ink over quieter ones, any of which may be blank.
#let headed(first, ..rest) = {
  let rest = kit.lines(..rest)
  kit.lines(first, if rest != none { text(fill: kit.muted, rest) })
}

// The offer: the price, the dates and what the client gets, read before anything else.

#let figure-cell(name, value, note: none) = {
  block(above: 0pt, below: 1.5 * kit.unit, kit.label(name))
  block(above: 0pt, below: 0pt, value)
  if note != none { block(above: 1.25 * kit.unit, below: 0pt, small(note)) }
}
#let headline(body) = text(size: kit.size.subsection, weight: "semibold", body)
#let weeks = if first-day != none and first-day != last-day {
  let count = (last-day - first-day).days() + 1
  if count >= 14 { str(calc.ceil(count / 7)) + " weeks" } else { str(count) + " days" }
}
#let price-cell = if priced(items) {
  figure-cell(
    [Price #sym.dot.c #qm.ink(d, "currency")],
    qm.region("items", text(size: price-size, weight: "semibold", fill: accent, tracking: -0.012em, money(price.gross))),
    note: if taxed [Including #tax-words],
  )
}
#let date-cells = (
  if first-day != none {
    figure-cell([Work], headline(qm.region("schedule", if first-day == last-day { long(first-day) } else [#long(first-day) \ to #long(last-day)])), note: weeks)
  },
  if d.valid_until != none { figure-cell([Accept by], headline(qm.ink(d, "valid_until", kit.dates.long))) },
).filter(cell => cell != none)
#let named = deliverables.filter(row => row.name != "")
#let offer = if price-cell != none or date-cells.len() > 0 or named.len() > 0 {
  block(
    width: 100%,
    breakable: false,
    above: 3 * kit.unit,
    below: 4 * kit.unit,
    fill: tint,
    stroke: (top: 2pt + accent),
    inset: (x: 3 * kit.unit, top: 2.75 * kit.unit, bottom: 3 * kit.unit),
    {
      set text(font: kit.sans, size: kit.size.fact, number-type: "lining")
      set par(justify: false, leading: 0.5em)
      let row(cells) = grid(columns: cells.map(_ => auto), column-gutter: 1fr, ..cells)
      // A price of many digits takes a line of its own above the dates.
      layout(space => {
        let cells = ((price-cell,) + date-cells).filter(cell => cell != none)
        let width = cells.map(cell => measure(cell).width).sum(default: 0pt) + 2.5 * kit.unit * (cells.len() - 1)
        if width <= space.width { row(cells) } else {
          price-cell
          block(above: 3 * kit.unit, below: 0pt, grid(columns: date-cells.map(_ => 1fr), ..date-cells))
        }
      })
      if named.len() > 0 {
        if price-cell != none or date-cells.len() > 0 { block(above: 2.5 * kit.unit, below: 2.5 * kit.unit, line(length: 100%, stroke: 0.5pt + accent.lighten(70%))) }
        block(above: 0pt, below: 1.5 * kit.unit, kit.label[What you get])
        let half = calc.ceil(named.len() / 2)
        grid(
          columns: (1fr, 1fr),
          column-gutter: 4 * kit.unit,
          ..named.chunks(half).map(part => list(..part.map(row => qm.ink(row, "name")))),
        )
      }
    },
  )
}

#let revised = if d.version != "" [Version #qm.ink(d, "version")]
#let parties = kit.facts(
  kit.fact[Prepared for][#headed(qm.ink(d, "to.name"), qm.ink(d, "to.address"))],
  kit.fact[From][#headed(qm.ink(d, "from.name"), qm.ink(d, "from.address"), qm.ink(d, "from.phone"))],
  kit.fact[Issued][#headed(qm.ink(d, "issued", kit.dates.long), qm.ink(d, "number"), revised)],
)

#let opening = if d.cover_page { kit.cover } else { kit.title-block }
#opening(
  if titled { qm.ink(d, "title") } else [Proposal],
  kicker: (qm.ink(d, "from.name"), if titled [Proposal]).filter(part => part != none).join[ #sym.dot.c ],
  subtitle: qm.ink(d, "subtitle"),
  byline: kit.byline(..d.authors.map(author => (name: qm.ink(author, "name"), detail: (qm.ink(author, "role"), qm.ink(author, "email"))))),
  facts: parties,
)
#offer

#kit.summary(qm.ink(d, "summary"), title: [In brief])

#if d.table_of_contents { kit.contents() }

#if d.problem != "" { kit.section([The problem], qm.ink(d, "problem"), field: "problem") }

#if d.at("$body", default: "") != "" { kit.section([Approach], d) }

#if deliverables.len() > 0 { kit.section([What you get], none) }
#kit.kept(kit.data-table(
  deliverables,
  kit.column([Deliverable], width: 1fr, (row, i) => headed(strong-sans(qm.ink(row, "name")), qm.ink(row, "detail"))),
  if deliverables.any(row => row.due != none) { kit.field-column([Ready by], "due", format: kit.dates.long, align: right) },
))

// A stage as a bar on the calendar of the whole work, from the first of its columns to the last.

#let day-pattern = if first-day != none and first-day.year() == last-day.year() { kit.dates.row } else { kit.dates.short }
#let stage-dates(row) = {
  let keys = ("starts", "ends").filter(key => row.at(key) != none).sorted(key: key => row.at(key))
  if keys.len() == 2 and row.starts == row.ends { keys = ("ends",) }
  keys.map(key => qm.ink(row, key, day-pattern)).join[ – ]
}
#let span = if first-day != none { (last-day - first-day).days() + 1 } else { 0 }
#let share(count) = calc.max(0, count) * 1fr
#let drawn = span >= 7 and schedule.len() > 1
#let bar(row) = {
  let ends = (row.starts, row.ends).filter(day => day != none).sorted()
  if ends.len() == 0 { return }
  let before = (ends.first() - first-day).days()
  let length = (ends.last() - ends.first()).days() + 1
  qm.region(row.at("$path") + "ends", if length == 1 {
    grid(columns: (share(before), auto, share(span - before - 1)), [], text(font: "JetBrains Mono", fill: accent)[◆], [])
  } else {
    pad(y: 0.5pt, grid(columns: (share(before), share(length), share(span - before - length)), [], block(width: 100%, height: bar-height, fill: bar-fill), []))
  })
}
#let months = if drawn {
  let starts = (first-day,)
  let (year, month) = (first-day.year(), first-day.month())
  while true {
    (year, month) = if month == 12 { (year + 1, 1) } else { (year, month + 1) }
    let next = datetime(year: year, month: month, day: 1)
    if next > last-day { break }
    starts.push(next)
  }
  let every = calc.ceil(starts.len() / 5)
  let kept = starts.enumerate().filter(((i, _)) => calc.rem(i, every) == 0).map(array.last)
  let ends = kept.slice(1) + (last-day + duration(days: 1),)
  grid(
    columns: kept.zip(ends).map(((from, to)) => share((to - from).days())),
    ..kept.zip(ends).map(((from, to)) => if (to - from).days() / span > 0.1 { box(width: 0pt, box(width: 4em, from.display("[month repr:short]"))) }),
  )
}

#if schedule.len() > 0 { kit.section([Schedule], none) }
#kit.kept(kit.data-table(
  schedule,
  kit.field-column([Stage], "stage", width: if drawn { 1fr } else { auto }),
  if days.len() > 0 { kit.column([Dates], (row, i) => stage-dates(row)) },
  if drawn { kit.column(months, width: 1.35fr, (row, i) => bar(row)) },
))

#if team.len() > 0 { kit.section([The team], none) }
#kit.kept(kit.data-table(
  team,
  kit.column([Who], (row, i) => headed(strong-sans(qm.ink(row, "name")), qm.ink(row, "role"))),
  if team.any(row => row.detail != "") { kit.field-column([What they do for you], "detail", width: 1fr) },
))

#let price-table(rows, first, sums, total, total-with-tax, ticked: false) = kit.data-table(
  rows,
  if ticked { kit.column([], (row, i) => text(font: "JetBrains Mono", size: 11pt)[□]) },
  kit.column(first, width: 1fr, (row, i) => headed(qm.ink(row, "description"), qm.ink(row, "detail"))),
  kit.column([Quantity], align: right, (row, i) => qm.region(row.at("$path") + "quantity", money-kit.quantity(row.quantity))),
  kit.column([Rate], align: right, (row, i) => if row.rate not in (none, 0) { qm.region(row.at("$path") + "rate", money-kit.money(row.rate, currency: d.currency, whole: whole, exact: true)) }),
  kit.column([Amount], align: right, (row, i) => qm.region(row.at("$path") + "rate", if row.rate == none [–] else if row.rate == 0 { if ticked [No charge] else [Included] } else { money(cost(row)) })),
  foot: {
    let line(words, amount) = (none, words, none, none, amount)
    if taxed { (line([Before tax], money(sums.net)), line(tax-words, money(sums.tax)), line(total-with-tax, money(sums.gross))) } else { (line(total, money(sums.net)),) }
  },
)

#if items.len() > 0 or d.price_note != "" { kit.section([Price], none) }
#kit.kept(price-table(items, [For], price, [Total price], [Total price with tax]))
#if d.price_note != "" { block(above: 2 * kit.unit, below: 2 * kit.unit, { set par(justify: false); small(qm.ink(d, "price_note")) }) }

#if options.len() > 0 [
  #heading(level: 2)[Options] <options>
  #kit.kept({
    price-table(options, [Tick to add], extras, [All options], [All options with tax], ticked: true)
    block(above: 2 * kit.unit, below: 2 * kit.unit, small({
      [None of these is in the price.]
      if priced(items) and options.all(row => row.rate != none) [ With every one of them it comes to #qm.region("options", strong-sans(money(round(price.gross + extras.gross)))).]
    }))
  })
]

#if d.terms != "" { kit.section([Terms], qm.ink(d, "terms"), field: "terms") }

#let party(key) = {
  let party = d.at(key)
  if (party.name, party.signer).any(filled) {
    ((organization: qm.ink(party, "name"), name: qm.ink(party, "signer"), title: qm.ink(party, "signer_title")),)
  }
}
#if d.to.name != "" or d.to.signer != "" {
  let client = if d.to.name != "" { qm.ink(d, "to.name") } else { qm.ink(d, "to.signer") }
  kit.section([Acceptance], none)
  block(width: 100%, breakable: false, {
    par(justify: false)[
      By signing, #client accepts this proposal#if d.issued != none [ of #qm.ink(d, "issued", kit.dates.long)]#if d.terms != "" [ and its terms]#if priced(items) [, at a price of #strong(qm.region("items", money(price.gross)))#if options.len() > 0 [ plus each option ticked in @options]].
      #if d.valid_until != none [The offer is open until #strong(qm.ink(d, "valid_until", kit.dates.long)).]
    ]
    kit.signatures(..party("to"), ..party("from"))
  })
}
