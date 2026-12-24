#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit

#let d = qm.data

#let words = (invoice: "Invoice", charge: "Charge", refund: "Refund", payment: "Payment", credit_note: "Credit note")
#let money-column = 1in
#let balance-column = kit.aside - 2 * money-column
#let adding = ("invoice", "charge", "refund")
#let buckets = (
  (30, "1 to 30 days late"),
  (60, "31 to 60 days"),
  (90, "61 to 90 days"),
  (calc.inf, "Over 90 days"),
)

#let currency = if d.currency != "" { d.currency } else { "USD" }
#let money = kit.money.with(currency: currency)
#let round = kit.round-money.with(currency: currency)

// The account, oldest entry first. An entry with no date keeps to the end.

#let opening = round(d.opening_balance)
#let entries = d.entries.sorted(key: row => if row.date == none { "9999" } else { row.date.display(kit.dates.iso) })
#let adds(row) = row.kind in adding
#let signed(row) = round(if adds(row) { row.amount } else { -row.amount })
#let balances = entries.fold((opening,), (run, row) => run + (round(run.last() + signed(row)),))
#let closing = balances.last()
#let charged = round(entries.filter(adds).map(signed).sum(default: 0))
#let credited = -round(entries.filter(row => not adds(row)).map(signed).sum(default: 0))
#let used = entries.len() > 0 or opening != 0

// What is still owed, by how late it is: every payment and credit clears the oldest amount first.
// The opening balance is as old as the day before the period.

#let ageing = {
  let first = if d.period_start != none { d.period_start } else { entries.map(row => row.date).find(date => date != none) }
  let owed = entries.filter(adds).map(row => (row.date, signed(row)))
  if opening > 0 { owed.insert(0, (if first != none { first - duration(days: 1) }, opening)) }
  let cleared = credited - calc.min(0, opening)
  let sorted = (current: 0, ..buckets.map(((_, name)) => (name, 0)).to-dict())
  for (date, amount) in owed {
    let left = calc.max(0, round(amount - cleared))
    cleared = calc.max(0, round(cleared - amount))
    let due = kit.due-date(date, d.terms)
    let late = if due != none and d.issued != none { (d.issued - due).days() } else { 0 }
    let bucket = if late <= 0 { "current" } else { buckets.find(((days, _)) => late <= days).last() }
    sorted.at(bucket) = round(sorted.at(bucket) + left)
  }
  sorted
}
#let aged = closing > 0 and d.issued != none and kit.terms-words(d.terms) != none
#let overdue = round(closing - ageing.current)

#let dated = entries.map(row => row.date).filter(date => date != none)
#let ledger = if dated.map(date => date.year()).dedup().len() > 1 { kit.dates.short } else { kit.dates.ledger }
#for row in entries.filter(row => row.date != none) {
  let early = d.period_start != none and row.date < d.period_start
  let late = d.period_end != none and row.date > d.period_end
  if early or late {
    qm.warn(row.at("$path") + "date", "This date falls outside the period the statement covers.")
  }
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
        note: if aged and overdue > 0 { qm.region("terms")[#money(overdue) is past due] },
      )
    },
  )
})

#let rows = if opening != 0 { (("$path": "", kind: "opening", date: d.period_start),) } else { () } + entries
#let running = if opening != 0 { balances } else { balances.slice(1) }
#let opens(row) = row.kind == "opening"

#let strip = if aged {
  block(above: 4 * kit.unit, below: 0pt, breakable: false, {
    grid(
      columns: (1fr, auto),
      kit.caps[How late it is],
      text(size: kit.size.small, fill: kit.palette.muted)[Payments and credits clear the oldest amounts first.],
    )
    v(-0.5 * kit.unit)
    line(length: 100%, stroke: kit.rule.light)
    block(above: 1.5 * kit.unit, below: 0pt, grid(
      columns: (1fr,) * ageing.len(),
      column-gutter: 2 * kit.unit,
      ..ageing.pairs().map(((bucket, amount)) => {
        let quiet = amount == 0
        block(below: 0.75 * kit.unit, text(size: kit.size.small, fill: kit.palette.muted, if bucket == "current" [Not yet due] else { bucket }))
        text(
          weight: if quiet { "regular" } else { "semibold" },
          fill: if quiet { kit.palette.muted } else { kit.palette.text },
          qm.region("terms", money(amount)),
        )
      }),
    ))
  })
}

#kit.items-table(
  rows,
  kit.column("Date", width: kit.widths.date, (row, i) => if opens(row) { qm.ink(d, "period_start", ledger) } else { qm.ink(row, "date", ledger) }),
  kit.column("Entry", width: 1fr, (row, i) => {
    set par(leading: 0.5em)
    if opens(row) { return text(weight: "medium", qm.region("opening_balance")[Opening balance]) }
    text(weight: "medium", {
      kit.claim(row, "kind", words.at(row.kind, default: "Entry"))
      if row.number != "" [ #qm.ink(row, "number")]
    })
    if row.detail != "" {
      linebreak()
      text(size: kit.size.small, fill: kit.palette.muted, qm.ink(row, "detail"))
    }
  }),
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
