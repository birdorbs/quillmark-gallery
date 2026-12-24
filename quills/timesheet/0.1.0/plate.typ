#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit

#let d = qm.data

#let day-column = 0.54in
#let hours-column = 0.75in
#let blank-rows = 10
#let spare-rows = 2
#let blank-row = 0.42in
#let least-row = 0.25in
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
// `apart` says the signatures stand on a page away from the band.
#let signatures(apart: false) = kit.foot(
  ruled: not by-hand,
  // On the form the band has the line for the worker's name and title.
  if by-hand and d.worker.name == "" { kit.signature("Worked by", open: true, labels: (name: if apart { "Name and signature" } else { "Signature" })) } else {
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
  // What follows the grid. A typed note keeps lines to write on under it, where there is room.
  let after(ruled, apart: false) = {
    let written = if note != "" { note }
    let blanks = for _ in range(ruled) {
      block(above: 0pt, below: 0pt, height: 3 * kit.unit, width: 100%, stroke: (bottom: blank-line))
    }
    if written != none or ruled > 0 { block(above: 0pt, below: 4 * kit.unit, kit.fact("Notes", { written; blanks })) }
    signatures(apart: apart)
    // Room for Word, which sets a line a little taller, so the signatures stay on the page.
    v(2 * kit.unit)
  }
  // A named job, its detail after it, in type of one size.
  let named(row, size) = {
    set text(size: size)
    set par(leading: 0.4em)
    text(weight: "medium", qm.ink(row, "description"))
    if row.detail != "" { text(fill: kit.palette.muted)[#if row.description != "" [ ·~]#qm.ink(row, "detail")] }
  }
  let heading(body) = table.cell(inset: (x: 0pt, top: 0pt, bottom: 1.5 * kit.unit), kit.caps(body))
  let headings = table.header(heading("Job"), ..range(7).map(i => heading(day-heading(i))), heading("Hours"))
  // The rows from one line to another, each of its own height, with the total under the last where
  // `total` gives that row's height.
  let grid-of(heights, from, job, headed: true, total: none) = {
    let first = if headed { 1 } else { 0 }
    let last = first + heights.len() - 1
    table(
      columns: (1fr,) + (day-column,) * 7 + (hours-column,),
      rows: if headed { (auto,) } + heights + if total != none { (total,) },
      align: (x, y) => (if x == 0 { left } else { center }) + (if y < first { top } else { horizon }),
      inset: 0pt,
      stroke: (x, y) => (
        left: if x > 0 and y >= first { blank-line },
        bottom: if y < first or (total != none and y == last) { kit.rule.strong } else { blank-line },
      ),
      ..if headed { (headings,) },
      ..range(heights.len()).map(i => (job(from + i),) + ([],) * 8).flatten(),
      ..if total != none { (text(weight: "semibold")[Total], ..([],) * 8) },
    )
  }
  // The height that lets rows of the heights in `needs` fill `room`: a row that needs more keeps
  // what it needs, and the others share the rest. `none` where they do not fit.
  let level(needs, room) = {
    let (rest, count) = (room, needs.len())
    for need in needs.sorted().rev() {
      if need <= rest / count { return calc.min(blank-row, rest / count) }
      rest -= need
      count -= 1
    }
  }
  let raised(needs, row) = needs.map(need => if row == none { need } else { calc.max(need, row) })

  context {
    let width = page.width - (page.margin.left + page.margin.right).length
    let job-width = width - 7 * day-column - hours-column - kit.unit
    let left = page.height - page.margin.bottom.length - here().position().y
    let job-in(size) = i => if i < d.jobs.len() { block(width: job-width, named(d.jobs.at(i), size)) }
    let needs(lines, size) = range(lines).map(i => {
      if i < d.jobs.len() { calc.max(least-row, measure(job-in(size)(i)).height + kit.unit) } else { least-row }
    })
    let lines-with(spare) = calc.max(blank-rows, d.jobs.len() + spare)

    // On one page the lines for notes give way first, then the type, then the rows left empty.
    let plans = range(spare-rows + 1).rev().map(spare => (kit.size.body, kit.size.small).map(size => {
      (if note != "" { (2, 1, 0) } else { (3, 2, 1, 0) }).map(ruled => (needs: needs(lines-with(spare), size) + (least-row,), size: size, ruled: ruled))
    })).flatten()
    let plan = plans.find(plan => level(plan.needs, left - measure(width: width, after(plan.ruled)).height - 11 * kit.unit) != none)
    if plan != none {
      block(height: 1fr, above: 0pt, below: 3 * kit.unit, layout(room => {
        let heights = raised(plan.needs, level(plan.needs, room.height - 5 * kit.unit))
        grid-of(heights.slice(0, -1), 0, job-in(plan.size), total: heights.last())
      }))
      after(plan.ruled)
    } else {
      // Too much for one page: the last rows and the total go over with the signatures, so whoever
      // signs sees hours above the line.
      let job = job-in(kit.size.small)
      let needs = needs(lines-with(spare-rows), kit.size.small)
      let over = needs.len() - 2 - spare-rows
      let row = level(needs.slice(0, over), left - 6 * kit.unit)
      let heights = raised(needs, row)
      block(above: 0pt, below: 0pt, grid-of(heights.slice(0, over), 0, i => {
        job(i)
        if i == over - 1 [#metadata(none) <timesheet-over>]
      }))
      block(above: 0pt, below: 0pt, width: 100%, breakable: false, {
        context {
          let follows = query(selector(<timesheet-over>).before(here())).last().location().page() == here().page()
          grid-of(heights.slice(over), over, job, headed: not follows, total: if row == none { least-row } else { row })
        }
        v(4 * kit.unit)
        after(if note != "" { 2 } else { 3 }, apart: true)
      })
    }
  }
} else {
  // One width for all seven days, enough for 11.75. A longer number widens its own day alone.
  let widest = calc.min(5, calc.max(..(d.jobs.map(row => days.map(key => row.at(key))).flatten() + days.map(worked)).map(value => {
    if value == none { 0 } else { kit.quantity(value).len() }
  })))
  let day-width = calc.max(day-column, widest * 0.57 * kit.size.body + 3 * kit.unit)
  kit.items-table(
    d.jobs,
    kit.description-column(heading: "Job"),
    ..days.enumerate().map(((i, key)) => kit.column(day-heading(i), width: day-width, align: right, figure: (row, j) => row.at(key), (row, j) => {
      kit.claim(row, key, kit.quantity(row.at(key)))
    })),
    kit.column("Hours", width: hours-column, align: right, figure: (row, i) => hours(row), (row, i) => {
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
    foot: signatures(),
  )
}
