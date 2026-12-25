#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/agreements-kit:0.1.0" as kit
#import "@local/money-kit:0.1.0" as money-kit

#let d = qm.data
#let sow = d.statement_of_work
#let source-url = "https://github.com/CommonPaper/PSA/tree/1.1"
#let licence-url = "https://creativecommons.org/licenses/by/4.0/"

#let money = money-kit.money.with(currency: sow.currency, whole: true)
#let filled(value) = value not in (none, "")

// What a term is for, then the sections of the standard terms that use it.
#let used(purpose, sections) = [#purpose. #box(sections)]

#let choice(field, id, body) = {
  let (group, name) = field.split(".")
  let held = d.at(group).at(name)
  let (chosen, path) = if type(held) == dictionary { (held.value, field + ".value") } else { (held, field) }
  kit.option(chosen == id, qm.region(path, body))
}

// Whether the parties wrote that there is nothing of a kind.
#let denied(value) = qm.str(value).match(regex("(?i)^\s*(none|n/a|no)\.?\s*$")) != none

// The answer that belongs to one choice of an enum, none while another is taken.
#let answer(field, id, name, format: none) = {
  let (group, key) = field.split(".")
  let chosen = d.at(group).at(key)
  if chosen.value == id and filled(chosen.at(name)) {
    let path = field + "." + name
    if format == none { qm.ink(d, path) } else { qm.region(path, format(chosen.at(name))) }
  }
}

// A period in days, with the word that agrees with its count.
#let days(count, printed) = [#kit.value(printed, width: 28pt) #if count == 1 [day] else [days]]

// A term answered in the parties' own words.
#let written(field, lines: 1, hint: [Write None if there are none.]) = kit.value(qm.ink(d, field), lines: lines, hint: hint)

// The rest of a choice's wording, closed with `otherwise` once the parties have taken another.
#let open(field, id, otherwise: none, body) = {
  let (group, name) = field.split(".")
  if d.at(group).at(name).value in ("", id) { body } else { otherwise }
}

#let cap(field, ..first) = kit.options(
  ..first,
  choice(field, "multiple_of_fees")[
    #kit.value(
      answer(field, "multiple_of_fees", "multiple", format: multiple => money-kit.quantity(multiple) + "×"),
      width: 28pt,
      unit: [×],
      hint: [A multiple of],
    ) the total Fees for the whole SOW Term, paid or unpaid.
  ],
  choice(field, "fixed_amount")[A fixed amount#open(field, "fixed_amount")[ of #kit.value(answer(field, "fixed_amount", "amount", format: money), width: 90pt)].],
)

#let deliverables = sow.deliverables.map(row => {
  let (name, requirements) = (qm.ink(row, "name"), qm.ink(row, "requirements"))
  let due = qm.ink(row, "due", kit.date)
  if (name, requirements, due).any(filled) {
    block(above: 9pt, below: 0pt, breakable: false, {
      if denied(row.name) { name } else { strong(name) }
      if filled(due) [#if filled(name) [, ]due #due]
      if filled(requirements) { block(above: 5pt, below: 0pt, text(weight: "regular", requirements)) }
    })
  }
}).filter(filled)

#let party(role) = kit.entries(
  ([Company:], kit.value(qm.ink(d.at(role), "company"), lines: 1)),
  ([Notice Address:], kit.value(qm.ink(d.at(role), "notice_address"), lines: 2)),
)

#let (starts, ends) = sow.sow_term
#if starts != none and ends != none and ends < starts {
  qm.warn("statement_of_work.sow_term.ends", "The SOW ends before it starts.")
}
#if starts != none and d.effective != none and starts < d.effective {
  qm.warn("statement_of_work.sow_term.starts", "The work starts before the Effective Date, so the agreement does not cover its first days.")
}
#for row in sow.deliverables {
  if row.due != none and ((starts != none and row.due < starts) or (ends != none and row.due > ends)) {
    qm.warn(row.at("$path") + "due", "This deliverable is due outside the SOW Term.")
  }
}
#for row in sow.deliverables {
  if denied(row.name) and (row.requirements != "" or row.due != none) {
    qm.warn(row.at("$path") + "name", "This row names no deliverable but describes one. Name it, or clear the rest of the row.")
  }
}
#if sow.acceptance.value == "required" and sow.deliverables.any(row => denied(row.name)) {
  qm.warn("statement_of_work.acceptance.value", "There is no deliverable to accept. Choose not required, or list what the provider hands over.")
}

