#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/letter-kit:0.1.0" as letter
#import "@local/resume-kit:0.1.0" as resume

#let d = qm.data
#let size = 10.5pt

#let name = qm.ink(d, "basics.name")
#let date = qm.ink(d, "date", letter.date-pattern(d.paper))
#let greeted = if d.to.greeted_as != "" { qm.ink(d, "to.greeted_as") } else if d.to.name != "" { qm.ink(d, "to.name") }
#let reach = resume.contact(d.basics, profiles: false)

#show: letter.sheet.with(
  paper: d.paper,
  title: resume.document-title(d.basics, kind: "Cover letter"),
  author: qm.str(d.basics.name),
  running: (name, date).filter(part => part != none).join[#h(0.5em)·#h(0.5em)],
  text-font: resume.face,
  label-font: resume.face,
)
#set text(size: size)
#show heading: set text(size: size)

#letter.opening(letterhead: if d.basics.name != "" or reach.len() > 0 {
  block(
    width: 100%,
    above: 0pt,
    below: 0pt,
    stroke: (bottom: 0.5pt + resume.hairline),
    inset: (bottom: 12pt),
    resume.header(d.basics, items: reach, label: false),
  )
})

// The date and the reader, one empty line under each.
#{
  let apart = letter.leading.body + letter.pitch.body
  let reader = letter.lines(..("to.name", "to.title", "to.organization", "to.address").map(path => qm.ink(d, path)))
  if date != none { block(above: 18pt, below: apart, date) }
  if reader != none {
    set par(leading: letter.leading.address)
    block(above: if date == none { 18pt } else { apart }, below: apart, reader)
  }
}

#let message = d.at("$body", default: "")
#let greeting = letter.salutation(d.salutation, name: if greeted != none { greeted } else if message != "" [Hiring Manager])
#if greeting != none { qm.region("salutation", greeting) }

#letter.subject(qm.ink(d, "subject"))

#letter.body(
  message,
  qm.region("closing", letter.sign-off(closing: d.closing, name: name)),
  letter.notes(letter.note(
    count => qm.region("enclosures", if count == 1 [Enclosure] else [Enclosures (#count)]),
    qm.ink(d, "enclosures"),
  )),
)

#context if counter(page).final().first() > 1 {
  qm.warn("$body", "This letter runs past one page, and a cover letter is expected to be one. Shorten it.")
}
