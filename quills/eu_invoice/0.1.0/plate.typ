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
#let mark(treatment) = super[#(untaxed.position(it => it == treatment) + 1)]
#let vat-cell(rate) = if rate == "" { none } else if type(rate) == str { box[–#mark(rate)] } else { kit.percent(rate, style: style) }

// Dates

#let day(date) = if date != none { date.display(words.date) }
#let due = kit.due-date(d.issued, d.terms)
#let supplied = if d.supply.value == "completed" {
  kit.fact(qm.region("supply.value", words.supplied), {
    if d.supply.from != none and d.supply.until != none [#qm.ink(d, "supply.from", words.date) – ]
    qm.ink(d, "supply.until", words.date)
  })
} else if d.supply.value == "advance_payment" {
  kit.fact(qm.region("supply.value", words.advance), qm.ink(d, "supply.received", words.date))
} else if d.supply.value == "on_invoice_date" and itemised {
  kit.fact(words.supplied, qm.region("supply.value", day(d.issued)))
}

// Payment

#let holder = if d.payment.account_holder != "" { "payment.account_holder" } else { "from.name" }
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

// What the directive asks for and the writer has left out

#if itemised {
  for row in d.items {
    if taxed-at(row) == "" { qm.warn(row.at("$path") + "vat_rate", "Type the VAT rate of this item, or choose the VAT treatment that puts none on it.") }
  }
  if d.from.tax_id == "" { qm.warn("from.tax_id", "A VAT invoice states the seller's VAT number.") }
  if d.bill_to.tax_id == "" and untaxed.any(it => it in ("reverse_charge", "intra_community_supply")) {
    qm.warn("bill_to.tax_id", "A reverse charge or an intra-Community supply needs the customer's VAT number.")
  }
  if d.supply.value == "completed" and d.supply.until == none {
    qm.warn("supply.until", "Type the day the supply was completed.")
  }
  if d.supply.value == "" { qm.warn("supply.value", "Say when the supply was made.") }
}

#let national = d.national_vat
#if national.currency != "" and national.exchange_rate == none {
  qm.warn("national_vat.exchange_rate", "Type the exchange rate, so the page can print the VAT in this currency.")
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
    number: qm.ink(d, "number"),
    name: text(size: if long-name { kit.size.lead } else { kit.size.name }, qm.ink(d, "from.name")),
    initials: kit.initials(seller),
    mark: qm.image.with(d.from, "logo", decorative: true),
    details: if d.from.tax_id != "" [#words.vat-number #qm.ink(d, "from.tax_id")],
  ),
  kit.party(d.bill_to, keys: ("attention", "address"), tone: kit.palette.text),
  return-line: if d.bill_to.name != "" {
    let street = qm.str(d.from.address).split("\n").map(line => line.trim()).filter(line => line != "").join(" · ")
    qm.ink(d, "from.name")
    if street != none {
      if (seller + street).clusters().len() > return-room { linebreak() } else [ · ]
      qm.region("from.address", street)
    }
  },
  beside: if itemised {
    kit.amount-due(owed.balance, money, currency: currency, labels: (due: words.amount-due, credit: words.credit))
    if owed.balance > 0 {
      kit.facts(
        kit.fact(words.due, qm.region("terms.value", day(due))),
        kit.fact(words.terms, qm.region("terms.value", kit.terms-words(d.terms, receipt: words.receipt, net: words.net))),
      )
    }
  },
)

#kit.facts(
  columns: (1fr, 1.3fr, 1fr, 1fr),
  kit.fact(words.issued, qm.ink(d, "issued", words.date)),
  supplied,
  kit.fact(words.reference, qm.ink(d, "reference")),
  kit.fact(words.buyer-vat, qm.ink(d, "bill_to.tax_id")),
)

#for (y, length) in (..folds.map(y => (y, 4mm)), (punch, 6mm)) {
  place(top + left, dx: 5mm - margin.left, dy: y - 0.7in, pdf.artifact(line(length: length, stroke: kit.rule.light)))
}

// The mentions, one line each, and the customer's note

#let wording = (
  reverse_charge: words.reverse-charge,
  intra_community_supply: words.intra-community,
  exempt: if d.exemption_reference != "" [#words.exempt, #qm.ink(d, "exemption_reference")] else { words.exempt },
  margin_travel_agents: words.margin-travel-agents,
  margin_second_hand_goods: words.margin-second-hand-goods,
  margin_works_of_art: words.margin-works-of-art,
  margin_collectors_items: words.margin-collectors-items,
)
#let mentions = kit.lines(
  if d.self_billed { qm.region("self_billed", strong(words.self-billing)) },
  if d.cash_accounting { qm.region("cash_accounting", strong(words.cash-accounting)) },
  ..untaxed.map(it => {
    let first = d.items.at(rates.position(rate => rate == it))
    kit.claim(first, "vat_treatment", [#mark(it) #strong(wording.at(it))])
  }),
  if owed.groups.any(group => type(group.rate) == float and group.rate > 0) {
    text(size: kit.size.small, fill: kit.palette.muted, words.rounding)
  },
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
        label: group => vat-cell(group.rate),
        headings: (rate: words.rate, base: words.base, tax: words.tax),
        labels: (
          subtotal: words.subtotal, discount: words.discount, total: words.total,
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
  foot: kit.foot(
    columns: (5fr, 6fr, auto),
    kit.fact(words.seller, {
      kit.party(d.from, keys: ("address",))
      kit.lines(
        none,
        qm.ink(d, "from.email"),
        qm.ink(d, "from.phone"),
        qm.ink(d, "from.website"),
        text(size: kit.size.small, fill: kit.palette.muted, qm.ink(d, "from.registration")),
      )
    }),
    if account != none {
      kit.fact(words.payment, kit.lines(
        strong(qm.ink(d, holder)),
        [IBAN #qm.region("payment.iban", account.printed)],
        if bic != "" [BIC #qm.region("payment.bic", bic)],
        qm.ink(d, "payment.bank"),
        if d.number != "" [#words.quote#qm.ink(d, "number")],
      ))
    },
    if code != none {
      // The dark squares, not the white border round them, line up with the label and the margin.
      let border = 4 * code-side / qr-modules(code)
      let ink = code-side - 2 * border
      kit.fact(words.scan, box(width: ink, height: ink, move(dx: -border, dy: -border, qm.region(
        "payment.iban",
        qr(code, side: code-side, alt: words.code, field: "payment.iban"),
      ))))
    },
  ),
)
