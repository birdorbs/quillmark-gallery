#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/letter-kit:0.1.0" as kit

// The column the labels of the heading stand in.
#let names = 64pt
#let columns-from = 7
#let column-gap = 18pt

#let d = qm.data
#let date = qm.ink(d, "date", kit.date-pattern(d.paper))
#let marking = qm.ink(d, "marking")

#let person(row) = {
  (qm.ink(row, "name"), qm.ink(row, "title")).filter(part => part != none).join[, ]
}

#let roll(people) = context {
  let columns = if people.len() < columns-from { 1 } else { 2 }
  let page = kit.geometry(d.paper)
  let width = (page.measure - names - (columns - 1) * column-gap) / columns
  let turn = 1em.to-absolute()
  grid(
    columns: (1fr,) * columns,
    column-gutter: column-gap,
    row-gutter: kit.leading.address + if columns > 1 { 3pt } else { 0pt },
    ..people.map(it => grid.cell(breakable: false, par(hanging-indent: turn, kit.held(it, width - turn)))),
  )
}

#let people-entry(name, rows) = {
  let people = rows.filter(row => row.name != "" or row.title != "").map(person)
  if people.len() > 0 { kit.entry(name, roll(people), breakable: people.len() >= columns-from) }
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
    if date != none { box(date) },
  ).filter(part => part != none).join[ ·~],
)

#set footnote.entry(separator: line(length: 30%, stroke: 0.5pt + kit.ink))

#let owner = if d.logo != none {
  let mark(..size) = qm.image(d, "logo", decorative: true, ..size)
  let logo = kit.bounded(mark, width: 104pt, height: 34pt)
  let name = if d.organization != "" { qm.ink(d, "organization") }
  context {
    let drawn = measure(logo)
    if name != none and drawn.width <= 2 * drawn.height {
      // The points beyond the logo are room for Word, which clips a picture as wide as its cell.
      grid(columns: (1fr, drawn.width + 3pt), column-gutter: 5pt, align: right + horizon, name, logo)
    } else {
      block(above: 0pt, below: 0pt, logo)
      if name != none { block(above: 8pt, below: 0pt, kit.small(fill: kit.ink, name)) }
    }
  }
} else if d.organization != "" {
  // Down to the baseline of the word opposite.
  v(kit.cap.serif * (kit.size.name - kit.size.body))
  block(above: 0pt, below: 0pt, qm.ink(d, "organization"))
}

#kit.opening(letterhead: grid(
  columns: (auto, 1fr),
  column-gutter: 24pt,
  align: (left + top, right + top),
  {
    block(above: 0pt, below: 0pt, text(font: kit.display, size: kit.size.name, weight: "medium")[Memorandum])
    if marking != none { block(above: 10pt, below: 0pt, text(size: kit.size.note, weight: "semibold", marking)) }
  },
  owner,
))

// Word hangs the letterhead on the paragraph after it. Without this one that is the first
// paragraph of the text, which a long list of names puts on the second page.
#v(-1.5 * kit.pitch.body)
#par(text(size: 1pt)[~])
#kit.ledger(
  names: names,
  ruled: false,
  people-entry([To:], d.to),
  people-entry([From:], d.from),
  people-entry([Cc:], d.cc),
  kit.entry([Date:], date),
  kit.entry([Subject:], if d.subject != "" { heading(level: 1, qm.ink(d, "subject")) }),
)
#block(above: 0pt, below: kit.leading.body + 1.6 * kit.gap, line(length: 100%, stroke: 0.75pt + kit.ink))

#let attachments = qm.ink(d, "attachments").filter(it => it != none)

#set heading(offset: 1)
#show selector.or(..range(3, 8).map(level => heading.where(level: level))): set text(weight: "regular", style: "italic")
#kit.body(
  d.at("$body", default: ""),
  none,
  if attachments.len() > 0 {
    v(kit.gap)
    kit.notes(kit.note([Attachments], (enum(spacing: kit.leading.note, ..attachments),)))
  },
)
