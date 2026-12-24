#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/report-kit:0.1.0" as kit

#let d = qm.data

#let accent = rgb("#46378f")
#let severities = (
  sev_1: (word: "Sev 1", tone: rgb("#7a1f5c"), meaning: [Critical]),
  sev_2: (word: "Sev 2", tone: "bad", meaning: [Major]),
  sev_3: (word: "Sev 3", tone: "warn", meaning: [Minor]),
  sev_4: (word: "Sev 4", tone: "neutral", meaning: [Low]),
)
#let statuses = (
  draft: (word: "Draft", tone: "warn"),
  in_review: (word: "In review", tone: "accent"),
  final: (word: "Final", tone: "good"),
)
#let action-types = (prevent: [Prevents a repeat], detect: [Detects it sooner], mitigate: [Mitigates the harm], process: [Changes how we work])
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

#let unnamed(words) = text(fill: kit.muted, words)

// The rows of a list that hold something.
#let filled(key) = if d.at(key).len() > 0 { qm.ink(d, key).filter(row => row not in (none, [], "")) } else { () }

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

// An incident with no time of resolution is still open.
#let is-open = moments.len() > 0 and d.resolved == none

// Times

// The pattern of a clock time, with its seconds where they are given.
#let clock(moment) = "[hour]:[minute]" + if moment.second() != 0 { ":[second]" }
#let day-of(moment) = (moment.year(), moment.month(), moment.day())
#let one-day = moments.map(moment => day-of(d.at(moment.key))).dedup().len() < 2
#let one-year = moments.map(moment => d.at(moment.key).year()).dedup().len() < 2
#let minute-of(moment) = moment.display("[year][month][day][hour][minute]")
#let has-seconds = (moments.map(moment => d.at(moment.key)) + d.timeline.map(event => event.at).filter(at => at != none)).any(at => at.second() != 0)

