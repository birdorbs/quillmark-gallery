#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/recognition-kit:0.1.0" as kit
#import "@local/money-kit:0.1.0": money

#let d = qm.data
#let (width, height) = (8in, 3.5in)
#let border = (edge: 21pt, ring: 46pt, band: 6pt, corner: 22pt)
#let inset = (x: 50pt, top: 43pt, bottom: 36pt)
#let (left-width, gutter) = (372pt, 18pt)
#let half = (left-width - gutter) / 2
#let size = (title: 20pt, value: 58pt, service: 28pt, name: 14pt, text: 11.5pt, terms: 8pt)
// Clear of the dates over the ring, which begin further left than the ring does.
#let offer-width = 326pt
#let dates = kit.date-pattern(d.paper)

#show: kit.sheet.with(
  paper: d.paper,
  accent: d.accent,
  title: if d.title != "" { qm.str(d.title) } else { "Gift Certificate" },
  author: if d.from.name != "" { qm.str(d.from.name) },
)

#let contact = {
  let address = if d.from.address != "" {
    qm.region("from.address", qm.str(d.from.address).split("\n").map(line => line.trim()).filter(line => line != "").join(", "))
  }
  let parts = (address, qm.ink(d.from, "phone"), qm.ink(d.from, "website")).filter(part => part != none).map(kit.unbroken)
  if parts.len() > 0 { kit.small(size: 7.5pt, parts.join[ · ]) }
}

#let head = block(height: 40pt, grid(
  columns: (1fr, 164pt),
  align: (left + top, right + top),
  {
    kit.issuer(
      name: qm.ink(d, "from.name"),
      mark: (..size) => qm.image(d.from, "logo", decorative: true, ..size),
      caption: [Business],
      width: 292pt,
      height: 24pt,
      fitted: true,
    )
    if contact != none { block(above: 8pt, below: 0pt, contact) }
  },
  kit.title(qm.ink(d, "title"), accent: d.accent, size: size.title, align: right),
))

#let fact(name, value) = if value != none {
  block(above: 0pt, below: 5.5pt, { kit.label(name); h(0.6em); value })
} else {
  block(above: 0pt, below: 5.5pt, grid(
    columns: (1fr, 7pt, 90pt),
    align: right + bottom,
    kit.label(name),
    [],
    grid.cell(stroke: (bottom: kit.rule), v(11pt)),
  ))
}

// Over the ring: what the counter reads.
#let facts(row) = {
  let code = kit.cell(row, "code")
  if code != none { fact([Code], kit.code(code, size: 8.5pt, fill: kit.black)) } else if row == none { fact([Code], none) }
  let day(key) = if d.at(key) != none { kit.small(qm.ink(d, key, dates)) }
  fact([Issued], day("issued"))
  if d.expires != none { fact([Expires], day("expires")) }
}

#let worth(row) = {
  if row == none or row.value in (none, 0) { return }
  let sum = money(row.value, currency: d.currency, whole: true)
  (
    sum: qm.region(kit.cell-path(row, "value"), sum),
    // A symbol that several currencies share is named once.
    code: if sum.starts-with(regex("[$¥]")) { kit.label(qm.ink(d, "currency")) },
  )
}

#let offer(row) = {
  let worth = worth(row)
  let service = kit.cell(row, "service")
  let message = kit.cell(row, "message")
  if message != none { message = text(size: size.text, style: "italic", message) }
  let next(above, body) = if body != none { block(above: above, below: 0pt, body) }
  if worth != none {
    let beside = (if service != none { text(size: size.text, service) }, message).filter(part => part != none)
    context {
      let full = measure(kit.display(worth.sum, size: size.value)).width + 4pt
      grid(
        columns: (calc.min(full, if beside.len() > 0 { 0.5 } else { 0.85 } * offer-width), 2pt, 20pt, 20pt, 1fr),
        align: horizon,
        kit.figure-line(worth.sum, size: size.value, accent: d.accent, field: kit.cell-path(row, "value")),
        [],
        align(bottom, worth.code),
        [],
        stack(spacing: 8pt, ..beside),
      )
    }
  } else if service != none {
    kit.figure-line(service, size: size.service, lines: 2, fold: 75%, least: 12pt, accent: d.accent, field: kit.cell-path(row, "service"))
    next(11pt, message)
  } else {
    kit.write-on(none, caption: [Value], width: 180pt, height: 34pt)
    next(9pt, message)
  }
}

