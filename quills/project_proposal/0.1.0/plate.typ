#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/report-kit:0.1.0" as kit
#import "@local/money-kit:0.1.0" as money-kit

#let d = qm.data

#let accent = rgb("#7a2b4c")
#let tint = accent.lighten(94%)
#let bar-fill = accent.lighten(35%)
#let bar-height = 6pt
#let price-size = kit.size.title
#let calendar-width = 1.9in

#let round(x) = money-kit.round-money(x, currency: d.currency)
#let filled(value) = value not in ("", none)

// A row added in the form and not yet typed prints nothing. A quantity starts at 1, so it alone
// does not fill one.
#let used(rows) = rows.filter(row => row.pairs().any(((key, value)) => not key.starts-with("$") and key != "quantity" and filled(value)))
#let (deliverables, schedule, team, items, options) = (d.deliverables, d.schedule, d.team, d.items, d.options).map(used)

// Price. A line nobody has priced leaves the price incomplete, and no part of the page then states
// a total as if it were whole.

#let taxed = d.tax_rate > 0
#let net(row) = if row.rate == none { 0 } else { round(row.quantity * row.rate) }
#let tax-on(amount) = round(amount * d.tax_rate / 100)
#let with-tax(row) = round(net(row) + tax-on(net(row)))
#let has-price(row) = row.rate != none
#let price = {
  let before = round(items.map(net).sum(default: 0))
  let tax = tax-on(before)
  (net: before, tax: tax, gross: round(before + tax))
}
// Each option carries its own tax, so that any of them add up with the price.
#let extras = (net: round(options.map(net).sum(default: 0)), gross: round(options.map(with-tax).sum(default: 0)))
#let to-price = items.filter(row => not has-price(row)).len()
#let complete = items.len() > 0 and to-price == 0
#let tickable = options.filter(has-price)
#let lines-to-price = if to-price == 1 [1 line] else [#to-price lines]

#let whole = ((items + options).map(row => (net(row), with-tax(row))).flatten() + price.values()).all(amount => calc.fract(amount) == 0)
#let money = money-kit.money.with(currency: d.currency, whole: whole)
#let sum-words(amount) = if amount == 0 [No charge] else { money(amount) }
#let tax-words = [#if filled(d.tax_label) { qm.ink(d, "tax_label") } else [Tax]~#qm.region("tax_rate", money-kit.percent(d.tax_rate))]
// A currency whose symbol is its code already names itself in every amount.
#let code = if not money-kit.money(1, currency: d.currency).contains(d.currency) { qm.ink(d, "currency") }
#let in-code = if code != none [ in #code]

#for row in items.filter(row => not has-price(row)) {
  qm.warn(row.at("$path") + "rate", "This line has no price, so the page says the price is not complete and the client signs for no total. Write 0 if it is included at no charge.")
}
#if complete and not taxed and d.price_note == "" {
  qm.warn("price_note", "Say whether tax is in the price or comes on top. No tax line prints while the rate is 0.")
}
#if complete and price.net < 0 {
  qm.warn("items", "The price comes to less than nothing. Check the rates, and the size of any discount.")
}

// Dates

#let days = schedule.map(row => (row.starts, row.ends)).flatten().filter(day => day != none).sorted()
#let (first-day, last-day) = if days.len() > 0 { (days.first(), days.last()) } else { (none, none) }
#for row in schedule.filter(row => row.starts != none and row.ends != none and row.ends < row.starts) {
  qm.warn(row.at("$path") + "ends", "This stage ends before it starts. Its dates print in order; check that both are right.")
}
#for row in schedule.filter(row => first-day != none and row.starts == none and row.ends == none) {
  qm.warn(row.at("$path") + "ends", "This stage has no date, so nothing is drawn for it. Give the day it ends.")
}
#if first-day != none and (d.issued, d.valid_until).any(day => day != none and first-day <= day) {
  qm.warn("schedule", "The work starts on or before the day this is issued or the offer closes, so a client who accepts on the last day is already late. Check the dates.")
}
#for row in deliverables.filter(row => row.due != none and last-day != none and row.due > last-day) {
  qm.warn(row.at("$path") + "due", "This is ready after the last stage of the schedule ends. Check the date, or add the stage it belongs to.")
}
#if d.valid_until != none and d.issued != none and d.valid_until < d.issued {
  qm.warn("valid_until", "The offer closes before the day it is made. Check both dates.")
}

