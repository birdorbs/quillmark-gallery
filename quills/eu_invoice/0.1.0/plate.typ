#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit
#import "@local/cards-kit:0.1.0": qr, qr-modules
#import "words.typ": english, languages
#import "epc.typ"

#let d = qm.data
#let words = languages.at(d.language, default: english)

// DIN 5008 form B: the text's margins, and the marks a sheet is folded and punched at.
#let margin = (left: 25mm, right: 20mm)
#let folds = (105mm, 210mm)
#let punch = 148.5mm

// The code's side, its white border included: room for the largest code the guideline allows.
#let code-side = 32mm

// The window, narrowed so an address keeps clear of its right edge when the sheet slides.
#let window = (width: 81mm)

// Four facts under the window, the third on the line where the amount due and the totals start.
#let gap = 2 * kit.unit
#let lead = 15 * kit.unit
#let tail = (kit.aside - gap) / 2
#let fact-columns = (lead, 100% - lead - kit.aside - 2 * gap, tail, tail)

// Figures

#let currency = if d.currency != "" { d.currency } else { "EUR" }
#let style = words.numbers
#let money = kit.money.with(currency: currency, style: style)
#let itemised = d.items.len() > 0
#let seller = qm.str(d.from.name)

// What an item is taxed at: its rate, or the treatment that puts no VAT on it. Blank is no answer.
#let taxed-at(row) = if row.vat_treatment not in ("", "taxable") { row.vat_treatment } else if row.vat_rate == none { "" } else { float(row.vat_rate) }
#let rates = d.items.map(taxed-at)
#let amounts = kit.line-amounts(d.items, currency: currency)
#let owed = kit.sums-by-rate(amounts, rates, currency: currency, discount-rate: d.discount_rate, paid: d.amount_paid)

#let untaxed = rates.dedup().filter(rate => type(rate) == str and rate != "")
#let taxed = rates.any(rate => type(rate) == float and rate > 0)
#let mark(treatment) = super[#(untaxed.position(it => it == treatment) + 1)]
#let vat-cell(rate, untaxed: _ => [–]) = if rate == "" { none } else if type(rate) == str { box[#untaxed(rate)#mark(rate)] } else {
  kit.percent(rate, style: style)
}

// Dates

#let day(date) = if date != none { date.display(words.date) }
#let due = kit.due-date(d.issued, d.terms)
#let supplied = if d.supply.value == "completed" {
  kit.fact(qm.region("supply.value", words.supplied), {
    if d.supply.from != none and d.supply.until != none [#qm.ink(d, "supply.from", words.date) – ]
    qm.ink(d, "supply.until", words.date)
  })
} else if d.supply.value == "advance_payment" {
  if d.supply.received != none {
    kit.fact(qm.region("supply.value", words.advance), qm.ink(d, "supply.received", words.date))
  } else { kit.fact(words.supplied, qm.region("supply.value", words.advance-open)) }
} else if d.supply.value == "on_invoice_date" and itemised {
  kit.fact(words.supplied, qm.region("supply.value", day(d.issued)))
}

// Payment

#let payee = if d.payment.account_holder != "" { qm.str(d.payment.account_holder) } else { seller }
#let account = kit.iban(qm.str(d.payment.iban))
#let bic = upper(qm.str(d.payment.bic).replace(" ", ""))
#let iban-fault = if account != none { epc.iban-fault(account) }
#let bic-fault = if account != none and iban-fault == none { epc.bic-fault(bic, account) }
#let code = if account != none and iban-fault == none and bic-fault == none and epc.payable(payee, owed.balance, currency) {
  epc.payload(payee, account, bic, owed.balance, qm.str(d.number))
}

#if iban-fault != none { qm.warn("payment.iban", iban-fault) }
#if bic-fault != none { qm.warn("payment.bic", bic-fault) }

// The provision an item goes untaxed under belongs to one treatment, the first of these on the page.
#let provision = d.exemption_reference
#let provided = ("exempt", "small_business", "outside_scope").find(it => it in untaxed)

