#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/letter-kit:0.1.0" as kit

// The labels hang in this column, and the values, the text and the attachments share its edge.
#let hang = 72pt
#let columns-from = 7
#let column-gap = 18pt
#let size = (subject: 17pt, organization: 13pt)

#let d = qm.data
#let date = qm.ink(d, "date", kit.date-pattern(d.paper))
#let marking = qm.ink(d, "marking")

#let person(row) = {
  (qm.ink(row, "name"), qm.ink(row, "title")).filter(part => part != none).join[, ]
}

#let roll(people) = context {
  let columns = if people.len() < columns-from { 1 } else { 2 }
  let page = kit.geometry(d.paper)
  let width = (page.measure + page.gutter + page.aside - hang - (columns - 1) * column-gap) / columns
  let turn = 1em.to-absolute()
  grid(
    columns: (1fr,) * columns,
    column-gutter: column-gap,
    row-gutter: kit.leading.body + if columns > 1 { 3pt } else { 0pt },
    ..people.map(it => grid.cell(breakable: false, par(hanging-indent: turn, kit.held(it, width - turn)))),
  )
}

#let people-entry(name, rows) = {
  let people = rows.filter(row => row.name != "" or row.title != "").map(person)
  if people.len() > 0 { kit.entry(name, roll(people), breakable: people.len() >= columns-from, ruled: false) }
}

#let written = d.at("$body", default: "") != ""

#if written and d.subject == "" {
  qm.warn("subject", "The memo does not say what it is about. Type a subject.")
}

#show: kit.sheet.with(
  paper: d.paper,
  title: if d.subject != "" { qm.str(d.subject) } else { "Memorandum" },
  author: d.from.map(row => qm.str(row.name)).filter(name => name != ""),
  running: (
    if marking != none { text(fill: kit.ink, weight: "medium", marking) },
    qm.ink(d, "subject"),
    date,
  ).filter(part => part != none).join[ ·~],
  // The space before the words is room for Word, which sets the line a little wider.
  page-label: (page, pages) => [#h(8pt)Page~#page~of~#pages],
)

#set footnote.entry(separator: pad(left: hang, line(length: 30%, stroke: 0.5pt + kit.ink)))
#show footnote.entry: pad.with(left: hang, right: -hang)

#kit.opening(letterhead: kit.letterhead(
  name: [Memorandum],
  tagline: marking,
  details: if d.logo != none {
    let mark(..size) = qm.image(d, "logo", decorative: true, ..size)
    align(right, kit.bounded(mark, width: 104pt, height: 36pt))
    block(above: 7pt, width: 100%, align(right, text(fill: kit.ink, weight: "medium", qm.ink(d, "organization"))))
  } else {
    show "&": text.with(style: "italic", fill: kit.accent)
    set text(font: kit.display, size: size.organization, weight: "medium", fill: kit.ink, overhang: false)
    // Down to the baseline of the word opposite.
    v(kit.cap.serif * (kit.size.name - size.organization))
    block(above: 0pt, width: 100%, align(right, qm.ink(d, "organization")))
  },
))

// Word hangs the letterhead on the paragraph after it. Without this one that is the first
// paragraph of the text, which a long list of names puts on the second page.
#v(-2 * kit.pitch.body)
#par(text(size: 1pt)[~])
#kit.across(kit.ledger(
  names: hang,
  people-entry([To], d.to),
  people-entry([From], d.from),
  people-entry([Cc], d.cc),
  kit.entry([Date], date, ruled: false),
  kit.entry([Subject], size: size.subject, if d.subject != "" {
    set par(leading: 0.4em)
    heading(level: 1, text(font: kit.display, size: size.subject, weight: "medium", qm.ink(d, "subject")))
  }),
))

#let attachments = qm.ink(d, "attachments").filter(it => it != none)

#if written { v(kit.gap) }
#pad(left: hang, right: -hang, {
  set heading(offset: 1)
  show selector.or(..range(3, 8).map(level => heading.where(level: level))): set text(weight: "regular", style: "italic")
  kit.body(
    d.at("$body", default: ""),
    none,
    if attachments.len() > 0 {
      if written { v(kit.gap) }
      pad(left: -hang, kit.across(kit.ledger(
        names: hang,
        kit.entry([Attachments], enum(..attachments)),
      )))
    },
  )
})
