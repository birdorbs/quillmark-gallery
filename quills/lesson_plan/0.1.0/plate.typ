#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/school-kit:0.1.0" as kit

#let d = qm.data

#let paper = if d.paper == "a4" { "a4" } else { "us_letter" }
#let days = kit.dates(paper)
#let stem = "By the end of the lesson, students will be able to"
#let gap = 3 * kit.unit

#let groupings = (whole_class: "Whole class", small_groups: "Small groups", pairs: "Pairs", individual: "Individual")
#let minutes(n) = if n == 1 [1 minute] else [#n minutes]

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

// Clock times run on from the start until the first phase with no minutes.
#let phases = {
  let running = start
  let number = 0
  let kept = ()
  for card in d.at("$cards", default: ()) {
    if card.at("$kind") != "phase" { continue }
    let body = card.at("$body", default: "")
    if card.at("$title") == "" and card.minutes == none and card.grouping == "" and body == "" and card.check_for_understanding == "" { continue }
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
  running: (heading-text, qm.ink(d, "taught_on", days.full)),
)

#if d.start_time != "" and start == none {
  qm.warn("start_time", "Write the start time on the 24-hour clock as H:MM or HH:MM, such as 9:05 or 13:05. No clock times print until it reads.")
}
#if period != none and total > period {
  qm.warn("period_minutes", "The phases add to " + str(total) + " minutes; the period is " + str(period) + ".")
}

#kit.title(
  heading-text,
  logo: if d.school.logo != none { (..size) => qm.image(d.school, "logo", decorative: d.school.name != "", ..size) },
  if d.title != "" [Lesson plan],
  qm.ink(d, "school.name"),
)

#let date = qm.ink(d, "taught_on", days.full)
#let time = if lesson-span != none { qm.region("start_time", lesson-span) } else if period != none {
  qm.region("period_minutes", minutes(period))
}
#kit.facts(
  (
    ([Teacher], kit.lines(qm.ink(d, "teacher.name"), kit.email(d.teacher, "email"))),
    ([Subject], qm.ink(d, "subject")),
    ([Unit], qm.ink(d, "unit")),
  ),
  (
    ([Date], date),
    (if start != none [Time] else [Length], time),
    ([Grade], qm.ink(d, "grade")),
    ([Section], qm.ink(d, "section")),
  ),
)

#kit.section("Essential question", qm.ink(d, "essential_question"))
#kit.section("Objectives", kit.outcomes(stem, range(d.objectives.len()).map(i => qm.ink(d, "objectives." + str(i)))))

#kit.section("Standards", kit.rows-table(
  d.standards.map(row => (text(weight: "semibold", qm.ink(row, "code")), qm.ink(row, "summary"))),
  columns: (24 * kit.unit, 1fr),
))

#kit.section("Assessment", kit.written(qm.ink(d, "assessment")))

// The joiner keeps each term's dot on its line, so no line starts on a dot.
#let terms = range(d.vocabulary.len()).filter(i => d.vocabulary.at(i) != "")
#kit.section("Vocabulary", terms
  .map(i => qm.ink(d, "vocabulary." + str(i)))
  .join([ #hide(sym.wj)· ]))

// A list to tick off, in two columns, read down, where every item takes at most two lines of
// half the column and the pair comes out shorter than one column; else in one.
#let tick-list(items) = layout(region => {
  let tick = box(width: 0.62em, height: 0.62em, stroke: 0.6pt + kit.palette.ink)
  let entry(body) = grid(columns: (auto, 1fr), column-gutter: 2 * kit.unit, tick, body)
  let item(i) = entry(items.at(i))
  let column(indices) = stack(spacing: 1.75 * kit.unit, ..indices.map(item))
  let all = range(items.len())
  let half-width = (region.width - gap) / 2
  let two-lines = measure(width: half-width, entry[X \ X]).height
  let height(indices) = measure(width: half-width, column(indices)).height
  let split = if items.len() > 3 and all.all(i => height((i,)) <= two-lines) {
    let best = range(1, items.len()).map(k => (k, calc.max(height(range(k)), height(range(k, items.len())))))
      .sorted(key: ((k, h)) => (h, -k)).first()
    if best.last() < measure(width: region.width, column(all)).height { best.first() }
  }
  if split != none {
    grid(columns: (1fr, 1fr), column-gutter: gap, column(range(split)), column(range(split, items.len())))
  } else { column(all) }
})

#kit.section("Materials", if d.materials.len() > 0 {
  tick-list(range(d.materials.len()).map(i => qm.ink(d, "materials." + str(i))))
})

