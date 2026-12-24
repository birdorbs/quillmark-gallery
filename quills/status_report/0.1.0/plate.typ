#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/report-kit:0.1.0" as kit
#import "@local/money-kit:0.1.0" as money-kit

#let d = qm.data

// Each state has a word, a colour and a shape of its own, so none is told by colour alone.
#let states = (
  off_track: (word: "Off track", tone: kit.tones.bad, shape: "■", trouble: true),
  at_risk: (word: "At risk", tone: kit.tones.warn, shape: "▲", trouble: true),
  on_track: (word: "On track", tone: kit.tones.good, shape: "●", trouble: false),
  done: (word: "Done", tone: kit.accent, shape: "✓", trouble: false),
)
#let unstated = (word: "Not stated", tone: kit.muted, shape: "–")
#let state-word = 23pt
#let block-width = 6.8in
#let side-margin = (kit.papers.at(d.paper, default: kit.papers.us_letter).width - block-width) / 2

#let shape(state, size: 1em, fill: auto) = text(font: "JetBrains Mono", size: size, fill: if fill == auto { state.tone } else { fill }, weight: "bold", state.shape)
// The states that need the reader stand solid, so a grey print picks them out too.
#let health-pill(row) = if row.health in states {
  let state = states.at(row.health)
  qm.region(row.at("$path") + "health", kit.pill(
    tone: state.tone,
    solid: state.trouble,
    shape(state, fill: if state.trouble { white } else { auto }) + h(0.4em) + state.word,
  ))
}

// A row added in the form and not yet typed prints nothing.
#let filled(row) = row.pairs().any(((key, value)) => not key.starts-with("$") and value not in ("", none))
#let (decisions, workstreams, risks) = (d.decisions, d.workstreams, d.risks).map(rows => rows.filter(filled))
#let points = (highlights: none, next_steps: none)
#for key in points.keys() { points.insert(key, if d.at(key).len() > 0 { qm.ink(d, key).filter(point => point != none) } else { () }) }

#let titled = d.title != ""
#let period = kit.date-span(d, "period_start", "period_end")
#if d.period_start != none and d.period_end != none and d.period_end < d.period_start {
  qm.warn("period_end", "The period ends before it starts. They print in order; check that both are right.")
}

// The running header has room for one line above it.
#let running-title = {
  let words = qm.str(d.title).clusters()
  if not titled [Status report] else if words.len() <= 80 { qm.ink(d, "title") } else {
    qm.region("title", words.slice(0, 80).join().split(" ").slice(0, -1).join(" ").trim(regex("[,;: ]"), at: end) + "…")
  }
}

#show: kit.sheet.with(
  paper: d.paper,
  title: (if titled { (qm.str(d.title),) } + ("Status report",)).join(": "),
  author: d.authors.map(author => qm.str(author.name)).filter(name => name != ""),
  numbered: false,
  margin: (left: side-margin, right: side-margin, top: 0.7in, bottom: 0.8in),
  running-title: running-title,
  running-note: period,
  marking: (qm.ink(d, "marking"), qm.ink(d, "number")).filter(part => part != none).join[ #sym.dot.c ],
)

// A day prints without its year while it lies within half a year of the issue date, where no other
// year's can be meant.
#let as-of = if d.issued != none { d.issued } else { datetime.today() }
#let due-pattern(..days) = if days.pos().all(day => day == none or calc.abs((day - as-of).days()) <= 180) { (row: kit.dates.row, prose: "[month repr:long] [day padding:none]") } else { (row: kit.dates.short, prose: kit.dates.long) }

