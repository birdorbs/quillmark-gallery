#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit
#import "words.typ": country-name, english, languages
#import "bill.typ"
#import "slip.typ"

#let d = qm.data
#let words = languages.at(d.language, default: english)

// Where the address begins in the window of a Swiss envelope, from the paper's left edge, and the
// window's other measures: those a window on either side shows by every source the brief cites. On
// the right the address shares its left edge with the totals.
#let address-at = (right: 118mm, left: 22mm)
#let window = (top: 45mm, height: 39mm, inset: 5mm, width: kit.aside + 5mm)
#let margin = (left: address-at.left, right: 210mm - address-at.right - kit.aside)
#let left-window = d.window == "left"
// Keeps the amount due out of a left window, which can reach 120 mm across.
#let clear = if left-window { 4mm } else { 0mm }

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

// Dates

#let day(date) = if date != none { date.display(words.date) }
#let due = kit.due-date(d.issued, d.terms)
// A period within one year names the year once.
#let opening = if d.supply.value == "completed" and d.supply.from != none and d.supply.until != none and d.supply.from.year() == d.supply.until.year() {
  words.date.replace(regex("[ /]?\\[year\\]$"), "")
} else { words.date }
#let supplied = if d.supply.value == "completed" {
  kit.particular(qm.region("supply.value", words.supplied), {
    if d.supply.from != none and d.supply.until != none [#qm.ink(d, "supply.from", opening) – ]
    qm.ink(d, "supply.until", words.date)
  })
} else if d.supply.value == "advance_payment" {
  if d.supply.received != none {
    kit.particular(qm.region("supply.value", words.advance), qm.ink(d, "supply.received", words.date))
  } else { kit.particular(words.supplied, qm.region("supply.value", words.advance-open)) }
} else if d.supply.value == "on_invoice_date" and itemised {
  kit.particular(words.supplied, qm.region("supply.value", day(d.issued)))
}

// The payment part. It prints only where it can be paid; what stands in its way is said at the field.

#let holder = if d.payment.account_holder != "" { "payment.account_holder" } else { "from.name" }
#let creditor = bill.party(d.from, name: if d.payment.account_holder != "" { bill.plain(d.payment.account_holder) })
#let party-of-debtor = bill.party(d.bill_to)
#let account = kit.iban(bill.account-text(d.payment.iban))
#let reference = bill.reference-text(d.payment.reference)
#let message = if d.payment.message != "" { bill.plain(d.payment.message) } else if reference == "" and d.number != "" {
  if itemised { words.invoice + " " } + bill.plain(d.number)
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

#let debtor-faults = if asked and d.bill_to.name != "" { bill.party-faults(party-of-debtor) } else { (:) }
#let debtor = if d.bill_to.name != "" and debtor-faults.len() == 0 { party-of-debtor }

#for (field, fault) in faults { qm.warn(field, fault) }
#for (key, fault) in debtor-faults {
  qm.warn("bill_to." + key, fault + " Until then the customer is left to write their address on the payment part.")
}

// What an invoice states and the writer has left out, or got wrong, once there is something to bill

