#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit

#let d = qm.data

#let margin = (left: 0.75in, right: 0.75in, top: 0.7in, bottom: 0.7in)
#let day-column = 0.72in
#let hours-column = 0.8in
#let row-height = 0.42in
#let tallest-row = 0.5in
#let least-row = 0.27in
#let blank-rows = 8
#let spare-rows = 2
#let grid-line = 0.5pt + kit.palette.muted
#let weekend = kit.palette.plain-band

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
  flipped: true,
  margin: margin,
  title: if d.number != "" { "Timesheet " + qm.str(d.number) } else { "Timesheet" },
  author: sender,
  sender: qm.ink(d, "from.name"),
  running-title: whose,
)

#let small = text.with(size: kit.size.small, fill: kit.palette.muted)

// The head: what the page is, whose business it belongs to, and one line that says who, when and for whom.

#let business = context {
  let tall = 4 * kit.unit
  let mark = qm.image(d.from, "logo", decorative: true, height: tall)
  let wordmark = mark != none and measure(mark).width > 2 * tall
  let named = if d.from.name != "" and not wordmark { text(weight: "semibold", qm.ink(d, "from.name")) }
  let parts = (mark, named).filter(part => part != none)
  if parts.len() > 0 { grid(columns: parts.len(), column-gutter: 1.25 * kit.unit, align: horizon, ..parts) }
}
#block(above: 0pt, below: 3 * kit.unit, width: 100%, grid(
  columns: (1fr, auto),
  column-gutter: 4 * kit.unit,
  align: (left + horizon, right + horizon),
  {
    show heading: set text(size: kit.size.title, weight: "semibold")
    show heading: set block(above: 0pt, below: 0pt)
    grid(
      columns: 2,
      column-gutter: 2 * kit.unit,
      align: bottom,
      heading(level: 1)[Timesheet],
      if d.number != "" { small(qm.ink(d, "number")) },
    )
  },
  business,
))

// The seven days, the month and the year named once where the week keeps to one.
#let week-shown = if start != none {
  let end = start + duration(days: 6)
  let opening = if start.year() != end.year() { kit.dates.short } else { kit.dates.ledger }
  let closing = if start.month() == end.month() { "[day padding:none], [year]" } else { kit.dates.short }
  [#qm.ink(d, "week_starting", opening) – #end.display(closing)]
}
#let rule = block(above: 0pt, below: 0pt, height: 2.5 * kit.unit, width: 100%, stroke: (bottom: kit.rule.signature))
// A typed answer on the form is let down to the height of its neighbors' rules.
#let answer(name, body) = {
  let printed = kit.fact(name, body)
  if not by-hand { printed } else if printed == none { kit.fact(name, rule) } else { kit.fact(name, pad(top: kit.unit, body)) }
}
#let person = {
  let name = if d.worker.name != "" { strong(qm.ink(d, "worker.name")) }
  let title = if d.worker.title != "" { text(fill: kit.palette.muted, qm.ink(d, "worker.title")) }
  if name != none and title != none [#name, #title] else { name }
}
#let worker = if by-hand and d.worker.name == "" and d.worker.title != "" {
  kit.fact("Worked by", { rule; v(kit.unit); small(qm.ink(d, "worker.title")) })
} else { answer("Worked by", person) }
#block(above: 0pt, below: 3 * kit.unit, width: 100%, kit.facts(
  columns: (1.35fr, 1fr, 1.35fr, 1fr),
  worker,
  answer("Week", week-shown),
  answer("Client", if d.bill_to.name != "" { qm.ink(d, "bill_to.name") }),
  answer("Reference", if d.reference != "" { qm.ink(d, "reference") }),
))

// The hours all print to as many decimal places as the longest of them has, at least one.

#let typed = d.jobs.map(row => days.map(key => row.at(key))).flatten()
#let figures = (typed + days.map(worked) + d.jobs.map(hours) + (total,)).filter(value => value != none)
#let places(value) = { let parts = kit.quantity(value).replace(",", "").split("."); if parts.len() > 1 { parts.last().len() } else { 0 } }
#let most = calc.max(1, ..figures.map(places))
#let shown(value) = if value != none {
  let printed = kit.quantity(value)
  printed + (if places(value) == 0 { "." }) + "0" * (most - places(value))
}