#let rated = workstreams.filter(row => row.health in states)
#let tally = if rated.len() > 0 {
  let entry(state, count) = qm.region("workstreams", [#shape(state)#h(0.5em)#count #lower(state.word)])
  states.pairs().map(((id, state)) => (state, rated.filter(row => row.health == id).len())).filter(((state, count)) => count > 0).map(((state, count)) => entry(state, count))
  if workstreams.len() > rated.len() { (entry(unstated, workstreams.len() - rated.len()),) }
}
#let asked = if decisions.len() > 0 {
  let days = decisions.map(row => row.due).filter(day => day != none).sorted()
  let count = decisions.len()
  qm.region("decisions", {
    if count == 1 [1 decision needed] else [#count decisions needed]
    if days.len() > 0 [#if count > 1 [, the first] by #days.first().display(due-pattern(days.first()).prose)]
  })
}

#let state = states.at(d.health, default: none)
#let before = states.at(d.previous_health, default: none)
#if state == none and (before != none or rated.len() > 0) {
  qm.warn("health", "The report gives no overall health" + (if before != none { ", so the health last time does not print" } else { ", though it rates its workstreams" }) + ". Pick one.")
}
#let small(body) = text(font: kit.sans, size: kit.size.fact, number-type: "lining", body)
#let headed = state != none or d.summary != ""
#let banner = if headed or tally != none {
  block(
    width: 100%,
    above: 2.5 * kit.unit,
    below: 2.5 * kit.unit,
    fill: if state != none { state.tone.lighten(92%) } else { kit.wash },
    radius: 2pt,
    inset: (x: 2.5 * kit.unit, y: 2.25 * kit.unit),
    if not headed { small(tally.join(h(2em)) + if asked != none { linebreak() + asked }) } else {
      grid(
        columns: if tally != none { (1fr, auto) } else { (1fr,) },
        column-gutter: 5 * kit.unit,
        {
          if state != none {
            block(above: 0pt, below: 2 * kit.unit, {
              qm.region("health", text(font: kit.sans, size: state-word, weight: "semibold", fill: state.tone, [#shape(state, size: 0.8em)#h(0.35em)#state.word]))
              if before != none {
                [ ] + h(0.5em)
                qm.region("previous_health", text(fill: kit.muted, small(if before == state [Unchanged] else [Was #lower(before.word)])))
              }
            })
          }
          set par(justify: false)
          qm.ink(d, "summary")
          if asked != none { block(above: 2 * kit.unit, below: 0pt, small(text(weight: "semibold", asked))) }
        },
        ..if tally != none { (small(kit.label[Workstreams] + tally.map(entry => block(above: kit.unit, below: 0pt, entry)).join()),) },
      )
    },
  )
}

#let named = d.authors.filter(author => author.name != "")
#let in-strip = named.len() <= 2
#let author-lines(author) = kit.lines(
  { qm.ink(author, "name"); if author.role != "" { [, ]; text(fill: kit.muted, qm.ink(author, "role")) } },
  if author.email != "" { text(size: kit.size.small, fill: kit.muted, qm.ink(author, "email")) },
)

#kit.title-block(
  if titled { qm.ink(d, "title") } else [Status report],
  kicker: qm.ink(d, "organization"),
  subtitle: (if titled [Status report], period).filter(part => part != none).join[, ],
  facts: {
    kit.facts(
      if in-strip { kit.fact[Reported by][#kit.lines(..named.map(author-lines))] },
      kit.fact[Prepared for][#qm.ink(d, "prepared_for")],
      kit.fact[Issued][#qm.ink(d, "issued", kit.dates.long)],
    )
    banner
  },
)

// A column nobody filled is left out.
#let column-if-used(rows, heading, key, ..options) = if rows.any(row => row.at(key) not in ("", none)) {
  kit.field-column(heading, key, ..options)
}

#let due-days(rows) = due-pattern(..rows.map(row => row.due)).row

#kit.labelled(fill: kit.accent)[Decisions needed][#kit.data-table(
  decisions,
  kit.field-column([Decision], "decision", width: 3fr),
  column-if-used(decisions, [Who decides], "owner", width: 1fr),
  column-if-used(decisions, [By], "due", format: due-days(decisions), align: right),
)]

#kit.labelled[Workstreams][#kit.data-table(
  workstreams,
  kit.field-column([Workstream], "name", width: 1.1fr),
  if rated.len() > 0 { kit.column([Health], (row, i) => health-pill(row)) },
  column-if-used(workstreams, [Where it stands], "note", width: 3.3fr),
  column-if-used(workstreams, [Owner], "owner", width: 1fr),
  column-if-used(workstreams, [Due], "due", format: due-days(workstreams), align: right),
)]

// A measure and its earlier value print to as many decimal places as the longer of the two has.
#let places(x) = { let parts = money-kit.quantity(x).split("."); if parts.len() > 1 { parts.last().len() } else { 0 } }
#let to-places(x, count) = {
  let whole = money-kit.quantity(x)
  let missing = count - places(x)
  if missing > 0 { whole + if places(x) == 0 { "." } + "0" * missing } else { whole }
}
#let minus = str(sym.minus)
// A unit in the three parts it prints in: what stands before the number, what follows close, and
// what follows after a space. "$M", "$ M" and "M$" are millions of dollars, "US$" is dollars, and
// "$/ride" and "% of trips" keep their words behind.
#let unit-parts(typed) = {
  let unit = typed.trim()
  if unit.match(regex("(?i)^(percent|per cent|percentage|pct\\.?|％)$")) != none { unit = "%" }
  let scales = "(?i:k|m|mn|mio|mm|b|bn|bio|t|tn|thousand|million|billion|trillion)"
  let sign = "((?:US|CA|C|AU|A|NZ|HK|SG|S|R|MX|NT|CN|JP)?\\p{Sc})"
  let turned = unit.match(regex("^(" + scales + ")\\s?" + sign + "$"))
  if turned != none { unit = turned.captures.rev().join() }
  let money = unit.match(regex("^" + sign + "(.*)$"))
  if money != none {
    let (sign, rest) = money.captures
    let scaled = rest.match(regex("^\\s?(" + scales + ")([^\\p{L}].*)?$"))
    if scaled == none { return (sign: sign, close: "", apart: rest.trim(), scaled: false) }
    let (scale, rest) = scaled.captures.map(part => if part == none { "" } else { part.trim() })
    let is-word = scale.len() > 3
    return (sign: sign, close: if is-word { "" } else { scale }, apart: if is-word { (scale + " " + rest).trim() } else { rest }, scaled: true)
  }
  let close = unit.match(regex("^([%°])(?:\\s(.*))?$"))
  if close != none { return (sign: "", close: close.captures.first(), apart: if close.captures.last() != none { close.captures.last() } else { "" }, scaled: false) }
  (sign: "", close: "", apart: unit, scaled: false)
}
#let with-unit(number, unit) = {
  let minus-first = number.starts-with(minus)
  if minus-first and unit.sign != "" { minus + hide(sym.wj) + unit.sign + number.slice(minus.len()) } else { unit.sign + number }
  unit.close
  if unit.apart.starts-with("/") { unit.apart } else if unit.apart != "" { sym.space.nobreak + unit.apart }
}
// A figure too long for its column is set smaller.
#let large(body) = layout(space => {
  let figure = text.with(size: kit.size.section, weight: "semibold")
  let width = measure(figure(body)).width
  box(if width > space.width { figure(size: kit.size.section * (space.width / width) * 0.98, body) } else { figure(body) })
})
#let measure-cells(row) = {
  let values = (row.previous, row.current).filter(value => value != none)
  let unit = unit-parts(qm.str(row.unit))
  let count = calc.max(0, ..values.map(places))
  if count == 1 and unit.sign != "" and not unit.scaled { count = 2 }
  let path = row.at("$path")
  let claim(key, body) = qm.region(path + key, body)
  let value(key) = with-unit(to-places(row.at(key), count), unit)
  let change = if values.len() == 2 { calc.round(row.current - row.previous, digits: count) }
  let points = if change != none { (sign: "", close: "", apart: if to-places(calc.abs(change), count) == "1" { "pt" } else { "pts" }, scaled: false) }
  let verdict = if change not in (none, 0) and row.better_when != "" {
    if (change > 0) == (row.better_when == "higher") { (word: "better", tone: kit.tones.good) } else { (word: "worse", tone: kit.tones.bad) }
  }
  let cautions = {
    if row.current == none { qm.warn(path + "current", "This measure has no value for this period, so a dash prints in its place.") }
    for key in ("previous", "current") {
      if row.at(key) not in (none, 0) and money-kit.quantity(row.at(key)).find(regex("[1-9]")) == none {
        qm.warn(path + key, "This prints as 0, since a measure keeps six decimal places. Give it in a smaller unit.")
      }
    }
  }
  (
    cautions + kit.label(qm.ink(row, "name")),
    large(claim("current", if row.current != none { value("current") } else { text(fill: kit.muted)[–] })),
    {
      set text(size: kit.size.small, fill: kit.muted)
      if change == 0 { claim("previous")[No change] } else {
        if verdict != none { claim("better_when", text(fill: verdict.tone, weight: "semibold", verdict.word)) + [, ] }
        if change != none {
          claim("unit", text(fill: kit.ink, { if change > 0 [+]; with-unit(to-places(change, count), if unit.close == "%" { points } else { unit }) }))
          [ from#sym.space.nobreak]
        } else if row.previous != none [Was ]
        if row.previous != none { claim("previous", value("previous")) }
      }
    },
  )
}

