#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/report-kit:0.1.0" as kit

#let d = qm.data

#let purposes = (
  inform: (word: "Inform", tone: "neutral"),
  discuss: (word: "Discuss", tone: "neutral"),
  decide: (word: "Decide", tone: "accent"),
)
#let day = 24 * 60

#let filled(row) = row.pairs().any(((key, value)) => not key.starts-with("$") and value not in ("", none))
#let items = d.items.filter(filled)
#let is-break(item) = item.purpose == "break"

// The clock. Every time is in minutes after the midnight that starts the day of the meeting, and
// prints only where what was typed determines it.

#let (start, end: stated-end, twelve-hour) = kit.read-span(d.starts_at, d.ends_at)
#let clock = kit.clock.with(twelve-hour: twelve-hour)
#for (key, time) in (("starts_at", start), ("ends_at", stated-end)) {
  let typed = d.at(key)
  let read = kit.read-time(typed)
  if typed == "" or time != none { continue }
  if read == none {
    qm.warn(key, "This does not read as a time, so it prints as typed and no other time counts from it. Write it as 9:30 AM or 14:30, and a time zone in its own field.")
  } else if not read.certain {
    qm.warn(key, "This reads as " + kit.clock(read.minutes) + ", early in the morning, so no other time counts from it. Write " + kit.clock(read.minutes + 720) + " or " + kit.clock(read.minutes + 720, twelve-hour: false) + " for the afternoon, or " + kit.clock(read.minutes) + ".")
  } else {
    qm.warn(key, "The meeting ends at the time it starts. Check the two, and write AM or PM after both.")
  }
}
#if start != none and stated-end != none and stated-end - start > 12 * 60 {
  qm.warn("ends_at", "From " + clock(start) + " to " + clock(stated-end) + " is more than twelve hours. Check the two times, and write AM or PM after both, or use the 24-hour clock.")
}

#let lengths = items.map(item => item.duration_minutes)
#let total = lengths.filter(length => length != none).sum(default: 0)
#let untimed = lengths.position(length => length == none)
#let complete = total > 0 and untimed == none
#let starts = range(items.len()).map(i => if start != none and total > 0 and (untimed == none or i <= untimed) {
  start + lengths.slice(0, i).sum(default: 0)
})
#let planned-end = if start != none and complete { start + total }
// With an item of no length in it this is the most there can be, so only an overrun is certain.
#let spare = if start != none and stated-end != none and total > 0 { stated-end - start - total }
#let over = spare != none and spare < 0

#let counted(count, one, many) = [#count #if count == 1 { one } else { many }]
#let length(count) = if count <= 90 { counted(count, [minute], [minutes]) } else {
  counted(calc.quo(count, 60), [hour], [hours])
  if calc.rem(count, 60) > 0 [ #counted(calc.rem(count, 60), [minute], [minutes])]
}

#if start != none and total > 0 {
  for item in items.filter(item => item.duration_minutes == none) {
    qm.warn(item.at("$path") + "duration_minutes", "This item has no length, so no clock time prints after it. Give it a number of minutes, or 0 if it takes no time.")
  }
}
#if over {
  qm.warn("ends_at", "The items run " + str(-spare) + (if spare == -1 { " minute" } else { " minutes" }) + " past the end. They take " + str(total) + " minutes and there are " + str(total + spare) + ". Shorten or drop one, or end later.")
}

// The day a time falls on, where that is not the day of the meeting.
#let day-of(minutes) = {
  let later = calc.quo(minutes, day)
  if d.held_on != none { (d.held_on + duration(days: later)).display("[weekday]") } else if later == 1 [next day] else [day #(later + 1)]
}
#let small(body) = text(size: kit.size.small, weight: "regular", fill: kit.muted, body)
#let time-cell(minutes, before: 0) = {
  clock(minutes)
  if calc.quo(minutes, day) > calc.quo(before, day) { linebreak() + small(day-of(minutes)) }
}
#let ends-late(minutes) = if minutes >= day { [ ] + small(day-of(minutes)) }

// With no time and no length to show, the column of times is left out.
#let time-width = if items.len() == 0 or start != none and total > 0 or lengths.any(length => length not in (none, 0)) { kit.time-width } else { 0pt }
#let block-width = time-width + kit.text-width
#let side-margin = (kit.papers.at(d.paper, default: kit.papers.us_letter).width - block-width) / 2

