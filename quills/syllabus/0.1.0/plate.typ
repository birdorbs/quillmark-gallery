#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/school-kit:0.1.0" as kit

#let d = qm.data

#let paper = if d.paper == "a4" { "a4" } else { "us_letter" }
#let days = kit.dates(paper)
#let stem = "By the end of this course you will be able to"
#let week = duration(days: 7)

#let formats = (in_person: "In person", online: "Online", hybrid: "Hybrid")
#let needs = (required: "Required", recommended: "Recommended")
#let muted(body) = if body != none { text(fill: kit.palette.muted, body) }

// A percentage as it is written: 25, 33.3, 12.5, never 25.0.
#let num(n) = {
  let rounded = calc.round(n, digits: 2)
  if rounded == calc.trunc(rounded) { str(int(rounded)) } else { str(rounded) }
}
#let places(n) = {
  let written = num(n)
  let dot = written.position(".")
  if dot == none { 0 } else { written.len() - dot - 1 }
}

// Grading. Weights written to a decimal place, such as three of 33.3, or 66.67 and 33.3, may
// miss 100 by their rounding: up to half a unit of the last place written, for each weight.
// That counts as 100.
#let weights = d.grading.map(row => row.weight).filter(weight => weight != none)
#let total = weights.sum(default: 0)
#let slack = weights.map(w => if places(w) == 0 { 0 } else { 0.5 * calc.pow(10.0, -places(w)) }).sum(default: 0)
#let whole = calc.abs(total - 100) <= slack + 1e-9
#let percent(n) = num(n) + "%"

// The schedule. The first row falls on the first day, an undated row a week after the row above
// and a dated row on its date. Week numbers count teaching weeks: a row starts a new one when it
// falls in a later week, Monday to Sunday, than the last numbered row, and a row with no class
// takes no number. A row's number prints where it starts its week and again where the row above
// had no class, so a class after a holiday is never read as part of it.
#let monday(day) = day - duration(days: day.weekday() - 1)
#let schedule = {
  let rows = ()
  let previous = none
  let block = none
  let number = 0
  for (i, row) in d.schedule.enumerate() {
    let on = if row.meets_on != none { row.meets_on } else if previous != none { previous + week } else if i == 0 { d.first_day }
    let early = row.meets_on != none and (
      (previous != none and row.meets_on < previous) or (d.first_day != none and row.meets_on < d.first_day)
    )
    let starts = false
    if not row.no_class {
      let here = if on != none { monday(on) }
      starts = here == none or here != block
      if starts { number += 1 }
      block = here
    }
    let resumes = not row.no_class and i > 0 and d.schedule.at(i - 1).no_class
    rows.push((row: row, on: on, week: if not row.no_class { number }, number: if starts or resumes { number }, early: early))
    if on != none { previous = on }
  }
  rows
}

#let dated = schedule.filter(entry => entry.on != none).map(entry => entry.on)
#let opens = if d.first_day != none { d.first_day } else if dated.len() > 0 { calc.min(..dated) }
#let closes = if dated.len() > 0 { calc.max(..dated) }
#let term-span = if opens != none and closes != none and closes > opens {
  kit.span(opens, closes, paper: paper)
} else if opens != none and closes == opens { opens.display(days.short) } else if opens != none [From #opens.display(days.short)]

#let heading-string = if d.code != "" and d.title != "" { qm.str(d.code) + ": " + qm.str(d.title) } else if d.title != "" {
  qm.str(d.title)
} else if d.code != "" { qm.str(d.code) + " Syllabus" } else { "Syllabus" }

#show: kit.sheet.with(
  paper: paper,
  title: heading-string,
  author: qm.str(d.teacher.name),
  body-size: kit.size.reading,
  running: kit.joined(qm.ink(d, "code"), if d.title != "" { qm.ink(d, "title") } else [Syllabus]),
)

#for (i, row) in d.grading.enumerate() {
  if row.weight == none { qm.warn("grading." + str(i) + ".weight", "Row " + str(i + 1) + " has no weight, so none prints and the total leaves it out.") }
}
#if weights.len() > 0 and not whole {
  qm.warn("grading", "The weights add to " + percent(total) + ". They should add to 100%.")
}
#for (i, row) in d.grade_scale.enumerate() {
  let above = if i > 0 { d.grade_scale.at(i - 1).minimum }
  if row.minimum == none {
    qm.warn("grade_scale." + str(i) + ".minimum", "Row " + str(i + 1) + " has no minimum, so none prints beside its grade.")
  } else if above != none and row.minimum >= above {
    qm.warn("grade_scale." + str(i) + ".minimum", "List the grades highest first, each starting below the one above it: row " + str(i + 1) + " starts at " + percent(row.minimum) + ", row " + str(i) + " at " + percent(above) + ".")
  }
}
#for (i, entry) in schedule.enumerate() {
  if entry.early {
    qm.warn("schedule." + str(i) + ".meets_on", "Row " + str(i + 1) + " is dated before the row above it or the first day. List the classes in order.")
  }
}