// What the directive asks for and the writer has left out, once there is something to bill

#if itemised {
  for (field, value, warning) in (
    ("number", d.number, "A VAT invoice needs its own number."),
    ("from.name", d.from.name, "A VAT invoice states the seller's full name."),
    ("from.address", d.from.address, "A VAT invoice states the seller's full address."),
    ("bill_to.name", d.bill_to.name, "A VAT invoice states the customer's full name."),
    ("bill_to.address", d.bill_to.address, "A VAT invoice states the customer's full address."),
  ) {
    if qm.str(value).trim() == "" { qm.warn(field, warning) }
  }
  if d.issued == none { qm.warn("issued", "Type the invoice date. The due date counts from it.") }
  if d.terms.value == "" { qm.warn("terms.value", "Choose the payment terms, or the page prints no due date.") }
  if d.terms.value == "other" and d.terms.days == none {
    qm.warn("terms.days", "Type the number of days, or the page prints no due date.")
  }
  if d.supply.value == "advance_payment" and d.supply.received != none and d.amount_paid == 0 {
    qm.warn("amount_paid", "The advance payment has arrived, so type here what was paid. Until then the page asks for the whole amount.")
  }
  for row in d.items {
    let at(key) = row.at("$path") + key
    if row.description == "" { qm.warn(at("description"), "Say what this item is.") }
    if taxed-at(row) == "" {
      qm.warn(at("vat_rate"), "Type the VAT rate of this item, or choose the VAT treatment that puts none on it.")
    } else if type(taxed-at(row)) == str and row.vat_rate != none and row.vat_rate > 0 {
      qm.warn(at("vat_rate"), "This item's VAT treatment adds no VAT, so the rate is not used. Clear it, or set the treatment to taxable.")
    }
  }
  // A seller all of whose items are exempt or out of scope may have no VAT number to state.
  if d.from.tax_id == "" and rates.any(rate => rate not in ("exempt", "small_business", "outside_scope")) {
    qm.warn("from.tax_id", "A VAT invoice states the seller's VAT number.")
  }
  if d.bill_to.tax_id == "" and untaxed.any(it => it in ("reverse_charge", "intra_community_supply")) {
    qm.warn("bill_to.tax_id", "A reverse charge or an intra-Community supply needs the customer's VAT number.")
  }
  if provision != "" and provided == none {
    qm.warn("exemption_reference", "This is not printed, since no item is exempt, small_business or outside_scope. Set that treatment on the items it applies to.")
  }
  let representative = (name: "full name", address: "full address", tax_id: "VAT number")
  let missing = representative.pairs().filter(((key, _)) => qm.str(d.tax_representative.at(key)).trim() == "")
  if missing.len() < representative.len() {
    for (key, what) in missing { qm.warn("tax_representative." + key, "The invoice states the tax representative's " + what + ".") }
  }
}
#if d.supply.value == "" {
  if itemised { qm.warn("supply.value", "Say when the supply was made.") }
} else if d.supply.value == "completed" {
  let (from, until) = (d.supply.from, d.supply.until)
  if until == none {
    if itemised { qm.warn("supply.until", "Type the day the supply was completed.") }
  } else {
    if from != none and from > until { qm.warn("supply.from", "The first day is after the day the supply was completed.") }
    if d.issued != none and until > d.issued { qm.warn("supply.until", "This day is after the invoice date.") }
  }
} else if d.supply.value == "advance_payment" and d.supply.received != none and d.issued != none and d.supply.received > d.issued {
  qm.warn("supply.received", "This day is after the invoice date. Leave it blank if the payment has not arrived.")
}

#let national = d.national_vat
#if national.currency != "" and national.exchange_rate == none {
  qm.warn("national_vat.exchange_rate", "Type the exchange rate, so the page can print the VAT in this currency.")
}
#if national.currency == "" and national.exchange_rate != none {
  qm.warn("national_vat.currency", "Choose the currency this exchange rate is for, so the page can print the VAT in it.")
}

