#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/report-kit:0.1.0" as kit
#import "@local/money-kit:0.1.0" as money-kit

#let d = qm.data

#let accent = rgb("#3b4a63")

#let filled(value) = value not in ("", none)
#let round(x) = money-kit.round-money(x, currency: d.currency)
#let used(rows) = rows.filter(row => row.pairs().any(((key, value)) => not key.starts-with("$") and filled(value)))
#let (deliverables, milestones) = (d.deliverables, d.milestones).map(used)
#let entries(key) = if d.at(key).len() > 0 { qm.ink(d, key).filter(filled) } else { () }
#let has-body = d.at("$body", default: "") != ""

// Fees. A blank answer inside a choice prints a rule to complete by hand.

#let fee = d.fees
#let sums = milestones.map(row => row.amount).filter(amount => amount != none).map(round)
#let paid = round(sums.sum(default: 0))
#let stated = if fee.value == "fixed" { fee.amount } else if fee.value == "hourly" { fee.limit }
#let gap = if stated != none and sums.len() > 0 { round(round(stated) - paid) } else { 0 }
#let unbalanced = if fee.value == "fixed" { gap != 0 } else { gap < 0 }
#let whole = (sums + (stated, fee.at("rate", default: none), fee.at("monthly_fee", default: none)).filter(filled)).all(amount => calc.fract(amount) == 0)
#let money = money-kit.money.with(currency: d.currency, whole: whole)
#let gap-rule = box(width: 70pt, stroke: (bottom: kit.rule.medium), sym.zws)
#let or-rule(body) = if filled(body) { body } else { gap-rule }
#let fee-amount(key) = or-rule(if fee.at(key) != none { qm.region("fees." + key, money(fee.at(key))) })
#let fee-line = (
  fixed: () => fee-amount("amount"),
  hourly: () => [#fee-amount("rate") an hour#if fee.limit != none [, up to #fee-amount("limit")]],
  monthly: () => [#fee-amount("monthly_fee") a month],
).at(fee.value, default: () => none)()

// Checks

#let started = d.title != "" or d.services != "" or d.customer.company != "" or d.provider.company != ""
#if started and d.governed_by.value == "" {
  qm.warn("governed_by.value", "Choose whether this comes under a master agreement or stands alone. The page prints a notice until you do.")
}
#if d.governed_by.value == "master_agreement" and d.governed_by.prevails == "" {
  qm.warn("governed_by.prevails", "Say which holds where this and the master agreement disagree.")
}
#if d.governed_by.value == "standalone" and not has-body {
  qm.warn("$body", "Nothing here says who owns the deliverables, what is confidential, how far each side is liable or how the work can be ended. With no master agreement to say so, consider adding terms on them.")
}
#if d.governed_by.value == "standalone" and d.governed_by.governing_law == "" {
  qm.warn("governed_by.governing_law", "Name the law that governs this contract, since no master agreement does.")
}
#let (starts, ends) = (d.sow_term.starts, d.sow_term.ends)
#if starts != none and ends != none and ends < starts {
  qm.warn("sow_term.ends", "The work ends before it starts. The two dates print in order; check that both are right.")
}
#let (first-day, last-day) = if starts != none and ends != none { (calc.min(starts, ends), calc.max(starts, ends)) } else { (starts, ends) }
#for row in deliverables.filter(row => row.due != none) {
  if first-day != none and row.due < first-day or last-day != none and row.due > last-day {
    qm.warn(row.at("$path") + "due", "This is due outside the SOW Term. Check the date, or the term.")
  }
}
#if d.acceptance.value == "required" {
  for row in deliverables.filter(row => row.requirements == "") {
    qm.warn(row.at("$path") + "requirements", "Say when this is accepted. Without a test, the two sides have nothing to agree on.")
  }
}
#for row in milestones.filter(row => row.amount == none) {
  qm.warn(row.at("$path") + "amount", "This milestone has no amount, so a dash prints and the total leaves it out.")
}
#if fee.value == "fixed" and fee.amount == none and sums.len() > 0 {
  qm.warn("fees.amount", "State the fee, so that the milestones can be checked against it.")
}
#if unbalanced {
  let (sum, whole-fee) = (money(paid), money(round(stated)))
  qm.warn(
    if fee.value == "fixed" { "fees.amount" } else { "fees.limit" },
    if fee.value == "fixed" { "The milestones add up to " + sum + " and the fee is " + whole-fee + ". The difference prints in the table until they agree." } else { "The milestones add up to " + sum + ", more than the limit of " + whole-fee + "." },
  )
}

