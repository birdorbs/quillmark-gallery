#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/school-kit:0.1.0" as kit

#let d = qm.data

#let paper = if d.paper == "a4" { "a4" } else { "us_letter" }
#let days = kit.dates(paper)
#let stem = "By the end of the lesson, students will be able to"
#let gap = 3 * kit.unit
#let rail-indent = 6 * kit.unit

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
    if card.name == "" and card.minutes == none and card.grouping == "" and body == "" and card.check_for_understanding == "" { continue }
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

#kit.school-line(qm.ink(d, "school.name"))
#kit.title(heading-text)

#let when = kit.lines(
  qm.ink(d, "taught_on", days.full),
  if lesson-span != none { qm.region("start_time", lesson-span) } else if period != none {
    qm.region("period_minutes", minutes(period))
  },
)
#let when-label = if d.taught_on != none [Date] else if start != none [Time] else [Length]

// The head stands on the page's grid: the rail, then two equal columns beside it. Each column
// closes up its blank cells, and a column with none filled gives its place to the next.
#let columns = (
  (kit.fact(when-label, when), kit.fact[Grade][#qm.ink(d, "grade")]),
  (
    kit.fact[Teacher][#kit.lines(qm.ink(d, "teacher.name"), kit.email(d.teacher, "email"))],
    kit.fact[Unit][#qm.ink(d, "unit")],
  ),
  (kit.fact[Subject][#qm.ink(d, "subject")], kit.fact[Section][#qm.ink(d, "section")]),
).map(cells => cells.filter(cell => cell != none))
#let railed = columns.first().len() > 0
#let columns = columns.filter(cells => cells.len() > 0)
#for row in range(2) {
  kit.facts(
    columns: range(columns.len()).map(i => if i == 0 and railed { kit.rail.measure } else { 1fr }),
    ..columns.map(cells => cells.at(row, default: none)),
  )
}

// The ruler: the period divided among its phases, the clock under each boundary up to the first
// untimed phase, and at the bell.
#let clocked = phases.filter(phase => phase.times != none).map(phase => phase.card.minutes).sum(default: 0)
#if timed.len() > 0 {
  block(above: 2 * kit.unit, below: 0pt, kit.bar(
    phases.map(phase => (
      amount: phase.card.minutes,
      label: if phase.card.minutes != none {
        let figure = " · " + str(phase.card.minutes)
        let name = qm.str(phase.card.name)
        (if name != "" { (name + figure, name) } else { () }) + (str(phase.number) + figure,)
      },
    )),
    mark: period,
    scale: if start != none { amount => if amount <= clocked or amount == period { clock(start + amount) } },
  ))
}

#kit.section("Essential question", kit.lead(qm.ink(d, "essential_question")))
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
  .join([ #hide(sym.wj)#text(fill: kit.palette.accent)[·] ]))

// A list to tick off, in two columns, read down, where every item takes at most two lines of
// half the column and the pair comes out shorter than one column; else in one.
#let tick-list(items) = layout(region => {
  let tick = box(width: 0.62em, height: 0.62em, stroke: 0.6pt + kit.palette.ink)
  let entry(body) = grid(columns: (auto, 1fr), column-gutter: 2 * kit.unit, tick, body)
  let item(i) = entry(items.at(i))
  let column(indices) = stack(spacing: 2 * kit.unit, ..indices.map(item))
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

// A number of minutes as the rail sets it, its phases' and their total's.
#let rail-minutes(figure) = {
  text(size: kit.size.card, weight: "semibold", fill: kit.palette.accent, top-edge: "cap-height", number-width: "tabular", figure)
  text(size: kit.size.small, fill: kit.palette.muted)[ min]
}
#let phase-rail(phase) = {
  let card = phase.card
  grid(
    columns: (rail-indent, 1fr),
    row-gutter: 2 * kit.unit,
    text(size: kit.size.card, fill: kit.palette.muted, top-edge: "cap-height", number-width: "tabular", qm.region(
      card.at("$path") + "name",
      str(phase.number),
    )),
    if card.minutes != none { rail-minutes(qm.ink(card, "minutes")) },
    [],
    if phase.times != none {
      text(size: kit.size.small, fill: kit.palette.muted, number-width: "tabular", qm.region("start_time", clock-span(..phase.times)))
    },
  )
}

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
  block(above: 0pt, below: 3 * kit.unit, sticky: true, grid(
    columns: (auto, 1fr),
    column-gutter: gap,
    align: bottom,
    heading(level: 3, if card.name != "" { qm.ink(card, "name") } else [Phase #phase.number]),
    if card.grouping != "" { qm.region(card.at("$path") + "grouping", kit.caps(groupings.at(card.grouping))) },
  ))
  if phase.body != "" {
    kit.written(if last and card.check_for_understanding == "" { keep-last(phase.body) } else { phase.body }, under: 3)
  }
  if card.check_for_understanding != "" {
    block(above: if phase.body != "" { gap } else { 0pt }, below: 0pt, sticky: last)[
      *Check for understanding:* #qm.ink(card, "check_for_understanding")
    ]
  }
}

#if phases.len() > 0 {
  kit.section-head("Sequence")
  // The total, in the rail's column of minutes, under a strong rule across the rail and the column.
  let foot = if timed.len() > 0 {
    let words = [*Total*] + if period != none [ for the #{ period }-minute period] + if period != none and total < period [
      #sym.dot.c #minutes(period - total) unplanned
    ] else if period != none and total > period [ #sym.dot.c #minutes(total - period) over]
    block(above: 4 * kit.unit, below: 0pt, breakable: false, {
      line(length: 100%, stroke: kit.rule.strong)
      kit.rail-row(
        pad(left: rail-indent, qm.region("period_minutes", rail-minutes[#total])),
        context text(top-edge: measure(text(size: kit.size.card, top-edge: "cap-height")[H]).height, qm.region("period_minutes", words)),
        above: 4 * kit.unit,
      )
    })
  }
  let between = block(above: 3 * kit.unit, below: 0pt, line(length: 100%, stroke: kit.rule.light))
  for (i, phase) in phases.enumerate() {
    let last = i == phases.len() - 1
    kit.rail-row(phase-rail(phase), phase-body(phase, last: last and foot != none), above: 3.5 * kit.unit, keep: 50 * kit.unit, foot: if last { foot } else { between })
  }
}

#kit.section("Support and scaffolds", kit.written(qm.ink(d, "support")))
#kit.section("Extension", kit.written(qm.ink(d, "extension")))
#kit.section("Accommodations", kit.written(qm.ink(d, "accommodations")))
#kit.section("Homework", qm.ink(d, "homework"))
#kit.section("Reflection", kit.written(qm.ink(d, "reflection")))

#kit.section("Notes", kit.written(d.at("$body", default: ""), under: 2))
