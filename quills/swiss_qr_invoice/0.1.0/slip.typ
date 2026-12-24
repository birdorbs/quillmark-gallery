// The payment part and receipt of a QR-bill, 210 by 105 mm, drawn to the Swiss Implementation
// Guidelines for the QR-bill, version 2.4, chapter 3, and to the measures on pages 6, 7 and 15 of
// the Style Guide, version 1.1. Lengths are from the slip's top left corner.

#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit
#import "@local/cards-kit:0.1.0": qr, qr-modules

#let height = 105mm
#let _border = 5mm

// The payment part begins where the receipt ends.
#let _part = 62mm

#let _title = (y: _border, size: 11pt, line: 11pt)
#let _code = (x: _part + _border, y: 17mm, side: 46mm)
#let _information = (x: _part + 56mm, y: _border, width: 87mm, height: 85mm)
#let _amount = (x: _part + _border, y: 68mm, column: 15mm)
// Two of its 56 mm keep it clear of the amount.
#let _receipt = (x: _border, y: 12mm, width: 52mm, height: 54mm)
#let _receipt-amount = (y: 68mm, column: 12mm)
#let _acceptance = 82mm

// The fields a payer fills in by hand.
#let _open = (debtor: (65mm, 25mm), amount: (40mm, 15mm), receipt-debtor: (52mm, 20mm), receipt-amount: (30mm, 10mm))

// From a heading to the empty field under it.
#let _gap = 0.8mm

// Type sizes for a heading and a value, and the distance between lines, the recommended first. The
// smaller ones are for an address or a message that would not fit.
#let _sizes = (
  (heading: 8pt, value: 10pt, line: 11pt),
  (heading: 7.5pt, value: 9.5pt, line: 10.5pt),
  (heading: 7pt, value: 9pt, line: 10pt),
  (heading: 6.5pt, value: 8.5pt, line: 9.5pt),
  (heading: 6pt, value: 8pt, line: 9pt),
)
#let _receipt-sizes = (
  (heading: 6pt, value: 8pt, line: 9pt, street: true),
  (heading: 6pt, value: 8pt, line: 9pt, street: false),
  (heading: 6pt, value: 7pt, line: 8pt, street: false),
  (heading: 6pt, value: 6pt, line: 7pt, street: false),
)

#let _rule = 0.5pt + black
#let _corner = (length: 3mm, stroke: 0.75pt + black)

// Lines of one size or another stand the same distance apart.
#let _set(size, line, weight: "regular", body) = {
  set text(size: size, weight: weight, top-edge: 0.8 * line, bottom-edge: -0.2 * line)
  set par(leading: 0pt, spacing: 0pt)
  // Lets a run of characters longer than its line break.
  show regex("\S{28,}"): run => run.text.clusters().join(box())
  body
}
#let _heading(sizes, body) = _set(sizes.heading, sizes.line, weight: "bold", body)
#let _value(sizes, body) = _set(sizes.value, sizes.line, body)

#let _corners((width, height)) = box(width: width, height: height, {
  let (length, stroke) = _corner
  // The marks lie inside the field, so its outer edges are its size.
  let inset = stroke.thickness / 2
  for (side, x) in ((left, inset), (right, -inset)) {
    for (edge, y) in ((top, inset), (bottom, -inset)) {
      place(edge + side, dy: y, line(length: length, stroke: stroke))
      place(edge + side, dx: x, line(angle: 90deg, length: length, stroke: stroke))
    }
  }
})

// Digits and letters in groups counted from the left, or from the right.
#let _groups(text, size, from-right: false) = {
  let head = if from-right { calc.rem(text.len(), size) } else { 0 }
  (if head > 0 { (text.slice(0, head),) } else { () } + text.slice(head).clusters().chunks(size).map(it => it.join())).join(" ")
}

// Postal code and town, with the country's code before them outside Switzerland.
#let town-line(party, home: "CH") = {
  (if party.country != home { party.country + "-" } + party.postal_code, party.town).join(" ")
}

#let _address(party, paths, street: true) = {
  let road = (party.street, party.building_number).filter(it => it != "").join(" ")
  (
    qm.region(paths.name, party.name),
    if street and road != none { qm.region(paths.street, road) },
    qm.region(paths.town, town-line(party)),
  ).filter(it => it != none)
}

#let _paths(record, name: none) = (name: if name == none { record + ".name" } else { name }, street: record + ".street", town: record + ".town")

// The Swiss cross of 6.4.2, with its white border: 7 mm.
#let _cross = {
  let side = 7mm
  let square = 6mm
  let (long, wide) = (3.9mm, 1.17mm)
  box(width: side, height: side, fill: white, align(center + horizon, box(width: square, height: square, fill: black, {
    place(center + horizon, rect(width: long, height: wide, fill: white))
    place(center + horizon, rect(width: wide, height: long, fill: white))
  })))
}