#let titled = d.title != ""
#let marked = (qm.ink(d, "marking"), qm.ink(d, "number"), if d.version != "" [Version #qm.ink(d, "version")])
#show: kit.sheet.with(
  paper: d.paper,
  title: (("Statement of Work",) + if titled { (qm.str(d.title),) }).join(": "),
  author: (d.provider, d.customer).map(party => qm.str(party.company)).filter(name => name != ""),
  accent: accent,
  running-title: if titled { qm.ink(d, "title") },
  running-note: [Statement of Work],
  marking: marked.filter(part => part != none).join[ #sym.dot.c ],
)

// A line in full ink over quieter ones, any of which may be blank.
#let headed(first, ..rest) = {
  let rest = kit.lines(..rest)
  kit.lines(first, if rest != none { text(fill: kit.muted, rest) })
}
#let strong-sans(body) = if filled(body) { text(weight: "semibold", body) }
#let mark(letter, i) = text(weight: "semibold", fill: accent, letter + str(i + 1))

// A party is its company, or the person who signs where no company is named.
#let party-name(key) = qm.ink(d.at(key), if d.at(key).company != "" { "company" } else { "name" })
#let work = {
  let span = kit.date-span(d.sow_term, "starts", "ends")
  if starts != none and ends == none [From #span] else if starts == none and ends != none [Until #span] else { span }
}
#let revised = if d.version != "" [Version #qm.ink(d, "version")]

