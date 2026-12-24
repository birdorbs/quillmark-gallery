#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/report-kit:0.1.0" as kit

#let d = qm.data

#let accent = rgb("#46378f")
#let severities = (
  sev1: (word: "Sev 1", tone: rgb("#7a1f5c"), meaning: [Critical]),
  sev2: (word: "Sev 2", tone: "bad", meaning: [Major]),
  sev3: (word: "Sev 3", tone: "warn", meaning: [Minor]),
  sev4: (word: "Sev 4", tone: "neutral", meaning: [Low]),
)
#let statuses = (
  draft: (word: "Draft", tone: "warn"),
  in_review: (word: "In review", tone: "accent"),
  final: (word: "Final", tone: "good"),
)
#let action-types = (prevent: [Prevent], detect: [Detect], mitigate: [Mitigate], process: [Process])
#let action-states = (
  open: (word: "Open", tone: "neutral"),
  in_progress: (word: "In progress", tone: "accent"),
  done: (word: "Done", tone: "good"),
)
#let mark(record, key, words) = {
  let entry = words.at(record.at(key), default: none)
  if entry != none { qm.region(record.at("$path", default: "") + key, kit.pill(entry.word, tone: entry.tone)) }
}

// A column no row fills in is left out.
#let field-column(rows, heading, key, ..options) = if rows.any(row => row.at(key) not in ("", none)) { kit.field-column(heading, key, ..options) }

// The four moments an incident turns on, those that are known, in the order they should fall.

#let moments = (
  (key: "started", word: [Started]),
  (key: "detected", word: [Detected]),
  (key: "mitigated", word: [Mitigated]),
  (key: "resolved", word: [Resolved]),
).filter(moment => d.at(moment.key) != none)
#let disordered = range(1, moments.len()).filter(i => d.at(moments.at(i).key) < d.at(moments.at(i - 1).key))
#for i in disordered {
  let (before, after) = (moments.at(i - 1).key, moments.at(i).key)
  qm.warn(after, "This time is before " + before + ", so the durations are not printed. Check the time and the date of both.")
}

// Times

