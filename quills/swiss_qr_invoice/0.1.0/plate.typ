#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit
#import "words.typ": country-name, english, languages
#import "bill.typ"
#import "slip.typ"

#let d = qm.data
#let words = languages.at(d.language, default: english)

// Where the address begins in the window of a Swiss envelope, from the paper's left edge, and the
// window's other measures. On the right it shares its left edge with the totals.
#let address-at = (right: 118mm, left: 22mm)
#let window = (top: 45mm, height: 45mm, inset: 5mm, lead: 15mm, width: kit.aside + 5mm)
#let margin = (left: address-at.left, right: 210mm - address-at.right - kit.aside)

// Figures

#let currency = if d.currency != "" { d.currency } else { "CHF" }
#let style = "swiss"
#let money = kit.money.with(currency: currency, style: style, symbol: false)
#let itemised = d.items.len() > 0
#let seller = qm.str(d.from.name)

#let amounts = kit.line-amounts(d.items, currency: currency)
#let rates = d.items.map(row => if row.vat_rate == none { "" } else { float(row.vat_rate) })
#let taxed = rates.any(rate => rate != "")
#let owed = kit.sums-by-rate(amounts, rates, currency: currency, discount-rate: d.discount_rate, paid: d.amount_paid)
#let vat-cell(rate) = if rate == "" [–] else { kit.percent(rate, style: style) }

#if itemised {
  if d.from.tax_id != "" {
    for row in d.items.filter(row => row.vat_rate == none) {
      qm.warn(row.at("$path") + "vat_rate", "Type the VAT rate of this item, or 0 if no VAT is due on it.")
    }
  } else if owed.tax != 0 {
    qm.warn("from.tax_id", "Only a business registered for VAT may charge it, and its invoices state its VAT number.")
  }
  if d.supply.value == "completed" and d.supply.until == none {
    qm.warn("supply.until", "Type the day the supply was completed.")
  }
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
  kit.fact(qm.region("supply.value", words.advance), qm.ink(d, "supply.received", words.date))
} else if d.supply.value == "on_invoice_date" and itemised {
  kit.fact(words.supplied, qm.region("supply.value", day(d.issued)))
}

// The payment part. It prints only where it can be paid; what stands in its way is said at the field.

#let holder = if d.payment.account_holder != "" { "payment.account_holder" } else { "from.name" }
#let creditor = bill.party(d.from, name: if d.payment.account_holder != "" { bill.plain(d.payment.account_holder) })
#let debtor = bill.party(d.bill_to)
#let account = kit.iban(qm.str(d.payment.iban))
#let reference = bill.reference-text(d.payment.reference)
#let message = if d.payment.message != "" { bill.plain(d.payment.message) } else if reference == "" and d.number != "" {
  words.invoice + " " + bill.plain(d.number)
} else { "" }

#let asked = d.payment.open_amount or (itemised and owed.balance > 0)
#let faults = if asked {
  if account == none {
    (("payment.iban", "Type the account's IBAN. Without it the page prints no payment part."),)
  } else {
    let faults = (
      ("payment.iban", bill.account-fault(account, currency)),
      ("payment.message", bill.message-fault(message)),
      ..bill.party-faults(creditor).pairs().map(((key, fault)) => (if key == "name" { holder } else { "from." + key }, fault)),
      if not d.payment.open_amount and not bill.payable(owed.balance) {
        ("items", "A QR-bill asks for at most 999 999 999.99, so the page prints no payment part.")
      },
    )
    if faults.first().last() == none { faults.push(("payment.reference", bill.reference-fault(reference, account))) }
    faults.filter(fault => fault != none and fault.last() != none)
  }
} else { () }

#let debtor-faults = if asked and d.bill_to.name != "" { bill.party-faults(debtor) } else { (:) }
#let debtor = if d.bill_to.name != "" and debtor-faults.len() == 0 { debtor }

#for (field, fault) in faults { qm.warn(field, fault) }
#for (key, fault) in debtor-faults {
  qm.warn("bill_to." + key, fault + " Until then the customer is left to write their address on the payment part.")
}

#let payment = if asked and faults.len() == 0 {
  let amount = if not d.payment.open_amount { owed.balance }
  (
    payload: bill.payload(account, creditor, amount, currency, debtor, reference, message),
    account: account, reference: reference, message: message, message-typed: d.payment.message != "",
    creditor: creditor, holder: holder, debtor: debtor, amount: amount, currency: currency,
  )
}
#let held = payment != none and bill.fits(payment.payload)
#if payment != none and not held {
  qm.warn("payment.message", "The Swiss QR Code cannot hold this much. Shorten the message or the names.")
}

// Page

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

