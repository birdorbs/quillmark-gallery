#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/recognition-kit:0.1.0" as kit

#let d = qm.data
#let gutter = 24pt
#let code-side = 62pt
// The lines a reader looks up: the hours, the names and positions, the number and its address. Three
// signatures leave narrow columns, which take them smaller.
#let crowded = d.signatories.len() > 2
#let small = if crowded { 8pt } else { 9.5pt }
#let signer-size = if crowded { 10pt } else { 11pt }
#let name-of(field) = if field != "" { qm.str(field) }

#show: kit.sheet.with(
  paper: d.paper,
  landscape: true,
  frame: "cord",
  margin: (x: 92pt, top: 72pt, bottom: 52pt),
  accent: d.accent,
  title: (name-of(qm.str(d.at("$title"))), name-of(d.course)).filter(part => part != none).join(": ", default: "Certificate"),
  author: name-of(d.from.name),
)

#let date-of(row) = {
  let own = kit.cell(row, "completed", kit.date-pattern(d.paper))
  if own != none { own } else { qm.ink(d, "completed", kit.date-pattern(d.paper)) }
}

// Of one height whatever it holds, so that every page of a class registers.
#let head = block(height: 40pt, width: 100%, kit.issuer(
  name: qm.ink(d, "from.name"),
  mark: (..size) => qm.image(d.from, "logo", decorative: true, ..size),
  width: 420pt,
  align: center,
  fitted: true,
  lines: 2,
))

#let award(row) = {
  set par(linebreaks: "optimized")
  let line(above, body) = if body != none { block(above: above, below: 0pt, width: 100%, align(center, body)) }
  let name = kit.cell(row, "name")
  let result = kit.cell(row, "result")
  kit.title(qm.ink(d, "$title"), accent: d.accent, align: center, bookmarked: name == none)
  line(22pt, qm.ink(d, "wording.before_name"))
  line(0pt, kit.write-on(
    kit.recipient(name, size: 50pt, align: center, field: kit.cell-path(row, "name")),
    width: 500pt,
    height: 70pt,
    drop: 15pt,
    align: center,
  ))
  line(16pt, qm.ink(d, "wording.after_name"))
  line(15pt, if d.course != "" {
    kit.fit(qm.ink(d, "course"), size: kit.size.lead, align: center, lines: 2, fold: 80%, least: 14pt, field: "course")
  } else {
    kit.write-on(none, width: 400pt, height: 20pt)
  })
  line(13pt, if d.citation != "" { kit.balanced(width: 470pt, qm.ink(d, "citation")) })
  line(12pt, result)
  line(12pt, if d.credit != "" { kit.small(size: small, qm.ink(d, "credit")) })
}

#let foot(row, check) = {
  let date = date-of(row)
  let location = qm.ink(d, "location")
  let signers = if d.signatories.len() == 0 { (none,) } else { d.signatories }
  let line = if signers.len() == 1 { 200pt } else { 1fr }
  let signing = kit.sign-row(
    columns: (112pt,) + (line,) * signers.len(),
    gutter: gutter,
    align: center,
    under: if crowded { 31pt } else { 35pt },
    name-size: signer-size,
    note-size: small,
    if date != none { (value: date, name: location) } else {
      (name: { kit.label(size: small)[Date]; if location != none { block(above: 6pt, below: 0pt, location) } })
    },
    ..signers.map(signer => kit.signature(
      name: kit.cell(signer, "name"),
      title: kit.cell(signer, "title"),
      image: if signer != none { (..size) => qm.image(signer, "image", alt: "Signature", ..size) },
    )),
  )
  let code = if check != none {
    qm.region("verify_at", kit.qr(check.link, side: code-side, alt: "QR code for " + check.words, field: "verify_at"))
  }
  if check == none or signers.len() == 1 {
    place(bottom + right, code)
    align(center, signing)
  } else {
    grid(
      columns: (1fr, gutter, code-side),
      align: bottom,
      signing, [], code,
    )
  }
  let number = kit.cell(row, "number")
  if number != none or check != none {
    let numbered = if number != none { kit.label(size: small)[No.]; h(0.5em); kit.code(size: small, number) }
    block(above: 11pt, below: 0pt, width: 100%, align(center, if check == none { numbered } else {
      qm.region("verify_at", kit.address(check, size: small, lead: { if numbered != none { numbered; h(1.6em) }; [Verify at] }))
    }))
  }
  // Room under the last line, which Word otherwise cuts at the frame it gives the foot.
  block(above: 0pt, below: 0pt, height: 8pt)
}

#for (field, value) in (
  ("$title", qm.str(d.at("$title"))),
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
  kit.parts(gap: 26pt, clear: 22pt, head: head, foot: foot(row, check), field: "citation", air => {
    v(calc.min(0.4 * air, 28pt))
    award(row)
  })
})