#let measures = d.metrics.filter(row => row.name != "" or row.current != none or row.previous != none)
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
          align: (_, y) => if y == 0 { bottom } else { top },
          ..range(3).map(i => range(per-row).map(j => if j < cells.len() { cells.at(j).at(i) })).flatten()),
      )
    }
  }]
}

#let bullets(rows) = {
  set text(font: kit.sans, size: kit.size.fact, number-type: "lining")
  set par(justify: false, leading: 0.5em)
  list(..rows)
}
#let halves = (
  if points.highlights.len() > 0 { kit.labelled[Highlights][#bullets(points.highlights)] },
  if points.next_steps.len() > 0 { kit.labelled[Next][#bullets(points.next_steps)] },
).filter(half => half != none)
#if halves.len() > 0 {
  block(above: 3.25 * kit.unit, below: 3 * kit.unit, grid(columns: halves.map(_ => 1fr), column-gutter: 4 * kit.unit, ..halves))
}

#kit.labelled[Risks][#kit.data-table(
  risks,
  kit.field-column([Risk], "risk", width: 1fr),
  column-if-used(risks, [What we are doing], "mitigation", width: 1fr),
  column-if-used(risks, [Owner], "owner"),
)]

#if d.at("$body", default: "") != "" { block(width: kit.text-width, kit.sections(d)) }

#if not in-strip {
  kit.labelled[Reported by][#block(
    above: 1.5 * kit.unit,
    kit.byline(..named.map(author => (name: qm.ink(author, "name"), detail: (qm.ink(author, "role"), qm.ink(author, "email"))))),
  )]
}
