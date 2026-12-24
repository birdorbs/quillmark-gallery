#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/letter-kit:0.1.0" as kit
#import "@local/money-kit:0.1.0" as money-kit

#let label-column = 90pt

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
#let schedules = (
  weekly: (word: "every week", in-year: 52, period: "week"),
  every_two_weeks: (word: "every two weeks", in-year: 26, period: none),
  twice_a_month: (word: "twice a month", in-year: 24, period: none),
  monthly: (word: "every month", in-year: 12, period: "month"),
)

#let d = qm.data
#let offered = d.position != ""
#let date-pattern = kit.date-pattern(d.paper)
#let day-pattern = "[weekday]" + if d.paper == "a4" { " " } else { ", " } + date-pattern
#let date = qm.ink(d, "date", date-pattern)
#let candidate = qm.ink(d, "to.name")
// Boxed, so that a short name such as Calder & Wynn does not break across lines.
#let employer = if d.from.name != "" { box(qm.ink(d, "from.name")) }
#let greeted = if d.to.greeted_as != "" { qm.ink(d, "to.greeted_as") } else { candidate }
#let signer = if d.signature.name != "" { qm.ink(d, "signature.name") } else { qm.ink(d, "from.name") }

#if d.date != none and d.respond_by != none and d.respond_by < d.date {
  qm.warn("respond_by", "This deadline falls before the date of the letter.")
}
#if d.start_date != none and d.end_date != none and d.end_date < d.start_date {
  qm.warn("end_date", "The job ends before it starts.")
}
#if d.termination.value == "at_will" and (d.currency != "USD" or d.paper == "a4") {
  qm.warn("termination.value", "At-will employment is a United States rule. Choose notice, or leave this blank, for a job anywhere else.")
}

// The terms

#let employment = (
  if d.employment_type != "" { qm.region("employment_type", employment-types.at(d.employment_type)) },
  if d.hours_per_week > 0 {
    qm.region("hours_per_week")[#money-kit.quantity(d.hours_per_week) #if d.hours_per_week == 1 [hour] else [hours] a week]
  },
).filter(part => part != none).join[, ]

#let place-of-work = if d.work_arrangement == "" { qm.ink(d, "location") } else {
  let word = arrangements.at(d.work_arrangement)
  if d.location != "" [#qm.ink(d, "location") #qm.region("work_arrangement")[(#lower(word))]] else { qm.region("work_arrangement", word) }
}

#let money = money-kit.money.with(currency: d.currency, whole: true)
#let yearly = if d.pay != none and d.pay > 0 and d.pay_period != "" {
  if d.pay_period != "hour" { d.pay * periods.at(d.pay_period).in-year } else if d.hours_per_week > 0 {
    d.pay * d.hours_per_week * 52
  }
}

// What a year comes to, where the figure is for a shorter time and the job lasts a year.
#let brief = d.start_date != none and d.end_date != none and (d.end_date - d.start_date).days() < 364
#let year-note = if yearly != none and d.pay_period != "year" and not brief {
  let estimate = d.pay_period == "hour"
  qm.region("pay")[#if estimate [About ]#money(yearly) #periods.at(d.pay_period).span#if estimate [ at #money-kit.quantity(d.hours_per_week) hours a week]]
}

// What a payday comes to: "about" where the hours can vary or the year does not divide to the cent.
#let payday-note = if d.pay_schedule != "" and d.pay != 0 {
  let schedule = schedules.at(d.pay_schedule)
  let each = if yearly != none { money-kit.round-money(yearly / schedule.in-year, currency: d.currency) }
  let exact = each != none and d.pay_period != "hour" and calc.abs(each * schedule.in-year - yearly) < 0.0001
  qm.region("pay_schedule", if each == none or schedule.period == d.pay_period [Paid #schedule.word] else [
    #if not exact [About ]#money(each) before tax, paid #schedule.word
  ])
}

#let pay = if d.pay != none {
  block(above: 0pt, below: 0pt, if d.pay == 0 { qm.region("pay")[Unpaid] } else {
    qm.region("pay", money(d.pay))
    if d.pay_period != "" [ #qm.region("pay_period", periods.at(d.pay_period).word)]
  })
  for note in (year-note, payday-note).filter(note => note != none) {
    block(above: kit.leading.body, below: 0pt, text(size: kit.size.note, fill: kit.muted, note))
  }
}

#let listed(items) = items.filter(item => item != none).map(item => block(
  above: kit.leading.body,
  below: 0pt,
  par(hanging-indent: 1em, item),
)).join()

#let terms = kit.ledger(
  names: label-column,
  kit.entry([Position], qm.ink(d, "position")),
  kit.entry([Start date], qm.ink(d, "start_date", day-pattern)),
  kit.entry([End date], qm.ink(d, "end_date", day-pattern)),
  kit.entry([Employment], employment),
  kit.entry([Reports to], qm.ink(d, "reports_to")),
  kit.entry([Location], place-of-work),
  kit.entry([Pay#if d.pay != 0 [ · #qm.ink(d, "currency")]], pay),
  kit.entry([Bonus], qm.ink(d, "bonus")),
  kit.entry([Equity], qm.ink(d, "equity")),
  kit.entry([Benefits], listed(qm.ink(d, "benefits"))),
  if d.termination.value == "notice" { kit.entry([Notice], qm.ink(d, "termination.notice_period")) },
)

// The wording

#let contingencies = qm.ink(d, "contingencies").filter(item => item != none)

#let at-will = if d.termination.value == "at_will" {
  qm.region("termination.value")[
    Your employment will be at will: you or #if employer != none { employer } else [we] may end it at any time#if d.end_date != none [, before the end date above as well as on it], with or without notice, for any reason the law allows.
  ]
}

#let to-accept = [
  To accept, please sign and date the form below and return this letter to us#if d.respond_by != none [ by *#qm.ink(d, "respond_by", day-pattern)*. The offer lapses after that day].
]

#show: kit.sheet.with(
  paper: d.paper,
  title: if offered { "Offer of employment: " + qm.str(d.position) } else { "Offer of employment" },
  author: qm.str(d.from.name),
  running: (candidate, date).filter(part => part != none).join[#h(0.5em)·#h(0.5em)],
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
    if offered [We are pleased to offer you the position of #qm.ink(d, "position")#if employer != none [ at #employer].],
    d.at("$body", default: ""),
    if offered { block(sticky: true)[The terms are these:] },
    terms,
    if contingencies.len() > 0 {
      block(breakable: false)[
        This offer depends on:
        #list(..contingencies)
      ]
    },
    at-will,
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
      kit.acceptance(name: candidate)[I accept the position of #qm.ink(d, "position")#if employer != none [ at #employer] on the terms set out in this letter.]
    }
  },
  kit.notes(kit.note(
    count => qm.region("enclosures", if count == 1 [Enclosure] else [Enclosures (#count)]),
    qm.ink(d, "enclosures"),
  )),
)
