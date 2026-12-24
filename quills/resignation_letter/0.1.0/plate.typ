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
// Notice that runs out at a weekend has the Friday before as its last working day, unless the
// letter is dated that Friday or later: then no notice would be left.
#let friday = if weekend { counted - duration(days: counted.weekday() - 5) }
#let agrees = {
  counted == none or last-day == counted or (weekend and last-day == friday and friday > d.date)
}
// A counted Saturday or Sunday is the end of the notice, and not known to be a day of work.
#let supposed = weekend and d.last_day == none

// Where the notice and the typed day cannot both be true, the letter states the day alone.
#let backdated = d.last_day != none and d.date != none and d.last_day < d.date
#let states-notice = not backdated and (d.notice != 0 or agrees)

#let notice-length = if d.notice != none and d.notice > 0 {
  let one = d.notice == 1
  let number = if d.notice <= number-words.len() { number-words.at(d.notice - 1) } else { str(d.notice) }
  let word = (days: "day", weeks: "week", months: "month").at(unit)
  (number: number, word: word + if one { "’s" } else { "s’" })
}

#let resigning = d.position != "" or d.notice != none or d.last_day != none
#let written = d.at("$body", default: "") != ""

#if backdated {
  qm.warn("last_day", "This day falls before the date of the letter. Correct one of the two.")
} else if not agrees {
  let ends = counted.display(day-pattern)
  let length = str(d.notice) + " " + if d.notice == 1 { unit.trim("s", at: end) } else { unit }
  qm.warn("last_day", if d.notice == 0 {
    "Notice of 0 means leaving on the date of the letter, " + ends + ". The letter gives the later day instead. Clear the notice to keep it, or leave this blank to go at once."
  } else if last-day > counted {
    "This is later than your notice asks of you: " + length + " from the date of the letter ends on " + ends + ". Keep it if you mean to stay longer, or leave this blank to use that day."
  } else {
    "Notice of " + length + " from the date of the letter ends on " + ends + ", not on this day. Leave this blank to use that day, or clear the notice to keep this one."
  })
} else if supposed and d.notice > 0 {
  qm.warn("last_day", "The notice runs out on " + counted.display(day-pattern) + ", so the letter says when it ends and names no last working day. Type the last day you will be at work" + if friday > d.date {
    ": that " + counted.display("[weekday]") + " or the Friday before."
  } else { "." })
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
#if resigning and d.from.name == "" {
  qm.warn("from.name", "The letter is not signed. Type your name.")
}
#if resigning and d.to.name == "" and d.to.greeted_as == "" {
  qm.warn("to.name", "The letter greets nobody. Type your manager's name, or a department such as Human Resources.")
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
  if states-notice and d.notice == 0 [, #qm.region("notice")[effective immediately].] else if states-notice and notice-length != none {
    [ and giving #qm.region("notice", notice-length.number)~#qm.region("notice_unit", notice-length.word) notice.]
  } else if not qm.str(ends).trim().ends-with(".") [.]
}

#let leaving = if last-day != none {
  // The day and its month stay on one line.
  let pattern = day-pattern.replace("long] [day", "long]\u{00A0}[day").replace("none] ", "none]\u{00A0}")
  let tense = if backdated [was] else if last-day == d.date [is] else [will be]
  if not supposed [My last working day #tense #last-printed(pattern).] else if d.notice == 0 [
    My last day is #last-printed(pattern).
  ] else [My notice ends on #last-printed(pattern).]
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

#let name = if sender != none {
  set par(leading: 0.4em)
  text(font: kit.display, size: 16pt, weight: "medium", sender)
}
// The narrow column carries the sender's details and the dates, on one left edge.
#let details = {
  set text(size: kit.size.note)
  set par(leading: kit.leading.note, spacing: kit.leading.note)
  show regex("@\\b"): it => it + box()
  kit.lines(qm.ink(d, "from.address"), qm.ink(d, "from.phone"), qm.ink(d, "from.email"))
}
// The dates keep the baselines of the address beside them, with one of its lines empty between.
#let dates = if date != none or last-day != none {
  // The strut makes a line of the label as tall as a line of the address.
  let label(name, fill: kit.muted) = kit.label(name, fill: fill) + box(height: kit.cap.serif * kit.size.note)
  let ends = if supposed and d.notice > 0 [Notice ends] else [Last day]
  set text(size: kit.size.note)
  set par(leading: kit.leading.note, spacing: kit.leading.note + kit.pitch.note)
  // A white line as wide as the column, since Word's frame is only as wide as what is in it and
  // clips a date that Word sets a little wider.
  place(line(length: 100%, stroke: 0.5pt + white))
  (
    if date != none [#label[Date] \ #date],
    if last-day != none [#label(ends, fill: kit.accent) \ #strong(last-printed(date-pattern))],
  ).filter(part => part != none).join(parbreak())
}
#let measures = kit.geometry(d.paper)

#kit.opening(
  field: "from.name",
  nameplate: name,
  letterhead: grid(
    columns: (measures.measure, 1fr),
    column-gutter: measures.gutter,
    // The room under the details keeps a long list of them clear of the dates.
    name, if details != none { pad(bottom: kit.gap, details) },
  ),
  address: kit.address(
    field: "to.address",
    warning: fit => "This is too tall for a window envelope, which shows " + str(fit) + " lines from the name down. That matters only if you post the letter in one: then leave out the job title, or put two lines on one.",
    qm.ink(d, "to.name"),
    qm.ink(d, "to.title"),
    employer,
    qm.ink(d, "to.address"),
  ),
  aside: dates,
)

#kit.subject(if resigning [Resignation])

#kit.salutation("dear", name: greeted, mark: ",")

#kit.body(
  (
    if resigning [#resignation #leaving],
    d.at("$body", default: ""),
  ),
  qm.region("closing", kit.sign-off(closing: d.closing, name: sender)),
  kit.notes(kit.note(count => qm.region("cc", if count == 1 [Copy to] else [Copies to]), qm.ink(d, "cc"))),
)
