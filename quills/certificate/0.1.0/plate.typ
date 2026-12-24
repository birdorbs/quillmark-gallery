#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/recognition-kit:0.1.0" as kit

#let d = qm.data
#let (margin, gutter) = (108pt, 20pt)
#let axis = margin + gutter
#let name-of(field) = if field != "" { qm.str(field) }

#show: kit.sheet.with(
  paper: d.paper,
  landscape: true,
  frame: "seal",
  accent: d.accent,
  title: (name-of(d.title), name-of(d.course)).filter(part => part != none).join(": ", default: "Certificate"),
  author: name-of(d.from.name),
)

#let date-of(row) = {
  let own = kit.cell(row, "completed", kit.date-pattern(d.paper))
  if own != none { own } else { qm.ink(d, "completed", kit.date-pattern(d.paper)) }
}

#let head(row, check) = grid(
  columns: (1fr, 280pt),
  column-gutter: 24pt,
  align: (left + top, right + top),
  block(height: 40pt, kit.issuer(
    name: qm.ink(d, "from.name"),
    mark: (..size) => qm.image(d.from, "logo", decorative: true, ..size),
  )),
  {
    let number = kit.cell(row, "number")
    if number != none { block(above: 0pt, below: 7pt, kit.label[No. #number]) }
    show regex("[/.=-]"): it => it + sym.zws
    if check != none { qm.region("verify_at", kit.small[Verify at #link(check.link, check.words)]) }
  },
)

// The phrases that lead the name and the course stand in the margin column, level with them.
#let award(row) = {
  let result = kit.cell(row, "result")
  let facts = (
    if result != none { text(fill: kit.pair(d.accent).first, result) },
    qm.ink(d, "credit"),
  ).filter(fact => fact != none)
  set par(linebreaks: "optimized")
  // The space over a line is inside its row, so a phrase of several lines rises into it.
  let led(above, phrase, body, drop: 0pt) = block(above: 0pt, below: 0pt, grid(
    columns: (margin, 1fr),
    column-gutter: gutter,
    align: left + bottom,
    pad(bottom: drop, phrase),
    pad(top: above, body),
  ))
  let hung(above, body) = if body != none { block(above: above, below: 0pt, inset: (left: axis), body) }
  hung(0pt, kit.title(qm.ink(d, "title"), accent: d.accent))
  led(20pt, qm.ink(d, "wording.before_name"), drop: 19pt, kit.write-on(
    kit.fit(kit.cell(row, "name"), least: 15pt, field: kit.cell-path(row, "name")),
    height: 84pt,
    drop: 19pt,
  ))
  led(30pt, qm.ink(d, "wording.after_name"), if d.course != "" {
    kit.fit(qm.ink(d, "course"), size: kit.size.lead, least: 14pt, field: "course")
  } else {
    kit.write-on(none, height: 24pt)
  })
  hung(16pt, if d.citation != "" { block(width: 480pt, text(costs: (runt: 800%), qm.ink(d, "citation"))) })
  if facts.len() > 0 { hung(16pt, kit.small(facts.join[#h(0.7em)·#h(0.7em)])) }
}

#let foot(row) = {
  let date = date-of(row)
  let place = qm.ink(d, "place")
  let signers = if d.signatories.len() == 0 { (none,) } else { d.signatories }
  let line = if signers.len() == 1 { 210pt } else { 1fr }
  block(width: 100% - 100pt, kit.sign-row(
    columns: (margin,) + (line,) * signers.len(),
    gutter: gutter,
    (value: date, caption: [Date], ..if date != none { (name: place) } else { (note: place) }),
    ..signers.map(signer => kit.signature(
      name: kit.cell(signer, "name"),
      title: kit.cell(signer, "title"),
      image: if signer != none { (..size) => qm.image(signer, "image", alt: "Signature", ..size) },
    )),
  ))
}

#kit.each-page(d.recipients, row => {
  let check = kit.verification(d.verify_at, number: if row != none { row.number })
  if row != none and d.verify_at != "" and check == none {
    qm.warn(kit.cell-path(row, "number"), "The verification address needs this certificate's number. Without it the page prints no address and no QR code.")
  }
  kit.parts(gap: 42pt, head: head(row, check), foot: foot(row), field: "citation", award(row))
  kit.in-seal(room => if check != none {
    qm.region("verify_at", kit.qr(check.link, side: 1.36 * room, alt: "QR code for " + check.words, field: "verify_at"))
  } else {
    kit.rosette(2 * room - 20pt, accent: d.accent)
  })
})
