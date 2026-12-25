#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/report-kit:0.1.0" as kit
#import "@local/money-kit:0.1.0" as money-kit

#let d = qm.data

#let states = (
  off_track: (word: "Off track", tone: "bad"),
  at_risk: (word: "At risk", tone: "warn"),
  on_track: (word: "On track", tone: "good"),
  done: (word: "Done", tone: "good"),
)
#let health(record, key: "health") = {
  let state = states.at(record.at(key), default: none)
  if state != none { qm.region(record.at("$path", default: "") + key, kit.status(state.word, tone: state.tone)) }
}

// A row added in the form and not yet typed prints nothing.
#let filled(row) = row.pairs().any(((key, value)) => not key.starts-with("$") and value not in ("", none, false))
#let (decisions, workstreams, milestones, budget, risks) = (d.decisions, d.workstreams, d.milestones, d.budget, d.risks).map(rows => rows.filter(filled))
#let points = (highlights: none, next_steps: none)
#for key in points.keys() { points.insert(key, if d.at(key).len() > 0 { qm.ink(d, key).filter(point => point != none) } else { () }) }

#let titled = d.title != ""
#let period = kit.date-span(d, "period_start", "period_end")
#if d.period_start != none and d.period_end != none and d.period_end < d.period_start {
  qm.warn("period_end", "The period ends before it starts. They print in order; check that both are right.")
}

#show: kit.sheet.with(
  paper: d.paper,
  title: (if titled { (qm.str(d.title),) } + ("Status report",)).join(": "),
  author: d.authors.map(author => qm.str(author.name)).filter(name => name != ""),
  face: "sans",
  numbered: false,
  running-title: if titled { qm.ink(d, "title") } else [Status report],
  running-note: if period != none [Status report, #period],
  marking: qm.ink(d, "marking"),
)

#let as-of = if d.issued != none { d.issued } else { datetime.today() }
#for decision in decisions.filter(row => row.due != none and row.due < as-of) {
  qm.warn(decision.at("$path") + "due", "This answer is needed before the day the report is issued. Check both dates, and the year first.")
}

#let state = states.at(d.health, default: none)
#let before = states.at(d.previous_health, default: none)
#let rated = workstreams.any(row => row.health in states)
#if state == none and (before != none or rated) {
  qm.warn("health", "The report gives no overall health" + (if before != none { ", so the health last time does not print" } else { ", though it rates its workstreams" }) + ". Pick one.")
}

#let named = d.authors.filter(author => author.name != "")
#let at-head = named.len() <= 2
#let author-lines(author) = kit.lines(
  (qm.ink(author, "name"), if author.role != "" { qm.ink(author, "role") }).filter(part => part != none).join[, ],
  qm.ink(author, "email"),
)

#kit.title-block(
  if titled { qm.ink(d, "title") } else [Status report],
  organization: qm.ink(d, "organization"),
  mark: qm.image.with(d, "logo"),
  kind: qm.ink(d, "number"),
  subtitle: (if titled [Status report], period).filter(part => part != none).join[, ],
  facts: kit.facts(
    kit.fact[Overall status][#if state != none {
      health(d)
      if before != none { [ ] + qm.region("previous_health")[(#if before == state [unchanged] else [was #lower(before.word)])] }
    }],
    kit.fact[Report date][#qm.ink(d, "issued", kit.dates.long)],
    if at-head { kit.fact[Prepared by][#kit.lines(..named.map(author-lines))] },
    kit.fact[Prepared for][#qm.ink(d, "prepared_for")],
  ),
)

#if d.summary != "" { kit.labelled[Summary][#qm.ink(d, "summary")] }

#let brief-table(..parts) = if parts.pos().first().len() > 0 { kit.kept(kit.data-table(..parts)) }

// A column nobody filled is left out.
#let column-if-used(rows, heading, key, ..options) = if rows.any(row => row.at(key) not in ("", none)) {
  kit.field-column(heading, key, ..options)
}

#kit.labelled[Decisions needed][#brief-table(
  decisions,
  kit.field-column([Decision], "decision", width: 3fr),
  column-if-used(decisions, [Who decides], "owner", width: 1fr),
  column-if-used(decisions, [Needed by], "due", format: kit.dates.short),
)]

#kit.labelled[Workstreams][#brief-table(
  workstreams,
  kit.field-column([Workstream], "name", width: 1.1fr),
  if rated { kit.column([Status], (row, i) => health(row)) },
  column-if-used(workstreams, [Where it stands], "note", width: 3.3fr),
  column-if-used(workstreams, [Owner], "owner", width: 1fr),
)]