#let increased = d.key_terms.increased_claims
#if increased.value in ("multiple_of_fees", "fixed_amount") {
  if denied(increased.claims) {
    qm.warn("key_terms.increased_claims.claims", "These claims have a cap, but this says there are none. Name them, or choose None under Increased Claims.")
  }
  let general = d.key_terms.general_cap
  // Multiples compare with each other, and with an amount once the fee is a fixed one.
  let alike = general.value == increased.value
  let fee = if alike { 1 } else if sow.fees.value == "fixed" { sow.fees.amount }
  let (least, most) = (general, increased).map(held => {
    if held.value == "fixed_amount" { held.amount } else if held.value == "multiple_of_fees" and none not in (held.multiple, fee) { held.multiple * fee }
  })
  if none not in (least, most) and most <= least {
    let figure(cap) = if alike and increased.value == "multiple_of_fees" { money-kit.quantity(cap) + "× the Fees" } else { money(cap) }
    qm.warn(
      "key_terms.increased_claims." + if increased.value == "fixed_amount" { "amount" } else { "multiple" },
      "The Increased Cap Amount, " + figure(most) + ", is not more than the General Cap Amount, " + figure(least) + ". Raise it, or choose None under Increased Claims.",
    )
  }
}

#let names = (d.customer, d.provider).map(party => qm.ink(party, "company"))

#show: kit.sheet.with(
  paper: d.paper,
  title: "Professional Services Agreement",
  author: (d.customer, d.provider).map(party => qm.str(party.company)),
  running-title: [Professional Services Agreement],
  running-note: names.filter(filled).join[ and ],
)

#kit.title(parties: names)[Professional Services Agreement]

#kit.key-terms(
  kit.term([This Cover Page])[
    This Cover Page names *Customer* and *Provider* and holds their first statement of work (*SOW*) and the *Key Terms* between them. It incorporates the *Standard Terms* printed after it: Common Paper’s #link(source-url)[Professional Services Agreement, Version 1.1]. Each row below settles something the Standard Terms leave to the parties, and names the main sections it bears on.
  ],
  kit.term([Customer], whole: true, note: used([Who receives the Services], [Sections 1.1, 12.8]), anchor: <customer>, party("customer")),
  kit.term([Provider], whole: true, note: used([Who performs the Services], [Sections 1.1, 12.8]), anchor: <provider>, party("provider")),
  kit.term(
    [Effective Date],
    whole: true,
    note: used([When this Agreement starts], [Section 5.1]),
    anchor: <effective-date>,
    kit.value(qm.ink(d, "effective", kit.date), lines: 1),
  ),
)

#kit.section[Statement of Work]