#let day-heading(i) = {
  let name = names.at(days.at(i))
  if start == none { name } else [#name #block(above: kit.unit / 2, text(weight: "regular", fill: kit.palette.muted, str((start + duration(days: i)).day())))]
}

// What follows the grid: the note beside the price, then the two lines to sign.

// A line to sign. A title typed without a name follows the caption.
#let signed(name, key, caption: "Name and signature") = {
  let named = d.at(key).name != ""
  let title = if d.at(key).title != "" { qm.ink(d, key + ".title") }
  kit.signature(
    name,
    name: if named { qm.ink(d, key + ".name") },
    title: if named { title },
    open: true,
    labels: (name: [#caption#if title != none [ · #title]]),
  )
}
#let note = d.at("$body", default: "")
#let price = if d.rate != none and not by-hand {
  text(fill: kit.palette.muted)[
    #qm.region("jobs", kit.quantity(total)) hours at #qm.region("rate", money(d.rate, exact: true)):
    #qm.region("rate", money(total * d.rate)) #qm.region("currency", currency)
  ]
}
#let after(ruled) = {
  let blanks = for _ in range(ruled) {
    block(above: 0pt, below: 0pt, height: 3 * kit.unit, width: 100%, stroke: (bottom: grid-line))
  }
  let written = if note != "" or ruled > 0 { kit.fact("Notes", { note; blanks }) }
  if written != none or price != none {
    block(above: 0pt, below: 3 * kit.unit, width: 100%, grid(
      columns: if price == none { (1fr,) } else { (1fr, auto) },
      column-gutter: 4 * kit.unit,
      written, ..if price != none { (price,) },
    ))
  }
  grid(
    columns: (1fr, 1fr),
    column-gutter: 6 * kit.unit,
    signed("Worked by", "worker"),
    signed("Approved by", "approval"),
  )
  // Room for Word, which sets a line a little taller, so the signatures stay on the page.
  if by-hand { v(kit.unit) }
}

// The grid

// A job, with its detail under it, or after it in a form that has to save room.
#let named(row, tight: false) = kit.breaking({
  set text(size: kit.size.small) if tight
  set par(leading: 0.4em)
  text(weight: "medium", qm.ink(row, "description"))
  if row.detail != "" {
    if tight { text(fill: kit.palette.muted)[ ·~#qm.ink(row, "detail")] } else {
      linebreak()
      small(qm.ink(row, "detail"))
    }
  }
})