#kit.school-line(qm.ink(d, "school.name"), qm.ink(d, "school.department"), kit.website(d.school, "website"))
#kit.title(if d.title != "" { qm.ink(d, "title") } else [Syllabus], code: qm.ink(d, "code"))

// The contact panel stands on the page's grid: the course's facts in the rail, then who teaches
// it and where it meets.
#let credits = if d.credits != none {
  qm.region("credits", if d.credits == 0 [No credit] else if d.credits == 1 [1 credit] else [#num(d.credits) credits])
}
#let format = if d.format != "" { qm.region("format", formats.at(d.format)) }
#let who = if d.teacher.name != "" {
  qm.ink(d, "teacher.name")
  if d.teacher.pronouns != "" [ (#qm.ink(d, "teacher.pronouns"))]
}
// The assistants take the two columns by turns, the first under where the course meets, whose
// facts are fewer.
#let assistants(even: true) = d.assistants.enumerate().filter(((i, _)) => calc.even(i) == even).map(((_, row)) => kit.fact(
  if row.role != "" { qm.ink(row, "role") } else [Assistant],
  kit.lines(qm.ink(row, "name"), kit.email(row, "email"), kit.lines(qm.ink(row, "office_hours"))),
))
#let course = kit.stacked(
  kit.fact(
    if d.term != "" [Term] else if d.section != "" [Section] else [Dates],
    kit.lines(qm.ink(d, "term"), qm.ink(d, "section"), if term-span != none { qm.region("first_day", term-span) }),
  ),
  kit.fact(if format != none [Format] else [Credits], kit.lines(format, credits)),
  kit.fact[Revised][#qm.ink(d, "revised", days.short)],
)
#let teacher = kit.stacked(
  kit.fact[Instructor][#kit.lines(who, kit.email(d.teacher, "email"), qm.ink(d, "teacher.phone"))],
  kit.fact[Office hours][#kit.lines(qm.ink(d, "teacher.office_hours"))],
  kit.fact[Office][#qm.ink(d, "teacher.office")],
  kit.fact[Reply time][#qm.ink(d, "teacher.reply_time")],
  ..assistants(even: false),
)
#let place = kit.stacked(
  kit.fact[Meets][#kit.lines(qm.ink(d, "meets"))],
  kit.fact[Course site][#kit.website(d, "course_site")],
  ..assistants(even: true),
)
#let beside = (teacher, place).filter(column => column != none)
#let railed = if course != none and beside.len() > 0 { (kit.rail.measure,) } else { () }
#kit.facts(columns: railed + (1fr,) * calc.max(beside.len(), 1), ..(course, ..beside).filter(column => column != none))

#kit.section("About", kit.written(d.at("$body", default: ""), under: 2))
#kit.section("Prerequisites", qm.ink(d, "prerequisites"))
#kit.section("Outcomes", kit.outcomes(stem, range(d.outcomes.len()).map(i => qm.ink(d, "outcomes." + str(i)))))

// An item's title shares its line with the need, set on the title's first baseline; the detail
// runs the full width under both.
#let need(row) = if row.need != "" {
  context text(top-edge: measure(text(size: kit.size.body)[H]).height, qm.region(row.at("$path") + "need", kit.caps(needs.at(row.need))))
}
#kit.section("Materials", kit.rows-table(
  d.materials.map(row => (
    {
      block(below: 0pt, grid(columns: (1fr, auto), column-gutter: 3 * kit.unit, qm.ink(row, "title"), need(row)))
      if row.detail != "" { context block(above: par.leading, muted(qm.ink(row, "detail"))) }
    },
  )),
  columns: (1fr,),
  size: kit.size.body,
))

#kit.section("Grading", if d.grading.len() > 0 {
  kit.rows-table(
    d.grading.map(row => (
      kit.lines(qm.ink(row, "component"), muted(qm.ink(row, "detail"))),
      if row.weight != none { qm.region(row.at("$path") + "weight", percent(row.weight)) },
    )),
    header: ("Component", "Weight"),
    columns: (1fr, auto),
    align: (left, right),
    size: kit.size.body,
    foot: if weights.len() > 0 { ([Total], qm.region("grading", if whole [100%] else [#percent(total)])) },
  )
  block(above: 3 * kit.unit, below: 0pt, kit.bar(
    d.grading.filter(row => row.weight != none).map(row => (amount: row.weight, label: percent(row.weight))),
    mark: if not whole { 100 },
  ))
})

// The grade scale in up to three columns, read down, as many as fit their widest grade and words.
#let grade(row) = {
  show "-": "−"
  text(weight: "semibold", qm.ink(row, "grade"))
}
#let threshold(i) = {
  let row = d.grade_scale.at(i)
  let above = if i > 0 { d.grade_scale.at(i - 1).minimum }
  if row.minimum == none or (row.minimum == 0 and i > 0 and above == none) { return }
  let words = if row.minimum == 0 and i > 0 [below #percent(above)] else [#percent(row.minimum) and above]
  qm.region(row.at("$path") + "minimum", words)
}
#let scale-count = d.grade_scale.len()
#kit.section("Grade scale", if scale-count > 0 {
  layout(region => {
    let gutter = 6 * kit.unit
    let wide(body) = measure(text(size: kit.size.body, body)).width
    // A point to spare, so the widest grade is not measured a hair wider in its cell and broken.
    let grade-width = calc.max(..range(scale-count).map(i => wide(grade(d.grade_scale.at(i))))) + 3 * kit.unit + 1pt
    let words-width = calc.max(..range(scale-count).map(i => wide(threshold(i))))
    let fit = calc.max(1, calc.floor((region.width + gutter) / (grade-width + words-width + gutter)))
    let columns = calc.min(3, calc.ceil(scale-count / 4), fit)
    let depth = calc.ceil(scale-count / columns)
    grid(
      columns: (1fr,) * columns,
      column-gutter: gutter,
      ..range(columns).map(c => {
        let rows = range(c * depth, calc.min(scale-count, (c + 1) * depth))
        kit.rows-table(rows.map(i => (grade(d.grade_scale.at(i)), threshold(i))), columns: (grade-width, 1fr), size: kit.size.body)
      }),
    )
  })
})

