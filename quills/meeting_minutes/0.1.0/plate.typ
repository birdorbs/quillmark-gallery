#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/report-kit:0.1.0" as kit

#let d = qm.data

#let purposes = (inform: [For information], discuss: [For discussion], decide: [For decision])
#let kinds = (draft: [Draft minutes], approved: [Approved minutes])
#let came = (present: none, remote: [online])
#let missed = (excused: [Excused], absent: [Absent])

#let block-width = kit.time-width + kit.text-width
#let side-margin = (kit.papers.at(d.paper, default: kit.papers.us_letter).width - block-width) / 2

// A run with no space in it, such as a web address, breaks where a line cannot hold it.
#let breaking(body) = {
  show regex("\\S{30,}"): run => run.text.clusters().chunks(3).map(chunk => chunk.join()).join(box())
  body
}
#let filled(row) = row.pairs().any(((key, value)) => not key.starts-with("$") and value not in ("", none, ()))
#let small(body) = text(font: kit.sans, size: kit.size.small, fill: kit.muted, number-type: "lining", body)

// The items, each with its number, and what came of them. A break takes no number.

#let items = {
  let number = 0
  ()
  for item in d.items.filter(filled) {
    if item.purpose != "break" { number += 1 }
    let actions = item.actions.filter(action => action.action != "")
    ((..item, actions: actions, number: if item.purpose != "break" { number }),)
  }
}
#for action in d.items.map(item => item.actions).flatten() {
  if action.action == "" and (action.owner != "" or action.due != none) {
    qm.warn(action.at("$path") + "action", "This row says who or when but not what will be done, so it is not printed.")
  }
}
#for item in items.filter(item => item.title == "" and item.number != none) {
  qm.warn(item.at("$path") + "title", "This item has no name. Give it one, since the lists at the top point to it.")
}
#let decided = items.filter(item => item.decision != "")
#let name-of(action) = lower(qm.str(action.owner)).trim()
// By owner, each one's soonest first, with what nobody owns or has dated at the end.
#let actions = items.map(item => item.actions.map(action => (..action, item: item))).flatten().sorted(key: action => (
  action.owner == "",
  name-of(action),
  action.due == none,
  if action.due != none { action.due.display(kit.dates.iso) } else { "" },
))
#let due-format = if actions.any(action => action.due != none and (d.held_on == none or action.due.year() != d.held_on.year())) { kit.dates.short } else { kit.dates.row }
// The same with spaces that do not break, so a date keeps to one line beside a long name.
#let unbroken-due = due-format.replace("] [", "]\u{a0}[").replace(", ", ",\u{a0}")
#let owner(action) = if action.owner != "" { qm.ink(action, "owner") } else { text(weight: "regular", fill: kit.muted)[Unassigned] }
#let anchor(item) = label(item.at("$path"))
#let to-item(item, body) = link(anchor(item), body)

// A time prints as it was typed where it does not read as one.
#let hours(record, from, to: none) = {
  let ends = (from, to).filter(key => key != none and record.at(key) != "")
  if ends.len() == 0 { return }
  let (start, end, twelve-hour) = kit.read-span(record.at(from), if to != none { record.at(to) } else { "" })
  let prefix = record.at("$path", default: "")
  for key in ends {
    if kit.read-time(record.at(key)) == none {
      qm.warn(prefix + key, "This does not read as a time, so it prints as typed. Write it as 9:30 AM or 14:30, and a time zone in its own field.")
    }
  }
  if ends.len() == 2 and start != none and end != none {
    kit.clock-span(start, end, twelve-hour: twelve-hour).split("–").zip(ends).map(((time, key)) => qm.region(prefix + key, time)).join[–]
  } else if ends.len() == 2 { ends.map(key => qm.ink(record, key)).join[ – ] } else {
    if ends.first() == to [Until ]
    let time = if ends.first() == from { start }
    if time != none { qm.region(prefix + from, kit.clock(time, twelve-hour: twelve-hour)) } else { qm.ink(record, ends.first()) }
  }
}