#context {
  let (width, height) = (calc.max(page.width, page.height), calc.min(page.width, page.height))
  let line = width - margin.left - margin.right
  let figure(value) = text(number-width: "tabular", shown(value))
  let widest = calc.max(0pt, ..figures.map(value => measure(figure(value)).width))
  // The figures stand in the middle of their cells, on one right edge.
  let edge = calc.max(0.6 * kit.unit, (day-column - calc.min(widest, 0.36in)) / 2)
  let day-width = calc.max(day-column, widest + 2 * edge)
  let hours-width = calc.max(hours-column, widest + 2 * edge)
  let job-width = line - 7 * day-width - hours-width
  let job-in(tight) = i => if i < d.jobs.len() { block(width: job-width - 2 * kit.unit, named(d.jobs.at(i), tight: tight)) }
  let needs(lines, tight, least) = range(lines).map(i => {
    if i < d.jobs.len() { calc.max(least, measure(job-in(tight)(i)).height + 1.75 * kit.unit) } else { least }
  })
  let cell(value, field, weight: "regular") = if value != none {
    align(right + horizon, pad(right: edge, text(weight: weight, qm.region(field, figure(value)))))
  }
  let heading-cell(body) = text(size: kit.size.small, weight: "semibold", body)
  let headings = table.header(
    align(left + bottom, pad(x: kit.unit, heading-cell[Job])),
    ..range(7).map(i => heading-cell(day-heading(i))),
    heading-cell[Total],
  )
  // The rows from one job on, each of its own height, with the week's totals under the last where
  // `total-row` gives that row's height.
  let grid-of(heights, from, job, headed: true, total-row: none) = {
    let first = if headed { 1 } else { 0 }
    let last = first + heights.len() - 1
    let closing(y) = total-row != none and y == last + 1
    table(
      columns: (1fr,) + (day-width,) * 7 + (hours-width,),
      rows: if headed { (auto,) } + heights + if total-row != none { (total-row,) },
      align: (x, y) => (if x == 0 { left } else { center }) + horizon,
      inset: (x, y) => if y < first { (x: 0pt, y: 0.9 * kit.unit) } else { 0pt },
      fill: (x, y) => if x in range(1, 8) and days.at(x - 1) in ("sat", "sun") { weekend },
      stroke: (x, y) => (
        left: grid-line,
        right: grid-line,
        top: if y == 0 and headed { grid-line },
        bottom: if y < first or (total-row != none and y == last) { kit.rule.strong } else { grid-line },
      ),
      ..if headed { (headings,) },
      ..range(heights.len()).map(i => {
        let row = d.jobs.at(from + i, default: none)
        (
          pad(x: kit.unit, job(from + i)),
          ..days.map(key => if row != none { cell(row.at(key), row.at("$path") + key) }),
          if row != none { cell(hours(row), row.at("$path") + "description", weight: "medium") },
        )
      }).flatten(),
      ..if total-row != none {
        (
          pad(x: kit.unit, strong[Total]),
          ..days.map(key => cell(worked(key), "jobs", weight: "semibold")),
          if not by-hand { cell(total, "jobs", weight: "bold") },
        )
      },
    )
  }
  // The height that lets rows of the heights in `needs` fill `room`: a row that needs more keeps
  // what it needs, and the others share the rest. `none` where they do not fit.
  let level(needs, room) = {
    let (rest, count) = (room, needs.len())
    for need in needs.sorted().rev() {
      if need <= rest / count { return calc.min(tallest-row, rest / count) }
      rest -= need
      count -= 1
    }
  }
  let raised(needs, row) = needs.map(need => if row == none { need } else { calc.max(need, row) })
  let gap = 3 * kit.unit
  let left = height - margin.bottom - here().position().y
  let head-height = measure(grid(heading-cell(day-heading(0)))).height + 2 * kit.unit
  let below(ruled) = measure(width: line, after(ruled)).height + gap + 2pt

  // On one page the lines for notes give way first, then the rows' height, the rows left empty and
  // the line under a job.
  let lines-with(spare) = if by-hand { calc.max(blank-rows, d.jobs.len() + spare) } else { d.jobs.len() }
  let plans = (if by-hand { range(spare-rows + 1).rev() } else { (0,) }).map(spare => (false, true).map(tight => {
    (if by-hand and note == "" { (2, 1, 0) } else { (0,) }).map(ruled => (
      needs: needs(lines-with(spare), tight, least-row) + (least-row,), tight: tight, ruled: ruled,
    ))
  })).flatten()
  let plan = plans.find(plan => level(plan.needs, left - head-height - below(plan.ruled)) != none)
  if by-hand or d.jobs.len() > 0 {
    if plan != none {
      let heights = raised(plan.needs, level(plan.needs, left - head-height - below(plan.ruled)))
      block(above: 0pt, below: gap, grid-of(heights.slice(0, -1), 0, job-in(plan.tight), total-row: heights.last()))
      after(plan.ruled)
    } else {
      // Too much for one page: the last rows and the total go over with the signatures, so whoever
      // signs sees hours above the line.
      let count = lines-with(if by-hand { spare-rows } else { 0 })
      let all = needs(count, false, row-height)
      let over = calc.max(1, count - 2 - if by-hand { spare-rows } else { 0 })
      block(above: 0pt, below: 0pt, grid-of(all.slice(0, over), 0, i => {
        job-in(false)(i)
        if i == over - 1 [#metadata(none) <timesheet-over>]
      }))
      block(above: 0pt, below: 0pt, width: 100%, breakable: false, {
        context {
          let follows = query(selector(<timesheet-over>).before(here())).last().location().page() == here().page()
          grid-of(all.slice(over), over, job-in(false), headed: not follows, total-row: row-height)
        }
        v(gap)
        after(if by-hand and note == "" { 2 } else { 0 })
      })
    }
  }
}
