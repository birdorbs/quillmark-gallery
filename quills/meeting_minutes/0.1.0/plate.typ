#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/report-kit:0.1.0" as kit

#let d = qm.data

#let purposes = (inform: [For information], discuss: [For discussion], decide: [For decision])
#let kinds = (draft: [Draft minutes], approved: [Approved minutes])
#let came = (present: none, remote: [remote])
#let missed = (excused: [Excused], absent: [Absent])

#let filled(row) = row.pairs().any(((key, value)) => not key.starts-with("$") and value not in ("", none, ()))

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
// An item that was up for decision and got none is listed with the decisions.
#let decided = items.filter(item => item.decision != "" or item.purpose == "decide")
#let undecided(item) = qm.region(item.at("$path") + "decision", [None recorded.])
#let name-of(action) = lower(qm.str(action.owner)).trim()
// By owner, each one's soonest first, with what nobody owns or has dated at the end.
#let actions = items.map(item => item.actions.map(action => (..action, item: item))).flatten().sorted(key: action => (
  action.owner == "",
  name-of(action),
  action.due == none,
  if action.due != none { action.due.display(kit.dates.iso) } else { "" },
))
#let dated = actions.any(action => action.due != none)
#let undated = [No date]
#let due-format = if actions.any(action => action.due != none and (d.held_on == none or action.due.year() != d.held_on.year())) { kit.dates.short } else { kit.dates.row }
#let owner(action) = if action.owner != "" { qm.ink(action, "owner") } else [Unassigned]
#let anchor(item) = label(item.at("$path"))
#let to-item(item, body) = link(anchor(item), body)

// A time prints as it was typed where it does not read as one.
#let hours(record, from, to: none) = {
  let ends = (from, to).filter(key => key != none and record.at(key) != "")
  if ends.len() == 0 { return }
  let (start, end, twelve-hour) = kit.read-span(record.at(from), if to != none { record.at(to) } else { "" })
  let prefix = record.at("$path", default: "")
  for (key, time) in ((from, start), (to, end)).filter(((key, time)) => key in ends and time == none) {
    let read = kit.read-time(record.at(key))
    if read == none {
      qm.warn(prefix + key, "This does not read as a time, so it prints as typed. Write it as 9:30 AM or 14:30, and a time zone in its own field.")
    } else if not read.certain {
      let afternoon = read.minutes + 720
      qm.warn(prefix + key, "This reads as " + kit.clock(read.minutes) + ", early in the morning, so it prints as typed. Write " + kit.clock(afternoon) + " or " + kit.clock(afternoon, twelve-hour: false) + " for the afternoon, or " + kit.clock(read.minutes) + ".")
    } else if key == to and start != none {
      qm.warn(prefix + key, "The meeting ends at the time it starts. Check the two, and write AM or PM after both.")
    }
  }
  if start != none and end != none and end - start > 12 * 60 {
    qm.warn(prefix + to, "From " + kit.clock(start, twelve-hour: twelve-hour) + " to " + kit.clock(end, twelve-hour: twelve-hour) + " is more than twelve hours. Check the two times, and write AM or PM after both, or use the 24-hour clock.")
  }
  if ends.len() == 2 and start != none and end != none {
    kit.clock-span(start, end, twelve-hour: twelve-hour).split("–").zip(ends).map(((time, key)) => qm.region(prefix + key, time)).join[–]
    if end >= 24 * 60 [ (#if record.held_on != none { (record.held_on + duration(days: 1)).display("[weekday]") } else [next day])]
  } else if ends.len() == 2 { ends.map(key => qm.ink(record, key)).join[ – ] } else {
    if ends.first() == to [Until ]
    let time = if ends.first() == from { start }
    if time != none { qm.region(prefix + from, kit.clock(time, twelve-hour: twelve-hour)) } else { qm.ink(record, ends.first()) }
  }
}

#let address(record, key) = if record.at(key) != "" {
  let typed = qm.str(record.at(key)).trim()
  if typed.contains(".") and not typed.contains(" ") {
    link(if typed.contains("://") { typed } else { "https://" + typed }, qm.region(record.at("$path", default: "") + key, qm.ink(record, key)))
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
#if d.next_meeting.held_on != none and d.held_on != none and d.next_meeting.held_on < d.held_on {
  qm.warn("next_meeting.held_on", "The next meeting is before this one. Check the two dates, and the year first.")
}

#if d.next_meeting.held_on == none and (d.next_meeting.starts_at != "" or d.next_meeting.location != "") {
  qm.warn("next_meeting.held_on", "The next meeting has a time or a place and no day. Give the day, or leave all three blank.")
}

#show: kit.sheet.with(
  paper: d.paper,
  title: (if d.title != "" { (qm.str(d.title),) } + ("Minutes",)).join(": "),
  face: "serif",
  margin: (top: 0.85in, bottom: 0.85in),
  running-title: if d.title != "" { qm.ink(d, "title") } else [Minutes],
  running-note: qm.ink(d, "held_on", kit.dates.long),
  marking: (if d.status == "draft" { kind }, qm.ink(d, "marking")).filter(part => part != none).join[ #sym.dot.c ],
)

#show par: kit.breaking

