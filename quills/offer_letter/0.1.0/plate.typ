#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/letter-kit:0.1.0" as kit
#import "@local/money-kit:0.1.0" as money-kit

#let label-column = 90pt
// What sets apart two items of one term beyond the space between lines.
#let item-gap = 2.5pt

#let employment-types = (
  full_time: "Full time",
  part_time: "Part time",
  temporary: "Temporary",
  seasonal: "Seasonal",
  internship: "Internship",
)
#let arrangements = (on_site: "On site", hybrid: "Hybrid", remote: "Remote")
#let periods = (
  year: (word: "a year", in-year: 1, span: none),
  month: (word: "a month", in-year: 12, span: "over 12 months"),
  week: (word: "a week", in-year: 52, span: "over 52 weeks"),
  hour: (word: "an hour", in-year: none, span: "over 52 weeks"),
)
// `days` is the longest one pay period can be.
#let schedules = (
  weekly: (word: "every week", in-year: 52, days: 7, period: "week"),
  every_two_weeks: (word: "every two weeks", in-year: 26, days: 14, period: none),
  twice_a_month: (word: "twice a month", in-year: 24, days: 16, period: none),
  monthly: (word: "every month", in-year: 12, days: 31, period: "month"),
)

#let d = qm.data
#let offered = d.position != ""
#let date-pattern = kit.date-pattern(d.paper)
#let day-pattern = "[weekday]" + if d.paper == "a4" { " " } else { ", " } + date-pattern
#let date = qm.ink(d, "date", date-pattern)
#let candidate = qm.ink(d, "to.name")
// The value at `path`, its last two words kept on one line.
#let tied(path, value) = {
  let words = qm.str(value).split()
  qm.region(path, words.slice(0, -1).join(" ") + if words.len() > 1 [ #hide(sym.wj)] + words.last())
}
// The company that employs, by its legal name where that is given.
#let employer = {
  let key = if d.from.legal_name != "" { "legal_name" } else { "name" }
  let name = d.from.at(key)
  if name != "" { tied("from." + key, name) }
}
#let greeted = if d.to.greeted_as != "" { qm.ink(d, "to.greeted_as") } else { candidate }
#let signer = if d.signature.name != "" { qm.ink(d, "signature.name") } else { qm.ink(d, "from.name") }

#if d.date != none and d.respond_by != none and d.respond_by < d.date {
  qm.warn("respond_by", "This deadline falls before the date of the letter.")
}
#if d.start_date != none and d.respond_by != none and d.respond_by > d.start_date {
  qm.warn("respond_by", "This deadline falls after the first day of work.")
}
#if d.start_date != none and d.end_date != none and d.end_date < d.start_date {
  qm.warn("end_date", "The job ends before it starts.")
}
#if d.termination.value == "at_will" and (d.currency != "USD" or d.paper == "a4") {
  qm.warn("termination.value", "At-will employment is a United States rule. Choose notice, or leave this blank, for a job anywhere else.")
}
#if d.termination.value == "notice" and d.termination.notice_period == "" {
  qm.warn("termination.notice_period", "Say how much notice. Until this is filled the letter says nothing about how the job can be ended.")
}
#if d.date != none and d.start_date != none and d.start_date < d.date {
  qm.warn("start_date", "The first day of work falls before the date of the letter.")
}
#if offered and d.to.name == "" {
  qm.warn("to.name", if d.to.greeted_as == "" { "The letter greets nobody, and the" } else { "The" } + " line to sign on does not say whose signature it wants. Type the candidate's name.")
}
#if not offered and (d.pay != none or d.start_date != none or d.contingencies.len() > 0 or d.termination.value != "") {
  qm.warn("position", "The letter makes no offer until this is filled.")
}
#for row in d.other_terms.filter(row => row.name != "" and row.detail == "") {
  qm.warn(row.at("$path") + "detail", "This term says nothing yet, so the letter leaves it out.")
}

// The terms

#let hours = if d.hours_per_week > 0 [#money-kit.quantity(d.hours_per_week) #if d.hours_per_week == 1 [hour] else [hours] a week]

