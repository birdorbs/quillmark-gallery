#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit

#let d = qm.data

#let words = (invoice: "Invoice", charge: "Charge", refund: "Refund", payment: "Payment", credit_note: "Credit note")
#let money-column = 1in
#let balance-column = kit.aside - 2 * money-column
#let adding = ("invoice", "charge", "refund")
#let ages = ((0, "Not yet due"), (30, "1 to 30 days late"), (60, "31 to 60 days"), (90, "61 to 90 days"), (calc.inf, "Over 90 days"))

#let currency = if d.currency != "" { d.currency } else { "USD" }
#let money = kit.money.with(currency: currency)
#let round = kit.round-money.with(currency: currency)

// The account, oldest entry first. An entry with no date keeps to the end.

#let opening = round(d.opening_balance)
#let entries = d.entries.sorted(key: row => if row.date == none { "9999" } else { row.date.display(kit.dates.iso) })
#let kind(row) = if row.kind == "" { "invoice" } else { row.kind }
#let adds(row) = kind(row) in adding
#let signed(row) = round(if adds(row) { row.amount } else { -row.amount })
#let balances = entries.fold((opening,), (run, row) => run + (round(run.last() + signed(row)),))
#let closing = balances.last()
#let charged = round(entries.filter(adds).map(signed).sum(default: 0))
#let credited = -round(entries.filter(row => not adds(row)).map(signed).sum(default: 0))
#if d.terms.value == "other" and d.terms.days == none {
  qm.warn("terms.days", "Type the number of days, or the page prints no terms and cannot say what is late.")
}

#let used = entries.len() > 0 or opening != 0

// What is still owed, by how late it is: every payment and credit clears the oldest amount first.
// An amount whose date nobody typed has no age. What the opening invoices leave unexplained of
// the opening balance is one, and the oldest.

#let before = d.opening_invoices.map(row => (row.date, round(row.amount)))
#let explained = round(before.map(pair => pair.last()).sum(default: 0))
#let brought = "Brought forward"
#let undated = "No date"
#let owed = {
  ()
  if opening > explained { ((brought, none, round(opening - explained)),) }
  for (date, amount) in before.sorted(key: pair => if pair.first() == none { "" } else { pair.first().display(kit.dates.iso) }) {
    ((if date == none { brought }, date, amount),)
  }
  for row in entries.filter(adds) { ((if row.date == none { undated }, row.date, signed(row)),) }
}
#let ageing = {
  // What the opening invoices exceed the opening balance by was already on the account as credit.
  let cleared = credited + calc.max(0, explained - opening)
  let sorted = (brought, ..ages.map(age => age.last()), undated).map(name => (name, 0)).to-dict()
  for (name, date, amount) in owed {
    let left = calc.max(0, round(amount - cleared))
    cleared = calc.max(0, round(cleared - amount))
    let due = kit.due-date(date, d.terms)
    let age = if name != none { name } else if due != none and d.issued != none {
      ages.find(((days, _)) => (d.issued - due).days() <= days).last()
    }
    if age != none { sorted.at(age) = round(sorted.at(age) + left) }
  }
  sorted
}
#let aged = closing > 0 and d.issued != none and kit.terms-words(d.terms) != none
#let shown = ageing.pairs().filter(((name, amount)) => amount != 0 or name not in (brought, undated))
#let overdue = round(ages.slice(1).map(age => ageing.at(age.last())).sum())

#let dated = entries.map(row => row.date).filter(date => date != none)
#let ledger = if dated.map(date => date.year()).dedup().len() > 1 { kit.dates.short } else { kit.dates.ledger }
#let checked(row, wrong, message) = if wrong { qm.warn(row.at("$path") + "date", message) }
#for row in entries {
  checked(row, row.date == none, "Type the date, so the entry takes its place and the page can say how late it is.")
  checked(
    row,
    row.date != none and (
      (d.period_start != none and row.date < d.period_start) or (d.period_end != none and row.date > d.period_end)
    ),
    "This date falls outside the period the statement covers.",
  )
  checked(row, row.date != none and d.issued != none and row.date > d.issued, "This date is after the statement date.")
}
#for row in d.opening_invoices {
  checked(
    row,
    row.date != none and d.period_start != none and row.date >= d.period_start,
    "This date is not before the period. An invoice from the period belongs in the entries alone.",
  )
}
#if explained > calc.max(0, opening) {
  qm.warn("opening_invoices", "These come to more than the opening balance. The difference is taken as credit already on the account.")
}

#let sender = qm.str(d.from.name)

#show: kit.sheet.with(
  paper: d.paper,
  title: if d.number != "" { "Statement of account " + qm.str(d.number) } else { "Statement of account" },
  author: sender,
  sender: qm.ink(d, "from.name"),
  running-title: if d.number != "" [Statement #qm.ink(d, "number")] else [Statement of account],
)