#kit.title-block(
  if d.title != "" { qm.ink(d, "title") } else { kind },
  organization: qm.ink(d, "organization"),
  mark: qm.image.with(d, "logo"),
  subtitle: (if d.title != "" { kind }, qm.ink(d, "held_on", kit.dates.weekday)).filter(part => part != none).join[ of ],
  facts: kit.facts(
    kit.fact[Time][#kit.lines(hours(d, "starts_at", to: "ends_at"), qm.ink(d, "time_zone"))],
    kit.fact(if d.location != "" [Place] else [Online], kit.lines(qm.ink(d, "location"), address(d, "link"))),
    kit.fact[Chair][#qm.ink(d, "chair")],
    kit.fact[Note taker][#qm.ink(d, "note_taker")],
  ),
)

// Who came

#let asked = d.attendees.filter(person => person.name != "")
#let listed(people) = people.map(person => (
  name: qm.ink(person, "name"),
  detail: ((qm.ink(person, "role"), if came.at(person.attendance, default: none) != none { qm.region(person.at("$path") + "attendance", came.at(person.attendance)) }).filter(part => part != none).join[, ], qm.ink(person, "email")),
))
#let groups = (
  ([Present], asked.filter(person => person.attendance in came)),
  ..missed.pairs().map(((id, word)) => (word, asked.filter(person => person.attendance == id))),
  ([Attendance not recorded], asked.filter(person => person.attendance == "")),
).filter(((word, people)) => people.len() > 0)
#for (word, people) in groups { kit.labelled(word, kit.people(columns: 2, ..listed(people))) }

// What came of it, for whoever reads no further.

#passage([Objective], "objective")
#passage([Summary], "summary")

#if decided.len() > 0 {
  kit.labelled[Decisions][#kit.data-table(
    decided,
    kit.column([Item], (item, i) => to-item(item, if item.number != none [#item.number] else [Break])),
    kit.column([Decision], width: 1fr, breaks: true, (item, i) => if item.decision != "" { qm.region(item.at("$path") + "decision", qm.ink(item, "decision")) } else {
      if item.title != "" { to-item(item, qm.str(item.title).trim(regex("[.:]"), at: end) + ". ") }
      undecided(item)
    }),
  )]
} else if items.len() > 0 and d.status in kinds {
  kit.labelled[Decisions][None recorded.]
}

#kit.labelled(
  [Actions],
  kit.data-table(
    actions,
    kit.column([Item], (action, i) => to-item(action.item, if action.item.number != none [#action.item.number] else [Break])),
    kit.field-column([Action], "action", width: 3fr, breaks: true),
    kit.column([Owner], width: 1.3fr, breaks: true, (action, i) => owner(action)),
    if dated { kit.column([Due], (action, i) => if action.due != none { qm.ink(action, "due", due-format) } else { undated }) },
  ),
)

// The record

// What an item left to do: "Ingrid Halvorsen, by December 11".
#let outcome-actions(item) = for action in item.actions {
  let when = if action.due != none [by #qm.ink(action, "due", if due-format == kit.dates.short { kit.dates.long } else { kit.dates.day })]
  let whose = (owner(action), when).filter(part => part != none).join[, ]
  kit.run-in([Action], [#kit.breaking(qm.ink(action, "action")) (#kit.breaking(whose))])
}

#let closes = d.status in kinds or d.signature_lines
#if items.len() > 0 { kit.plain-heading[Record of the meeting] }
#for item in items {
  let path = item.at("$path")
  let is-break = item.number == none
  let title = if item.title != "" { kit.breaking(qm.ink(item, "title")) } else if is-break { qm.region(path + "purpose")[Break] } else { qm.region(path + "title", [Untitled item]) }
  let asked = if item.purpose in purposes { qm.region(path + "purpose", purposes.at(item.purpose)) }
  let presenter = (qm.ink(item, "presenter"), asked).filter(part => part != none).join[ #sym.dot.c ]
  let background = kit.sections(qm.ink(item, "background"), under: 2, field: path + "background")
  kit.timed-section(
    [#title#metadata(none)#anchor(item)],
    qm.ink(item, "discussion"),
    field: path + "discussion",
    width: 0pt,
    ruled: false,
    detail: if item.background == "" { presenter } else {
      presenter
      block(above: 0.75 * kit.unit, below: 0pt, background)
    },
    after: {
      if item.decision != "" { kit.run-in([Decision], kit.breaking(qm.ink(item, "decision"))) } else if item.purpose == "decide" { kit.run-in([Decision], undecided(item)) }
      outcome-actions(item)
    },
    numbered: not is-break,
    sticky: item == items.last() and closes,
  )
}

#let next = d.next_meeting
#let next-parts = (
  qm.ink(next, "held_on", kit.dates.weekday),
  hours(next, "starts_at"),
  address(next, "location"),
).filter(part => part != none)
#if next-parts.len() > 0 { kit.run-in([Next meeting], [#next-parts.join[, ].]) }

// Approval

#let corrections = {
  let writer = d.attendees.find(person => d.note_taker != "" and qm.str(person.name) == qm.str(d.note_taker))
  if d.note_taker != "" [Send corrections to #(qm.ink(d, "note_taker"), if writer != none and writer.email != "" { link("mailto:" + qm.str(writer.email).trim(), qm.ink(writer, "email")) }).filter(part => part != none).join[, ].]
}
#if closes { kit.kept({
  set text(hyphenate: false)
  set par(justify: false)
  if d.status == "draft" { kit.run-in([Approval])[#qm.region("status")[These minutes are a draft until the group approves them.] #corrections] }
  if approved { [#qm.region("status")[These minutes were approved]#if d.approved_on != none [ on #qm.ink(d, "approved_on", kit.dates.long)].] }
  if d.signature_lines {
    kit.signatures(
      ..(("chair", [Chair]), ("note_taker", [Note taker])).map(((key, role)) => (name: qm.ink(d, key), title: qm.region("signature_lines", role))),
    )
  }
}) }