#let employment = (
  if d.employment_type != "" { qm.region("employment_type", employment-types.at(d.employment_type)) },
  if hours != none { qm.region("hours_per_week", hours) },
).filter(part => part != none).join[, ]

#let place-of-work = if d.work_arrangement == "" { qm.ink(d, "location") } else {
  let word = arrangements.at(d.work_arrangement)
  let said = d.location != "" and lower(qm.str(d.location)).replace("-", " ").contains(regex("\b" + lower(word) + "\b"))
  if d.location == "" { qm.region("work_arrangement", word) } else {
    qm.ink(d, "location")
    if not said [ #qm.region("work_arrangement")[(#lower(word))]]
  }
}

// How long the job lasts, in days counting both ends: `none` where nothing says.
#let days = if d.start_date != none and d.end_date != none { (d.end_date - d.start_date).days() + 1 }
#let open-ended = d.end_date == none and d.employment_type in ("", "full_time", "part_time")

#let a-year-on(day) = if day.month() == 2 and day.day() == 29 {
  datetime(year: day.year() + 1, month: 3, day: 1)
} else {
  datetime(year: day.year() + 1, month: day.month(), day: day.day())
}

#let money = money-kit.money.with(currency: d.currency, whole: true)
#let yearly = if d.pay != none and d.pay > 0 and d.pay_period != "" {
  if d.pay_period != "hour" { d.pay * periods.at(d.pay_period).in-year } else if d.hours_per_week > 0 {
    d.pay * d.hours_per_week * 52
  }
}

// What a year comes to, only where the job is known to last one.
#let year-note = if yearly != none and d.pay_period != "year" {
  let lasts = open-ended or (days != none and if d.pay_period == "month" {
    d.end_date + duration(days: 1) >= a-year-on(d.start_date)
  } else { days >= 364 })
  if lasts {
    let span = periods.at(d.pay_period).span
    qm.region("pay", if d.pay_period == "hour" [About #money(calc.round(yearly)) #span at #hours] else [#money(yearly) #span])
  }
}

// What a full pay period comes to, only where the job is long enough to hold one wherever it starts.
// Exact only between periods that divide the calendar evenly: a year is not quite 52 weeks.
#let payday-note = if d.pay_schedule != "" and d.pay != 0 {
  let schedule = schedules.at(d.pay_schedule)
  let each = if yearly != none { money-kit.round-money(yearly / schedule.in-year, currency: d.currency) }
  let holds = open-ended or (days != none and days >= 2 * schedule.days)
  let even = if d.pay_period == "week" { ("weekly", "every_two_weeks") } else if d.pay_period in ("month", "year") {
    ("twice_a_month", "monthly")
  } else { () }
  let exact = d.pay_schedule in even and each != none and calc.abs(each * schedule.in-year - yearly) < 0.0001
  qm.region("pay_schedule")[Paid #schedule.word#if each != none and each > 0 and holds and schedule.period != d.pay_period [; a full period is #if not exact [about ]#money(each) before~tax]]
}

#let pay = if d.pay == none { payday-note } else {
  block(above: 0pt, below: 0pt, if d.pay == 0 { qm.region("pay")[Unpaid] } else {
    qm.region("pay", money(d.pay, exact: true))
    if d.pay_period != "" [ #qm.region("pay_period", periods.at(d.pay_period).word)]
  })
  for note in (year-note, payday-note).filter(note => note != none) {
    block(above: kit.leading.body, below: 0pt, text(size: kit.size.note, fill: kit.muted, note))
  }
}

// Each line of a `lines` field as a paragraph of its own.
#let spaced(body) = if body != none {
  set par(spacing: kit.leading.body + item-gap)
  show linebreak: _ => parbreak()
  body
}

#let listed(items) = items.filter(item => item != none).map(item => block(
  above: kit.leading.body + item-gap,
  below: 0pt,
  par(hanging-indent: 1em, item),
)).join()