#let titled = d.title != ""
#let numbered = if d.number != "" [No. #qm.ink(d, "number")]
#show: kit.sheet.with(
  paper: d.paper,
  title: (if titled { (qm.str(d.title),) } + ("Proposal",)).join(": "),
  author: d.authors.map(author => qm.str(author.name)).filter(name => name != ""),
  accent: accent,
  running-title: qm.ink(d, "title"),
  running-note: qm.ink(d, "from.name"),
  marking: (qm.ink(d, "marking"), numbered, if d.version != "" [Version #qm.ink(d, "version")]).filter(part => part != none).join[ #sym.dot.c ],
)

#let small(body) = text(font: kit.sans, size: kit.size.small, fill: kit.muted, number-type: "lining", body)
#let strong-sans(body) = if filled(body) { text(weight: "semibold", body) }
// A line in full ink over quieter ones, any of which may be blank.
#let headed(first, ..rest) = {
  let rest = kit.lines(..rest)
  kit.lines(first, if rest != none { text(fill: kit.muted, rest) })
}
// A word too long for its column may break after any few letters. An empty box is not copied.
#let breakable(row, key) = {
  let words = qm.str(row.at(key)).split(" ").map(word => word.clusters())
  if words.all(word => word.len() <= 24) { return qm.ink(row, key) }
  qm.region(row.at("$path") + key, words.map(word => if word.len() <= 24 { word.join() } else { word.chunks(3).map(array.join).join(box()) }).join(" "))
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
  if count >= 14 { str(int(calc.round(count / 7))) + " weeks" } else { str(count) + " days" }
}
#let price-cell = if items.len() + tickable.len() > 0 {
  let name = [Price #sym.dot.c #qm.ink(d, "currency")]
  if complete {
    figure-cell(
      name,
      qm.region("items", text(size: price-size, weight: "semibold", fill: accent, tracking: -0.012em, sum-words(price.gross))),
      note: if taxed [Including #tax-words],
    )
  } else if items.len() == 0 {
    figure-cell(name, headline(qm.region("options")[By what you choose]), note: [Priced one by one in @options])
  } else if items.any(has-price) {
    figure-cell(name, headline(qm.region("items")[Not yet complete]), note: [#money(price.gross) so far#if taxed [, with tax] \ #lines-to-price not yet priced])
  } else { figure-cell(name, headline(qm.region("items")[Not yet priced])) }
}
#let date-cells(pattern) = {
  let shown(day) = day.display(pattern)
  (
    if first-day != none {
      figure-cell([Work], headline(qm.region("schedule", if first-day == last-day { shown(first-day) } else [#shown(first-day) \ to #shown(last-day)])), note: weeks)
    },
    if d.valid_until != none { figure-cell([Accept by], headline(qm.ink(d, "valid_until", pattern))) },
  ).filter(cell => cell != none)
}
#let dated = first-day != none or d.valid_until != none
#let named = deliverables.filter(row => row.name != "")
#let offer = if price-cell != none or dated or named.len() > 0 {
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
      // Where the long dates leave the price no room they are shortened, and a price of many digits
      // takes a line of its own above them.
      layout(space => {
        let row-of(pattern) = ((price-cell,) + date-cells(pattern)).filter(cell => cell != none)
        let fits(cells) = cells.map(cell => measure(cell).width).sum(default: 0pt) + 2.5 * kit.unit * (cells.len() - 1) <= space.width
        let cells = (kit.dates.long, kit.dates.short).map(row-of).find(fits)
        if cells != none { row(cells) } else {
          let dates = date-cells(kit.dates.long)
          price-cell
          if dates.len() > 0 { block(above: 3 * kit.unit, below: 0pt, grid(columns: dates.map(_ => 1fr), ..dates)) }
        }
      })
      if named.len() > 0 {
        if price-cell != none or dated { block(above: 2.5 * kit.unit, below: 2.5 * kit.unit, line(length: 100%, stroke: 0.5pt + accent.lighten(70%))) }
        block(above: 0pt, below: 1.5 * kit.unit, kit.label[What you get])
        let half = calc.ceil(named.len() / 2)
        grid(
          columns: (1fr, 1fr),
          column-gutter: 4 * kit.unit,
          ..named.chunks(half).map(part => list(..part.map(row => breakable(row, "name")))),
        )
      }
    },
  )
}

#let revised = if d.version != "" [Version #qm.ink(d, "version")]
#let parties = kit.facts(
  kit.fact[Prepared for][#headed(qm.ink(d, "to.name"), qm.ink(d, "to.address"))],
  kit.fact[From][#headed(qm.ink(d, "from.name"), qm.ink(d, "from.address"), qm.ink(d, "from.phone"), qm.ink(d, "from.tax_id"))],
  kit.fact[Issued][#headed(qm.ink(d, "issued", kit.dates.long), numbered, revised)],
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

#let one-year = first-day != none and first-day.year() == last-day.year()
#let day-pattern = if one-year { kit.dates.row } else { kit.dates.short }
#let stage-dates(row) = {
  let keys = ("starts", "ends").filter(key => row.at(key) != none).sorted(key: key => row.at(key))
  if keys.len() == 2 and row.starts == row.ends { keys = ("ends",) }
  keys.map(key => qm.ink(row, key, day-pattern)).join[ – ]
}
#let span = if first-day != none { (last-day - first-day).days() + 1 } else { 0 }
// Where the last year has only begun, the calendar runs on past the work to leave its name room.
#let calendar-span = if one-year or first-day == none { span } else {
  calc.max(span, calc.ceil((datetime(year: last-day.year(), month: 1, day: 1) - first-day).days() * 1.33))
}
#let share(count) = calc.max(0, count) * 1fr
#let drawn = span >= 7 and schedule.len() > 1
#let bar(row) = {
  let ends = (row.starts, row.ends).filter(day => day != none).sorted()
  if ends.len() == 0 { return }
  let before = (ends.first() - first-day).days()
  let length = (ends.last() - ends.first()).days() + 1
  qm.region(row.at("$path") + "ends", if length == 1 {
    grid(columns: (share(before), auto, share(calendar-span - before - 1)), [], text(font: "JetBrains Mono", fill: accent)[◆], [])
  } else {
    pad(y: 0.5pt, grid(columns: (share(before), share(length), share(calendar-span - before - length)), [], block(width: 100%, height: bar-height, fill: bar-fill), []))
  })
}

// The months over the bars, as many as fit, or the years of a long schedule, each with a tick on its
// first day. Where the work spans years, each January is named by its year, and the first label carries its own.
#let months = layout(space => {
  if not drawn or space.width > 10in { return }
  let at(day) = space.width * ((day - first-day).days() / calendar-span)
  let index(day) = day.year() * 12 + day.month() - 1
  let labels-every(step) = {
    let turns = range(calc.quo(index(first-day), step) + 1, calc.quo(index(last-day), step) + 1)
    if turns.len() > 24 { return }
    let days = (first-day, ..turns.map(turn => datetime(year: calc.quo(turn * step, 12), month: calc.rem(turn * step, 12) + 1, day: 1)))
    let labelled(days) = days.enumerate().map(((i, day)) => {
      let turn = not one-year and (i == 0 or day.year() != days.at(i - 1).year())
      let word = day.display(if step >= 12 or turn and day.month() == 1 { "[year]" } else if turn { "[month repr:short] [year]" } else { "[month repr:short]" })
      (at: at(day), word: word, end: at(day) + measure(text(weight: "bold", word)).width + 5pt)
    })
    let crowded(labels) = labels.len() > 1 and labels.zip(labels.slice(1)).any(((a, b)) => a.end + 2pt > b.at)
    let labels = labelled(days)
    // The part of a month the work opens with may be too short to name.
    if crowded(labels.slice(0, calc.min(2, labels.len()))) { labels = labelled(days.slice(1)) }
    if labels.len() > 0 and labels.last().end > space.width { labels.last().word = none }
    if not crowded(labels) { labels }
  }
  let labels = (1, 2, 3, 6, 12, 24, 60, 120, 600, 1200).map(labels-every).filter(labels => labels != none).sorted(key: labels => -labels.len()).first(default: ())
  if labels.len() == 0 { return }
  let stops = labels.map(label => label.at) + (space.width,)
  grid(
    columns: (labels.first().at, ..stops.zip(stops.slice(1)).map(((from, to)) => to - from)),
    [],
    ..labels.map(label => grid.cell(stroke: (left: kit.rule.light), inset: (left: 3pt), label.word)),
  )
})

#if schedule.len() > 0 { kit.section([Schedule], none) }
#kit.kept(kit.data-table(
  schedule,
  kit.column([Stage], width: 1fr, (row, i) => breakable(row, "stage")),
  if days.len() > 0 { kit.column(if one-year [Dates in #first-day.year()] else [Dates], (row, i) => stage-dates(row)) },
  if drawn { kit.column(months, width: calendar-width, (row, i) => bar(row)) },
))

#if team.len() > 0 { kit.section([The team], none) }
#kit.kept(kit.data-table(
  team,
  kit.column([Who], width: if team.any(row => row.detail != "") { auto } else { 1fr }, (row, i) => headed(strong-sans(qm.ink(row, "name")), qm.ink(row, "role"))),
  if team.any(row => row.detail != "") { kit.field-column([What they do for you], "detail", width: 1fr) },
))

