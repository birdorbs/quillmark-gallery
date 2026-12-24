#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/recognition-kit:0.1.0" as kit

#let d = qm.data
#let (margin, gutter) = (120pt, 20pt)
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

// Of one height whatever it holds, so that every page of a class registers.
#let head(row, check) = block(height: 40pt, grid(
  columns: (1fr, 280pt),
  column-gutter: 24pt,
  align: (left + top, right + top),
  kit.issuer(
    name: qm.ink(d, "from.name"),
    mark: (..size) => qm.image(d.from, "logo", decorative: true, ..size),
    fitted: true,
    lines: 2,
  ),
  {
    let number = kit.cell(row, "number")
    if number != none { block(above: 0pt, below: 7pt, { kit.label[No.]; h(0.6em); kit.code(number) }) }
    qm.region("verify_at", kit.address(check, lead: [Verify at]))
  },
))

// The phrases that lead the name and the course stand in the margin column, level with them.
#let award(row) = {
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
  let name = kit.cell(row, "name")
  let result = kit.cell(row, "result")
  hung(0pt, kit.title(qm.ink(d, "title"), accent: d.accent, bookmarked: name == none))
  led(20pt, qm.ink(d, "wording.before_name"), drop: if name != none { 21pt } else { 0pt }, kit.write-on(
    kit.recipient(name, field: kit.cell-path(row, "name")),
    height: 86pt,
    drop: 21pt,
  ))
  led(27pt, qm.ink(d, "wording.after_name"), if d.course != "" {
    kit.fit(qm.ink(d, "course"), size: kit.size.lead, lines: 2, fold: 80%, least: 14pt, field: "course")
  } else {
    kit.write-on(none, height: 24pt)
  })
  hung(14pt, if d.citation != "" { block(width: 480pt, text(costs: (runt: 800%), qm.ink(d, "citation"))) })
  hung(13pt, if result != none { text(size: 14pt, style: "italic", fill: kit.pair(d.accent).first, result) })
  hung(12pt, if d.credit != "" { kit.small(qm.ink(d, "credit")) })
}

#let foot(row) = {
  let date = date-of(row)
  let location = qm.ink(d, "location")
  let signers = if d.signatories.len() == 0 { (none,) } else { d.signatories }
  let line = if signers.len() == 1 { 210pt } else { 1fr }
  block(width: 100% - 106pt, kit.sign-row(
    columns: (margin,) + (line,) * signers.len(),
    gutter: gutter,
    if date != none { (value: date, name: location) } else {
      (name: { kit.label[Date]; if location != none { block(above: 6pt, below: 0pt, location) } })
    },
    ..signers.map(signer => kit.signature(
      name: kit.cell(signer, "name"),
      title: kit.cell(signer, "title"),
      image: if signer != none { (..size) => qm.image(signer, "image", alt: "Signature", ..size) },
    )),
  ))
}

#for (field, value) in (
  ("title", d.title),
  ("course", d.course),
  ("citation", d.citation),
  ("location", d.location),
  ("credit", d.credit),
  ("wording.before_name", d.wording.before_name),
  ("wording.after_name", d.wording.after_name),
  ("from.name", d.from.name),
) { kit.check-letters(value, field) }
#kit.check-address(d.verify_at, "verify_at")
#for signer in d.signatories {
  for key in ("name", "title") { kit.check-letters(signer.at(key), kit.cell-path(signer, key)) }
}

#for (i, row) in d.recipients.enumerate() {
  for key in ("name", "number", "result") { kit.check-letters(row.at(key), kit.cell-path(row, key)) }
  if row.name == "" {
    qm.warn(kit.cell-path(row, "name"), "This row has no name, so its certificate could be anyone's. Write the name or remove the row.")
  }
  let number = qm.str(row.number)
  if number == "" and d.verify_at != "" and qm.str(d.verify_at).contains("{number}") {
    qm.warn(kit.cell-path(row, "number"), "The verification address needs this certificate's number. Without it the page prints no address and no QR code.")
  }
  if number != "" and d.recipients.slice(0, i).any(other => qm.str(other.number) == number) {
    qm.warn(kit.cell-path(row, "number"), "Another certificate on this list has the same number. Give each its own.")
  }
}

#kit.each-page(d.recipients, row => {
  let check = kit.verification(d.verify_at, number: if row != none { row.number })
  kit.parts(gap: 40pt, head: head(row, check), foot: foot(row), field: "citation", award(row))
  kit.in-seal(room => if check != none {
    qm.region("verify_at", kit.qr(check.link, side: 1.4 * room, alt: "QR code for " + check.words, field: "verify_at"))
  } else {
    kit.rosette(2 * room - 12pt, accent: d.accent)
  })
})