#let terms = kit.ledger(
  names: label-column,
  kit.entry([Position], kit.held(qm.ink(d, "position"), kit.geometry(d.paper).measure - label-column)),
  kit.entry([Start date], qm.ink(d, "start_date", day-pattern)),
  kit.entry([End date], qm.ink(d, "end_date", day-pattern)),
  kit.entry([Employment], employment),
  kit.entry([Reports to], qm.ink(d, "reports_to")),
  kit.entry([Location], place-of-work),
  kit.entry([Pay#if d.pay != none and d.pay > 0 [ · #qm.ink(d, "currency")]], pay),
  kit.entry([Bonus], spaced(qm.ink(d, "bonus"))),
  kit.entry([Equity], spaced(qm.ink(d, "equity"))),
  kit.entry([Benefits], listed(qm.ink(d, "benefits"))),
  if d.termination.value == "notice" { kit.entry([Notice], qm.ink(d, "termination.notice_period")) },
  ..d.other_terms.map(row => kit.entry(qm.ink(row, "name"), qm.ink(row, "detail"))),
)

// The wording

#let contingencies = qm.ink(d, "contingencies").filter(item => item != none)

#let at-will = if d.termination.value == "at_will" {
  qm.region("termination.value")[
    Your employment will be at will. You or #if employer != none { employer } else [we] may end it at any time, with or without notice and with or without a reason, as the law allows.#if d.end_date != none [ The end date above is not a promise that it will last until then.]
  ]
}

#let to-accept = [
  To accept, please sign and date the form below and return this letter to us#if d.from.email != "" [ at #qm.ink(d, "from.email")].#if d.respond_by != none [ We must have it by *#qm.ink(d, "respond_by", day-pattern)*; after that day the offer lapses.]
]

#show: kit.sheet.with(
  paper: d.paper,
  title: if offered { "Offer of employment: " + qm.str(d.position) } else { "Offer of employment" },
  author: qm.str(d.from.name),
  running: (candidate, date).filter(part => part != none).join[ ·~],
  // The space before the words is room for Word, which sets the line a little wider.
  page-label: (page, pages) => [#h(8pt)Page~#page~of~#pages],
  footer: qm.ink(d, "from.registration"),
)

#kit.opening(
  field: "from.name",
  letterhead: kit.letterhead(
    name: qm.ink(d, "from.name"),
    tagline: qm.ink(d, "from.tagline"),
    mark: (..size) => qm.image(d.from, "logo", decorative: true, ..size),
    details: (
      qm.ink(d, "from.address"),
      kit.lines(qm.ink(d, "from.phone"), qm.ink(d, "from.email"), qm.ink(d, "from.website")),
    ),
  ),
  address: kit.address(
    field: "to.address",
    notation: qm.ink(d, "notation"),
    return-address: kit.lines(qm.ink(d, "from.name"), qm.ink(d, "from.address")),
    candidate,
    qm.ink(d, "to.address"),
  ),
  aside: kit.aside(date),
)

#kit.salutation("dear", name: greeted)

#kit.subject(if offered [Offer of employment])

#kit.body(
  (
    if offered [#if employer != none [#employer is] else [We are] pleased to offer you the position of #tied("position", d.position).],
    d.at("$body", default: ""),
    if offered { block(sticky: true)[The terms are these:] },
    terms,
    if offered and contingencies.len() > 0 {
      block(breakable: false)[
        This offer depends on:
        #list(..contingencies)
      ]
    },
    if offered { at-will },
    if offered { to-accept },
  ),
  {
    qm.region("closing", kit.sign-off(
      closing: d.closing,
      name: signer,
      title: qm.ink(d, "signature.title"),
      signature: (..size) => qm.image(d.signature, "image", alt: "Signature", ..size),
    ))
    if offered {
      kit.acceptance(name: if candidate != none { candidate } else if greeted != none { greeted } else [Signature])[I accept the position of #qm.ink(d, "position")#if employer != none [ at #employer] on the terms set out in this letter.]
    }
  },
  kit.notes(kit.note(
    count => qm.region("enclosures", if count == 1 [Enclosure] else [Enclosures (#count)]),
    qm.ink(d, "enclosures"),
  )),
)