#kit.band({
  kit.masthead(
    "Statement",
    number: qm.ink(d, "number"),
    name: qm.ink(d, "from.name"),
    initials: kit.initials(sender),
    mark: qm.image.with(d.from, "logo", decorative: true),
    details: kit.lines(qm.ink(d, "from.address"), qm.ink(d, "from.tax_id")),
  )
  kit.facts(
    columns: (kit.tracks.party, kit.tracks.fact, kit.tracks.fact),
    kit.fact[Account of][#kit.party(d.bill_to)],
    kit.stacked(
      kit.fact[Statement date][#qm.ink(d, "issued", kit.dates.short)],
      kit.fact[Terms][#qm.region("terms", kit.terms-words(d.terms))],
    ),
    kit.stacked(
      kit.fact[Period from][#qm.ink(d, "period_start", kit.dates.short)],
      kit.fact[Period to][#qm.ink(d, "period_end", kit.dates.short)],
    ),
    figure: if used {
      kit.headline(
        [#if closing < 0 [Credit balance] else [Balance due] · #qm.region("currency", currency)],
        qm.region("entries", money(calc.abs(closing))),
        note: if closing == 0 { qm.region("entries")[Nothing is owed] } else if aged {
          if overdue > 0 {
            qm.region("terms")[#money(overdue) #if ageing.at(brought) > 0 [or more ]is~past~due]
          } else if ageing.at(brought) > 0 {
            qm.region("opening_balance")[#money(ageing.at(brought)) brought forward]
          }
        },
      )
    },
  )
})

#let rows = if opening != 0 { (("$path": "", kind: "opening", date: d.period_start),) } else { () } + entries
#let running = if opening != 0 { balances } else { balances.slice(1) }
#let opens(row) = row.kind == "opening"

#let strip = if aged {
  let gutter = 2 * kit.unit
  let named(name) = text(size: kit.size.small, fill: kit.palette.muted, name)
  let figure(name, amount) = text(
    weight: if amount == 0 { "regular" } else { "semibold" },
    fill: if amount == 0 { kit.palette.muted } else { kit.palette.text },
    qm.region(if name == brought { "opening_balance" } else if name == undated { "entries" } else { "terms" }, money(amount)),
  )
  let cell((name, amount)) = {
    block(above: 0pt, below: 0.75 * kit.unit, named(name))
    figure(name, amount)
  }
  let rows(columns, ages) = grid(
    columns: columns,
    column-gutter: gutter,
    inset: (y: 1.25 * kit.unit),
    ..ages.map(cell),
    grid.hline(stroke: kit.rule.light),
  )
  block(above: 4 * kit.unit, below: 0pt, breakable: false, layout(region => kit.on-aside(aside => {
    grid(
      columns: (1fr, aside),
      inset: (bottom: 1.25 * kit.unit),
      kit.caps[How late it is],
      named[Payments and credits clear the oldest first.],
      grid.hline(stroke: kit.rule.light),
    )
    set block(spacing: 0pt)
    let widths = shown.map(age => measure(cell(age)).width)
    let count = shown.len()
    let third = (aside - 2 * gutter) / 3
    let rest = (region.width - aside) / (count - 3) - gutter
    // The last three stand under the money columns.
    let columns = (rest,) * (count - 3) + (third,) * 3
    if widths.zip(columns).all(((width, column)) => width <= column) {
      rows(columns, shown)
    } else {
      // In equal columns, over as many lines as the widest amount asks for.
      let widest = calc.max(..widths)
      let fitting = calc.max(1, calc.floor((region.width + gutter) / (widest + gutter)))
      let across = calc.ceil(count / calc.ceil(count / fitting))
      for line in shown.chunks(across) { rows((1fr,) * across, line) }
    }
  })))
}

#kit.items-table(
  rows,
  kit.column("Date", width: kit.widths.date, (row, i) => if opens(row) { qm.ink(d, "period_start", ledger) } else { qm.ink(row, "date", ledger) }),
  kit.column("Entry", width: 1fr, (row, i) => kit.breaking({
    set par(leading: 0.5em)
    if opens(row) { return text(weight: "medium", qm.region("opening_balance")[Opening balance]) }
    text(weight: "medium", {
      kit.claim(row, "kind", words.at(kind(row)))
      if row.number != "" [ #qm.ink(row, "number")]
    })
    if row.detail != "" {
      linebreak()
      text(size: kit.size.small, fill: kit.palette.muted, kit.claim(row, "detail", qm.ink(row, "detail")))
    }
  })),
  kit.column("Charges", width: money-column, align: right, (row, i) => if adds(row) { kit.claim(row, "amount", money(row.amount)) }),
  kit.column("Credits", width: money-column, align: right, (row, i) => if not opens(row) and not adds(row) {
    text(fill: kit.palette.accent, kit.claim(row, "amount", money(row.amount)))
  }),
  kit.column("Balance", width: balance-column, align: right, (row, i) => kit.claim(row, if opens(row) { "opening_balance" } else { "amount" }, money(running.at(i)))),
  closing: {
    kit.closing(note: d.at("$body", default: ""), totals: if used {
      kit.totals(
        kit.total-row[Opening balance][#qm.region("opening_balance", money(opening))],
        kit.total-row[Charges][#qm.region("entries", money(charged))],
        kit.total-row(kind: "credit")[Payments and credits][#qm.region("entries", money(-credited))],
        kit.total-row(
          kind: "total",
          if closing < 0 [Credit balance] else [Balance due],
          qm.region("entries", money(calc.abs(closing))),
        ),
      )
    })
    strip
  },
  foot: kit.foot(
    kit.fact[Payment details][#qm.ink(d, "payment_details")],
    kit.fact[Questions][#kit.lines(qm.ink(d, "from.email"), qm.ink(d, "from.phone"), qm.ink(d, "from.website"))],
  ),
)
