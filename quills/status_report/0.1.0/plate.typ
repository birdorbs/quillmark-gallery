#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/report-kit:0.1.0" as kit
#import "@local/money-kit:0.1.0" as money-kit

#let d = qm.data

// Each state has a word, a colour and a shape of its own, so none is told by colour alone.
#let states = (
  off_track: (word: "Off track", tone: kit.tones.bad, shape: "■"),
  at_risk: (word: "At risk", tone: kit.tones.warn, shape: "▲"),
  on_track: (word: "On track", tone: kit.tones.good, shape: "●"),
  done: (word: "Done", tone: kit.accent, shape: "✓"),
)
#let state-word = 23pt
#let block-width = 6.8in
#let side-margin = (kit.papers.at(d.paper, default: kit.papers.us_letter).width - block-width) / 2

#let shape(state, size: 1em) = text(font: "JetBrains Mono", size: size, fill: state.tone, weight: "bold", state.shape)
#let health-pill(row) = if row.health in states {
  let state = states.at(row.health)
  qm.region(row.at("$path") + "health", kit.pill(tone: state.tone, shape(state) + h(0.4em) + state.word))
}

#let titled = d.title != ""
#let period = kit.date-span(d, "period_start", "period_end")
#if d.period_start != none and d.period_end != none and d.period_end < d.period_start {
  qm.warn("period_end", "The period ends before it starts. Check the two dates.")
}

#show: kit.sheet.with(
  paper: d.paper,
  title: (if titled { (qm.str(d.title),) } + ("Status report",)).join(": "),
  author: d.authors.map(author => qm.str(author.name)).filter(name => name != ""),
  numbered: false,
  margin: (left: side-margin, right: side-margin, top: 0.75in, bottom: 0.9in),
  running-title: if titled { qm.ink(d, "title") } else [Status report],
  running-note: period,
  marking: (qm.ink(d, "marking"), qm.ink(d, "number")).filter(part => part != none).join[ #sym.dot.c ],
)

