#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/recognition-kit:0.1.0" as kit
#import "@local/money-kit:0.1.0": money, round-money

#let d = qm.data
#let (width, height) = (8in, 3.5in)
#let border = (edge: 21pt, ring: 46pt, band: 6pt, corner: 22pt)
// The middle of the kit's loop, 3.2 pt being the white it leaves between two passes of the cord.
#let loop = {
  let off = border.edge + border.ring + 2 * border.band + 3.2pt
  (x: width - off, y: height - off)
}
#let inset = (x: 50pt, top: 43pt, bottom: 36pt)
// `offer` ends clear of the dates over the ring, which begin further left than the ring does.
#let column = (business: 284pt, contact: 304pt, till: 184pt, title: 168pt, names: 382pt, gutter: 14pt, offer: 326pt)
#let size = (title: 20pt, value: 62pt, service: 30pt, note: (14pt, 13pt, 12pt, 11pt, 10pt), message: (12.5pt, 12pt, 11.5pt, 11pt, 10.5pt, 10pt, 9.5pt, 9pt, 8.5pt), name: 14pt, terms: 8pt, code: 8.5pt, contact: 8pt)
#let height-of = (note: 50pt)
#let dates = kit.date-pattern(d.paper)
#let empty = sym.space.nobreak

#show: kit.sheet.with(
  paper: d.paper,
  accent: d.accent,
  title: if d.at("$title") != "" { qm.str(d.at("$title")) } else { "Gift Certificate" },
  author: if d.from.name != "" { qm.str(d.from.name) },
)

// Whole parts to a line, so that no line ends in the point between two of them.
#let contact = {
  let address = if d.from.address != "" {
    qm.region("from.address", qm.str(d.from.address).split("\n").map(line => line.trim()).filter(line => line != "").join(", "))
  }
  let parts = (address, qm.ink(d.from, "phone"), qm.ink(d.from, "website")).filter(part => part != none).map(kit.unbroken)
  let set-in(parts) = kit.small(size: size.contact, parts.join[ · ])
  if parts.len() > 0 {
    context {
      let lines = ((),)
      for part in parts {
        let longer = lines.last() + (part,)
        if lines.last() != () and measure(set-in(longer)).width > column.contact { lines.push((part,)) } else { lines.last() = longer }
      }
      lines.map(set-in).join(linebreak())
    }
  }
}

#let head = block(height: 40pt, {
  let unnamed = d.from.name == "" and d.from.logo == none
  let level = if unnamed { top } else { horizon }
  grid(
    columns: (1fr, column.title),
    align: (left + level, right + level),
    if unnamed { kit.write-on(empty, caption: [Business], width: 0.6 * column.business, height: 24pt) } else {
      kit.issuer(
        name: qm.ink(d, "from.name"),
        mark: (..size) => qm.image(d.from, "logo", decorative: true, ..size),
        width: column.business,
        height: 24pt,
        fitted: true,
      )
    },
    kit.title(qm.ink(d, "$title"), accent: d.accent, size: size.title, align: right),
  )
  if contact != none { block(above: 8pt, below: 0pt, width: column.contact, contact) }
})

// Over the ring: what the counter reads. A fact nobody typed is a rule with room for a pen.
#let facts(row) = {
  let writing = if d.expires == none { 22pt } else if kit.cell(row, "code") == none { 17pt } else { 14pt }
  let fact(name, value) = block(above: 0pt, below: if value != none { 5.5pt } else { 0pt }, if value != none {
    kit.label(name); h(0.6em); value
  } else {
    grid(
      columns: (1fr, 7pt, 124pt),
      rows: writing,
      align: right + bottom,
      kit.label(name), [], grid.cell(stroke: (bottom: kit.rule), empty),
    )
  })
  let code = kit.cell(row, "code")
  let day(key) = if d.at(key) != none { kit.small(qm.ink(d, key, dates)) }
  let blank-code = row == none and code == none
  if blank-code { v(-13pt) } else if d.issued == none { v(-6pt) }
  if code != none {
    context {
      let line(size) = { kit.label[Code]; h(0.6em); kit.code(code, size: size, fill: kit.black) }
      let fitted = (size.code, 8pt, 7.5pt, 7pt, 6.5pt).find(size => measure(line(size)).width <= column.till)
      block(above: 0pt, below: 5.5pt, line(if fitted == none { 6pt } else { fitted }))
    }
  } else if blank-code { fact([Code], none) }
  fact([Issued], day("issued"))
  if d.expires != none { if d.issued == none { v(9pt) }; fact([Expires], day("expires")) }
}

// The amount as it prints. One that rounds to nothing is no amount.
#let worth(row) = {
  if row == none or row.value == none { return }
  if round-money(row.value, currency: d.currency) == 0 { return }
  let sum = money(row.value, currency: d.currency, whole: true)
  (
    sum: qm.region(kit.cell-path(row, "value"), sum),
    // A symbol that several currencies share is named once.
    code: if sum.starts-with(regex("[$¥]")) { kit.label(qm.ink(d, "currency")) },
  )
}

