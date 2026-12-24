#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/letter-kit:0.1.0" as kit

#let number-words = ("one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten")

#let d = qm.data
#let date-pattern = kit.date-pattern(d.paper)
#let day-pattern = "[weekday]" + if d.paper == "a4" { " " } else { ", " } + date-pattern
#let date = qm.ink(d, "date", date-pattern)
#let sender = qm.ink(d, "from.name")
#let greeted = if d.to.greeted_as != "" { qm.ink(d, "to.greeted_as") } else { qm.ink(d, "to.name") }

// The last day

// The day with the same number `count` months on, or that month's last day where it has none:
// one month from January 31 ends on February 28 or 29.
#let months-on(day, count) = {
  let month = day.month() - 1 + count
  let first(month) = datetime(year: day.year() + calc.quo(month, 12), month: calc.rem(month, 12) + 1, day: 1)
  let length = (first(month + 1) - first(month)).days()
  first(month) + duration(days: calc.min(day.day(), int(length)) - 1)
}

#let unit = if d.notice_unit != "" { d.notice_unit } else { "weeks" }

// The day the notice runs out. The day it is given is not counted.
#let counted = if d.notice != none and d.date != none {
  if unit == "months" { months-on(d.date, d.notice) } else {
    d.date + duration(days: d.notice * if unit == "weeks" { 7 } else { 1 })
  }
}
#let last-day = if d.last_day != none { d.last_day } else { counted }

#let weekend = counted != none and counted.weekday() > 5
// Notice that runs out at a weekend has the Friday before as its last working day.
#let agrees = {
  counted == none or last-day == counted or (weekend and last-day == counted - duration(days: counted.weekday() - 5))
}

#let notice-length = if d.notice != none and d.notice > 0 {
  let one = d.notice == 1
  let number = if d.notice <= number-words.len() { number-words.at(d.notice - 1) } else { str(d.notice) }
  let word = (days: "day", weeks: "week", months: "month").at(unit)
  (number: number, word: word + if one { "’s" } else { "s’" })
}

#let resigning = d.position != "" or d.notice != none or d.last_day != none
#let written = d.at("$body", default: "") != ""

#if d.last_day != none and d.date != none and d.last_day < d.date {
  qm.warn("last_day", "This day falls before the date of the letter.")
} else if not agrees {
  let ends = counted.display(day-pattern)
  let length = str(d.notice) + " " + if d.notice == 1 { unit.trim("s", at: end) } else { unit }
  qm.warn("last_day", if d.notice == 0 {
    "The letter resigns effective immediately, which makes " + ends + " the last working day, not this one. Leave this blank, or clear the notice to keep it."
  } else {
    "Notice of " + length + " from the date of the letter ends on " + ends + ", not on this day. Leave this blank to use that day, or clear the notice to keep this one."
  })
} else if weekend and d.last_day == none and d.notice > 0 {
  qm.warn("last_day", "The notice runs out on " + counted.display(day-pattern) + ". Type the last day you will be at work: that " + counted.display("[weekday]") + " or the Friday before.")
}
#if d.notice != none and d.date == none and d.last_day == none {
  qm.warn("date", "The last working day counts from this date. Fill it in, or type the last working day.")
}
#if d.position != "" and d.notice == none and d.last_day == none {
  qm.warn("last_day", "The letter does not say when you are leaving. Give your notice, or type your last working day.")
}
#if written and not resigning {
  qm.warn("position", "The letter does not resign until you give your job, your notice or your last working day.")
}

// The wording

#let employer = qm.ink(d, "to.organization")
#let last-printed(pattern) = if d.last_day != none {
  qm.ink(d, "last_day", pattern)
} else if last-day != none {
  qm.region("last_day", last-day.display(pattern))
}

#let resignation = if resigning {
  // `ends` is the field the sentence would end on, which may bring its own full stop.
  let (left, ends) = if d.position != "" and employer != none {
    ([my position as #qm.ink(d, "position") at #employer], d.to.organization)
  } else if d.position != "" {
    ([my position as #qm.ink(d, "position")], d.position)
  } else if employer != none { (employer, d.to.organization) } else { ([my position], "") }
  [I am resigning from #left]
  if d.notice == 0 [, #qm.region("notice")[effective immediately].] else if notice-length != none {
    [, with #qm.region("notice", notice-length.number)~#qm.region("notice_unit", notice-length.word) notice.]
  } else if not qm.str(ends).trim().ends-with(".") [.]
}

#let leaving = if last-day != none {
  // The day and its month stay on one line.
  let pattern = day-pattern
    .replace(" [day", "\u{00A0}[day")
    .replace("none] ", "none]\u{00A0}")
  let tense = if d.date != none and last-day <= d.date [is] else [will be]
  [My last working day #tense #last-printed(pattern).]
}

// The letter

#show: kit.sheet.with(
  paper: d.paper,
  title: if d.from.name != "" { "Letter of resignation: " + qm.str(d.from.name) } else { "Letter of resignation" },
  author: qm.str(d.from.name),
  running: (sender, date).filter(part => part != none).join[ ·~],
  // The space before the words is room for Word, which sets the line a little wider.
  page-label: (page, pages) => [#h(8pt)Page~#page~of~#pages],
)

#kit.opening(
  field: "from.address",
  warning: "Your address is so tall that it pushes your employer's out of the envelope's window. Shorten it.",
  // The full width is room for Word, which sets a line a little wider.
  letterhead: grid(columns: 1fr, {
    set text(size: kit.size.note)
    set par(leading: kit.leading.note, spacing: kit.leading.note)
    kit.lines(
      sender,
      qm.ink(d, "from.address"),
      (qm.ink(d, "from.email"), qm.ink(d, "from.phone")).filter(part => part != none).join[ · ],
    )
  }),
  address: kit.address(
    field: "to.address",
    qm.ink(d, "to.name"),
    qm.ink(d, "to.title"),
    employer,
    qm.ink(d, "to.address"),
  ),
  aside: kit.aside(date, kit.reference(text(fill: kit.accent)[Last day])[#last-printed(date-pattern)]),
)

#kit.salutation("dear", name: greeted, mark: ",")

#kit.subject(if resigning [Resignation])

#kit.body(
  (
    if resigning [#resignation #leaving],
    d.at("$body", default: ""),
  ),
  qm.region("closing", kit.sign-off(closing: d.closing, name: sender)),
  kit.notes(kit.note(count => qm.region("cc", if count == 1 [Copy to] else [Copies to]), qm.ink(d, "cc"))),
)
