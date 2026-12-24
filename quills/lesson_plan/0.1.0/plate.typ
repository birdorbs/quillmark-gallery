#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/school-kit:0.1.0" as kit

#let d = qm.data

#let paper = if d.paper == "a4" { "a4" } else { "us_letter" }
#let days = kit.dates(paper)
#let stem = "By the end of the lesson, students will be able to"
#let gap = 3 * kit.unit

#let groupings = (whole_class: "Whole class", small_groups: "Small groups", pairs: "Pairs", individual: "Individual")

// The start time in minutes after midnight, read from H:MM or HH:MM on the 24-hour clock.
#let start = {
  let typed = qm.str(d.start_time).trim()
  let parts = typed.match(regex("^(\d{1,2}):(\d{2})$"))
  if parts != none {
    let (hours, minutes) = parts.captures.map(int)
    if hours <= 23 and minutes <= 59 { hours * 60 + minutes }
  }
}

// A time of day, on the 12-hour clock without a.m. or p.m. on US Letter, as American bell
// schedules print it, and on the 24-hour clock on A4.
#let clock(at) = {
  let at = calc.rem(at, 24 * 60)
  let (hours, minutes) = (calc.quo(at, 60), calc.rem(at, 60))
  let mm = if minutes < 10 { "0" + str(minutes) } else { str(minutes) }
  if paper == "a4" {
    (if hours < 10 { "0" } else { "" }) + str(hours) + ":" + mm
  } else {
    str(calc.rem(hours + 11, 12) + 1) + ":" + mm
  }
}
#let clock-span(from, to) = clock(from) + "–" + clock(to)

// The phases that print: a card with nothing written prints nothing. Each takes its number
// among them, and its clock times run on from the start until the first phase with no minutes.
#let phases = {
  let running = start
  let number = 0
  let kept = ()
  for card in d.at("$cards", default: ()) {
    if card.at("$kind") != "phase" { continue }
    let body = card.at("$body", default: "")
    if card.name == "" and card.minutes == none and body == "" and card.check_for_understanding == "" { continue }
    number += 1
    let times = if running != none and card.minutes != none { (running, running + card.minutes) }
    running = if times != none { times.last() }
    kept.push((card: card, body: body, number: number, times: times))
  }
  kept
}

#let timed = phases.filter(phase => phase.card.minutes != none)
#let total = timed.map(phase => phase.card.minutes).sum(default: 0)
#let period = d.period_minutes

#let lesson-span = if start != none {
  if period != none { clock-span(start, start + period) } else if timed.len() == phases.len() and total > 0 {
    clock-span(start, start + total)
  } else [From #clock(start)]
}

#let heading-text = if d.title != "" { qm.ink(d, "title") } else [Lesson plan]

#show: kit.sheet.with(
  paper: paper,
  title: if d.title != "" { qm.str(d.title) } else { "Lesson plan" },
  author: qm.str(d.teacher.name),
  running: kit.joined(heading-text, qm.ink(d, "taught_on", days.full)),
)

#if d.start_time != "" and start == none {
  qm.warn("start_time", "Write the start time on the 24-hour clock as H:MM or HH:MM, such as 9:05 or 13:05. No clock times print until it reads.")
}
#if period != none and total > period {
  qm.warn("period_minutes", "The phases add to " + str(total) + " minutes; the period is " + str(period) + ".")
}

#kit.school-line(qm.ink(d, "school.name"))
#kit.title(heading-text)

#let when = kit.lines(
  qm.ink(d, "taught_on", days.full),
  if lesson-span != none { qm.region("start_time", lesson-span) } else if period != none {
    qm.region("period_minutes")[#period minutes]
  },
)

#kit.facts(
  columns: (2fr, 1fr, 1fr),
  kit.fact[Teacher][#kit.lines(qm.ink(d, "teacher.name"), kit.email(d.teacher, "email"))],
  kit.fact[Subject][#qm.ink(d, "subject")],
  kit.fact[Grade][#qm.ink(d, "grade")],
)
#kit.facts(
  columns: (2fr, 1fr, 1fr),
  kit.fact[Unit][#qm.ink(d, "unit")],
  kit.fact[Section][#qm.ink(d, "section")],
  kit.fact(if d.taught_on != none [Date] else [Time], when),
)

#if timed.len() > 0 {
  block(above: 2 * kit.unit, below: 0pt, kit.bar(
    timed.map(phase => (amount: phase.card.minutes, label: str(phase.number) + " · " + str(phase.card.minutes))),
    mark: period,
  ))
}

#kit.section("Objectives", kit.outcomes(stem, range(d.objectives.len()).map(i => qm.ink(d, "objectives." + str(i)))))

#kit.section("Standards", kit.rows-table(
  d.standards.map(row => (text(weight: "semibold", qm.ink(row, "code")), qm.ink(row, "summary"))),
))

