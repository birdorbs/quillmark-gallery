#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/letter-kit:0.1.0" as kit

#let size = (nameplate: 15pt, headline: 26pt, subhead: 13pt, release: 9pt, embargo: 10.5pt)
#let band-inset = 9pt

#let d = qm.data
#let page = kit.geometry(d.paper)
#let a4 = d.paper == "a4"
#let date = qm.ink(d, "date", page.date)
#let day-pattern = "[weekday]" + if a4 { " " } else { ", " } + page.date
#let organization = qm.ink(d, "from.name")
#let message = d.at("$body", default: "")
#let written = message != ""

// The release line

#let clock(at) = if a4 { at.display("[hour]:[minute]") } else if at.minute() == 0 and at.hour() in (0, 12) {
  if at.hour() == 0 { "midnight" } else { "noon" }
} else {
  let hour = at.display("[hour repr:12 padding:none]")
  hour + if at.minute() > 0 { at.display(":[minute]") } + if at.hour() < 12 { " a.m." } else { " p.m." }
}

#let embargoed = d.release.value == "embargoed"
#let until = if embargoed { d.release.until }
#let embargo = if embargoed {
  qm.region("release.value")[Embargoed]
  if until != none {
    [ until ]
    qm.region("release.until", clock(until).replace(" ", "\u{00A0}"))
    if d.release.time_zone != "" [ #qm.ink(d, "release.time_zone")]
    [, ]
    qm.region("release.until", until.display(day-pattern).replace(" ", "\u{00A0}"))
  }
}

#if embargoed {
  if until == none {
    qm.warn("release.until", "This release is embargoed and does not say until when. Give the day and the time.")
  } else {
    if d.release.time_zone == "" {
      qm.warn("release.time_zone", "Say whose clock the embargo runs on, such as Eastern Time.")
    }
    if until.hour() == 0 and until.minute() == 0 {
      qm.warn("release.until", "Midnight can be read as either end of the day. Use 00:01 for the start of it.")
    }
    let lifts = datetime(year: until.year(), month: until.month(), day: until.day())
    if d.date != none and d.date != lifts {
      qm.warn("date", "The dateline gives a different day from the one the embargo lifts. Give " + lifts.display(page.date) + ", the day the news is out.")
    }
  }
}

#let release-line = {
  set text(font: kit.sans, size: size.release, weight: "medium", tracking: 0.06em)
  set par(leading: 0.6em, spacing: 6pt)
  if embargoed {
    set text(size: size.embargo, fill: white)
    // A grid, since Word narrows a filled block to its text.
    grid(columns: 1fr, fill: kit.accent, inset: (x: 12pt, y: band-inset + 1pt), {
      upper(embargo)
      parbreak()
      text(size: kit.size.small, weight: "regular", tracking: 0pt)[
        Not for publication, broadcast or posting#if until != none [ before then].
      ]
    })
  } else if d.release.value == "immediate" {
    block(width: 100%, stroke: (y: kit.rule), inset: (y: band-inset), upper(qm.region("release.value")[For immediate release]))
  }
}

// The dateline

#let place-name = (
  if d.city != "" { upper(qm.ink(d, "city")) },
  qm.ink(d, "region"),
).filter(part => part != none)
#let dateline = (..place-name, date).filter(part => part != none).join[, ]

// The page

#show: kit.sheet.with(
  paper: d.paper,
  title: if d.headline != "" { qm.str(d.headline) } else { "News release" },
  author: qm.str(d.from.name),
  running: (
    if embargoed { text(fill: kit.accent, weight: "medium", embargo) },
    qm.ink(d, "headline"),
  ).filter(part => part != none).join(linebreak()),
  // The space before the words is room for Word, which sets the line a little wider.
  page-label: (page, pages) => [#h(8pt)Page~#page~of~#pages],
  continued: text(size: kit.size.note, fill: kit.muted)[— more —],
)

#kit.opening(letterhead: grid(
  columns: (page.measure, 1fr),
  column-gutter: page.gutter,
  align: left + bottom,
  if d.from.logo != none {
    kit.bounded((..size) => qm.image(d.from, "logo", decorative: true, ..size), height: 36pt)
  } else {
    show "&": text.with(style: "italic", fill: kit.accent)
    text(font: kit.display, size: size.nameplate, weight: "medium", organization)
  },
  {
    if d.from.logo != none and organization != none {
      block(above: 0pt, below: 6pt, kit.small(fill: kit.ink, text(weight: "medium", organization)))
    }
    kit.label(fill: kit.accent)[News release]
  },
))

#kit.across({
  release-line
  if d.headline != "" {
    set par(leading: 0.36em)
    block(above: 24pt, below: 0pt, heading(level: 1, text(
      font: kit.display,
      size: size.headline,
      weight: "medium",
      qm.ink(d, "headline"),
    )))
  }
  if d.subhead != "" {
    set par(leading: 0.5em)
    block(above: 16pt, below: 0pt, width: page.measure + page.gutter, text(size: size.subhead, fill: kit.muted, qm.ink(d, "subhead")))
  }
})

#v(kit.gap)

#let contacts = d.contacts.map(row => kit.lines(
  text(fill: kit.ink, weight: "medium", qm.ink(row, "name")),
  qm.ink(row, "title"),
  qm.ink(row, "phone"),
  qm.ink(row, "email"),
)).filter(contact => contact != none)
#let labelled(name, body) = if body != none { kit.lines(kit.label(name), body) }
#let groups = (
  ..contacts.enumerate().map(((i, contact)) => if i > 0 { contact } else {
    labelled(if contacts.len() == 1 [Media contact] else [Media contacts], contact)
  }),
  labelled([Pictures], qm.ink(d, "pictures")),
).filter(group => group != none)

// Beside the first lines of the text, its first label on their baseline.
#place(left, dy: kit.cap.serif * kit.size.body - kit.cap.sans * kit.size.label, kit.letterhead(
  details: groups.enumerate().map(((i, group)) => if i > 0 { pad(top: 5pt, group) } else { group }),
))

#set heading(offset: 1)

#let about = if d.from.about != "" or d.from.website != "" {
  set text(size: kit.size.note)
  set par(leading: kit.leading.note, spacing: kit.leading.note + 4pt)
  block(above: 2 * kit.pitch.body, below: 0pt, stroke: (top: kit.rule), inset: (top: 10pt), width: 100%, {
    if organization != none { block(above: 0pt, below: kit.leading.note + 2pt, kit.label[About #organization]) }
    qm.ink(d, "from.about")
    if d.from.about != "" { parbreak() }
    qm.ink(d, "from.website")
  })
}

#kit.body(
  if written [#if dateline != none [#dateline — ]#message],
  none,
  about,
  if written { block(above: 1.5 * kit.pitch.body, below: 0pt, width: 100%, align(center, text(fill: kit.muted)[\#\#\#])) },
)
