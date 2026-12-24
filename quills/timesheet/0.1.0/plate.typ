#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit

#let d = qm.data

#let day-column = 0.54in
#let hours-column = 0.75in
#let blank-rows = 10
#let blank-row = 0.42in
#let least-row = 0.25in
#let note-lines = 3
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

// With no hours typed the page is a form to fill in by hand: its labels stand over rules, and
// the jobs named so far stand in the first rows of the grid.
#let by-hand = d.jobs.all(row => hours(row) == none)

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
// A typed answer on the form is let down to the height of its neighbors' rules.
#let answer(name, body) = {
  let printed = kit.fact(name, body)
  if not by-hand { printed } else if printed == none { kit.fact(name, rule) } else { kit.fact(name, pad(top: kit.unit, body)) }
}
#let worker = if by-hand and d.worker.name == "" and d.worker.title != "" {
  kit.fact("Worked by", {
    rule
    v(kit.unit)
    qm.ink(d, "worker.title")
  })
} else { answer("Worked by", kit.party(d.worker, keys: ("title",))) }
#let client = answer("Client", kit.party(d.bill_to))
#let week-of = answer("Week of", qm.ink(d, "week_starting", kit.dates.short))
#let reference = answer("Reference", qm.region("reference", qm.ink(d, "reference")))

#kit.band({
  kit.masthead(
    "Timesheet",
    number: qm.ink(d, "number"),
    name: qm.ink(d, "from.name"),
    initials: kit.initials(sender),
    mark: qm.image.with(d.from, "logo", decorative: true),
    details: qm.ink(d, "from.address"),
  )
  if by-hand {
    // Each answer has half the line to be written on, the right half over the approver's.
    kit.facts(columns: (1fr, kit.aside), worker, client)
    kit.facts(columns: (1fr, kit.aside), week-of, reference)
  } else {
    kit.facts(
      columns: (kit.tracks.party, kit.tracks.party, kit.tracks.fact),
      worker,
      client,
      kit.stacked(week-of, reference),
      figure: kit.headline("Hours", qm.region("jobs", kit.quantity(total))),
    )
  }
})

#let day-heading(i) = {
  let name = names.at(days.at(i))
  if start == none { name } else [#name #block(above: kit.unit / 2, str((start + duration(days: i)).day()))]
}

#let small = text.with(size: kit.size.small, fill: kit.palette.muted)
// A line to sign. A title typed without a name follows the caption.
#let signed(name, key) = {
  let named = d.at(key).name != ""
  let title = if d.at(key).title != "" { qm.ink(d, key + ".title") }
  kit.signature(
    name,
    name: if named { qm.ink(d, key + ".name") },
    title: if named { title },
    open: true,
    labels: (name: [Name and signature#if title != none [ · #title]]),
  )
}
#let signatures = kit.foot(
  // On the form the band has the line for the worker's name and title.
  if by-hand and d.worker.name == "" { kit.signature("Worked by", open: true, labels: (name: "Signature")) } else {
    signed("Worked by", "worker")
  },
  if by-hand and d.approval.name == "" {
    kit.signature("Approved by", name: {
      set text(weight: "regular")
      small[Signature]
      block(above: 0pt, below: kit.unit, height: 4 * kit.unit, width: 100%, stroke: (bottom: kit.rule.signature))
      small[Printed name#if d.approval.title != "" [ · #qm.ink(d, "approval.title")]]
    })
  } else { signed("Approved by", "approval") },
)
#let note = d.at("$body", default: "")

#if by-hand {
  let heading(body) = table.cell(inset: (x: 0pt, top: 0pt, bottom: 1.5 * kit.unit), kit.caps(body))
  // The rows share what the page has left, so a long address shortens them and adds no page.
  let lines = calc.max(blank-rows, d.jobs.len())
  block(height: 1fr, above: 0pt, below: 3 * kit.unit, layout(room => {
    let row = calc.min(blank-row, (room.height - 5 * kit.unit) / (lines + 1))
    if row < least-row { qm.warn("$body", "The rows are too low to write in. Shorten this note or the addresses, or name fewer jobs.") }
    // A job's name in the largest type that keeps it inside its row.
    let width = room.width - 7 * day-column - hours-column - kit.unit
    let job(i) = if i < d.jobs.len() {
      let set-in(size) = block(width: width, {
        set text(size: size, weight: "medium")
        set par(leading: 0.4em)
        qm.ink(d.jobs.at(i), "description")
      })
      let size = (kit.size.body, kit.size.small, kit.size.label).find(size => measure(set-in(size)).height < row - kit.unit / 2)
      set-in(if size == none { kit.size.label } else { size })
    }
    table(
      columns: (1fr,) + (day-column,) * 7 + (hours-column,),
      rows: (auto,) + (row,) * (lines + 1),
      align: (x, y) => (if x == 0 { left } else { center }) + (if y == 0 { top } else { horizon }),
      inset: 0pt,
      stroke: (x, y) => (
        left: if x > 0 and y > 0 { blank-line },
        bottom: if y in (0, lines) { kit.rule.strong } else { blank-line },
      ),
      table.header(heading("Job"), ..range(7).map(i => heading(day-heading(i))), heading("Hours")),
      ..range(lines).map(i => (job(i),) + ([],) * 8).flatten(),
      text(weight: "semibold")[Total], ..([],) * 8,
    )
  }))
  block(above: 0pt, below: 4 * kit.unit, kit.fact("Notes", if note != "" { note } else {
    for _ in range(note-lines) {
      block(above: 0pt, below: 0pt, height: 3 * kit.unit, width: 100%, stroke: (bottom: blank-line))
    }
  }))
  signatures
  // Room for Word, which sets a line a little taller, so the signatures stay on the page.
  v(2 * kit.unit)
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