#let tally = {
  let counted = states.pairs().map(((id, state)) => (state: state, rows: d.workstreams.filter(row => row.health == id))).filter(entry => entry.rows.len() > 0)
  if counted.len() > 0 {
    set text(font: kit.sans, size: kit.size.fact, number-type: "lining")
    kit.label[Workstreams]
    for (state, rows) in counted {
      block(above: kit.unit, below: 0pt, qm.region("workstreams", [#shape(state)#h(0.5em)#rows.len() #lower(state.word)]))
    }
  }
}

#let state = states.at(d.health, default: none)
#let before = states.at(d.previous_health, default: none)
#let banner = if state != none or d.summary != "" {
  block(
    width: 100%,
    above: 3 * kit.unit,
    below: 3 * kit.unit,
    fill: if state != none { state.tone.lighten(92%) } else { kit.wash },
    radius: 2pt,
    inset: 2.5 * kit.unit,
    grid(
      columns: if tally != none { (1fr, auto) } else { (1fr,) },
      column-gutter: 5 * kit.unit,
      {
        if state != none {
          block(above: 0pt, below: 2 * kit.unit, {
            qm.region("health", text(font: kit.sans, size: state-word, weight: "semibold", fill: state.tone, [#shape(state, size: 0.8em)#h(0.35em)#state.word]))
            if before != none {
              [ ] + h(0.5em)
              qm.region("previous_health", text(font: kit.sans, size: kit.size.fact, fill: kit.muted, if before == state [Unchanged] else [Was #lower(before.word)]))
            }
          })
        }
        set par(justify: false)
        qm.ink(d, "summary")
      },
      ..if tally != none { (tally,) },
    ),
  )
}

#let named = d.authors.filter(author => author.name != "")
#let in-strip = named.len() <= 2
#let author-lines(author) = kit.lines(
  { qm.ink(author, "name"); if author.role != "" { [, ]; text(fill: kit.muted, qm.ink(author, "role")) } },
  if author.email != "" { text(size: kit.size.small, fill: kit.muted, qm.ink(author, "email")) },
)

// A due date prints without its year while the day alone cannot be mistaken for another year's.
#let as-of = if d.issued != none { d.issued } else { datetime.today() }
#let due-pattern(rows) = if rows.all(row => row.due == none or calc.abs((row.due - as-of).days()) < 300) { kit.dates.row } else { kit.dates.short }

#kit.title-block(
  if titled { qm.ink(d, "title") } else [Status report],
  kicker: qm.ink(d, "organization"),
  subtitle: (if titled [Status report], period).filter(part => part != none).join[, ],
  facts: {
    banner
    kit.facts(
      if in-strip { kit.fact[Reported by][#kit.lines(..named.map(author-lines))] },
      kit.fact[Prepared for][#qm.ink(d, "prepared_for")],
      kit.fact[Issued][#qm.ink(d, "issued", kit.dates.long)],
    )
    if not in-strip {
      kit.labelled[Reported by][#block(
        above: 1.5 * kit.unit,
        kit.byline(..named.map(author => (name: qm.ink(author, "name"), detail: (qm.ink(author, "role"), qm.ink(author, "email"))))),
      )]
    }
  },
)

// A column nobody filled is left out.
#let column-if-used(rows, heading, key, ..options) = if rows.any(row => row.at(key) not in ("", none)) {
  kit.field-column(heading, key, ..options)
}

#kit.labelled[Decisions needed][#kit.data-table(
  d.decisions,
  kit.field-column([Decision], "decision", width: 3fr),
  column-if-used(d.decisions, [Who decides], "owner", width: 1fr),
  column-if-used(d.decisions, [By], "due", format: due-pattern(d.decisions), align: right),
)]

#kit.labelled[Workstreams][#kit.data-table(
  d.workstreams,
  kit.field-column([Workstream], "name", width: 1.1fr),
  if d.workstreams.any(row => row.health in states) { kit.column([Health], (row, i) => health-pill(row)) },
  column-if-used(d.workstreams, [Where it stands], "note", width: 3.3fr),
  column-if-used(d.workstreams, [Owner], "owner", width: 1fr),
  column-if-used(d.workstreams, [Due], "due", format: due-pattern(d.workstreams), align: right),
)]

// A measure and its earlier value print to as many decimal places as the longer of the two has.
#let places(x) = { let parts = money-kit.quantity(x).split("."); if parts.len() > 1 { parts.last().len() } else { 0 } }
#let to-places(x, count) = {
  let whole = money-kit.quantity(x)
  let missing = count - places(x)
  if missing > 0 { whole + if places(x) == 0 { "." } + "0" * missing } else { whole }
}
#let minus = str(sym.minus)
#let is-currency(unit) = unit.match(regex("^\p{Sc}$")) != none
#let with-unit(number, unit) = {
  if unit == "" { number } else if is-currency(unit) {
    if number.starts-with(minus) { minus + sym.wj + unit + number.slice(minus.len()) } else { unit + number }
  } else if unit in ("%", "°") { number + unit } else { number + sym.space.nobreak + unit }
}
// A figure too long for its column is set smaller.
#let large(body, verdict) = layout(space => {
  let figure = text.with(size: kit.size.section, weight: "semibold")
  let width = measure(figure(body)).width
  box(if width > space.width { figure(size: kit.size.section * (space.width / width) * 0.98, body) } else { figure(body) })
  verdict
})
#let measure-cells(row) = {
  let values = (row.previous, row.current).filter(value => value != none)
  let unit = qm.str(row.unit)
  let count = calc.max(0, ..values.map(places))
  if count == 1 and is-currency(unit) { count = 2 }
  let claim(key, body) = qm.region(row.at("$path") + key, body)
  let value(key) = with-unit(to-places(row.at(key), count), unit)
  let change = if values.len() == 2 { calc.round(row.current - row.previous, digits: count) }
  let verdict = if change not in (none, 0) and row.better != "" {
    if (change > 0) == (row.better == "higher") { (word: "better", tone: kit.tones.good) } else { (word: "worse", tone: kit.tones.bad) }
  }
  (
    kit.label(qm.ink(row, "name")),
    if row.current != none {
      large(claim("current", value("current")), if verdict != none { [ ] + h(0.3em); claim("better", text(fill: verdict.tone, weight: "semibold", verdict.word)) })
    },
    {
      set text(size: kit.size.small, fill: kit.muted)
      if change == 0 { claim("previous")[No change] } else {
        if change != none {
          claim("unit", text(fill: kit.ink, { if change > 0 [+]; with-unit(to-places(change, count), if unit == "%" { "pts" } else { unit }) }))
          [ from ]
        } else if row.previous != none [Was ]
        if row.previous != none { claim("previous", value("previous")) }
      }
    },
  )
}

#let measures = d.metrics.filter(row => row.name != "" or row.current != none)
#let per-row = 4
#if measures.len() > 0 {
  kit.labelled[Measures][#{
    set text(font: kit.sans, size: kit.size.fact, number-type: "lining")
    set par(justify: false, leading: 0.5em)
    for chunk in measures.chunks(per-row) {
      let cells = chunk.map(measure-cells)
      block(
        width: 100%, breakable: false, above: 1.75 * kit.unit, below: 3 * kit.unit,
        grid(columns: (1fr,) * per-row, column-gutter: 3 * kit.unit, row-gutter: kit.unit,
          ..range(3).map(i => range(per-row).map(j => if j < cells.len() { cells.at(j).at(i) })).flatten()),
      )
    }
  }]
}

#let points(key) = {
  set text(font: kit.sans, size: kit.size.fact, number-type: "lining")
  set par(justify: false, leading: 0.5em)
  list(..qm.ink(d, key).filter(point => point != none))
}
#let halves = (
  if d.highlights.len() > 0 { kit.labelled[Highlights][#points("highlights")] },
  if d.next_steps.len() > 0 { kit.labelled[Next][#points("next_steps")] },
).filter(half => half != none)
#if halves.len() > 0 {
  block(above: 3.25 * kit.unit, below: 3 * kit.unit, grid(columns: halves.map(_ => 1fr), column-gutter: 4 * kit.unit, ..halves))
}

#kit.labelled[Risks][#kit.data-table(
  d.risks,
  kit.field-column([Risk], "risk", width: 1fr),
  column-if-used(d.risks, [What we are doing], "mitigation", width: 1fr),
  column-if-used(d.risks, [Owner], "owner"),
)]

#if d.at("$body", default: "") != "" { kit.sections(d) }