#let address(record, key) = if record.at(key) != "" {
  let typed = qm.str(record.at(key)).trim()
  if typed.contains(".") and not typed.contains(" ") {
    link(if typed.contains("://") { typed } else { "https://" + typed }, qm.ink(record, key))
  } else { qm.ink(record, key) }
}

#let passage(word, key) = if d.at(key) != "" { kit.labelled(word, {
  set heading(numbering: none)
  kit.sections(qm.ink(d, key), under: 2, field: key)
}) }
#let kind = if d.status in kinds { qm.region("status", kinds.at(d.status)) } else [Minutes]
#let approved = d.status == "approved"
#if approved and d.approved_on != none and d.held_on != none and d.approved_on < d.held_on {
  qm.warn("approved_on", "The minutes are approved before the meeting was held. Check the two dates.")
}
#if d.approved_on != none and not approved {
  qm.warn("status", "There is a day of approval, but the status is not approved, so the day is not printed.")
}

#show: kit.sheet.with(
  paper: d.paper,
  title: (if d.title != "" { (qm.str(d.title),) } + ("Minutes",)).join(": "),
  margin: (left: side-margin, right: side-margin, top: 0.8in, bottom: 0.85in),
  running-title: if d.title != "" { qm.ink(d, "title") } else [Minutes],
  running-note: qm.ink(d, "held_on", kit.dates.long),
  marking: (if d.status == "draft" { kind }, qm.ink(d, "marking")).filter(part => part != none).join[ #sym.dot.c ],
)

#kit.title-block(
  if d.title != "" { qm.ink(d, "title") } else { kind },
  kicker: qm.ink(d, "organization"),
  subtitle: (if d.title != "" { kind }, qm.ink(d, "held_on", kit.dates.weekday)).filter(part => part != none).join[, ],
  facts: kit.facts(
    kit.fact[Time][#kit.lines(hours(d, "starts_at", to: "ends_at"), qm.ink(d, "time_zone"))],
    kit.fact(if d.location != "" [Place] else [Online], kit.lines(qm.ink(d, "location"), address(d, "link"))),
    kit.fact[Chair][#qm.ink(d, "chair")],
    kit.fact[Note taker][#qm.ink(d, "note_taker")],
  ),
)

// What came of it, for whoever reads no further.

#passage([Summary], "summary")

#if decided.len() > 0 {
  kit.labelled[Decisions][#grid(
    columns: (kit.time-width, 1fr),
    stroke: (top: kit.rule.light),
    inset: (y: 1.25 * kit.unit),
    ..decided.map(item => (
      pad(top: 2pt, to-item(item, text(font: kit.sans, size: kit.size.small, number-type: "lining", if item.number != none [Item #item.number] else [Break]))),
      grid.cell(breakable: false, breaking(qm.ink(item, "decision"))),
    )).flatten(),
  )]
}

#kit.labelled(
  [Actions],
  kit.data-table(
    actions,
    kit.column([Owner], width: kit.time-width - 2 * kit.unit, (action, i) => {
      let repeated = i > 0 and name-of(actions.at(i - 1)) == name-of(action)
      text(weight: if repeated { "regular" } else { "semibold" }, fill: if repeated { kit.muted } else { kit.ink }, owner(action))
    }),
    kit.field-column([Action], "action", width: 1fr),
    kit.column([Item], (action, i) => to-item(action.item, if action.item.number != none [#action.item.number] else [Break])),
    if actions.any(action => action.due != none) { kit.field-column([Due], "due", format: due-format) },
  ),
)

#let next = d.next_meeting
#let next-parts = (
  if next.held_on != none { strong(qm.ink(next, "held_on", kit.dates.weekday)) },
  hours(next, "starts_at"),
  address(next, "location"),
).filter(part => part != none)
#if next-parts.len() > 0 {
  kit.labelled[Next meeting][#text(font: kit.sans, size: kit.size.fact, number-type: "lining", next-parts.join[ #sym.dot.c ])]
}

// The record

#let asked = d.attendees.filter(person => person.name != "")
#let listed(people, detail: _ => none) = people.map(person => (
  name: qm.ink(person, "name"),
  detail: ((qm.ink(person, "role"), detail(person)).filter(part => part != none).join[, ], qm.ink(person, "email")),
))
#let present = asked.filter(person => person.attendance in came)
#let groups = (
  ([Present], present),
  ..missed.pairs().map(((id, word)) => (word, asked.filter(person => person.attendance == id))),
  ([Attendance not recorded], asked.filter(person => person.attendance == "")),
).filter(((word, people)) => people.len() > 0)
#let group(word, people, columns) = kit.labelled(word, kit.people(columns: columns, ..listed(people, detail: person => {
  let how = came.at(person.attendance, default: none)
  if how != none { qm.region(person.at("$path") + "attendance", how) }
})))
#if groups.len() > 1 and groups.first().last().len() <= 10 {
  let (first, ..rest) = groups
  block(above: 3.25 * kit.unit, below: 3 * kit.unit, grid(
    columns: (1fr, 1fr),
    column-gutter: 4 * kit.unit,
    group(..first, 1),
    rest.map(part => group(..part, 1)).join(),
  ))
} else {
  for part in groups { group(..part, 2) }
}