// A length of time, to the second under ten minutes where the document gives seconds, else to the
// minute. `coarse` rounds one of a day or more to the hour.
#let span(length, coarse: false) = {
  let seconds = calc.abs(length.seconds())
  let parts = if seconds < 600 and (has-seconds or seconds < 60) {
    ((calc.quo(seconds, 60), [min]), (calc.rem(seconds, 60), [s]))
  } else {
    let minutes = if coarse and seconds >= 86400 { 60 * calc.round(seconds / 3600) } else { calc.round(seconds / 60) }
    ((calc.quo(minutes, 1440), [d]), (calc.rem(calc.quo(minutes, 60), 24), [h]), (calc.rem(minutes, 60), [min]))
  }
  let shown = parts.filter(((count, unit)) => count > 0)
  if shown.len() == 0 { [0~s] } else { shown.map(((count, unit)) => [#count~#unit]).join([ ]) }
}

#let actions = d.actions.filter(action => action.action != "")
#for action in d.actions {
  let path = action.at("$path")
  if action.action == "" {
    if (action.owner, action.type).any(value => value != "") or action.due != none { qm.warn(path + "action", "This row says who or when but not what will be done, so it is not printed.") }
  } else if d.status == "final" and action.owner == "" and action.due == none {
    qm.warn(path + "owner", "This action has neither an owner nor a date, and the document is final. Give it one of each, or it will not happen.")
  }
}
#let done = actions.filter(action => action.state == "done")

#let authors = kit.credits(d.authors)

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
  let first = moments.first().key
  kit.lines(
    qm.ink(d, first, kit.dates.short),
    if is-open { qm.region("resolved")[#if d.mitigated != none [Not resolved] else [Ongoing]] } else if disordered == () and day-of(d.resolved) != day-of(d.at(first)) [to #qm.ink(d, "resolved", kit.dates.short)],
  )
}
#let facts = (
  kit.fact[Severity][#if severity != none { kit.lines(qm.region("severity", kit.pill(severity.word, tone: severity.tone, solid: true)), qm.region("severity", severity.meaning)) }],
  kit.fact[Happened][#happened],
  kit.fact[Services][#kit.lines(..filled("services"))],
  if d.number != "" { kit.fact[Incident][#kit.lines(qm.ink(d, "number"), revised)] } else { kit.fact[Version][#qm.ink(d, "version")] },
  if d.status != "" { kit.fact[Status][#kit.lines(mark(d, "status", statuses), if d.issued != none [Issued #qm.ink(d, "issued", kit.dates.short)])] } else { kit.fact[Issued][#qm.ink(d, "issued", kit.dates.short)] },
  if actions.len() > 0 { kit.fact[Actions][#qm.region("actions")[#done.len() of #actions.len() done]] },
).filter(fact => fact != none)

#kit.title-block(
  if d.title != "" { qm.ink(d, "title") } else [Incident postmortem],
  kicker: (qm.ink(d, "organization"), if d.title != "" [Incident postmortem]).filter(part => part != none).join[ #sym.dot.c ],
  subtitle: qm.ink(d, "subtitle"),
  byline: authors.opening,
  facts: kit.facts(columns: if facts.len() > 4 { (1fr, 1fr, 1fr) } else { auto }, ..facts),
)

// Each duration with the stretch of the incident it covers, drawn to one scale.

#let known(..keys) = keys.pos().all(key => d.at(key) != none)
#let durations = if disordered.len() > 0 { () } else { (
  (key: "affected", word: [Users affected], from: "started", to: "mitigated"),
  (key: "detect", word: [Time to detect], from: "started", to: "detected"),
  (key: "mitigate", word: [Time to mitigate], from: "detected", to: "mitigated"),
  (key: "whole", word: [Total duration], from: "started", to: "resolved"),
).filter(row => known(row.from, row.to)) }
#let figure-size = 32pt
#let dated = if one-day { "" } else if one-year { kit.dates.row + ", " } else { kit.dates.short + ", " }
#let ends = durations.map(row => (d.at(row.from), d.at(row.to))).flatten().sorted()
// The strip runs to the end of the incident, or to four times the stretch that hurt where the end is
// far past it, so that a night of tidying up does not shrink that stretch to a speck. The line of the
// total then stops at a cut.
#let whole = if ends.len() > 0 { calc.max((ends.last() - ends.first()).seconds(), 1) }
#let hurt = if durations.any(row => row.key == "affected") { (d.mitigated - d.started).seconds() }
#let is-cut = hurt != none and hurt > 0 and whole > 4 * hurt
#let scale = if is-cut { 4 * hurt } else { whole }
#let strip-height = 12pt
#let parts = (affected: accent, mitigate: accent, detect: accent.lighten(50%), whole: kit.muted)
#let strip = layout(space => {
  let at(key) = calc.min((d.at(key) - ends.first()).seconds() / scale, 1) * space.width
  let bar(from, to, height, colour) = place(left + horizon, dx: from, rect(width: calc.max(to - from, 1.5pt), height: height, fill: colour))
  block(width: 100%, height: strip-height, for key in ("whole", "affected", "detect", "mitigate") {
    let row = durations.find(row => row.key == key)
    if row == none { continue }
    let (from, to) = (at(row.from), at(row.to))
    if key != "whole" { bar(from, to, strip-height, parts.at(key)) } else if is-cut {
      bar(from, to - 14pt, 1.5pt, parts.whole)
      bar(to - 10pt, to - 7pt, 1.5pt, parts.whole)
      bar(to - 3pt, to, 1.5pt, parts.whole)
    } else { bar(from, to, 1.5pt, parts.whole) }
  })
})
// The colour a duration has on the strip.
#let swatch(row) = box(width: 7pt, height: 5pt, align(horizon, rect(width: 7pt, height: if row.key == "whole" { 1.5pt } else { 5pt }, fill: parts.at(row.key))))
#let clocks(row, stacked: true) = {
  let same-day = day-of(d.at(row.from)) == day-of(d.at(row.to))
  let gap = if same-day or one-year and not stacked [ ] else { linebreak() }
  text(size: kit.size.small, fill: kit.muted)[#qm.ink(d, row.from, dated + clock(d.at(row.from))) –#gap#qm.ink(d, row.to, if not same-day { dated } + clock(d.at(row.to)))]
}
#let length(row) = qm.region(row.to, span(d.at(row.to) - d.at(row.from)))
#if durations.len() > 0 {
  set text(font: kit.sans, size: kit.size.fact, number-type: "lining")
  set par(justify: false)
  let zone = if d.time_zone != "" { text(size: kit.size.running, fill: kit.muted)[Times in #qm.ink(d, "time_zone")] }
  // The largest figure is how long users were affected, or else the longest stretch that is known.
  let lead = ("affected", "whole", "mitigate", "detect").map(key => durations.find(row => row.key == key)).find(row => row != none)
  let rest = durations.filter(row => row.key != lead.key)
  let colour = if lead.key == "whole" { kit.ink } else { accent }
  block(breakable: false, above: 3.5 * kit.unit, below: 4.5 * kit.unit, {
    block(above: 0pt, below: 1.5 * kit.unit, grid(
      columns: (1fr, auto),
      row-gutter: 1.5 * kit.unit,
      align: (left + bottom, right + bottom),
      kit.label(lead.word, fill: colour), zone,
      text(size: figure-size, weight: "semibold", fill: colour, length(lead)), clocks(lead, stacked: false),
    ))
    if rest.len() > 0 {
      block(above: 0pt, below: 2 * kit.unit, strip)
      grid(
        columns: (1fr,) * rest.len(),
        column-gutter: 4 * kit.unit,
        ..rest.map(row => {
          swatch(row)
          h(5pt)
          kit.label(row.word)
          linebreak()
          text(weight: "semibold", length(row))
          linebreak()
          clocks(row)
        }),
      )
    }
  })
}

#kit.summary(qm.ink(d, "summary"))

#if d.impact != "" { kit.section([Impact], qm.ink(d, "impact"), field: "impact") }

// Events in order of time. One with no time keeps its place after the row above it. A moment marks
// the events of its own second, else of its own minute where either is given only to the minute;
// one that no event shares stands as an entry of its own.

#let events = d.timeline.filter(event => event.event != "" or event.at != none)
#for event in events {
  if event.event == "" { qm.warn(event.at("$path") + "event", "This row has a time and nothing that happened.") }
}
#let entries = {
  let at = none
  let rows = ()
  for event in events {
    if event.at != none { at = event.at }
    rows.push((at: at, event: event))
  }
  let sharing(moment) = {
    let same = events.filter(event => event.at == moment)
    if same.len() > 0 { same } else {
      events.filter(event => event.at != none and minute-of(event.at) == minute-of(moment) and (event.at.second() == 0 or moment.second() == 0))
    }
  }
  for moment in moments {
    if sharing(d.at(moment.key)).len() == 0 { rows.push((at: d.at(moment.key), moment: moment.key)) }
  }
  let fallback = datetime(year: 1, month: 1, day: 1, hour: 0, minute: 0, second: 0)
  rows = rows.sorted(key: row => (if row.at == none { fallback } else { row.at } - fallback).seconds())
  // Several moments take several events of one minute in turn, and the resolution the last of them.
  let marks = rows.map(_ => ())
  let taken = (:)
  for moment in moments {
    let shared = sharing(d.at(moment.key)).map(event => event.at("$path"))
    let places = range(rows.len()).filter(i => if shared.len() == 0 { rows.at(i).at("moment", default: none) == moment.key } else { "event" in rows.at(i) and rows.at(i).event.at("$path") in shared })
    let turn = taken.at(str(places.first()), default: 0)
    taken.insert(str(places.first()), turn + 1)
    let ahead = if moment.key != "resolved" and d.resolved != none and sharing(d.resolved).map(event => event.at("$path")) == shared { 2 } else { 1 }
    let place = if moment.key == "resolved" { places.last() } else { places.at(calc.min(turn, calc.max(places.len() - ahead, 0))) }
    marks.at(place).push(moment)
  }
  rows.zip(marks).map(((row, marks)) => (..row, marks: marks))
}
#let first-marked = entries.position(row => row.marks.len() > 0)
#let resolved-at = entries.position(row => row.marks.any(moment => moment.key == "resolved"))

#if events.len() > 0 {
  kit.section([Timeline], none)
  block(sticky: true, text(font: kit.sans, size: kit.size.small, fill: kit.muted)[#if d.time_zone != "" [All times are in #qm.ink(d, "time_zone"). ]#if d.started != none [The figures on the right count from the start.]])
  let day = none
  let shown = ()
  for (i, row) in entries.enumerate() {
    let new-day = row.at != none and day-of(row.at) != day
    if new-day { day = day-of(row.at) }
    let source = if "event" in row { (row.event, "at") } else { (d, row.moment) }
    let is-timed = "event" not in row or row.event.at != none
    let at = if row.marks.len() > 0 { d.at(row.marks.first().key) } else { row.at }
    let elapsed = if d.started != none and is-timed and at != d.started { at - d.started }
    shown.push((
      time: if is-timed { qm.ink(..source, clock(source.first().at(source.last()))) },
      day: if new-day { row.at.display(kit.dates.weekday) },
      mark: if row.marks.len() > 0 { row.marks.map(moment => qm.region(moment.key, moment.word)).join[ #sym.dot.c ] },
      body: if "event" in row { qm.ink(row.event, "event") },
      aside: if elapsed != none { let before = elapsed.seconds() < 0; [#if before { sym.minus } else [+]#span(elapsed, coarse: before)] },
      live: disordered == () and first-marked != none and i >= first-marked and (is-open or moments.len() > 1 and i < resolved-at),
    ))
  }
  kit.timeline(..shown)
}

#show raw.where(block: true, lang: "mermaid"): it => {
  qm.warn("$body", "Mermaid is not drawn, so its source prints instead. Draw the diagram in text between backtick fences, or put an image file in its place.")
  it
}

// The headings the page prints itself, and where the text under one in the body belongs.
#let taken = (
  "root cause": none,
  "summary": "the summary field",
  "impact": "the impact field",
  "timeline": "the timeline field",
  "contributing factors": "the contributing_factors field",
  "lessons": "the went_well, went_badly and got_lucky fields",
  "lessons learned": "the went_well, went_badly and got_lucky fields",
  "what went well": "the went_well field",
  "what went badly": "the went_badly field",
  "what went wrong": "the went_badly field",
  "where we got lucky": "the got_lucky field",
  "actions": "the actions field",
  "action items": "the actions field",
)
#let body = d.at("$body", default: "")
#if body != "" {
  let headings = if body.has("children") { body.children.filter(child => child.func() == heading) } else { () }
  let top = calc.min(9, ..headings.map(child => child.depth))
  for child in headings.filter(child => child.depth == top) {
    let words = qm.str(child.body).trim()
    let home = taken.at(lower(words), default: "")
    if home == none { qm.warn("$body", "The page prints the heading \"Root cause\" itself, so it appears twice. Take it out of the text.") } else if home != "" {
      qm.warn("$body", "The root cause holds the heading \"" + words + "\", which the page prints as a part of its own. Move the text under it to " + home + ".")
    }
  }
  kit.section([Root cause], d)
}

#let factors = filled("contributing_factors")
#if factors.len() > 0 { kit.section([Contributing factors], list(..factors)) }

#let lessons = (
  ([What went well], filled("went_well")),
  ([What went badly], filled("went_badly")),
  ([Where we got lucky], filled("got_lucky")),
).filter(((words, points)) => points.len() > 0)
#if lessons.len() > 0 { kit.section([Lessons], none) }
#for (words, points) in lessons { kit.section(words, list(..points), under: 2) }

#let due-format = if actions.any(action => action.due != none and (d.issued == none or action.due.year() != d.issued.year())) { kit.dates.short } else { kit.dates.row }
#if actions.len() > 0 { kit.section([Actions], none) }
#kit.kept(kit.data-table(
  actions,
  kit.column([Action], width: 1fr, (action, i) => {
    qm.ink(action, "action")
    if action.type != "" { linebreak() + unnamed(qm.region(action.at("$path") + "type", action-types.at(action.type))) }
  }),
  kit.column([Owner], width: 0.45fr, (action, i) => if action.owner != "" { qm.ink(action, "owner") } else { unnamed[Unassigned] }),
  field-column(actions, [Due], "due", format: due-format),
  kit.column([State], (action, i) => mark(action, "state", action-states)),
))

#authors.closing
