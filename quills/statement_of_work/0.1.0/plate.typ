#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/report-kit:0.1.0" as kit
#import "@local/money-kit:0.1.0" as money-kit

#let d = qm.data

#let accent = rgb("#3b4a63")
#let number-gap = 2 * kit.unit

#let filled(value) = value not in ("", none)
#let round(x) = money-kit.round-money(x, currency: d.currency)
#let used(rows) = rows.filter(row => row.pairs().any(((key, value)) => not key.starts-with("$") and filled(value)))
// A services agreement asks its writer for the word None where there is nothing to say.
#let says-none(value) = lower(qm.str(value).trim()) in ("none", "none.")
#let deliverables = used(d.deliverables).filter(row => not (says-none(row.name) and row.requirements == ""))
#let milestones = used(d.milestones)
#let entries(key) = if d.at(key).len() > 0 { qm.ink(d, key).filter(filled) } else { () }
#let has-body = d.at("$body", default: "") != ""

// Fees. A blank answer inside a choice prints a rule to complete by hand.

#let fee = d.fees
// Hours and months are priced by the unit, so a milestone under them is a date and never a second
// price for the same work.
#let by-milestone = fee.value not in ("hourly", "monthly")
#let amounts = milestones.map(row => row.amount)
#let sums = if by-milestone { amounts.filter(amount => amount != none).map(round) } else { () }
#let paid = round(sums.sum(default: 0))
#let stated = if fee.value == "fixed" and fee.amount != none { round(fee.amount) }
#let gap = if stated != none and sums.len() > 0 { round(stated - paid) } else { 0 }
#let marks-of(test) = milestones.enumerate().filter(((_, row)) => test(row)).map(((i, _)) => "M" + str(i + 1))
#let unpriced = if by-milestone { marks-of(row => row.amount == none) } else { () }
#let doubled = if by-milestone { () } else { marks-of(row => row.amount != none) }
#let fee-figures = (stated, fee.at("limit", default: none), fee.at("monthly_fee", default: none))
#let whole = (sums + fee-figures.filter(filled)).all(amount => calc.fract(amount) == 0)
#let money = money-kit.money.with(currency: d.currency, whole: whole)
#let gap-rule = box(width: 70pt, height: 0.8em, stroke: (bottom: kit.rule.medium))
#let or-rule(body) = if filled(body) { body } else { gap-rule }
#let fee-amount(key, exact: false) = or-rule(if fee.at(key) != none { qm.region("fees." + key, money(fee.at(key), exact: exact)) })
#let fee-line = (
  fixed: () => fee-amount("amount"),
  hourly: () => [#fee-amount("rate", exact: true) an hour#if fee.limit != none [, up to #fee-amount("limit")]],
  monthly: () => [#fee-amount("monthly_fee") a month],
).at(fee.value, default: () => none)()
#let code = if d.currency != "" { qm.ink(d, "currency") }

// Checks

#let started = (d.title, d.services, d.customer.company, d.customer.name, d.provider.company, d.provider.name).any(filled)
#let listed(marks) = marks.join(", ", last: " and ")

// What the page cannot settle for the two sides. While any of it is open, a notice names it and no
// lines to sign print.
#let open = if not started { () } else {
  (
    if d.governed_by.value == "" [whether it comes under a separate agreement or stands alone],
    if d.governed_by.value == "master_agreement" and d.governed_by.prevails == "" [which document prevails where it and the agreement disagree],
    if d.currency == "" and (sums + fee-figures + (fee.at("rate", default: none),)).any(filled) [the currency of the amounts],
    if milestones.len() > 0 and fee.value == "" [what the fee is],
    if milestones.len() > 0 and fee.value == "fixed" and stated == none [the amount of the fee],
    if unpriced.len() > 0 [an amount for #listed(unpriced)],
    if doubled.len() > 0 [how the work is paid for, since the fee is by the #if fee.value == "hourly" [hour] else [month] and #listed(doubled) #if doubled.len() == 1 [has an amount] else [have amounts] as well],
    if gap != 0 and unpriced.len() == 0 [the fee or the milestones, which do not add up to it],
  ).filter(item => item != none)
}
#if started and d.governed_by.value == "" {
  qm.warn("governed_by.value", "Choose whether this comes under a master agreement or stands alone. The page prints a notice until you do.")
}
#if d.governed_by.value == "master_agreement" and d.governed_by.prevails == "" {
  qm.warn("governed_by.prevails", "Say which holds where this and the master agreement disagree.")
}
#if d.governed_by.value == "standalone" and not has-body {
  qm.warn("$body", "Nothing here says who owns the deliverables, what is confidential, how far each side is liable or how the work can be ended. With no master agreement to say so, consider adding terms on them.")
}
#if d.governed_by.value == "standalone" and d.change_control == "" {
  qm.warn("change_control", "Nothing here says how the work, the dates or the fee can be changed. With no master agreement to say so, consider adding it.")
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
#if d.effective != none and first-day != none and first-day < d.effective {
  qm.warn("effective", "The work starts before this binds the two sides. Check both dates.")
}
#if d.governed_by.value == "master_agreement" and (d.effective, d.governed_by.dated).all(filled) and d.effective < d.governed_by.dated {
  qm.warn("effective", "This binds the two sides before the date of the agreement it is made under. Check both dates.")
}
#if started and d.services == "" {
  qm.warn("services", "Nothing says what the provider will do. Describe the work, so that both sides sign for the same thing.")
}
#if deliverables.len() == 0 and d.acceptance.value == "required" {
  qm.warn("acceptance.value", "There is no deliverable to accept, so the page says nothing about acceptance. List the deliverables, or choose not required.")
}
#if deliverables.len() > 0 and d.acceptance.value == "" {
  qm.warn("acceptance.value", "Nothing says who decides that a deliverable is done, or by when. Choose one, unless the master agreement says it.")
}
#if d.acceptance.value == "required" {
  for row in deliverables.filter(row => row.requirements == "") {
    qm.warn(row.at("$path") + "requirements", "Say when this is accepted. Without a test, the two sides have nothing to agree on.")
  }
}
#for row in milestones.filter(row => by-milestone and row.amount == none) {
  qm.warn(row.at("$path") + "amount", "This milestone has no amount, so the milestones do not add up to anything yet and no lines to sign print.")
}
#for row in milestones.filter(row => not by-milestone and row.amount != none) {
  qm.warn(row.at("$path") + "amount", "The fee is by the hour or the month, so an amount here would be a second price and does not print. Clear it, or choose a fixed fee or other.")
}
#if started and d.currency == "" and (sums + fee-figures + (fee.at("rate", default: none),)).any(filled) {
  qm.warn("currency", "Choose the currency. The amounts print without one until you do.")
}
#if started and fee.value == "" {
  qm.warn("fees.value", "Nothing says what the customer pays. State the fee, or choose other and say where it is agreed.")
}
#let stated-amounts = ("amount", "limit", "monthly_fee").map(key => ("fees." + key, fee.at(key, default: none))) + if by-milestone { milestones.map(row => (row.at("$path") + "amount", row.amount)) } else { () }
#for (path, amount) in stated-amounts.filter(((_, amount)) => amount != none and round(amount) != amount) {
  qm.warn(path, "This has more decimal places than the currency, so it prints as " + money(amount) + ". Write the amount to be paid.")
}
#if fee.value == "fixed" and stated == none and milestones.len() > 0 {
  qm.warn("fees.amount", "State the fee, so that the milestones can be checked against it.")
}
#if gap != 0 {
  qm.warn("fees.amount", "The milestones add up to " + money(paid) + " and the fee is " + money(stated) + ". The difference prints in the table until they agree.")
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