// Page

// A name of more letters than these takes the smaller size at the head of the page, and a return
// address of more letters two lines.
#let long-name = seller.clusters().len() > 36
#let return-room = 60

#show: kit.sheet.with(
  paper: "a4",
  margin: margin,
  lang: words.lang,
  title: words.invoice + if d.number != "" { " " + qm.str(d.number) },
  author: seller,
  sender: qm.ink(d, "from.name"),
  running-title: [#words.invoice #qm.ink(d, "number")],
  page-label: words.page,
)

#kit.window-head(
  kit.masthead(
    words.invoice,
    number: kit.lines(qm.ink(d, "number"), if d.self_billed { qm.region("self_billed", words.self-billing) }),
    name: text(size: if long-name { kit.size.lead } else { kit.size.name }, qm.ink(d, "from.name")),
    initials: kit.initials(seller),
    mark: qm.image.with(d.from, "logo", decorative: true),
    details: if d.from.tax_id != "" [#words.vat-number #qm.ink(d, "from.tax_id")],
  ),
  kit.party(d.bill_to, keys: ("attention", "address"), tone: kit.palette.text),
  window: window,
  placed-band: true,
  return-line: if d.bill_to.name != "" {
    let street = qm.str(d.from.address).split("\n").map(line => line.trim()).filter(line => line != "").join(" · ")
    qm.ink(d, "from.name")
    if street != none {
      if (seller + street).clusters().len() > return-room { linebreak() } else [ · ]
      qm.region("from.address", street)
    }
  },
  beside: if itemised {
    kit.amount-due(owed.balance, money, currency: currency, settled: owed.paid > 0, labels: (due: words.amount-due, credit: words.credit, settled: words.settled))
    if owed.balance > 0 {
      kit.facts(
        kit.fact(words.due, qm.region("terms.value", day(due))),
        kit.fact(words.terms, qm.region("terms.value", kit.terms-words(d.terms, receipt: words.receipt, net: words.net))),
      )
    }
  },
)

#let dated = (kit.fact(words.issued, qm.ink(d, "issued", words.date)), supplied).filter(fact => fact != none)
#kit.facts(
  // Where a date is missing the other takes its room, and the rest keep to their lines.
  columns: if dated.len() == 2 { fact-columns } else { (100% - kit.aside - gap, tail, tail) },
  ..if dated.len() > 0 { dated } else { (box(),) },
  kit.fact(words.reference, qm.ink(d, "reference")),
  kit.fact(words.buyer-vat, qm.ink(d, "bill_to.tax_id")),
)

#for (y, length) in (..folds.map(y => (y, 4mm)), (punch, 6mm)) {
  place(top + left, dx: 5mm - margin.left, dy: y - 0.7in, pdf.artifact(line(length: length, stroke: kit.rule.light)))
}

// The foot

#let contact = kit.lines(qm.ink(d, "from.email"), qm.ink(d, "from.phone"), qm.ink(d, "from.website"))
#let registration = if d.from.registration != "" {
  text(size: kit.size.small, fill: kit.palette.muted, qm.ink(d, "from.registration"))
}
#let account-line = if account != none [IBAN #qm.region("payment.iban", account.printed)]
#let paying = if account != none and (not itemised or owed.balance > 0) {
  kit.fact(words.payment, kit.lines(
    if d.payment.account_holder != "" { strong(qm.ink(d, "payment.account_holder")) },
    account-line,
    if bic != "" [BIC #qm.region("payment.bic", bic)],
    qm.ink(d, "payment.bank"),
    if d.number != "" [#words.quote#qm.ink(d, "number")],
  ))
}
#let scanning = if code != none {
  // The dark squares, not the white border round them, line up with the label and the margin.
  // The border starts under the label, which `fact` sets one unit above.
  let border = 4 * code-side / qr-modules(code)
  let ink = code-side - 2 * border
  let raised = kit.unit - 1pt
  kit.fact(box(width: ink, words.scan), box(width: ink, height: ink + border - raised, move(dx: -border, dy: -raised, qm.region(
    "payment.iban",
    qr(code, side: code-side, alt: words.code, field: "payment.iban"),
  ))))
}
// A long letterhead hands its e-mail address and telephone number to the payment's column, so the
// foot stays low and a short invoice keeps to one page. The IBAN prints on one line.
#let foot = context {
  let middle = if code == none { kit.aside } else { calc.min(210pt, calc.max(160pt, measure(account-line).width + 1pt)) }
  let laid(moved) = kit.foot(
    columns: (1fr, middle, auto),
    kit.fact(words.seller, {
      kit.party(d.from, keys: ("address",))
      kit.lines(none, if not moved { contact }, registration)
    }),
    if moved { kit.stacked(paying, kit.fact(words.questions, contact)) } else { paying },
    scanning,
  )
  let height(moved) = measure(width: page.width - margin.left - margin.right, laid(moved)).height
  laid(height(true) < height(false))
}