#let on-line(row, key, body) = qm.region(row.at("$path") + key, body)
#let line-columns(first) = (
  kit.column(first, width: 1fr, (row, i) => headed(qm.ink(row, "description"), qm.ink(row, "detail"))),
  kit.column([Quantity], align: right, (row, i) => on-line(row, "quantity", money-kit.quantity(row.quantity))),
  kit.column([Rate], align: right, (row, i) => if row.rate not in (none, 0) { on-line(row, "rate", money-kit.money(row.rate, currency: d.currency, whole: whole, exact: true)) }),
)
#let note(body) = block(above: 2 * kit.unit, below: 2 * kit.unit, { set par(justify: false); small(body) })
#let price-note = if d.price_note != "" { note(qm.ink(d, "price_note")) }

#if items.len() > 0 {
  [#heading(level: 2)[Price] <price>]
  kit.kept({
    kit.data-table(
      items,
      ..line-columns[For],
      kit.column([Amount], align: right, (row, i) => on-line(row, "rate", if not has-price(row) [Not yet priced] else if row.rate == 0 [Included] else { money(net(row)) })),
      foot: if items.any(has-price) {
        let line(words, amount) = (words, none, none, amount)
        let whose = if complete [Total price] else [Total of the priced lines]
        if taxed {
          (line(if complete [Before tax] else [Priced lines before tax], money(price.net)), line(tax-words, money(price.tax)), line([#whose with tax#in-code], sum-words(price.gross)))
        } else { line([#whose#in-code], sum-words(price.net)) }
      },
    )
    price-note
  })
}

#if options.len() > 0 [
  #heading(level: 2)[Options] <options>
  #kit.kept({
    let priced = tickable.len() > 0
    let last(row, amount) = on-line(row, "rate", if not has-price(row) [On request] else if row.rate == 0 [No charge] else { money(amount) })
    kit.data-table(
      options,
      if priced { kit.column([], (row, i) => if has-price(row) { text(font: "JetBrains Mono", size: 11pt)[□] }) },
      ..line-columns(if not priced [Option] else if items.len() > 0 [Tick to add] else [Tick to choose]),
      if taxed { kit.column([Before tax], align: right, (row, i) => if row.rate not in (none, 0) { on-line(row, "rate", money(net(row))) }) },
      kit.column(if taxed [With tax] else [Amount], align: right, (row, i) => last(row, with-tax(row))),
      foot: if priced {
        (none, [#if tickable.len() == options.len() [All options] else [All the priced options]#in-code], none, none, if taxed { money(extras.net) }, sum-words(extras.gross))
      },
    )
    if items.len() == 0 { price-note }
    if items.len() > 0 or priced and (taxed or tickable.len() < options.len()) { note({
      if items.len() > 0 [None of these is in the price.]
      if taxed and priced [ The last column has #tax-words added.]
      if tickable.len() < options.len() [ One on request has no price yet, so it cannot be ticked. Ask us for its price.]
      if complete and tickable.len() == options.len() [ With every one of them the price comes to #qm.region("options", strong-sans(money(round(price.gross + extras.gross))))#if taxed [, tax included].]
    }) }
  })
]
#if items.len() + options.len() == 0 { price-note }

#if d.conditions != "" { kit.section([Terms], qm.ink(d, "conditions"), field: "conditions") }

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
    let unbroken = kit.dates.long.replace("] [", "]\u{A0}[").replace(", [", ",\u{A0}[")
    let ticked = [each option ticked in @options#if taxed [, at its price with tax]]
    par(justify: false)[
      By signing, #client accepts this proposal#if d.issued != none [ of #qm.ink(d, "issued", unbroken)]#if d.conditions != "" [ and its terms]#if complete {
        if price.gross == 0 [, at no charge] else [, at a price of #strong(qm.region("items", money(price.gross)))#if code != none [ (#code)]#if taxed [ including #tax-words]]
        if tickable.len() > 0 [, plus #ticked]
      } else if tickable.len() > 0 [, with #ticked].
      #if to-price > 0 [#strong[The price is not complete.] In @price, #lines-to-price #if to-price == 1 [has] else [have] no price yet, so this signature agrees to no total.]
      #if d.valid_until != none [The offer is open until #strong(qm.ink(d, "valid_until", unbroken)).]
    ]
    kit.signatures(..party("to"), ..party("from"))
  })
}