#let blank(value) = qm.str(value).trim() == ""
#let missing = if itemised {
  let supply = d.supply
  (
    if blank(d.number) { ("number", "Type the invoice's number. An invoice needs one, and it tells you which payment is for it.") },
    if d.issued == none { ("issued", "Type the invoice date. The due date counts from it.") },
    if blank(d.from.name) and faults.all(fault => fault.first() != "from.name") { ("from.name", "An invoice states the seller's name.") },
    if blank(d.bill_to.name) {
      if ("attention", "street", "building_number", "postal_code", "town").any(key => not blank(d.bill_to.at(key))) {
        ("bill_to.name", "Type the customer's name. Without it the payment part leaves the payer to write their address.")
      } else if d.from.tax_id != "" and owed.total > 400 {
        ("bill_to.name", "A VAT invoice names the customer, unless it is for CHF 400 or less.")
      }
    },
    if d.terms.value == "other" and d.terms.days == none { ("terms.days", "Type the number of days, or the page prints no due date.") },
    if d.terms.value == "" { ("terms.value", "Choose the payment terms, or the page prints no due date.") },
    ..d.items.map(row => if blank(row.description) { (row.at("$path") + "description", "Say what this item is.") }),
    ..if d.from.tax_id != "" {
      d.items.filter(row => row.vat_rate == none).map(row => (
        row.at("$path") + "vat_rate", "Type the VAT rate of this item, or 0 if no VAT is due on it.",
      ))
    } else if owed.tax != 0 {
      (("from.tax_id", "Only a business registered for VAT may charge it, and its invoices state its VAT number."),)
    },
    if supply.value == "" { ("supply.value", "Say when the supply was made.") },
    if supply.value == "completed" and supply.until == none { ("supply.until", "Type the day the supply was completed.") },
    if supply.value == "advance_payment" and supply.received != none and d.amount_paid == 0 {
      ("amount_paid", "The advance payment has arrived, so type here what was paid. Until then the page asks for the whole amount.")
    },
  )
} else { () }
#let impossible = (
  if d.supply.value == "completed" and d.supply.until != none {
    if d.supply.from != none and d.supply.from > d.supply.until {
      ("supply.from", "The first day is after the day the supply was completed.")
    } else if d.issued != none and d.supply.until > d.issued { ("supply.until", "This day is after the invoice date.") }
  },
  if d.supply.value == "advance_payment" and d.supply.received != none and d.issued != none and d.supply.received > d.issued {
    ("supply.received", "This day is after the invoice date. Leave it blank if the payment has not arrived.")
  },
  ..if asked {
    (("from", creditor), ("bill_to", party-of-debtor)).map(((record, party)) => if bill.house-number-in-street(party) {
      (record + ".street", "Type the house number in its own field.")
    })
  },
)
#for (field, message) in (missing + impossible).filter(it => it != none) { qm.warn(field, message) }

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

// A page with an open amount and nothing billed asks for a gift, which nobody owes: it is no invoice.
#let appeal = not itemised and d.payment.open_amount
#let word = if not appeal { words.invoice }

#show: kit.sheet.with(
  paper: "a4",
  margin: margin,
  lang: words.lang,
  title: (word, qm.str(d.number)).filter(it => it != none and it != "").join(" ", default: seller),
  author: seller,
  sender: qm.ink(d, "from.name"),
  running-title: [#word #qm.ink(d, "number")],
  page-label: words.page,
)

// An address on the page: the street, then the town, with the country where the letter crosses a border.
// Switzerland and Liechtenstein share one post.
#let post(record) = { let code = upper(qm.str(record.country)); if code == "LI" { "CH" } else { code } }
#let abroad = post(d.from) != "" and post(d.bill_to) != "" and post(d.from) != post(d.bill_to)
#let road(record) = if record.street != "" or record.building_number != "" [#qm.ink(record, "street") #qm.ink(record, "building_number")]
#let place-name(record) = if record.postal_code != "" or record.town != "" [#qm.ink(record, "postal_code") #qm.ink(record, "town")]
#let country(record) = if abroad { qm.region(record.at("$path") + "country", country-name(upper(qm.str(record.country)), words.lang)) }
#let run(..parts) = parts.pos().filter(part => part != none and part != "").join([ · ])

// The band holds a line or two of the seller's address and one of contacts. Of more than these letters
// the contacts move under the facts, as they do from a left window, which begins above the band's end.
#let band-room = 100
// A return line of more letters than these takes two.
#let return-room = 60
#let seated = ("street", "building_number", "postal_code", "town")
#let contacts = ("email", "phone", "website")
#let letters(keys) = keys.map(key => qm.str(d.from.at(key)).clusters().len()).sum()
#let long(keys) = letters(keys) > return-room
#let two-lined = long(("name", ..seated))
#let contact = run(..contacts.map(key => qm.ink(d.from, key)))
#let moved = left-window or letters(seated + contacts) > band-room