#show: kit.sheet.with(
  paper: d.paper,
  title: (if d.title != "" { (qm.str(d.title),) } + ("Agenda",)).join(": "),
  margin: (left: side-margin, right: side-margin, top: 0.8in, bottom: 0.85in),
  running-title: if d.title != "" { qm.ink(d, "title") } else [Agenda],
  running-note: qm.ink(d, "held_on", kit.dates.long),
  marking: qm.ink(d, "marking"),
)

#let hours = {
  let as-typed = (d.starts_at != "" and start == none) or (d.ends_at != "" and stated-end == none)
  if as-typed {
    let ends = (qm.ink(d, "starts_at"), qm.ink(d, "ends_at"))
    if none in ends { if ends.first() == none [Until #ends.last()] else { ends.first() } } else { ends.join[ – ] }
  } else if start != none {
    let last = if stated-end != none { stated-end } else { planned-end }
    qm.region("starts_at", if last != none { kit.clock-span(start, last, twelve-hour: twelve-hour) + ends-late(last) } else { clock(start) })
  } else if stated-end != none { qm.region("ends_at", [Until #clock(stated-end)]) }
}
#let overrun = if over {
  qm.region("ends_at", text(size: kit.size.small, weight: "semibold", fill: kit.tones.bad, if planned-end != none [Items run to #clock(planned-end)#ends-late(planned-end)] else [Items run at least #length(-spare) over]))
}

#let address = if d.link != "" { qm.str(d.link).trim() }
#let join = if address != none {
  if address.contains(".") and not address.contains(" ") {
    link(if address.contains("://") { address } else { "https://" + address }, qm.ink(d, "link"))
  } else { qm.ink(d, "link") }
}

#kit.title-block(
  one-line: true,
  if d.title != "" { qm.ink(d, "title") } else [Agenda],
  kicker: qm.ink(d, "organization"),
  subtitle: (if d.title != "" [Agenda], qm.ink(d, "held_on", kit.dates.weekday)).filter(part => part != none).join[, ],
  facts: kit.facts(
    kit.fact[Time][#kit.lines(hours, qm.ink(d, "time_zone"), overrun)],
    kit.fact(if d.location != "" [Place] else [Online], kit.lines(qm.ink(d, "location"), join)),
    kit.fact[Chair][#qm.ink(d, "chair")],
    kit.fact[Note taker][#qm.ink(d, "note_taker")],
  ),
)

#if d.objective != "" { kit.labelled[Objective][#{ set par(justify: false); text(size: kit.size.lead, qm.ink(d, "objective")) }] }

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

#let follows-strip = d.objective == "" and halves.len() == 0
#v(3 * kit.unit, weak: true)
#for (i, item) in items.enumerate() {
  let path = item.at("$path")
  let purpose = purposes.at(item.purpose, default: none)
  let title = qm.ink(item, "title")
  kit.timed-section(
    if title == none and is-break(item) { qm.region(path + "purpose")[Break] } else { title },
    qm.ink(item, "background"),
    field: path + "background",
    time: if starts.at(i) != none { qm.region(path + "duration_minutes", time-cell(starts.at(i), before: if i > 0 { starts.at(i - 1) } else { 0 })) },
    note: if item.duration_minutes not in (none, 0) [#qm.ink(item, "duration_minutes") min],
    detail: qm.ink(item, "presenter"),
    aside: if purpose != none { qm.region(path + "purpose", kit.pill(purpose.word, tone: purpose.tone, solid: item.purpose == "decide")) },
    numbered: not is-break(item),
    ruled: i > 0 or not follows-strip,
    sticky: i == items.len() - 1,
    width: time-width,
    time-size: kit.size.subsection,
  )
}

#let closing = if planned-end != none { planned-end } else if start != none and total > 0 { stated-end }
#if complete or closing != none {
  let margin = if over {
    text(fill: kit.tones.bad, weight: "semibold")[#if not complete [At least ]#length(-spare) over the planned end, #clock(stated-end)]
  } else if complete and spare not in (none, 0) [#length(spare) to spare before #clock(stated-end)]
  kit.timed-section(
    none, "",
    time-size: kit.size.subsection,
    time: if closing != none { time-cell(closing, before: starts.filter(time => time != none).last()) },
    detail: ([End], if complete [#length(total) of items], if margin != none { qm.region("ends_at", margin) }).filter(part => part != none).join[ #sym.dot.c ],
  )
}