#kit.key-terms(
  kit.term(
    [Services],
    note: used([What Provider will do], [Sections 1.1, 13.17]),
    kit.value(qm.ink(sow, "services"), lines: 3),
  ),
  kit.term([SOW Term], whole: true, note: used([When the Services are performed], [Sections 5.1, 6.4]), anchor: <sow-term>, kit.entries(
    ([Starts:], kit.value(qm.ink(sow, "sow_term.starts", kit.date), lines: 1)),
    ([Ends:], kit.value(qm.ink(sow, "sow_term.ends", kit.date), lines: 1)),
  )),
  kit.term(
    [Deliverables],
    note: used([What Provider hands over, and the requirements each must meet], [Sections 1.4, 2.1, 6.3]),
    anchor: <deliverables>,
    kit.value(deliverables.join(), lines: 4, hint: [Each Deliverable with its requirements and the day it is due. Write None if there are none.]),
  ),
  kit.term(
    [Acceptance],
    whole: true,
    note: used([Whether Customer may reject a Deliverable, and how long each party has], [Section 1.4]),
    anchor: <acceptance>,
    {
      let period(name) = days(
        if sow.acceptance.value == "required" { sow.acceptance.at(name) },
        answer("statement_of_work.acceptance", "required", name),
      )
      kit.options(
        choice("statement_of_work.acceptance", "required")[
          Deliverables are subject to Section 1.4 (Acceptance).#open("statement_of_work.acceptance", "required")[ The *Rejection Period* is #period("rejection_days") from each delivery, resubmissions included. The *Resubmission Period* is #period("resubmission_days") from Customer’s notice of rejection.]
        ],
        choice("statement_of_work.acceptance", "not_required")[Deliverables are not subject to Section 1.4 (Acceptance).],
      )
    },
  ),
  kit.term(
    [Time of Assignment],
    whole: true,
    note: used([When a Deliverable becomes Customer’s], [Section 2.1]),
    anchor: <time-of-assignment>,
    kit.options(
      choice("statement_of_work.time_of_assignment", "on_payment")[When Customer has paid all Fees under this SOW.],
      choice("statement_of_work.time_of_assignment", "on_delivery")[When Provider delivers the Deliverable.],
      choice("statement_of_work.time_of_assignment", "other")[Another time#open("statement_of_work.time_of_assignment", "other", otherwise: [.])[: #kit.value(answer("statement_of_work.time_of_assignment", "other", "when"), width: 200pt)]],
    ),
  ),
  kit.term(
    [Use of Third-Party Materials],
    whole: true,
    note: used([Whether Deliverables may contain others’ work], [Section 2.4]),
    kit.options(
      choice("statement_of_work.third_party_materials", "allowed")[Allowed, once Customer authorizes them in writing.],
      choice("statement_of_work.third_party_materials", "not_allowed")[Not allowed.],
    ),
  ),
  kit.term([Fees], whole: true, note: used([What Customer pays, before taxes], [Sections 4.1, 4.2]), anchor: <fees>, {
    let fees = "statement_of_work.fees"
    let amount(id, name) = kit.value(answer(fees, id, name, format: money), width: 90pt)
    let limited = sow.fees.value == "" or answer(fees, "hourly", "limit") != none
    kit.options(
      choice(fees, "fixed")[A fixed fee#open(fees, "fixed")[ of #amount("fixed", "amount")].],
      choice(fees, "hourly")[An hourly rate#open(fees, "hourly")[ of #amount("hourly", "rate")#if limited [, up to a total of #amount("hourly", "limit")]].],
      choice(fees, "monthly")[A monthly fee#open(fees, "monthly")[ of #amount("monthly", "monthly_fee")].],
      choice(fees, "other")[Another way#open(fees, "other", otherwise: [.])[: #kit.value(answer(fees, "other", "terms"), width: 200pt)]],
    )
    block(above: 9pt, below: 0pt)[Amounts on this Cover Page are in #kit.value(if filled(sow.currency) { qm.ink(sow, "currency") }, width: 40pt)#if not filled(sow.currency) [ (U.S. dollars if left blank)] unless the amount names another currency.]
  }),
  kit.term(
    [Invoices],
    whole: true,
    note: used([When Provider sends them], [Section 4.1]),
    kit.value(qm.ink(sow, "invoicing"), lines: 2),
  ),
  kit.term([Payment Period], whole: true, note: used([How long Customer has to pay], [Sections 4.2, 4.4]), anchor: <payment-period>)[
    #days(sow.payment_days, qm.ink(sow, "payment_days")) from the date of the invoice.
  ],
  kit.term(
    [Customer Obligations],
    whole: true,
    note: used([What Provider needs from Customer], [Section 1.6]),
    anchor: <customer-obligations>,
    written("statement_of_work.customer_obligations", lines: 2),
  ),
  kit.term(
    [Insurance Minimums],
    whole: true,
    note: used([The coverage each party carries], [Section 10.1]),
    anchor: <insurance-minimums>,
    written("statement_of_work.insurance_minimums", lines: 2),
  ),
)

#kit.section[Key Terms]

#kit.key-terms(
  kit.term([Governing Law], whole: true, note: [Section 12.3], anchor: <governing-law>, written("key_terms.governing_law", hint: none)),
  kit.term([Chosen Courts], whole: true, note: [Section 12.3], anchor: <chosen-courts>, written("key_terms.chosen_courts", hint: none)),
  kit.term(
    [General Cap Amount],
    whole: true,
    note: used([The most a party can owe for claims not named below], [Section 8.1]),
    anchor: <general-cap>,
    cap("key_terms.general_cap"),
  ),
  kit.term(
    [Increased Claims],
    whole: true,
    note: used([Claims under a higher cap], [Sections 8.1, 8.3]),
    anchor: <increased-claims>,
    if increased.value == "none" {
      kit.value(qm.region("key_terms.increased_claims.value")[None])
    } else if increased.value == "" {
      kit.value(none, lines: 2, hint: [Write None if there are none.])
    } else {
      written("key_terms.increased_claims.claims", lines: 2, hint: none)
    },
  ),
  kit.term(
    [Increased Cap Amount],
    whole: true,
    note: used([The most a party can owe for Increased Claims], [Section 8.1]),
    anchor: <increased-cap>,
    cap(
      "key_terms.increased_claims",
      choice("key_terms.increased_claims", "none")[None, as there are no Increased Claims.],
    ),
  ),
  kit.term(
    [Unlimited Claims],
    whole: true,
    note: used([Claims under no cap], [Section 8.3]),
    anchor: <unlimited-claims>,
    written("key_terms.unlimited_claims", lines: 2),
  ),
  kit.term(
    [Provider Covered Claims],
    whole: true,
    note: used([Claims by others that Provider defends Customer against], [Section 9.1]),
    anchor: <provider-claims>,
    written("key_terms.provider_covered_claims", lines: 2),
  ),
  kit.term(
    [Customer Covered Claims],
    whole: true,
    note: used([Claims by others that Customer defends Provider against], [Section 9.2]),
    anchor: <customer-claims>,
    written("key_terms.customer_covered_claims", lines: 2),
  ),
  kit.term(
    [Additional Warranties],
    whole: true,
    note: used([Promises beyond the standard ones], [Section 6.1]),
    anchor: <additional-warranties>,
    written("key_terms.additional_warranties"),
  ),
  kit.term(
    [Customer Policies],
    whole: true,
    note: used([Customer’s rules for Provider], [Section 1.1]),
    anchor: <customer-policies>,
    written("key_terms.customer_policies"),
  ),
  kit.term(
    [Security Policy],
    whole: true,
    note: used([The policy Provider follows], [Section 3.2]),
    anchor: <security-policy>,
    written("key_terms.security_policy", hint: [Write None if there is none.]),
  ),
  kit.term(
    [DPA],
    whole: true,
    note: used([The parties’ data processing agreement], [Section 3.1]),
    anchor: <dpa>,
    written("key_terms.dpa", hint: [Write None if there is none.]),
  ),
  kit.term(
    [Other Termination Rights],
    whole: true,
    note: used([Ways to end early beyond the standard ones], [Section 5.3]),
    written("key_terms.termination_rights"),
  ),
)

#kit.signatures(
  ([CUSTOMER], [PROVIDER]),
  lead: [By signing this Cover Page, each party agrees to the SOW and the Key Terms above and to the Standard Terms that follow, as of the Effective Date.],
  kit.signature-row([Signature], height: 36pt),
  ..(
    ([Print Name], "name"),
    ([Title], "title"),
    ([Company], "company"),
  ).map(((label, part)) => kit.signature-row(label, qm.ink(d.customer, part), qm.ink(d.provider, part))),
  kit.signature-row([Date], qm.ink(d.customer, "signed", kit.date), qm.ink(d.provider, "signed", kit.date)),
)

#kit.attribution[The wording of this Cover Page was written for the Quillmark Gallery. Common Paper wrote the Standard Terms only, and has not reviewed or endorsed this Cover Page.]

#pagebreak()

#kit.standard-terms(
  read("assets/standard-terms.md"),
  part: [Standard Terms],
  anchors: (
    "Customer": <customer>,
    "Provider": <provider>,
    "Effective Date": <effective-date>,
    "SOW Term": <sow-term>,
    "Deliverable": <deliverables>,
    "Deliverables": <deliverables>,
    "Rejection Period": <acceptance>,
    "Resubmission Period": <acceptance>,
    "Time of Assignment": <time-of-assignment>,
    "Fees": <fees>,
    "Payment Period": <payment-period>,
    "Customer Obligations": <customer-obligations>,
    "Insurance Minimums": <insurance-minimums>,
    "Governing Law": <governing-law>,
    "Chosen Courts": <chosen-courts>,
    "General Cap Amount": <general-cap>,
    "Increased Claims": <increased-claims>,
    "Increased Cap Amount": <increased-cap>,
    "Unlimited Claims": <unlimited-claims>,
    "Provider Covered Claim": <provider-claims>,
    "Provider Covered Claims": <provider-claims>,
    "Customer Covered Claim": <customer-claims>,
    "Customer Covered Claims": <customer-claims>,
    "Additional Warranties": <additional-warranties>,
    "Customer Policies": <customer-policies>,
    "Security Policy": <security-policy>,
    "DPA": <dpa>,
  ),
)

#kit.attribution[Common Paper #link(source-url)[Professional Services Agreement (Version 1.1)], used under #link(licence-url)[CC BY 4.0], wording unchanged.]