#kit.head({
  kit.window-head(
    kit.masthead(
      word,
      number: qm.ink(d, "number"),
      status: if itemised and owed.paid > 0 and owed.balance == 0 { qm.region("amount_paid", words.settled) },
      name: qm.ink(d, "from.name"),
      mark: qm.image.with(d.from, "logo", decorative: true),
      details: kit.lines(
        run(road(d.from), place-name(d.from), if place-name(d.from) != none { country(d.from) }),
        qm.ink(d, "from.tax_id"),
        if not moved { kit.lines(qm.ink(d, "from.email"), run(qm.ink(d, "from.phone"), qm.ink(d, "from.website"))) },
      ),
    ),
    kit.lines(
      if d.bill_to.name != "" { text(weight: "semibold", qm.ink(d, "bill_to.name")) },
      qm.ink(d, "bill_to.attention"),
      road(d.bill_to),
      place-name(d.bill_to),
      if place-name(d.bill_to) != none and abroad { upper(country(d.bill_to)) },
    ),
    return-line: if d.bill_to.name != "" {
      let place = run(if not long(seated) { road(d.from) }, place-name(d.from), if place-name(d.from) != none { country(d.from) })
      if two-lined { kit.lines(qm.ink(d, "from.name"), place) } else { run(qm.ink(d, "from.name"), place) }
    },
    window: window + (lead: if two-lined { 11mm } else { 8mm }, left: address-at.at(d.window, default: address-at.right) - window.inset),
    field: "bill_to.name",
    beside: pad(left: clear, kit.stacked(
      kit.particulars(
        kit.particular(if appeal { words.date-label } else { words.issued }, qm.ink(d, "issued", words.date)),
        supplied,
        kit.particular(words.reference, qm.ink(d, "reference")),
        if itemised and owed.balance > 0 {
          kit.particular(words.due, qm.region("terms.value", if due == d.issued { words.receipt } else { day(due) }))
        },
        if itemised { kit.amount-due(owed.balance, money, currency: currency, labels: (due: words.amount-due, credit: words.credit)) },
      ),
      if moved { kit.fact(words.questions, contact) },
    )),
  )
})

// The VAT column lends the price's heading some room.
#let shift = if taxed { 0.04in } else { 0in }

#kit.items-table(
  d.items,
  kit.description-column(heading: words.description),
  kit.quantity-column(heading: words.quantity, style: style),
  kit.money-column(words.price, "rate", money, exact: true, width: kit.widths.rate + shift),
  ..if taxed {
    (kit.column(words.vat, width: kit.widths.quantity - shift, align: right, (row, i) => kit.claim(row, "vat_rate", vat-cell(rates.at(i)))),)
  },
  kit.amount-column(amounts, money, heading: if taxed { words.net } else { words.amount }),
  closing: grid(
    columns: (1fr, auto),
    column-gutter: 4 * kit.unit,
    kit.stacked(
      if appeal { d.at("$body", default: "") } else { kit.fact(words.notes, d.at("$body", default: "")) },
      if itemised and owed.discount != 0 and owed.groups.len() > 1 {
        text(size: kit.size.small, fill: kit.palette.muted, words.rounding)
      },
    ),
    if itemised {
      let labels = (
        subtotal: words.subtotal, discount: words.discount, total: [#(if rates.any(rate => rate != "" and rate > 0) { words.total-taxed } else { words.total }) #currency],
        paid: words.paid, balance: [#words.balance #currency], credit: [#words.credit #currency],
      )
      if taxed and owed.groups.len() > 1 {
        kit.taxed-totals(
          owed, money, style: style, labels: labels,
          label: group => vat-cell(group.rate),
          headings: (rate: words.rate, base: words.base, tax: words.tax, sum: words.sum),
        )
      } else {
        let rows = kit.sum-rows(owed + (tax-rate: 0, settlement: 0), money, style: style, labels: labels).filter(row => row != none)
        // One rate says in one line what a table says of several.
        if taxed {
          let at = rows.position(row => row.kind in ("sum", "total"))
          let (rate, base, tax) = owed.groups.first()
          rows.insert(at, kit.total-row(
            [#words.vat #vat-cell(rate) #words.on #qm.region("items", money(base))],
            qm.region("items", money(tax)),
          ))
        }
        kit.totals(..rows)
      }
    },
  ),
)

// The payment part stands at the foot of this page where it fits, and of the next where it does not.
#if held {
  place(bottom, float: true, clearance: 9mm, kit.slip(slip.height, slip.slip(payment, words, perforated: d.payment.perforated)))
}