// The mentions, one line each, and the customer's note

#let wording = (
  reverse_charge: words.reverse-charge,
  intra_community_supply: words.intra-community,
  exempt: words.exempt,
  small_business: words.small-business,
  outside_scope: words.outside-scope,
)
#let mention(treatment) = {
  let first = d.items.at(rates.position(rate => rate == treatment))
  kit.claim(first, "vat_treatment", [#mark(treatment) #strong(wording.at(treatment))])
  if provision != "" and treatment == provided [#strong(", ")#strong(qm.ink(d, "exemption_reference"))]
}
#let rounding = if owed.discount != 0 and owed.groups.len() > 1 { words.rounding-discount } else if owed.tax != 0 { words.rounding }
#let mentions = kit.lines(
  if d.cash_accounting { qm.region("cash_accounting", strong(words.cash-accounting)) },
  ..untaxed.map(mention),
  if rounding != none { text(size: kit.size.small, fill: kit.palette.muted, rounding(currency == "JPY")) },
)

#let remarks = kit.stacked(
  kit.fact(words.mentions, mentions),
  kit.fact(words.representative, {
    kit.party(d.tax_representative, keys: ("address",))
    if d.tax_representative.tax_id != "" { parbreak(); [#words.vat-number #qm.ink(d, "tax_representative.tax_id")] }
  }),
  kit.fact(words.notes, d.at("$body", default: "")),
)

#v(5 * kit.unit)

#kit.items-table(
  d.items,
  kit.description-column(heading: words.description),
  kit.quantity-column(heading: words.quantity, style: style),
  kit.money-column(words.unit-price, "rate", money, exact: true),
  kit.column(words.vat, width: kit.widths.quantity, align: right, (row, i) => {
    kit.claim(row, if type(rates.at(i)) == float { "vat_rate" } else { "vat_treatment" }, vat-cell(rates.at(i)))
  }),
  kit.amount-column(amounts, money, heading: words.amount),
  closing: grid(
    columns: (1fr, auto),
    column-gutter: 4 * kit.unit,
    remarks,
    if itemised {
      kit.taxed-totals(
        owed,
        money,
        style: style,
        label: group => if group.rate == "" [–] else { vat-cell(group.rate, untaxed: it => words.untaxed.at(it)) },
        headings: (rate: words.rate, base: words.base, tax: words.tax, sum: words.sum),
        labels: (
          subtotal: words.subtotal, discount: words.discount, total: if taxed { words.total-taxed } else { words.total },
          paid: words.paid, balance: words.balance, credit: words.credit,
        ),
        if national.currency != "" and national.exchange_rate != none {
          kit.total-row(
            (words.vat-in)(national.currency),
            qm.region("national_vat.exchange_rate", kit.money(owed.tax * national.exchange_rate, currency: national.currency, style: style)),
          )
        },
      )
    },
  ),
  foot: foot,
  airy: false,
)
