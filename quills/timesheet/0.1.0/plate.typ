#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit

#let d = qm.data

#let day-column = 0.54in
#let hours-column = 0.75in
#let blank-rows = 10
#let blank-row = 0.42in
#let blank-line = 0.5pt + kit.palette.muted

#let week = ("mon", "tue", "wed", "thu", "fri", "sat", "sun")
#let names = (mon: "Mon", tue: "Tue", wed: "Wed", thu: "Thu", fri: "Fri", sat: "Sat", sun: "Sun")

#let start = d.week_starting
#let days = if start == none { week } else { week.slice(start.weekday() - 1) + week.slice(0, start.weekday() - 1) }

#let sum(hours) = {
  let typed = hours.filter(value => value != none)
  if typed.len() > 0 { calc.round(typed.sum(), digits: 6) }
}
#let hours(row) = sum(days.map(key => row.at(key)))
#let worked(key) = sum(d.jobs.map(row => row.at(key)))
#let total = {
  let all = sum(d.jobs.map(hours))
  if all == none { 0 } else { all }
}

#let currency = if d.currency != "" { d.currency } else { "USD" }
#let money = kit.money.with(currency: currency)

// With no hours typed the page is a form to fill in by hand: its labels stand over rules.
#let by-hand = d.jobs.len() == 0

#for key in days {
  let day = worked(key)
  if day != none and day > 24 { qm.warn("jobs", names.at(key) + " adds up to more than 24 hours.") }
}
#if not by-hand and start == none {
  qm.warn("week_starting", "Type the first day of the week, so the page says which week these hours are.")
}

#let sender = qm.str(d.from.name)
#let whose = {
  let parts = (
    if d.worker.name != "" { qm.ink(d, "worker.name") },
    if start != none [#if d.worker.name != "" [week] else [Week] of #qm.ink(d, "week_starting", kit.dates.short)],
  ).filter(part => part != none)
  if d.number != "" [Timesheet #qm.ink(d, "number")] else if parts.len() > 0 { parts.join[, ] } else [Timesheet]
}

#show: kit.sheet.with(
  paper: d.paper,
  title: if d.number != "" { "Timesheet " + qm.str(d.number) } else { "Timesheet" },
  author: sender,
  sender: qm.ink(d, "from.name"),
  running-title: whose,
)

#let rule = block(above: 0pt, below: 0pt, height: 2.5 * kit.unit, width: 100%, stroke: (bottom: kit.rule.signature))
#let answer(name, body) = {
  let printed = kit.fact(name, body)
  if by-hand and printed == none { kit.fact(name, rule) } else { printed }
}
#let worker = if by-hand and d.worker.name == "" and d.worker.title != "" {
  rule
  v(kit.unit)
  qm.ink(d, "worker.title")
} else { kit.party(d.worker, keys: ("title",)) }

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
    answer("Worked by", worker),
    answer("Client", kit.party(d.bill_to)),
    kit.stacked(
      answer("Week of", qm.ink(d, "week_starting", kit.dates.short)),
      answer("Reference", qm.region("reference", qm.ink(d, "reference"))),
    ),
    figure: if not by-hand { kit.headline("Hours", qm.region("jobs", kit.quantity(total))) },
  )
})

#let day-heading(i) = {
  let name = names.at(days.at(i))
  if start == none { name } else [#name #block(above: kit.unit / 2, str((start + duration(days: i)).day()))]
}

#let signatures = kit.foot(
  kit.signature(
    "Worked by",
    name: qm.ink(d, "worker.name"),
    title: if d.worker.name != "" { qm.ink(d, "worker.title") },
    open: true,
    labels: (name: "Name and signature"),
  ),
  kit.signature(
    "Approved by",
    name: qm.ink(d, "approval.name"),
    title: if d.approval.name != "" { qm.ink(d, "approval.title") },
    open: true,
    labels: (name: "Name and signature"),
  ),
)
#let note = d.at("$body", default: "")

#if by-hand {
  let heading(body) = table.cell(inset: (x: 0pt, top: 0pt, bottom: 1.5 * kit.unit), kit.caps(body))
  // The rows share what the page has left, so a long address shortens them and adds no page.
  block(height: 1fr, above: 0pt, below: 3 * kit.unit, layout(room => {
    let row = calc.min(blank-row, (room.height - 5 * kit.unit) / (blank-rows + 1))
    table(
      columns: (1fr,) + (day-column,) * 7 + (hours-column,),
      rows: (auto,) + (row,) * (blank-rows + 1),
      align: (x, y) => if x == 0 { left + horizon } else { center + horizon },
      inset: 0pt,
      stroke: (x, y) => (
        left: if x > 0 and y > 0 { blank-line },
        bottom: if y in (0, blank-rows) { kit.rule.strong } else { blank-line },
      ),
      table.header(heading("Job"), ..range(7).map(i => heading(day-heading(i))), heading("Hours")),
      ..range(blank-rows).map(_ => ([],) * 9).flatten(),
      text(weight: "semibold")[Total], ..([],) * 8,
    )
  }))
  if note != "" { block(above: 0pt, below: 3 * kit.unit, kit.fact("Notes", note)) }
  signatures
} else {
  // One width for all seven days, enough for 11.75. A longer number widens its own day alone.
  let widest = calc.min(5, calc.max(..(d.jobs.map(row => days.map(key => row.at(key))).flatten() + days.map(worked)).map(value => {
    if value == none { 0 } else { kit.quantity(value).len() }
  })))
  let day-width = calc.max(day-column, widest * 0.57 * kit.size.body + 3 * kit.unit)
  kit.items-table(
    d.jobs,
    kit.description-column(heading: "Job"),
    ..days.enumerate().map(((i, key)) => kit.column(day-heading(i), width: day-width, align: right, (row, j) => {
      kit.claim(row, key, kit.quantity(row.at(key)))
    })),
    kit.column("Hours", width: hours-column, align: right, (row, i) => {
      text(weight: "medium", kit.claim(row, "description", kit.quantity(hours(row))))
    }),
    summary: ([Total], ..days.map(key => kit.quantity(worked(key))), kit.quantity(total)),
    closing: kit.closing(
      note: note,
      totals: if d.rate != none {
        kit.totals(
          kit.total-row([#qm.region("jobs", kit.quantity(total)) hours at #qm.region("rate", money(d.rate, exact: true))], none),
          kit.total-row(kind: "total", [Total · #qm.region("currency", currency)], qm.region("rate", money(total * d.rate))),
        )
      },
    ),
    foot: signatures,
  )
}