#let variance(row) = if row.baseline != none and row.forecast != none {
  let days = (row.forecast - row.baseline).days()
  let size = calc.abs(days)
  qm.region(row.at("$path") + "forecast", if days == 0 [On time] else {
    [#size #if size == 1 [day] else [days] #if days > 0 [late] else [early]]
  })
}
#for row in milestones.filter(row => row.happened and row.forecast != none and row.forecast > as-of) {
  qm.warn(row.at("$path") + "forecast", "This milestone is marked as reached on a day after the report is issued. Check the date, or untick it.")
}
#kit.labelled[Milestones][#brief-table(
  milestones,
  kit.field-column([Milestone], "name", width: 1fr),
  column-if-used(milestones, [Baseline], "baseline", format: kit.dates.short),
  if milestones.any(row => row.forecast != none) {
    kit.column([Forecast], (row, i) => {
      qm.ink(row, "forecast", kit.dates.short)
      if row.happened and row.forecast != none { qm.region(row.at("$path") + "happened")[ (actual)] }
    })
  },
  if milestones.any(row => row.baseline != none and row.forecast != none) { kit.column([Variance], (row, i) => variance(row)) },
)]

#let round(x) = money-kit.round-money(x, currency: d.currency)
#let sum(key) = round(budget.map(row => if row.at(key) == none { 0 } else { row.at(key) }).sum(default: 0))
#let amounts = budget.map(row => (row.budget, row.spent, row.forecast)).flatten().filter(x => x != none)
#let money = money-kit.money.with(currency: d.currency, whole: amounts.all(x => calc.fract(x) == 0))
#let amount(row, key) = if row.at(key) != none { qm.region(row.at("$path") + key, money(row.at(key))) }
// What the forecast leaves of the budget, or runs past it.
#let left-over(budgeted, forecast) = if budgeted != none and forecast != none {
  let rest = round(budgeted - forecast)
  if rest == 0 [None] else if rest > 0 [#money(rest) under] else [#money(-rest) over]
}
#let spends = budget.any(row => row.spent != none)
#let forecasts = budget.any(row => row.forecast != none)
#let comparable = budget.len() > 0 and budget.all(row => row.budget != none and row.forecast != none)
// A sum with a gap in it is no total, so its cell stays empty.
#let total(key) = if budget.all(row => row.at(key) != none) { money(sum(key)) }
#kit.labelled[Budget][#brief-table(
  budget,
  kit.field-column([Item], "item", width: 1fr),
  kit.column([Budget], align: right, (row, i) => amount(row, "budget")),
  if spends { kit.column([Spent to date], align: right, (row, i) => amount(row, "spent")) },
  if forecasts { kit.column([Forecast at completion], align: right, (row, i) => amount(row, "forecast")) },
  if forecasts { kit.column([Variance], align: right, (row, i) => left-over(row.budget, row.forecast)) },
  foot: if budget.len() > 1 { ([Total], total("budget"), total("spent"), total("forecast"), if comparable { left-over(sum("budget"), sum("forecast")) }) },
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
#let measured(row) = {
  let values = (row.previous, row.current).filter(value => value != none)
  let unit = unit-parts(qm.str(row.unit))
  let count = calc.max(0, ..values.map(places))
  if count == 1 and unit.sign != "" and not unit.scaled { count = 2 }
  let path = row.at("$path")
  let claim(key, body) = qm.region(path + key, body)
  let value(key) = if row.at(key) != none { claim(key, with-unit(to-places(row.at(key), count), unit)) }
  let change = if values.len() == 2 { calc.round(row.current - row.previous, digits: count) }
  let points = if change != none { (sign: "", close: "", apart: if to-places(calc.abs(change), count) == "1" { "point" } else { "points" }, scaled: false) }
  let verdict = if change not in (none, 0) and row.better_when != "" {
    if (change > 0) == (row.better_when == "higher") [better] else [worse]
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
    before: value("previous"),
    now: cautions + if row.current != none { value("current") } else [–],
    change: if change == 0 { claim("previous")[None] } else if change != none {
      claim("unit", { if change > 0 [+]; with-unit(to-places(change, count), if unit.close == "%" { points } else { unit }) })
      if verdict != none { [, ] + claim("better_when", verdict) }
    },
  )
}
#let measures = d.metrics.filter(row => row.name != "" or row.current != none or row.previous != none)
#kit.labelled[Measures][#brief-table(
  measures,
  kit.field-column([Measure], "name", width: 1fr),
  if measures.any(row => row.previous != none) { kit.column([Last report], align: right, (row, i) => measured(row).before) },
  kit.column([This report], align: right, (row, i) => measured(row).now),
  if measures.any(row => row.previous != none and row.current != none) { kit.column([Change], align: right, (row, i) => measured(row).change) },
)]

#kit.labelled[Risks][#brief-table(
  risks,
  kit.field-column([Risk], "risk", width: 1fr),
  column-if-used(risks, [What we are doing], "mitigation", width: 1fr),
  column-if-used(risks, [Owner], "owner"),
)]

#if points.highlights.len() > 0 { kit.labelled[Done this period][#list(..points.highlights)] }
#if points.next_steps.len() > 0 { kit.labelled[Next steps][#list(..points.next_steps)] }

#if d.at("$body", default: "") != "" { kit.sections(d) }

#if not at-head {
  kit.labelled[Prepared by][#kit.byline(..named.map(author => (name: qm.ink(author, "name"), detail: (qm.ink(author, "role"), qm.ink(author, "email")))))]
}