#kit.title-block(
  if titled { qm.ink(d, "title") } else [Statement of Work],
  kicker: if titled [Statement of Work],
  facts: kit.facts(columns: (1fr, 1fr), ..(
    kit.fact[Customer][#headed(strong-sans(party-name("customer")), qm.ink(d, "customer.notice_address"))],
    kit.fact[Provider][#headed(strong-sans(party-name("provider")), qm.ink(d, "provider.notice_address"))],
    kit.fact[Work][#work],
    if fee-line != none { kit.fact[Fee, before taxes #sym.dot.c #qm.ink(d, "currency")][#fee-line] },
    kit.fact[Effective][#qm.ink(d, "effective", kit.dates.long)],
    if d.number != "" { kit.fact[Number][#headed(qm.ink(d, "number"), revised)] } else { kit.fact[Version][#qm.ink(d, "version")] },
  ).filter(cell => cell != none)),
)

// Contract

#let contract = d.governed_by
#if contract.value == "master_agreement" {
  kit.section([Contract], none)
  par(qm.region("governed_by.value")[
    This Statement of Work is made under, and subject to the terms of, the #or-rule(qm.ink(d, "governed_by.agreement")) between Customer and Provider#if contract.dated != none [ dated #qm.ink(d, "governed_by.dated", kit.dates.long)].#if contract.prevails != "" [ Where it and this Statement of Work disagree, #qm.region("governed_by.prevails", if contract.prevails == "agreement" [the agreement] else [this Statement of Work]) prevails.]
  ])
} else if contract.value == "standalone" {
  kit.section([Contract], none)
  par[#qm.region("governed_by.value")[This Statement of Work stands alone. It is the whole agreement between Customer and Provider about this work, and replaces anything they said or wrote about it before.]]
  kit.facts(ruled: false, columns: (1fr, 1fr),
    kit.fact[Governing law][#qm.ink(d, "governed_by.governing_law")],
    kit.fact[Chosen courts][#qm.ink(d, "governed_by.chosen_courts")],
  )
} else if started {
  kit.section([Contract], none)
  kit.callout(title: [Not settled], tone: "warn", qm.region("governed_by.value")[This Statement of Work does not yet say whether it comes under a separate agreement or stands alone. Settle that before signing.])
}

#if d.services != "" { kit.section([Services], qm.ink(d, "services"), field: "services") }

#let numbered(items) = enum(..items)
#let exclusions = entries("exclusions")
#if exclusions.len() > 0 {
  kit.section([Not included], none)
  numbered(exclusions)
}

// Deliverables

#if deliverables.len() > 0 { kit.section([Deliverables], none) }
#kit.kept(kit.data-table(
  deliverables,
  kit.column([], (row, i) => mark("D", i)),
  kit.field-column([Deliverable], "name", width: 1fr),
  if deliverables.any(row => row.requirements != "") { kit.field-column([Accepted when], "requirements", width: 1.8fr) },
  if deliverables.any(row => row.due != none) { kit.field-column([Due], "due", format: kit.dates.short) },
))
#if deliverables.len() > 0 and d.acceptance.value == "required" {
  let days(key) = [#or-rule(qm.ink(d, "acceptance." + key)) #if d.acceptance.at(key) == 1 [day] else [days]]
  par(qm.region("acceptance.value")[
    Customer has #days("rejection_days") from the delivery of a deliverable to reject it in writing, saying which test above it fails. If Customer does so, Provider has #days("resubmission_days") to correct it and deliver it again, and Customer's time starts afresh. A deliverable not rejected in time is accepted.
  ])
} else if d.acceptance.value == "not_required" {
  par(qm.region("acceptance.value")[Deliverables are complete when Provider delivers them. Customer's acceptance is not required.])
}

// Fees and payment

#let clause(name, body) = if filled(body) { block(width: 100%, above: 1.75 * kit.unit, below: 1.75 * kit.unit)[*#name.* #kit.lines(body)] }
#let money-parts = (d.invoicing, d.expenses).any(filled) or d.payment_days != none
#if fee.value != "" or milestones.len() > 0 or money-parts { kit.section([Fees and payment], none) }
#let fee-words = qm.region("fees.value", if fee.value == "fixed" [
  Customer pays Provider a fixed fee of *#fee-amount("amount")* before taxes#if milestones.len() > 0 [, by milestone].
] else if fee.value in ("hourly", "monthly") [
  Customer pays Provider *#fee-line* before taxes.
] else if fee.value == "other" { clause([Fees], or-rule(qm.ink(d, "fees.terms"))) })
#if milestones.len() == 0 { fee-words }

#kit.kept(if milestones.len() > 0 { fee-words + kit.data-table(
  milestones,
  kit.column([], (row, i) => mark("M", i)),
  kit.field-column([Milestone], "milestone", width: 1fr),
  if milestones.any(row => row.due != none) { kit.field-column([Expected], "due", format: kit.dates.short) },
  kit.column([Amount], align: right, (row, i) => qm.region(row.at("$path") + "amount", if row.amount == none [–] else { money(round(row.amount)) })),
  foot: {
    let line(words, amount) = (none, words, none, amount)
    if not unbalanced { (line(if fee.value == "fixed" and stated != none and gap == 0 [Total, equal to the fee] else [Total], money(paid)),) } else {
      let alarm(body) = text(fill: kit.tones.bad, body)
      (
        line([Milestones], money(paid)),
        line(if fee.value == "fixed" [Fee stated] else [Limit stated], qm.region(if fee.value == "fixed" { "fees.amount" } else { "fees.limit" }, money(round(stated)))),
        line(alarm(if gap > 0 [Not yet in any milestone] else [Milestones over the amount stated]), alarm(money(calc.abs(gap)))),
      )
    }
  },
) })
#clause([Invoices], qm.ink(d, "invoicing"))
#if d.payment_days != none { clause([Payment], [Customer pays each invoice within #qm.ink(d, "payment_days") #if d.payment_days == 1 [day] else [days] of the date on it.]) }
#clause([Expenses], qm.ink(d, "expenses"))

// A field of one duty to a line, as a list.
#let duties(key) = {
  let body = qm.ink(d, key)
  if body == none { return () }
  let parts = ((),)
  for child in if body.has("children") { body.children } else { (body,) } {
    if child.func() in (linebreak, parbreak) { parts.push(()) } else { parts.last().push(child) }
  }
  parts.map(part => part.join()).filter(part => part not in (none, [], [ ]))
}
#let sides = (([Customer will], duties("customer_obligations")), ([Provider will], duties("provider_obligations"))).filter(((_, list)) => list.len() > 0)
#if sides.len() > 0 {
  kit.section([Responsibilities], none)
  set par(justify: false)
  let side(name, items) = {
    block(above: 0pt, below: 1.5 * kit.unit, sticky: true, kit.label(fill: kit.ink, name))
    text(font: kit.sans, size: kit.size.fact, number-type: "lining", { set par(leading: 0.5em); numbered(items) })
  }
  kit.kept(grid(columns: sides.map(_ => 1fr), column-gutter: 4 * kit.unit, ..sides.map(((name, items)) => side(name, items))))
}

#let assumptions = entries("assumptions")
#if assumptions.len() > 0 {
  kit.section([Assumptions], none)
  numbered(assumptions)
}

#if d.change_control != "" { kit.section([Changes], qm.ink(d, "change_control"), field: "change_control") }

#if has-body { kit.section([Other terms], d) }

// A contract has two signers, so one side's lines never print without the other's.
#let signer(key, role) = (
  organization: if filled(party-name(key)) { party-name(key) } else { role },
  name: qm.ink(d, key + ".name"),
  title: qm.ink(d, key + ".title"),
  date: qm.ink(d, key + ".signed", kit.dates.long),
)
#if (d.customer, d.provider).any(party => party.company != "" or party.name != "") {
  kit.section([Signatures], none)
  block(width: 100%, breakable: false, {
    par(justify: false)[
      Agreed by Customer and Provider, effective #if d.effective != none [#strong(qm.ink(d, "effective", kit.dates.long))] else [when the last of them signs].
    ]
    kit.signatures(signer("customer", [Customer]), signer("provider", [Provider]))
  })
}