#passage([Objective], "objective")

#let outcome-actions(item) = if item.actions.len() > 0 {
  set text(font: kit.sans, size: kit.size.fact, number-type: "lining")
  set par(justify: false, leading: 0.5em)
  grid(
    columns: (1fr, 1.9in),
    column-gutter: 2 * kit.unit,
    row-gutter: 1.5 * kit.unit,
    ..item.actions.map(action => (
      breaking(qm.ink(action, "action")),
      align(right, (owner(action), qm.ink(action, "due", unbroken-due)).filter(part => part != none).join[, ]),
    )).flatten(),
  )
}

#v(3 * kit.unit, weak: true)
#for item in items {
  let path = item.at("$path")
  let is-break = item.number == none
  let title = if item.title != "" { qm.ink(item, "title") } else if is-break { qm.region(path + "purpose")[Break] } else { qm.region(path + "title", text(fill: kit.muted)[Untitled item]) }
  let presenter = qm.ink(item, "presenter")
  let background = kit.sections(qm.ink(item, "background"), under: 2, field: path + "background")
  kit.timed-section(
    [#title#metadata(none)#anchor(item)],
    qm.ink(item, "discussion"),
    field: path + "discussion",
    note: if item.purpose in purposes { qm.region(path + "purpose", purposes.at(item.purpose)) },
    detail: if item.background == "" { presenter } else {
      presenter
      block(above: 0.75 * kit.unit, below: 0pt, background)
    },
    outcomes: (
      if item.decision != "" { (name: [Decision], fill: kit.accent, body: block(breakable: false, strong(breaking(qm.ink(item, "decision"))))) } else if item.purpose == "decide" {
        (name: [Decision], body: qm.region(path + "decision", text(fill: kit.muted)[None recorded.]))
      },
      (name: if item.actions.len() == 1 [Action] else [Actions], size: kit.size.fact, body: outcome-actions(item)),
    ),
    numbered: not is-break,
    sticky: item == items.last() and (d.status != "" or d.signature_lines),
  )
}

// Approval

#let corrections = {
  let writer = d.attendees.find(person => d.note_taker != "" and qm.str(person.name) == qm.str(d.note_taker))
  if d.note_taker != "" [Send corrections to #(qm.ink(d, "note_taker"), if writer != none { qm.ink(writer, "email") }).filter(part => part != none).join[, ].]
}
#kit.kept({
  set text(hyphenate: false)
  set par(justify: false)
  if d.status == "draft" { kit.labelled[Approval][#qm.region("status")[These minutes are a draft until the group approves them.] #corrections] }
  if approved { kit.labelled[Approval][#qm.region("status")[Approved]#if d.approved_on != none [ on #qm.ink(d, "approved_on", kit.dates.long)].] }
  if d.signature_lines {
    kit.signatures(
      ..(("chair", [Chair]), ("note_taker", [Note taker])).map(((key, role)) => (organization: role, name: qm.ink(d, key), title: qm.region("signature_lines", role))),
    )
  }
})
