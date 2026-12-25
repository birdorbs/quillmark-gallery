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

#if d.at("$body", default: "") != "" and d.salutation == "dear" and greeted == none {
  qm.warn("salutation", "The letter greets nobody. Type the recipient's name, or choose dear_sir_or_madam or to_whom_it_may_concern.")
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
  field: "from.name",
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
    field: "to.address",
    notation: qm.ink(d, "notation"),
    return-address: kit.lines(qm.ink(d, "from.name"), qm.ink(d, "from.address")),
    qm.ink(d, "to.name"),
    qm.ink(d, "to.title"),
    qm.ink(d, "to.organization"),
    qm.ink(d, "to.address"),
  ),
  date: date,
  references: (
    kit.reference([Your ref], qm.ink(d, "your_reference")),
    kit.reference([Our ref], qm.ink(d, "our_reference")),
  ),
)

#let greeting = kit.salutation(d.salutation, name: greeted)
#if greeting != none { qm.region("salutation", greeting) }

#kit.subject(qm.ink(d, "subject"))

#kit.body(
  d.at("$body", default: ""),
  qm.region("closing", kit.sign-off(
    closing: d.closing,
    name: signer,
    title: qm.ink(d, "signature.title"),
    signature: (..size) => qm.image(d.signature, "image", alt: "Signature", ..size),
  )),
  kit.notes(
    kit.note(
      count => qm.region("enclosures", if count == 1 [Enclosure] else [Enclosures (#count)]),
      qm.ink(d, "enclosures"),
    ),
    kit.note(count => qm.region("cc", if count == 1 [Copy to] else [Copies to]), qm.ink(d, "cc")),
  ),
  kit.postscript(qm.ink(d, "postscript")),
)
