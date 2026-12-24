#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/report-kit:0.1.0" as kit

#let d = qm.data

#let purposes = (
  inform: (word: "Inform", tone: "neutral"),
  discuss: (word: "Discuss", tone: "neutral"),
  decide: (word: "Decide", tone: "accent"),
)
#let block-width = kit.time-width + kit.text-width
#let side-margin = (kit.papers.at(d.paper, default: kit.papers.us_letter).width - block-width) / 2
#let day = 24 * 60

#let items = d.items.filter(item => item.title != "" or item.minutes != none or item.notes != "")

// The clock. Every time is in minutes after the midnight that starts the day of the meeting.

#let (start, end: stated-end, twelve-hour) = kit.read-span(d.starts_at, d.ends_at)
#let clock = kit.clock.with(twelve-hour: twelve-hour)
#for key in ("starts_at", "ends_at") {
  if d.at(key) != "" and kit.read-time(d.at(key)) == none {
    qm.warn(key, "This does not read as a time, so the page prints no times from it. Write it as 9:30 AM or 14:30.")
  }
}

#if start != none and stated-end != none and stated-end - start > 12 * 60 {
  qm.warn("ends_at", "From " + clock(start) + " to " + clock(stated-end) + " is more than twelve hours. Check the two times, and write AM or PM after both, or use the 24-hour clock.")
}

#let lengths = items.map(item => if item.minutes == none { 0 } else { item.minutes })
#let total = lengths.sum(default: 0)
#let starts = if start != none { range(items.len()).map(i => start + lengths.slice(0, i).sum(default: 0)) }
#let planned-end = if start != none and total > 0 { start + total }
#let spare = if planned-end != none and stated-end != none { stated-end - planned-end }
#let counted(count, one, many) = [#count #if count == 1 { one } else { many }]
#let length(count) = if count <= 90 { counted(count, [minute], [minutes]) } else {
  counted(calc.quo(count, 60), [hour], [hours])
  if calc.rem(count, 60) > 0 [ #counted(calc.rem(count, 60), [minute], [minutes])]
}

#if total > 0 {
  for item in items.filter(item => item.minutes == none) {
    qm.warn(item.at("$path") + "minutes", "This item has no minutes, so the ones after it start too early. Give it a number, or 0 if it takes no time.")
  }
}
#if spare != none and spare < 0 {
  qm.warn("ends_at", "The items run " + str(-spare) + (if spare == -1 { " minute" } else { " minutes" }) + " past the end. They take " + str(total) + " minutes and there are " + str(total + spare) + ". Shorten or drop one, or end later.")
}

// The day a time falls on, where that is not the day of the meeting.
#let later-day(minutes, before: 0) = if calc.quo(minutes, day) > calc.quo(before, day) {
  linebreak()
  text(size: kit.size.small, weight: "regular", fill: kit.muted, if d.held_on != none {
    (d.held_on + duration(days: calc.quo(minutes, day))).display("[weekday]")
  } else [next day])
}

#show: kit.sheet.with(
  paper: d.paper,
  title: (if d.title != "" { (qm.str(d.title),) } + ("Agenda",)).join(": "),
  margin: (left: side-margin, right: side-margin, top: 0.9in, bottom: 1in),
  running-title: if d.title != "" { qm.ink(d, "title") } else [Agenda],
  running-note: qm.ink(d, "held_on", kit.dates.long),
  marking: qm.ink(d, "marking"),
)

#let hours = if start != none {
  let last = if stated-end != none { stated-end } else { planned-end }
  qm.region("starts_at", if last != none { kit.clock-span(start, last, twelve-hour: twelve-hour) } else { clock(start) })
} else if stated-end != none {
  qm.region("ends_at", [Until #clock(stated-end)])
} else { qm.ink(d, "starts_at") }

#let address = if d.link != "" { qm.str(d.link).trim() }
#let join = if address != none {
  if address.contains(".") and not address.contains(" ") {
    link(if address.contains("://") { address } else { "https://" + address }, qm.ink(d, "link"))
  } else { qm.ink(d, "link") }
}

#kit.title-block(
  if d.title != "" { qm.ink(d, "title") } else [Agenda],
  kicker: qm.ink(d, "organization"),
  subtitle: (if d.title != "" [Agenda], qm.ink(d, "held_on", kit.dates.weekday)).filter(part => part != none).join[, ],
  facts: kit.facts(
    kit.fact[Time][#kit.lines(hours, qm.ink(d, "time_zone"))],
    kit.fact(if d.location != "" [Place] else [Online], kit.lines(qm.ink(d, "location"), join)),
    kit.fact[Chair][#qm.ink(d, "chair")],
    kit.fact[Note taker][#qm.ink(d, "note_taker")],
  ),
)

#kit.labelled[Objective][#qm.ink(d, "objective")]

#let attending = d.attendees.filter(person => person.name != "")
#let before = d.preparation.filter(line => line != "")
// A long list of people takes the full width in two columns, over the preparation.
#let side-by-side = before.len() > 0 and attending.len() <= 10
#let halves = (
  kit.labelled[Attending][#kit.people(
    columns: if side-by-side { 1 } else { 2 },
    ..attending.map(person => (name: qm.ink(person, "name"), detail: (qm.ink(person, "role"), qm.ink(person, "email")))),
  )],
  if before.len() > 0 {
    kit.labelled[Before the meeting][#{
      set text(font: kit.sans, size: kit.size.fact, number-type: "lining")
      set par(justify: false, leading: 0.5em)
      list(..qm.ink(d, "preparation").filter(line => line != none))
    }]
  },
).filter(half => half != none)
#if side-by-side and halves.len() > 1 {
  block(above: 3.25 * kit.unit, below: 3 * kit.unit, grid(columns: (1fr, 1fr), column-gutter: 4 * kit.unit, ..halves))
} else { halves.join() }

#v(3 * kit.unit, weak: true)
#for (i, item) in items.enumerate() {
  let purpose = purposes.at(item.purpose, default: none)
  kit.timed-section(
    qm.ink(item, "title"),
    qm.ink(item, "notes"),
    field: item.at("$path") + "notes",
    time: if start != none { qm.region(item.at("$path") + "minutes", clock(starts.at(i)) + later-day(starts.at(i), before: if i > 0 { starts.at(i - 1) } else { 0 })) },
    note: if item.minutes not in (none, 0) [#qm.ink(item, "minutes") min],
    detail: qm.ink(item, "presenter"),
    sticky: i == items.len() - 1,
    aside: if purpose != none { qm.region(item.at("$path") + "purpose", kit.pill(purpose.word, tone: purpose.tone)) },
  )
}

#if total > 0 {
  let ending = if spare == none or spare == 0 { none } else {
    qm.region("ends_at", if spare > 0 [#length(spare) to spare before #clock(stated-end)] else {
      text(fill: kit.tones.bad, weight: "semibold")[#length(-spare) over the planned end, #clock(stated-end)]
    })
  }
  kit.timed-section(
    none, "",
    time: if planned-end != none { clock(planned-end) + later-day(planned-end, before: starts.last()) },
    detail: ([End], length(total), ending).filter(part => part != none).join[ #sym.dot.c ],
  )
}