#let clock = "[hour]:[minute]"
#let day-of(moment) = (moment.year(), moment.month(), moment.day())
#let days = moments.map(moment => day-of(d.at(moment.key))).dedup()
#let one-day = days.len() < 2
#let minute-of(moment) = if moment != none { moment.display("[year][month][day][hour][minute]") }
#let span(length, precise: true) = {
  let minutes = calc.floor(calc.abs(length.minutes()))
  if minutes < 1 { return [#calc.floor(calc.abs(length.seconds())) s] }
  let parts = ((calc.quo(minutes, 1440), [d]), (calc.rem(calc.quo(minutes, 60), 24), [h]), (calc.rem(minutes, 60), [min]))
  if not precise and minutes >= 1440 { parts = parts.slice(0, 2) }
  parts.filter(((count, unit)) => count > 0).map(((count, unit)) => [#count~#unit]).join([ ])
}

#let actions = d.actions
#let done = actions.filter(action => action.state == "done")

#show: kit.sheet.with(
  paper: d.paper,
  title: if d.title != "" { qm.str(d.title) } else { "Incident postmortem" },
  author: d.authors.map(author => qm.str(author.name)).filter(name => name != ""),
  accent: accent,
  running-title: qm.ink(d, "title"),
  running-note: [Incident postmortem],
  marking: (qm.ink(d, "marking"), qm.ink(d, "number"), if d.version != "" [Version #qm.ink(d, "version")]).filter(part => part != none).join[ #sym.dot.c ],
)

#let severity = severities.at(d.severity, default: none)
#let revised = if d.version != "" [Version #qm.ink(d, "version")]
#let happened = if moments.len() > 0 {
  let (first, last) = (moments.first().key, moments.last().key)
  kit.lines(
    qm.ink(d, first, kit.dates.short),
    if disordered == () and day-of(d.at(last)) != day-of(d.at(first)) [to #qm.ink(d, last, kit.dates.short)],
  )
}
#let facts = (
  kit.fact[Severity][#if severity != none { kit.lines(mark(d, "severity", severities), qm.region("severity", severity.meaning)) }],
  kit.fact[Happened][#happened],
  kit.fact[Services][#if d.services.len() > 0 { kit.lines(..qm.ink(d, "services")) }],
  if d.number != "" { kit.fact[Incident][#kit.lines(qm.ink(d, "number"), revised)] } else { kit.fact[Version][#qm.ink(d, "version")] },
  kit.fact(if d.status != "" [Report] else [Issued])[#kit.lines(mark(d, "status", statuses), qm.ink(d, "issued", kit.dates.short))],
  if actions.len() > 0 { kit.fact[Actions][#qm.region("actions")[#done.len() of #actions.len() done]] },
).filter(fact => fact != none)

#kit.title-block(
  if d.title != "" { qm.ink(d, "title") } else [Incident postmortem],
  kicker: (qm.ink(d, "organization"), if d.title != "" [Incident postmortem]).filter(part => part != none).join[ #sym.dot.c ],
  subtitle: qm.ink(d, "subtitle"),
  byline: kit.byline(..d.authors.map(author => (name: qm.ink(author, "name"), detail: (qm.ink(author, "role"), qm.ink(author, "email"))))),
  facts: kit.facts(columns: if facts.len() > 4 { (1fr, 1fr, 1fr) } else { auto }, ..facts),
)

// Each duration with the stretch of the incident it covers, drawn to one scale.

#let known(..keys) = keys.pos().all(key => d.at(key) != none)
#let onset = if d.detected != none { "detected" } else { "started" }
#let durations = if disordered.len() > 0 { () } else { (
  (word: [Time to detect], from: "started", to: "detected"),
  (word: [Time to mitigate], from: onset, to: "mitigated"),
  if known("detected") { (word: [Time to resolve], from: onset, to: "resolved") },
  (word: [Total duration], from: "started", to: "resolved"),
).filter(row => row != none and row.from != row.to and known(row.from, row.to)) }

#let dated-clock = if one-day { clock } else { kit.dates.row + ", " + clock }
#let ends = durations.map(row => (d.at(row.from), d.at(row.to))).flatten().sorted()
#let lane(row) = layout(space => {
  let whole = calc.max((ends.last() - ends.first()).seconds(), 1)
  let at(key) = (d.at(key) - ends.first()).seconds() / whole * space.width
  let width = calc.max(at(row.to) - at(row.from), 1.5pt)
  pad(left: calc.min(at(row.from), space.width - width), rect(width: width, height: 5pt, fill: if row.word == [Total duration] { kit.ink } else { accent }))
})
#if durations.len() > 0 {
  set text(font: kit.sans, size: kit.size.fact, number-type: "lining")
  set par(justify: false)
  block(breakable: false, above: 3 * kit.unit, below: 4 * kit.unit, grid(
    columns: (auto, auto, auto, 1fr),
    column-gutter: 3 * kit.unit,
    row-gutter: 1.75 * kit.unit,
    align: horizon,
    ..durations.map(row => (
      kit.label(row.word),
      text(weight: "semibold", qm.region(row.to, span(d.at(row.to) - d.at(row.from)))),
      text(size: kit.size.small, fill: kit.muted)[#qm.ink(d, row.from, dated-clock) – #qm.ink(d, row.to, if day-of(d.at(row.from)) == day-of(d.at(row.to)) { clock } else { dated-clock })],
      lane(row),
    )).flatten(),
  ))
}

#kit.summary(qm.ink(d, "summary"))

#if d.impact != "" { kit.section([Impact], qm.ink(d, "impact"), field: "impact") }

// Events in order of time. One with no time keeps its place after the row above it, and a moment
// that no event shares stands as an entry of its own.

#let marked(at) = moments.filter(moment => minute-of(d.at(moment.key)) == minute-of(at))
#let entries = {
  let at = none
  let rows = ()
  for event in d.timeline.filter(event => event.event != "" or event.at != none) {
    if event.at != none { at = event.at }
    rows.push((at: at, event: event))
  }
  for moment in moments {
    if rows.all(row => minute-of(row.at) != minute-of(d.at(moment.key))) { rows.push((at: d.at(moment.key), moment: moment.key)) }
  }
  let fallback = datetime(year: 1, month: 1, day: 1, hour: 0, minute: 0, second: 0)
  rows.sorted(key: row => (if row.at == none { fallback } else { row.at } - fallback).seconds())
}
#if d.timeline.len() > 0 {
  kit.section([Timeline], none)
  block(sticky: true, text(font: kit.sans, size: kit.size.small, fill: kit.muted)[#if d.time_zone != "" [All times are in #qm.ink(d, "time_zone"). ]#if d.started != none [The figures on the right count from the start.]])
  let day = none
  let seen = ()
  let shown = ()
  for row in entries {
    let marks = if row.at != none and minute-of(row.at) not in seen { marked(row.at) } else { () }
    seen.push(minute-of(row.at))
    let new-day = row.at != none and day-of(row.at) != day
    if new-day { day = day-of(row.at) }
    let source = if "event" in row { (row.event, "at") } else { (d, row.moment) }
    let is-timed = "event" not in row or row.event.at != none
    let elapsed = if d.started != none and is-timed and minute-of(row.at) != minute-of(d.started) { row.at - d.started }
    shown.push((
      time: if is-timed { qm.ink(..source, clock) },
      day: if new-day { row.at.display("[weekday], " + kit.dates.long) },
      mark: if marks.len() > 0 { marks.map(moment => qm.region(moment.key, moment.word)).join[ #sym.dot.c ] },
      body: if "event" in row { qm.ink(row.event, "event") },
      aside: if elapsed != none { [#if elapsed.seconds() < 0 { sym.minus } else [+]#span(elapsed, precise: false)] },
      live: disordered == () and moments.len() > 1 and row.at != none and row.at >= d.at(moments.first().key) and row.at < d.at(moments.last().key),
    ))
  }
  kit.timeline(..shown)
}

#let body = d.at("$body", default: "")
#if body != "" {
  if body.has("children") and body.children.any(child => child.func() == heading and child.body == [Root cause]) {
    qm.warn("$body", "The page prints the heading \"Root cause\" itself, so it appears twice. Take it out of the text.")
  }
  kit.section([Root cause], d)
}

#let points(key) = list(..qm.ink(d, key))
#if d.contributing_factors.len() > 0 { kit.section([Contributing factors], points("contributing_factors")) }

#let lessons = (went_well: [What went well], went_badly: [What went badly], got_lucky: [Where we got lucky])
#if lessons.keys().any(key => d.at(key).len() > 0) { kit.section([Lessons], none) }
#for (key, words) in lessons {
  if d.at(key).len() > 0 { kit.section(words, points(key), under: 2) }
}

#if actions.len() > 0 { kit.section([Actions], none) }
#kit.data-table(
  actions,
  kit.field-column([Action], "action", width: 1fr),
  if actions.any(action => action.type != "") { kit.column([Type], (action, i) => qm.region(action.at("$path") + "type", action-types.at(action.type, default: none))) },
  field-column(actions, [Owner], "owner", width: 0.6fr),
  field-column(actions, [Due], "due", format: kit.dates.row),
  kit.column([State], (action, i) => mark(action, "state", action-states)),
)
