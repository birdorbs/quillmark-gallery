#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/letter-kit:0.1.0" as letter
#import "@local/resume-kit:0.1.0" as resume
#import "@local/columns-kit:0.1.0" as columns

#let d = qm.data
#let two-column = d.look == "two_column"

#let face = if two-column { columns.sans } else { resume.serif }
#let text-size = if two-column { 10pt } else { letter.size.body }
#let subject-face = if two-column { columns.slab } else { resume.serif }

#let page = letter.geometry(d.paper)
#let name = qm.ink(d, "basics.name")
#let date = qm.ink(d, "date", letter.date-pattern(d.paper))
#let greeted = if d.to.greeted_as != "" { qm.ink(d, "to.greeted_as") } else if d.to.name != "" { qm.ink(d, "to.name") }

#show: letter.sheet.with(
  paper: d.paper,
  title: resume.document-title(d.basics, kind: "Cover letter"),
  author: qm.str(d.basics.name),
  running: (name, date).filter(part => part != none).join[#h(0.5em)·#h(0.5em)],
  text-font: face,
  label-font: face,
)
#set text(size: text-size)

#let addressed = ("name", "title", "organization", "address").any(key => d.to.at(key) != "")

#letter.opening(
  field: "basics.name",
  letterhead: if two-column {
    columns.header(d.basics, side: page.aside, gutter: page.gutter)
  } else {
    resume.header(d.basics)
  },
  nameplate: if two-column { columns.nameplate(d.basics) },
  address: if addressed {
    letter.address(
      field: "to.address",
      qm.ink(d, "to.name"),
      qm.ink(d, "to.title"),
      qm.ink(d, "to.organization"),
      qm.ink(d, "to.address"),
    )
  },
  aside: if addressed { letter.aside(date) },
)
#if not addressed { date }

#let message = d.at("$body", default: "")
#let greeting = letter.salutation(d.salutation, name: if greeted != none { greeted } else if message != "" [Hiring Manager])
#if greeting != none { qm.region("salutation", greeting) }

#{
  show heading: set text(font: subject-face)
  letter.subject(qm.ink(d, "subject"))
}

#letter.body(
  message,
  qm.region("closing", letter.sign-off(closing: d.closing, name: name)),
  letter.notes(letter.note(
    count => qm.region("enclosures", if count == 1 [Enclosure] else [Enclosures (#count)]),
    qm.ink(d, "enclosures"),
  )),
)

#context if counter(std.page).final().first() > 1 {
  qm.warn("$body", "This letter runs past one page, and a cover letter is expected to be one. Shorten it.")
}