/// The slip for a `bill`: `payload`, `account`, `reference`, `message`, `creditor`, `debtor` (`none`
/// for the payer to fill in), `currency`, `amount` (likewise), and `holder`, the field that names the
/// account's holder. `words` is a language of `words.typ`. `perforated` leaves out the lines to cut by.
#let slip(bill, words, perforated: false) = {
  set text(font: "Liberation Sans", fill: black, number-width: "proportional", hyphenate: false)
  let terms = words.slip
  let creditor = _paths("from", name: bill.holder)
  let debtor = _paths("bill_to")
  let reference = if bill.reference != "" {
    let printed = if bill.reference.starts-with("RF") { _groups(bill.reference, 4) } else { _groups(bill.reference, 5, from-right: true) }
    qm.region("payment.reference", printed)
  }

  let details(sizes, open, receipt: false) = {
    let street = sizes.at("street", default: true)
    let part(heading, ..lines) = block(above: 0pt, below: sizes.line, {
      _heading(sizes, heading)
      parbreak()
      _value(sizes, lines.pos().join(parbreak()))
    })
    part(
      terms.creditor,
      qm.region("payment.iban", _groups(bill.account.text, 4)),
      .._address(bill.creditor, creditor, street: street),
    )
    if reference != none { part(terms.reference, reference) }
    if not receipt and bill.message != "" {
      part(terms.information, qm.region(if bill.message-typed { "payment.message" } else { "number" }, bill.message))
    }
    if bill.debtor != none {
      part(terms.debtor, .._address(bill.debtor, debtor, street: street))
    } else {
      stack(spacing: _gap, _heading(sizes, terms.debtor-open), _corners(open))
    }
  }

  // The first size at which the details fit their section.
  let fitted(sizes, area, draw) = {
    let found = sizes.find(it => measure(draw(it), width: area.width).height <= area.height)
    if found == none { sizes.last() } else { found }
  }

  let money-section(x, y, column, sizes, open, open-x, open-y) = {
    let claim(body) = qm.region("items", body)
    place(dx: x, dy: y, _heading(sizes, terms.currency))
    place(dx: x + column, dy: y, _heading(sizes, terms.amount))
    place(dx: x, dy: y + sizes.line, _value(sizes, qm.region("currency", bill.currency)))
    if bill.amount != none {
      place(dx: x + column, dy: y + sizes.line, _value(sizes, claim(kit.money(bill.amount, symbol: false, style: "plain"))))
    } else {
      place(dx: open-x, dy: open-y, _corners(open))
    }
  }

  let title(x, body) = place(dx: x, dy: _title.y, _set(_title.size, _title.line, weight: "bold", body))

  context {
    // Receipt
    let small = fitted(_receipt-sizes, _receipt, it => details(it, _open.receipt-debtor, receipt: true))
    title(_receipt.x, terms.receipt)
    place(dx: _receipt.x, dy: _receipt.y, block(width: _receipt.width, details(small, _open.receipt-debtor, receipt: true)))
    money-section(
      _receipt.x, _receipt-amount.y, _receipt-amount.column, _receipt-sizes.first(),
      _open.receipt-amount, _part - _border - _open.receipt-amount.first(), _receipt-amount.y,
    )
    place(dx: _receipt.x, dy: _acceptance, block(width: _receipt.width, align(right, _heading(_receipt-sizes.first(), terms.acceptance))))

    // Payment part
    let sizes = fitted(_sizes, _information, it => details(it, _open.debtor))
    title(_part + _border, terms.payment-part)
    // The code's dark squares fill the 46 mm, and its white border lies outside them.
    let across = qr-modules(bill.payload)
    let module = _code.side / (across - 8)
    place(dx: _code.x - 4 * module, dy: _code.y - 4 * module, qm.region("payment.iban", qr(bill.payload, side: across * module, alt: words.code)))
    place(dx: _code.x + _code.side / 2 - 3.5mm, dy: _code.y + _code.side / 2 - 3.5mm, _cross)
    money-section(
      _amount.x, _amount.y, _amount.column, sizes,
      _open.amount, _amount.x + 9mm, _amount.y + sizes.line + _gap,
    )
    place(dx: _information.x, dy: _information.y, block(width: _information.width, details(sizes, _open.debtor)))
  }

  if not perforated {
    place(line(length: 100%, stroke: _rule))
    place(dx: _part, line(angle: 90deg, length: height, stroke: _rule))
    place(dy: -4mm, block(width: 100%, align(center, text(size: 7pt, terms.separate))))
  }
}