#kit.section("Essential question", qm.ink(d, "essential_question"))
#kit.section("Assessment", qm.ink(d, "assessment"))

#kit.section("Vocabulary", range(d.vocabulary.len())
  .map(i => box(qm.ink(d, "vocabulary." + str(i))))
  .join([#h(0.45em)#text(fill: kit.palette.accent)[·]#h(0.45em)]))

// A list to tick off, in two columns where every item fits half the column, else in one.
#let tick-list(items) = layout(region => {
  let tick = box(width: 0.62em, height: 0.62em, stroke: 0.6pt + kit.palette.ink)
  let item(i) = grid(columns: (auto, 1fr), column-gutter: 2 * kit.unit, tick, items.at(i))
  let half-width = (region.width - gap) / 2
  let single = measure(text("X")).height
  let paired = items.len() > 3 and range(items.len()).all(i => measure(width: half-width, item(i)).height < 2 * single)
  let half = if paired { calc.ceil(items.len() / 2) } else { items.len() }
  let column(indices) = stack(spacing: 2 * kit.unit, ..indices.map(item))
  if paired {
    grid(columns: (1fr, 1fr), column-gutter: gap, column(range(half)), column(range(half, items.len())))
  } else { column(range(items.len())) }
})

#kit.section("Materials", if d.materials.len() > 0 {
  tick-list(range(d.materials.len()).map(i => qm.ink(d, "materials." + str(i))))
})

#let phase-rail(phase) = {
  let card = phase.card
  grid(
    columns: (5 * kit.unit, 1fr),
    row-gutter: 2 * kit.unit,
    text(size: kit.size.card, weight: "semibold", fill: kit.palette.accent, top-edge: "cap-height", qm.region(
      card.at("$path") + "name",
      str(phase.number),
    )),
    if card.minutes != none {
      text(size: kit.size.card, weight: "semibold", fill: kit.palette.accent, top-edge: "cap-height", number-width: "tabular", qm.ink(card, "minutes"))
      text(size: kit.size.small, fill: kit.palette.muted)[ min]
    },
    [],
    if phase.times != none {
      text(size: kit.size.small, fill: kit.palette.muted, number-width: "tabular", qm.region("start_time", clock-span(..phase.times)))
    },
  )
}

#let phase-body(phase) = {
  let card = phase.card
  block(above: 0pt, below: 2 * kit.unit, sticky: true, grid(
    columns: (auto, 1fr),
    column-gutter: gap,
    align: bottom,
    heading(level: 3, if card.name != "" { qm.ink(card, "name") } else [Phase #phase.number]),
    if card.grouping != "" { qm.region(card.at("$path") + "grouping", kit.caps(groupings.at(card.grouping))) },
  ))
  phase.body
  if card.check_for_understanding != "" {
    block(above: gap, below: 0pt)[*Check for understanding:* #qm.ink(card, "check_for_understanding")]
  }
}

#if phases.len() > 0 {
  kit.section-head("Sequence")
  for phase in phases {
    kit.rail-row(phase-rail(phase), phase-body(phase), above: 4 * kit.unit)
  }
  if timed.len() > 0 {
    let words = if period == none [#total minutes] else if total == period [#total of #period minutes] else if total < period [
      #total of #period minutes · #(period - total) minutes unplanned
    ] else [#total of #period minutes · #(total - period) minutes over]
    block(above: 4 * kit.unit, below: 0pt, breakable: false, {
      line(length: 100%, stroke: kit.rule.strong)
      kit.rail-row(kit.caps[Total], text(size: kit.size.small, qm.region("period_minutes", words)), above: gap)
    })
  }
}

#kit.section("Support and scaffolds", qm.ink(d, "support"))
#kit.section("Extension", qm.ink(d, "extension"))
#kit.section("Accommodations", qm.ink(d, "accommodations"))
#kit.section("Homework", qm.ink(d, "homework"))
#kit.section("Reflection", qm.ink(d, "reflection"))

#kit.section("Notes", {
  show heading: it => block(above: gap, below: kit.unit, sticky: true, strong(text(size: kit.size.body, it.body)))
  d.at("$body", default: "")
})