// The offer has the whole width to itself, and what the giver says is one line of its own over
// the names, so no text beside a figure has to give way to it.
#let offer(row) = {
  // Word keeps the width of a cell and not of a block.
  let held(across, body) = grid(columns: (0pt, across), [], body)
  let worth = worth(row)
  let service = kit.cell(row, "service")
  if worth != none {
    context {
      let full = measure(kit.display(worth.sum, size: size.value)).width + 4pt
      let wide = measure(worth.code).width
      let (join, gap) = (2pt, 20pt)
      let across = calc.min(full, if service != none { 0.55 * column.offer } else { column.offer - wide - join })
      let sum = kit.figure-line(worth.sum, size: size.value, accent: d.accent, field: kit.cell-path(row, "value"))
      // As tall as the figure, so that the code stands on its line.
      let code = if worth.code != none { block(height: measure(sum, width: across).height, align(bottom, worth.code)) }
      let rest = column.offer - across - join - wide - gap
      let note = if service != none {
        let set-in(size) = kit.balanced(align: left, text(size: size, service))
        let fitted = size.note.find(size => measure(set-in(size), width: rest).height <= height-of.note)
        set-in(if fitted == none { size.note.last() } else { fitted })
      }
      // Word starts a table whose first cell holds large type too far left, so an empty column leads.
      grid(
        columns: (0pt, across, join, wide, gap, rest),
        align: left + horizon,
        [], sum, [], code, [], note,
      )
    }
  } else if service != none {
    held(column.offer, kit.figure-line(service, size: size.service, lines: 2, fold: 86%, least: 12pt, accent: d.accent, field: kit.cell-path(row, "service")))
  } else {
    held(180pt, kit.write-on(empty, caption: [Value], height: 34pt))
  }
}

#let message(row) = {
  // The kit has no semibold italic, so what is stressed in an italic line stands upright.
  show strong: set text(style: "normal")
  layout(room => {
    let body = kit.cell(row, "message")
    let set-in(size) = text(size: size, style: "italic", body)
    let fitted = size.message.find(size => measure(set-in(size)).width <= room.width)
    set-in(if fitted == none { size.message.last() } else { fitted })
  })
}

#let foot(row) = block(width: column.names, {
  if row != none and row.message != "" { block(above: 0pt, below: 8pt, message(row)) }
  // The rules belong to the cells, which keep their width in Word whatever stands in them.
  let on(value) = grid.cell(stroke: (bottom: kit.rule), inset: (bottom: 5pt), if value != none { value } else { text(size: size.name, empty) })
  let lead(body) = grid.cell(inset: (bottom: 5pt), kit.label(body))
  grid(
    columns: (auto, 6pt, 1fr, column.gutter, auto, 6pt, 1fr, 0pt),
    rows: 22pt,
    align: left + bottom,
    lead[For], [],
    on(kit.recipient(kit.cell(row, "recipient"), size: size.name, lines: 1, least: 7.5pt, field: kit.cell-path(row, "recipient"))), [],
    lead[From], [],
    on(kit.fit(kit.cell(row, "giver"), size: size.name, least: 7.5pt, field: kit.cell-path(row, "giver"))), [],
  )
  if d.terms != "" {
    set par(leading: 0.5em)
    block(above: 9pt, below: 0pt, kit.balanced(align: left, text(size: size.terms, qm.ink(d, "terms"))))
  }
})

#let card(row) = {
  let check = kit.verification(d.redeem_at, number: if row != none { row.code }, key: "code")
  // Word gives a row the height of its text, so an empty line lies on the head and the foot of
  // the card. All else is placed, so that every card of the sheet is set alike.
  let ends = block(above: 0pt, below: 0pt, height: 1pt, text(size: 1pt, empty))
  { ends; v(height - 2pt); ends }
  place(top + left, dx: border.edge, dy: border.edge, kit.border(
    width - 2 * border.edge,
    height - 2 * border.edge,
    accent: d.accent,
    seal: border.ring,
    band: border.band,
    corner: border.corner,
    body: room => if check != none {
      qm.region("redeem_at", move(dy: -4pt, kit.qr(check.link, side: 1.4 * room, alt: "QR code for " + check.words, field: "redeem_at")))
    } else {
      kit.rosette(2 * room - 8pt, accent: d.accent)
    },
  ))
  if check != none {
    let label = block(width: 2 * border.ring, align(center, qm.region("redeem_at", kit.label(fill: kit.black)[Redeem])))
    place(top + left, dx: loop.x - border.ring, dy: loop.y + 27pt, label)
  }
  place(top + right, dx: -inset.x, dy: inset.top + 33pt, block(width: column.till, align(right, facts(row))))
  show: body => place(
    top + left,
    dx: inset.x,
    dy: inset.top,
    block(width: width - 2 * inset.x, height: height - inset.top - inset.bottom, body),
  )
  kit.parts(gap: 8pt, clear: 4pt, head: head, foot: foot(row), field: kit.cell-path(row, "service"), warning: "There is too much text for the card, so it prints smaller. Shorten the service or the message.", air => {
    v(0.5 * air)
    block(width: column.offer, offer(row))
  })
}

#for (field, value) in (
  ("$title", qm.str(d.at("$title"))),
  ("from.name", d.from.name),
  ("from.address", d.from.address),
  ("terms", d.terms),
) { kit.check-letters(value, field) }
#kit.check-address(d.redeem_at, "redeem_at", key: "code")
#if d.issued != none and d.expires != none and d.expires <= d.issued {
  qm.warn("expires", "The cards expire on or before the day they are issued. Check both dates.")
}
#for (i, row) in d.vouchers.enumerate() {
  for key in ("recipient", "service", "code", "giver", "message") { kit.check-letters(row.at(key), kit.cell-path(row, key)) }
  let shown = round-money(row.value, currency: d.currency)
  if row.value != none and calc.abs(shown - row.value) > 1e-9 {
    qm.warn(kit.cell-path(row, "value"), if shown == 0 {
      "This amount is smaller than " + d.currency + " can show, so the card prints none. Write a larger one."
    } else {
      "This amount has more decimal places than " + d.currency + " has, so the card prints " + money(shown, currency: d.currency, whole: true) + ". Write the amount you mean."
    })
  }
  if shown in (none, 0) and row.service == "" {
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

#kit.each-card(d.vouchers, card, width: width, height: height, paper: d.paper, inner-ticks: 10pt)