// A section's number stands in the margin, where an eye that looks for "Section 5" runs down it, and
// every heading starts on the edge of the text.
#show heading.where(level: 2): it => context {
  let number = text(fill: accent, counter(heading).display(it.numbering)) + h(number-gap)
  let hang = measure(number).width
  block(above: 5 * kit.unit, below: 2.25 * kit.unit, sticky: true, inset: (left: -hang - 0.8pt), text(size: kit.size.section, number + it.body))
}

#let party(key) = {
  let name = party-name(key)
  headed(if filled(name) { text(size: kit.size.subsection, weight: "semibold", name) }, qm.ink(d.at(key), "notice_address"))
}
#kit.title-block(
  if titled { qm.ink(d, "title") } else [Statement of Work],
  kicker: (if titled [Statement of Work], if d.number != "" { qm.ink(d, "number") }, revised).filter(part => part != none).join[ #sym.dot.c ],
  one-line: true,
  facts: {
    kit.facts(columns: (1fr, 1fr), ..(kit.fact[Customer][#party("customer")], kit.fact[Provider][#party("provider")]).filter(cell => cell != none))
    let terms = (
      kit.fact[Work][#strong-sans(work)],
      if fee-line != none { kit.fact[Fee, before taxes#if code != none [ #sym.dot.c #code]][#strong-sans(fee-line)] },
      kit.fact[Effective][#strong-sans(qm.ink(d, "effective", kit.dates.long))],
    ).filter(cell => cell != none)
    // Two stand under the two parties; three run from edge to edge.
    kit.facts(ruled: false, columns: if terms.len() < 3 { (1fr, 1fr) } else { auto }, ..terms)
  },
)

// Contract

#let contract = d.governed_by
#if contract.value != "" or open.len() > 0 [#heading(level: 2)[Contract] <contract>]
#if contract.value == "master_agreement" {
  par(qm.region("governed_by.value")[
    This Statement of Work is made under the #or-rule(qm.ink(d, "governed_by.agreement")) between Customer and Provider#if contract.dated != none [ dated #qm.ink(d, "governed_by.dated", kit.dates.long)].#if contract.prevails != "" [ Where the two disagree, #qm.region("governed_by.prevails", if contract.prevails == "agreement" [that agreement] else [this Statement of Work]) prevails.]
  ])
} else if contract.value == "standalone" {
  par[#qm.region("governed_by.value")[This Statement of Work stands alone. It is the whole agreement between Customer and Provider about this work, and replaces anything they said or wrote about it before.]]
  kit.facts(ruled: false, columns: (1fr, 1fr),
    kit.fact[Governing law][#qm.ink(d, "governed_by.governing_law")],
    kit.fact[Chosen courts][#qm.ink(d, "governed_by.chosen_courts")],
  )
}
#if open.len() > 0 {
  kit.callout(title: [Not settled], tone: "warn")[This Statement of Work is not ready to sign. It has yet to settle:
    #list(..open)
  ]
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
  if deliverables.any(row => row.requirements != "") { kit.field-column(if d.acceptance.value == "required" [Accepted when] else [Requirements], "requirements", width: 1.8fr) },
  if deliverables.any(row => row.due != none) { kit.field-column([Due], "due", format: kit.dates.short) },
))
#if deliverables.len() > 0 and d.acceptance.value == "required" {
  let days(key) = [#or-rule(qm.ink(d, "acceptance." + key)) calendar #if d.acceptance.at(key) == 1 [day] else [days]]
  let tested = deliverables.all(row => row.requirements != "")
  par(qm.region("acceptance.value")[
    Customer has #days("rejection_days") from the delivery of a deliverable to reject it in writing, saying #if tested [which test above it fails] else [what is wrong with it]. If Customer does so, Provider has #days("resubmission_days") from that notice to correct it and deliver it again, and Customer's time starts afresh. A deliverable not rejected in time is accepted.
  ])
} else if deliverables.len() > 0 and d.acceptance.value == "not_required" {
  let tested = deliverables.any(row => row.requirements != "")
  par(qm.region("acceptance.value")[A deliverable is complete when Provider has delivered it#if tested [ and it meets its requirements above]. It does not need Customer's acceptance.])
}

// Fees and payment

#let clause(name, body) = if filled(body) { block(width: 100%, above: 1.75 * kit.unit, below: 1.75 * kit.unit)[*#name.* #kit.lines(body)] }
#let money-parts = (d.invoicing, d.expenses).any(filled) or d.payment_days != none
#if fee.value != "" or milestones.len() > 0 or money-parts { kit.section([Fees and payment], none) }
#let fee-words = qm.region("fees.value", if fee.value == "fixed" [
  Customer pays Provider a fixed fee of *#fee-amount("amount")* before taxes#if milestones.len() > 0 [, in the amounts below as each milestone is met].
] else if fee.value in ("hourly", "monthly") [
  Customer pays Provider *#fee-line* before taxes.#if milestones.len() > 0 [ The milestones mark progress and carry no payment of their own.]
] else if fee.value == "other" { clause([Fees], or-rule(qm.ink(d, "fees.terms"))) })
#if milestones.len() == 0 { fee-words }

#kit.kept(if milestones.len() > 0 { fee-words + kit.data-table(
  milestones,
  kit.column([], (row, i) => mark("M", i)),
  kit.field-column([Milestone], "milestone", width: 1fr),
  if milestones.any(row => row.due != none) { kit.field-column([Expected], "due", format: kit.dates.short) },
  if by-milestone { kit.column(if fee-line == none and code != none [Amount in #code] else [Amount], align: right, (row, i) => qm.region(row.at("$path") + "amount", if row.amount == none [–] else { money(round(row.amount)) })) },
  foot: if sums.len() > 0 {
    let line(words, amount) = (none, words, none, amount)
    let alarm(words, amount) = line(..(words, amount).map(body => text(fill: kit.tones.bad, body)))
    let fee-row = if stated != none { (line([Fee stated], qm.region("fees.amount", money(stated))),) } else { () }
    if gap != 0 {
      (line([Milestones], money(paid)), ..fee-row, alarm(if gap > 0 [Not yet in any milestone] else [Milestones over the fee], money(calc.abs(gap))))
    } else if unpriced.len() > 0 {
      (line([Milestones with an amount], money(paid)), ..fee-row, alarm([No amount yet for #listed(unpriced)], [–]))
    } else { line(if stated != none [Total, equal to the fee] else [Total], money(paid)) }
  },
) })
#clause([Invoices], qm.ink(d, "invoicing"))
#if d.payment_days != none { clause([Payment], [Customer pays each invoice within #qm.ink(d, "payment_days") calendar #if d.payment_days == 1 [day] else [days] of the date on it.]) }
#clause([Expenses], qm.ink(d, "expenses"))

// A field of one duty to a line, as a list.
#let duties(key) = {
  let body = qm.ink(d, key)
  if body == none or says-none(d.at(key)) { return () }
  let parts = ((),)
  for child in if body.has("children") { body.children } else { (body,) } {
    if child.func() in (linebreak, parbreak) { parts.push(()) } else { parts.last().push(child) }
  }
  parts.map(part => part.join()).filter(part => part not in (none, [], [ ]))
}
#let sides = (([Customer’s duties], duties("customer_obligations")), ([Provider’s duties], duties("provider_obligations"))).filter(((_, list)) => list.len() > 0)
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
  par[If one proves wrong, either side may ask for a change#if d.change_control != "" [ under @changes].]
  numbered(assumptions)
}

#if d.change_control != "" [
  #heading(level: 2)[Changes] <changes>
  #kit.sections(qm.ink(d, "change_control"), under: 2, field: "change_control")
]

#if has-body { kit.section([Other terms], d) }

// A contract has two signers, so one side's lines never print without the other's.
#let signer(key, role) = (
  organization: {
    role
    if filled(party-name(key)) { block(above: 0.8 * kit.unit, below: 0pt, party-name(key)) }
  },
  name: qm.ink(d, key + ".name"),
  title: qm.ink(d, key + ".title"),
  date: qm.ink(d, key + ".signed", kit.dates.long),
)
#if (d.customer, d.provider).any(party => party.company != "" or party.name != "") {
  kit.section([Signatures], none)
  if open.len() > 0 {
    kit.callout(title: [Not ready to sign], tone: "warn")[The lines to sign print here once the points in @contract are settled.]
  } else { block(width: 100%, breakable: false, {
    par(justify: false)[
      Agreed by Customer and Provider, effective #if d.effective != none [#strong(qm.ink(d, "effective", kit.dates.long))] else [when the last of them signs].
    ]
    kit.signatures(signer("customer", [Customer]), signer("provider", [Provider]))
  }) }
}