#let phase-rail(phase) = kit.lines(
  if phase.times != none { qm.region("start_time", text(number-width: "tabular", clock-span(..phase.times))) },
  if phase.card.minutes != none { [#qm.ink(phase.card, "minutes") min] },
  if phase.card.grouping != "" { qm.region(phase.card.at("$path") + "grouping", kit.label(groupings.at(phase.card.grouping))) },
)

// The characters of inline content, to tell a short paragraph from a long one.
#let characters(body) = {
  if type(body) == str { return body.len() }
  if type(body) != content { return 0 }
  if body.has("text") and type(body.text) == str { return body.text.len() }
  if body.has("children") { return body.children.map(characters).sum(default: 0) }
  if body.has("body") { return characters(body.body) }
  if body.has("child") { return characters(body.child) }
  1
}

// A body whose last paragraph, where it is short (about three lines), is a block kept with what
// follows it, so a long phase that breaks across pages carries its last lines to the total.
#let keep-last(body) = {
  if type(body) != content or not body.has("children") { return body }
  let children = body.children
  while children.len() > 0 and children.last().func() in (parbreak, [ ].func()) { let _ = children.pop() }
  let from = children.rev().position(child => child.func() == parbreak)
  let at = if from == none { 0 } else { children.len() - from }
  let tail = children.slice(at)
  if tail.len() == 0 or characters(tail.join()) > 240 { return body }
  if tail.any(child => child.func() in (std.list.item, std.enum.item, std.terms.item, std.heading)) { return body }
  children.slice(0, at).join()
  context block(above: if at == 0 { 0pt } else { par.spacing }, below: 0pt, sticky: true, tail.join())
}

// The last phase carries the sequence's total (the kit's `foot`), which never opens a page
// alone; where that phase is long enough to break, its check, or else its body's last short
// paragraph, is sticky, so it goes over with the total.
#let phase-body(phase, last: false) = {
  let card = phase.card
  block(above: 0pt, below: 1.75 * kit.unit, sticky: true, {
    show heading: it => text(size: kit.size.body, weight: "semibold", it.body)
    heading(level: 3, {
      qm.region(card.at("$path") + "$title")[#phase.number. ]
      if card.at("$title") != "" { qm.ink(card, "$title") } else [Phase]
    })
  })
  if phase.body != "" {
    kit.written(if last and card.check_for_understanding == "" { keep-last(phase.body) } else { phase.body }, under: 3)
  }
  if card.check_for_understanding != "" {
    block(above: if phase.body != "" { 2 * kit.unit } else { 0pt }, below: 0pt, sticky: last)[
      *Check for understanding:* #qm.ink(card, "check_for_understanding")
    ]
  }
}

#if phases.len() > 0 {
  kit.section-head("Sequence")
  block(above: 1.75 * kit.unit, below: 2 * kit.unit, sticky: true, line(length: 100%, stroke: kit.rule.strong))
  // The total, in the rail's column of minutes, under a strong rule across the rail and the column.
  let foot = if timed.len() > 0 {
    let words = [*Total*] + if period != none [ for the #{ period }-minute period] + if period != none and total < period [
      #sym.dot.c #minutes(period - total) unplanned
    ] else if period != none and total > period [ #sym.dot.c #minutes(total - period) over]
    block(above: 2 * kit.unit, below: 0pt, breakable: false, {
      line(length: 100%, stroke: kit.rule.strong)
      kit.rail-row(qm.region("period_minutes")[*#total min*], qm.region("period_minutes", words), above: 2 * kit.unit)
    })
  }
  let between = block(above: 2 * kit.unit, below: 0pt, line(length: 100%, stroke: kit.rule.light))
  for (i, phase) in phases.enumerate() {
    let last = i == phases.len() - 1
    kit.rail-row(phase-rail(phase), phase-body(phase, last: last and foot != none), above: if i == 0 { 0pt } else { 2 * kit.unit }, keep: 50 * kit.unit, foot: if last { foot } else { between })
  }
}

#kit.section("Support and scaffolds", kit.written(qm.ink(d, "support")))
#kit.section("Extension", kit.written(qm.ink(d, "extension")))
#kit.section("Accommodations", kit.written(qm.ink(d, "accommodations")))
#kit.section("Homework", qm.ink(d, "homework"))
#kit.section("Reflection", kit.written(qm.ink(d, "reflection")))

#kit.section("Notes", kit.written(d.at("$body", default: ""), under: 2))