#let prepared = d.schedule.any(row => row.prepare != "")
#let dues = d.schedule.any(row => row.due != "")
// A row that goes on with its week prints the week again at the top of a page, where the row
// that numbered it is out of sight.
#let rail-cell(i, entry) = {
  let path = entry.row.at("$path")
  [#metadata(i)<schedule-row>]
  context {
    let above = if i > 0 { query(<schedule-row>).at(i - 1, default: none) }
    let topmost = above != none and above.location().page() != here().page()
    let number = if entry.number != none { entry.number } else if topmost { entry.week }
    kit.lines(
      qm.region(path + "no_class", if entry.row.no_class { text(fill: kit.palette.muted, weight: "semibold")[No class] } else if (
        number != none
      ) { text(weight: "semibold")[Week #number] }),
      if entry.on != none { qm.region(path + "meets_on", muted(entry.on.display(days.day))) },
    )
  }
}
#if schedule.len() > 0 {
  kit.section-head("Schedule")
  block(above: 3 * kit.unit, below: 0pt, kit.rows-table(
    schedule.enumerate().map(((i, entry)) => (
      rail-cell(i, entry),
      if entry.row.no_class and entry.row.topic != "" { muted(emph(qm.ink(entry.row, "topic"))) } else { qm.ink(entry.row, "topic") },
      ..if prepared { (qm.ink(entry.row, "prepare"),) },
      ..if dues { (qm.ink(entry.row, "due"),) },
    )),
    header: ("Week", "Topic") + if prepared { ("Prepare",) } else { () } + if dues { ("Due",) } else { () },
    columns: (kit.rail.width, 1fr) + if prepared { (1fr,) } else { () } + if dues { (0.7fr,) } else { () },
    size: kit.size.body,
  ))
}

#let policies = d.at("$cards", default: ()).filter(card => card.at("$kind") == "policy")
#for card in policies.filter(card => card.title != "" and card.at("$body", default: "") == "") {
  qm.warn(card.at("$path") + "$body", "The policy “" + qm.str(card.title) + "” has no text, so it does not print. Write the policy, or remove the card.")
}
#let policies = policies.filter(card => card.at("$body", default: "") != "")
#kit.section("Policies", if policies.len() > 0 {
  for card in policies {
    heading(level: 3, if card.title != "" { qm.ink(card, "title") } else { qm.region(card.at("$path") + "title", [Policy]) })
    kit.written(card.at("$body"), under: 3)
  }
})

#kit.section("Accessibility", qm.ink(d, "accessibility"))