#let foot(row) = block(width: left-width, {
  let name = kit.cell(row, "recipient")
  // A rule with nothing on it loses its height in Word.
  let on(value, caption) = kit.write-on(if value != none { value } else { text(size: size.name, sym.space.nobreak) }, caption: caption, height: 21pt)
  grid(
    columns: (half, gutter, half),
    on(kit.recipient(name, size: size.name, lines: 1, least: 8pt, field: kit.cell-path(row, "recipient")), [For]),
    [],
    on(kit.fit(kit.cell(row, "giver"), size: size.name, least: 8pt, field: kit.cell-path(row, "giver")), [From]),
  )
  if d.terms != "" {
    set par(leading: 0.5em)
    block(above: 9pt, below: 0pt, kit.balanced(align: left, text(size: size.terms, fill: kit.muted, qm.ink(d, "terms"))))
  }
})

#let card(row) = {
  let check = kit.verification(d.redeem_at, number: if row != none { row.code }, key: "code")
  place(dx: border.edge, dy: border.edge, kit.border(
    width - 2 * border.edge,
    height - 2 * border.edge,
    accent: d.accent,
    seal: border.ring,
    band: border.band,
    corner: border.corner,
    body: room => if check != none {
      qm.region("redeem_at", kit.qr(check.link, side: 1.4 * room, alt: "QR code for " + check.words, field: "redeem_at"))
    } else {
      kit.rosette(2 * room - 8pt, accent: d.accent)
    },
  ))
  place(top + right, dx: -inset.x, dy: inset.top + 33pt, block(width: 170pt, align(right, facts(row))))
  // Word gives a row the height of its text, so an empty line lies on the head and the foot of the card.
  let ends = block(above: 0pt, below: 0pt, height: 1pt, text(size: 1pt, sym.space.nobreak))
  show: body => {
    ends
    block(above: 0pt, below: 0pt, height: height - 2pt, inset: (x: inset.x, top: inset.top - 1pt, bottom: inset.bottom - 1pt), body)
    ends
  }
  kit.parts(gap: 8pt, clear: 2pt, head: head, foot: foot(row), field: kit.cell-path(row, "message"), air => {
    v(0.5 * air)
    block(width: offer-width, offer(row))
  })
}

#for (field, value) in (
  ("title", d.title),
  ("from.name", d.from.name),
  ("from.address", d.from.address),
  ("terms", d.terms),
) { kit.check-letters(value, field) }
#if d.issued != none and d.expires != none and d.expires <= d.issued {
  qm.warn("expires", "The cards expire on or before the day they are issued. Check both dates.")
}
#for (i, row) in d.vouchers.enumerate() {
  for key in ("recipient", "service", "code", "giver", "message") { kit.check-letters(row.at(key), kit.cell-path(row, key)) }
  if row.value in (none, 0) and row.service == "" {
    qm.warn(kit.cell-path(row, "value"), "This card is for no amount and no service, so it prints a rule to write one on.")
  }
  let code = qm.str(row.code)
  if code == "" and d.redeem_at != "" and qm.str(d.redeem_at).contains("{code}") {
    qm.warn(kit.cell-path(row, "code"), "The redemption address needs this card's code. Without it the card prints no QR code.")
  }
  if code != "" and d.vouchers.slice(0, i).any(other => qm.str(other.code) == code) {
    qm.warn(kit.cell-path(row, "code"), "Another card on this list has the same code. Give each its own.")
  }
}

#kit.each-card(d.vouchers, card, width: width, height: height, paper: d.paper)