// An address on the page: the street, then the town, with the country where the letter crosses a border.
#let abroad = d.from.country != "" and d.bill_to.country != "" and upper(qm.str(d.from.country)) != upper(qm.str(d.bill_to.country))
#let road(record) = if record.street != "" or record.building_number != "" [#qm.ink(record, "street") #qm.ink(record, "building_number")]
#let place-name(record) = if record.postal_code != "" or record.town != "" [#qm.ink(record, "postal_code") #qm.ink(record, "town")]
#let country(record) = if abroad { qm.region(record.at("$path") + "country", country-name(upper(qm.str(record.country)), words.lang)) }
#let run(..parts) = parts.pos().filter(part => part != none and part != "").join([ · ])

// The seller's lines in the band take a smaller size where more than these letters are typed in them;
// a return line of more takes two.
#let band-room = 100
#let return-room = 60
#let seated = ("street", "building_number", "postal_code", "town")
#let contacts = ("email", "phone", "website")
#let letters(keys) = keys.map(key => qm.str(d.from.at(key)).clusters().len()).sum()
#let long(keys) = letters(keys) > return-room

#kit.window-head(
  kit.masthead(
    words.invoice,
    number: qm.ink(d, "number"),
    name: text(size: if seller.clusters().len() > 36 { kit.size.lead } else { kit.size.name }, qm.ink(d, "from.name")),
    initials: kit.initials(seller),
    mark: qm.image.with(d.from, "logo", decorative: true),
    details: text(size: if letters(seated + contacts) > band-room { kit.size.label } else { kit.size.small }, kit.lines(
      run(road(d.from), place-name(d.from), if place-name(d.from) != none { country(d.from) }, qm.ink(d, "from.tax_id")),
      run(..contacts.map(key => qm.ink(d.from, key))),
    )),
  ),
  kit.lines(
    if d.bill_to.name != "" { text(weight: "semibold", qm.ink(d, "bill_to.name")) },
    qm.ink(d, "bill_to.attention"),
    road(d.bill_to),
    place-name(d.bill_to),
    if place-name(d.bill_to) != none and abroad { upper(country(d.bill_to)) },
  ),
  return-line: if d.bill_to.name != "" {
    let place = run(if not long(seated) { road(d.from) }, place-name(d.from))
    if letters(("name", ..seated)) > return-room { kit.lines(qm.ink(d, "from.name"), place) } else { run(qm.ink(d, "from.name"), place) }
  },
  window: window + (left: address-at.at(d.window, default: address-at.right) - window.inset),
  field: "bill_to.name",
  beside: kit.stacked(
    if itemised {
      kit.amount-due(owed.balance, money, currency: currency, labels: (due: words.amount-due, credit: words.credit))
    },
    grid(
      columns: (1fr, 1fr),
      column-gutter: 2 * kit.unit,
      row-gutter: 2 * kit.unit,
      ..(
        kit.fact(words.issued, qm.ink(d, "issued", words.date)),
        if itemised and owed.balance > 0 { kit.fact(words.due, qm.region("terms.value", if due == d.issued { words.receipt } else { day(due) })) },
        supplied,
        kit.fact(words.reference, qm.ink(d, "reference")),
      ).filter(fact => fact != none),
    ),
  ),
)

#kit.items-table(
  d.items,
  kit.description-column(heading: words.description),
  kit.quantity-column(heading: words.quantity, style: style),
  kit.money-column(words.price, "rate", money, exact: true),
  ..if taxed {
    (kit.column(words.vat, width: kit.widths.quantity, align: right, (row, i) => kit.claim(row, "vat_rate", vat-cell(rates.at(i)))),)
  },
  kit.amount-column(amounts, money, heading: if taxed { words.net } else { words.amount }),
  closing: grid(
    columns: (1fr, auto),
    column-gutter: 4 * kit.unit,
    kit.fact(words.notes, d.at("$body", default: "")),
    if itemised {
      let labels = (
        subtotal: words.subtotal, discount: words.discount, total: [#words.total #currency],
        paid: words.paid, balance: [#words.balance #currency], credit: [#words.credit #currency],
      )
      if taxed {
        kit.taxed-totals(
          owed, money, style: style, labels: labels,
          label: group => vat-cell(group.rate),
          headings: (rate: words.rate, base: words.base, tax: words.tax),
        )
      } else {
        kit.totals(..kit.sum-rows(owed + (tax-rate: 0, settlement: 0), money, style: style, labels: labels))
      }
    },
  ),
)

// The payment part stands at the foot of this page where it fits, and of the next where it does not.
#if held {
  place(bottom, float: true, clearance: 5mm, kit.slip(slip.height, slip.slip(payment, words, perforated: d.payment.perforated)))
}
