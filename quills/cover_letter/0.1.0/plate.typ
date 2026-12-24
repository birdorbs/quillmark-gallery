#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/letter-kit:0.1.0" as letter
#import "@local/resume-kit:0.1.0" as resume
#import "@local/columns-kit:0.1.0" as columns

#let d = qm.data
#let two-column = d.look == "two_column"

#let face = if two-column { columns.sans } else { resume.serif }
#let text-size = if two-column { 10pt } else { letter.size.body }
#let small-size = if two-column { 9.5pt } else { letter.size.note }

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

// An address is what an envelope needs. Without one the date and the reader head the text.
#let posted = d.to.address != ""
#let set-small(body) = if body != none { text(size: small-size, body) }
#let reader = ("to.name", "to.title", "to.organization", "to.address").map(path => set-small(qm.ink(d, path)))
#let headed = d.basics.name != "" or d.basics.label != "" or resume.contact(d.basics).len() > 0

#context {
  let across = page.measure + page.gutter + page.aside
  let contact = columns.reach(d.basics, across, side: page.aside, gutter: page.gutter).width
  let nameplate = block(width: across - page.gutter - contact, columns.nameplate(d.basics))
  // The resume's rules: one across the page, or one to each column.
  let rules = if two-column {
    set line(stroke: columns.rule)
    grid(columns: (1fr, contact), column-gutter: page.gutter, line(length: 100%), line(length: 100%))
  } else { line(length: 100%, stroke: 0.5pt + resume.hairline) }
  let head = if two-column { columns.header(d.basics, side: page.aside, gutter: page.gutter) } else { resume.header(d.basics) }
  // Over the address as over a section, and clear of it in the window.
  let over-address = {
    let left = if two-column { nameplate } else { block(width: across, head) }
    let foot = page.head + measure(left).height + letter.gap + page.window.lead
    calc.max(page.window.top, foot) - 9pt - page.head
  }
  letter.opening(
    field: "basics.name",
    letterhead: if headed {
      if posted { place(top + left, dy: over-address, rules) }
      head
      if not posted { block(above: if two-column { 0pt } else { 12pt }, rules) }
    },
    nameplate: if two-column { nameplate },
    warning: "Your name and headline are so tall that they push the address out of the envelope's window. Shorten them.",
    address: if posted {
      letter.address(
        field: "to.address",
        warning: fit => "The name, title, organization and address under To are too tall for the envelope's window. Shorten them to " + str(fit) + " lines in all.",
        ..reader,
      )
    },
    // The date stands flush right, as the classic resume's do, or on the contact items' left edge.
    aside: if posted and date != none {
      letter.aside(if two-column { move(dx: page.aside - contact, set-small(date)) } else { align(right, set-small(date)) })
    },
  )
}
#if not posted {
  let reader = letter.lines(..reader)
  if date != none { block(below: 2.2em, date) }
  if reader != none { block(below: 2.2em, reader) }
}

#let message = d.at("$body", default: "")
#let greeting = letter.salutation(d.salutation, name: if greeted != none { greeted } else if message != "" [Hiring Manager])
#if greeting != none { qm.region("salutation", greeting) }

#{
  show heading: it => if two-column { columns.slabbed(it) } else { it }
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
