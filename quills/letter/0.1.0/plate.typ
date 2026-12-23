#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/letter-kit:0.1.0" as kit

#let d = qm.data

#let date = qm.ink(d, "date", kit.date-pattern(d.paper))
#let recipient = if d.to.name != "" { qm.ink(d, "to.name") } else { qm.ink(d, "to.organization") }
#let greeted = if d.to.greeted_as != "" { qm.ink(d, "to.greeted_as") } else { qm.ink(d, "to.name") }
#let signer = if d.signature.name != "" { qm.ink(d, "signature.name") } else { qm.ink(d, "from.name") }
#let title = if d.subject != "" {
  qm.str(d.subject)
} else if d.to.name != "" {
  "Letter to " + qm.str(d.to.name)
} else {
  "Letter"
}

#show: kit.sheet.with(
  paper: d.paper,
  title: title,
  author: qm.str(d.from.name),
  running: (recipient, date).filter(part => part != none).join[#h(0.5em)·#h(0.5em)],
  footer: qm.ink(d, "from.registration"),
  fold-marks: d.fold_marks,
)

#kit.opening(
  paper: d.paper,
  letterhead: kit.letterhead(
    name: qm.ink(d, "from.name"),
    tagline: qm.ink(d, "from.tagline"),
    mark: (..size) => qm.image(d.from, "logo", decorative: true, ..size),
    details: (
      qm.ink(d, "from.address"),
      kit.lines(qm.ink(d, "from.phone"), qm.ink(d, "from.email"), qm.ink(d, "from.website")),
    ),
  ),
  address: kit.address(
    paper: d.paper,
    field: "to.address",
    notation: qm.ink(d, "notation"),
    return-address: kit.lines(qm.ink(d, "from.name"), qm.ink(d, "from.address")),
    qm.ink(d, "to.name"),
    qm.ink(d, "to.title"),
    qm.ink(d, "to.organization"),
    qm.ink(d, "to.address"),
  ),
  aside: kit.aside(
    date,
    kit.reference[Your ref][#qm.ink(d, "your_reference")],
    kit.reference[Our ref][#qm.ink(d, "our_reference")],
  ),
)

#qm.region("salutation", kit.salutation(d.salutation, name: greeted))

#kit.subject(qm.ink(d, "subject"))

#let message = d.at("$body", default: "")

#kit.body(
  message,
  if message != "" { qm.region("closing", kit.sign-off(
    closing: d.closing,
    name: signer,
    title: qm.ink(d, "signature.title"),
    signature: (..size) => qm.image(d.signature, "image", alt: "Signature", ..size),
  )) },
  kit.notes(
    kit.note(
      qm.region("enclosures", if d.enclosures.len() == 1 [Enclosure] else [Enclosures (#d.enclosures.len())]),
      qm.ink(d, "enclosures"),
    ),
    kit.note(qm.region("cc", if d.cc.len() == 1 [Copy to] else [Copies to]), qm.ink(d, "cc")),
  ),
  kit.postscript(qm.ink(d, "postscript")),
)
