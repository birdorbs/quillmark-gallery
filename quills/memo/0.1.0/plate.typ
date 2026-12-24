#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/letter-kit:0.1.0" as kit

// The labels hang in this column, and the values, the text and the attachments share its edge.
#let hang = 72pt
#let columns-from = 7

#let d = qm.data
#let date = qm.ink(d, "date", kit.date-pattern(d.paper))
#let marking = qm.ink(d, "marking")

#let person(row) = {
  (qm.ink(row, "name"), qm.ink(row, "title")).filter(part => part != none).join[, ]
}

#let roll(people) = {
  let listed(people) = people.map(it => block(above: kit.leading.body, below: 0pt, par(hanging-indent: 1em, it))).join()
  if people.len() < columns-from { return listed(people) }
  let half = calc.ceil(people.len() / 2)
  grid(columns: (1fr, 1fr), column-gutter: 18pt, listed(people.slice(0, half)), listed(people.slice(half)))
}

#let people(rows) = roll(rows.filter(row => row.name != "" or row.title != "").map(person))

#show: kit.sheet.with(
  paper: d.paper,
  title: if d.subject != "" { qm.str(d.subject) } else { "Memorandum" },
  author: d.from.map(row => qm.str(row.name)).filter(name => name != ""),
  running: (
    if marking != none { text(fill: kit.ink, weight: "medium", marking) },
    qm.ink(d, "subject"),
    date,
  ).filter(part => part != none).join[#h(0.5em)·#h(0.5em)],
)

#kit.opening(letterhead: kit.letterhead(
  name: [Memorandum],
  tagline: marking,
  details: if d.logo != none {
    let mark(..size) = qm.image(d, "logo", decorative: true, ..size)
    align(right, kit.bounded(mark, width: 104pt, height: 36pt))
    block(above: 7pt, width: 100%, align(right, text(fill: kit.ink, weight: "medium", qm.ink(d, "organization"))))
  } else {
    show "&": text.with(style: "italic", fill: kit.accent)
    set text(font: kit.display, size: 12pt, weight: "medium", fill: kit.ink)
    block(width: 100%, align(right, qm.ink(d, "organization")))
  },
))

#kit.across(kit.ledger(
  names: hang,
  kit.entry([To], people(d.to)),
  kit.entry([From], people(d.from)),
  kit.entry([Cc], roll(qm.ink(d, "cc").filter(it => it != none))),
  kit.entry([Date], date),
  kit.entry([Subject], if d.subject != "" { heading(level: 1, qm.ink(d, "subject")) }),
))

#let attachments = qm.ink(d, "attachments").filter(it => it != none)

#v(kit.gap)
#pad(left: hang, right: -hang, {
  set heading(offset: 1)
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
  kit.body(
    d.at("$body", default: ""),
    none,
    if attachments.len() > 0 {
      v(kit.gap)
      pad(left: -hang, kit.across(kit.ledger(names: hang, kit.entry([Attachments], enum(..attachments)))))
    },
  )
})
