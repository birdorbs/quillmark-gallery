#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit

#let d = qm.data

#let day-column = 0.48in
#let hours-column = 0.75in
#let blank-rows = 10
#let blank-row = 0.3in

#let week = ("mon", "tue", "wed", "thu", "fri", "sat", "sun")
#let names = (mon: "Mon", tue: "Tue", wed: "Wed", thu: "Thu", fri: "Fri", sat: "Sat", sun: "Sun")

#let start = d.week_starting
#let days = if start == none { week } else { week.slice(start.weekday() - 1) + week.slice(0, start.weekday() - 1) }
#let day(i) = if start != none { start + duration(days: i) }

#let hours(row) = days.map(key => row.at(key)).filter(value => value != none).sum(default: 0)
#let worked(key) = d.jobs.map(row => row.at(key)).filter(value => value != none).sum(default: 0)
#let total = d.jobs.map(hours).sum(default: 0)

#let currency = if d.currency != "" { d.currency } else { "USD" }
#let money = kit.money.with(currency: currency)

// With no hours typed the page is a form to fill in by hand: its labels stand over rules.
#let by-hand = d.jobs.len() == 0
#let rule = block(height: 2.5 * kit.unit, width: 100%, stroke: (bottom: kit.rule.signature))
#let divider(width) = place(top + left, dx: -width, dy: -1.25 * kit.unit, line(length: blank-row + 2.5 * kit.unit, angle: 90deg, stroke: kit.rule.light))
#let answer(name, body) = {
  let printed = kit.fact(name, body)
  if by-hand and (body == none or body == []) { kit.fact(name, rule) } else { printed }
}

#for key in days {
  if worked(key) > 24 { qm.warn("jobs", names.at(key) + " adds up to more than 24 hours.") }
}

#let sender = qm.str(d.from.name)

#show: kit.sheet.with(
  paper: d.paper,
  title: if d.number != "" { "Timesheet " + qm.str(d.number) } else { "Timesheet" },
  author: sender,
  sender: qm.ink(d, "from.name"),
  running-title: if d.number != "" [Timesheet #qm.ink(d, "number")] else [Timesheet],
)

#kit.band({
  kit.masthead(
    "Timesheet",
    number: qm.ink(d, "number"),
    name: qm.ink(d, "from.name"),
    initials: kit.initials(sender),
    mark: qm.image.with(d.from, "logo", decorative: true),
    details: qm.ink(d, "from.address"),
  )
  kit.facts(
    columns: (kit.tracks.party, kit.tracks.party, kit.tracks.fact),
    answer("Worked by", if d.worker.name != "" or d.worker.title != "" { kit.party(d.worker, keys: ("title",)) }),
    answer("Client", if d.bill_to.name != "" { kit.party(d.bill_to) }),
    kit.stacked(
      answer("Week of", qm.ink(d, "week_starting", kit.dates.short)),
      kit.fact[Reference][#qm.ink(d, "reference")],
    ),
    figure: if not by-hand { kit.headline("Hours", qm.region("jobs", kit.quantity(total))) },
  )
})

#let heading(i) = {
  let key = days.at(i)
  if start == none { names.at(key) } else [#names.at(key) #block(above: kit.unit / 2, str(day(i).day()))]
}

#kit.items-table(
  if by-hand { range(blank-rows).map(i => ("$path": "")) } else { d.jobs },
  if by-hand { kit.column("Job", width: 1fr, (row, i) => v(blank-row)) } else { kit.description-column(heading: "Job") },
  ..days.enumerate().map(((i, key)) => kit.column(heading(i), width: day-column, align: right, (row, j) => if by-hand { divider(day-column) } else {
    kit.claim(row, key, kit.quantity(row.at(key)))
  })),
  kit.column("Hours", width: hours-column, align: right, (row, i) => if by-hand { divider(hours-column) } else {
    text(weight: "medium", kit.claim(row, "description", kit.quantity(hours(row))))
  }),
  summary: ([Total], ..days.map(key => if worked(key) > 0 { kit.quantity(worked(key)) }), if not by-hand { kit.quantity(total) }),
  closing: kit.closing(
    note: d.at("$body", default: ""),
    totals: if d.rate != none and not by-hand {
      kit.totals(
        kit.total-row([#qm.region("jobs", kit.quantity(total)) hours at #qm.region("rate", money(d.rate, exact: true))], none),
        kit.total-row(kind: "total", [Total · #qm.region("currency", currency)], qm.region("rate", money(total * d.rate))),
      )
    },
  ),
  foot: kit.foot(
    kit.signature("Worked by", name: qm.ink(d, "worker.name"), title: qm.ink(d, "worker.title"), open: true),
    kit.signature("Approved by", name: qm.ink(d, "approval.name"), title: qm.ink(d, "approval.title"), open: true),
  ),
)
