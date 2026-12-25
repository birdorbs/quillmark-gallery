#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/letter-kit:0.1.0" as kit

#let size = (nameplate: 16pt, headline: 19pt, subhead: 12.5pt)

#let d = qm.data
#let page = kit.geometry(d.paper)
#let a4 = d.paper == "a4"
#let date = qm.ink(d, "date", page.pattern)
#let day-pattern = "[weekday]" + if a4 { " " } else { ", " } + page.pattern
#let organization = qm.ink(d, "from.name")
#let message = d.at("$body", default: "")
#let written = message != ""
#let half = (page.measure - 24pt) / 2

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

#let document-embargo = "EMBARGOED" + if until != none {
  " until " + clock(until) + if d.release.time_zone != "" { " " + qm.str(d.release.time_zone) } + ", " + until.display(page.pattern)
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
    // Close to midnight the day can differ between the embargo's clock and the dateline's city.
    let zones-apart = d.date != none and (
      (d.date - lifts == duration(days: 1) and until.hour() >= 16)
        or (lifts - d.date == duration(days: 1) and until.hour() < 8)
    )
    if d.date != none and d.date != lifts and not zones-apart {
      qm.warn("date", "The embargo lifts on " + lifts.display(page.pattern) + " and the dateline says " + d.date.display(page.pattern) + ". Check that both are meant.")
    }
  }
}

#let release-line = if embargoed {
  block(above: 0pt, below: 0pt, text(weight: "semibold", fill: kit.accent, upper(embargo)))
  block(above: kit.leading.note + 2pt, below: 0pt)[
    Not for publication, broadcast or posting#if until != none [ before then].
  ]
} else if d.release.value == "immediate" {
  text(weight: "semibold", upper(qm.region("release.value")[For immediate release]))
}

// `body` at `size`, or smaller where that would take a second line.
#let on-one-line(body, size) = layout(column => {
  let natural = measure(text(size: size, body)).width
  text(size: size * calc.min(1, 0.99 * column.width / calc.max(natural, 1pt)), body)
})

// The embargo again, for the head of every later page: pages part.
#let banner = if embargoed {
  on-one-line(text(weight: "semibold", fill: kit.accent, upper(embargo)), kit.size.note)
}

#if (d.headline != "" or written) and d.contacts.all(row => row.phone == "" and row.email == "") {
  qm.warn("contacts", "This release gives a reporter nobody to reach. Add a contact with a telephone number or an email address.")
}

// Setting to a width

// The size, no more than `size`, at which the longest word of `words` fits `width`.
#let fitting(words, size, width, ..face) = {
  let longest = calc.max(..words.split(regex("[\\s-]+")).map(word => measure(text(size: size, ..face, word)).width), 1pt)
  size * calc.min(1, 0.995 * width / longest)
}

// `body` in lines of even length: the narrowest block that takes no more lines than `width` does.
#let balanced(body, width) = {
  let height(width) = measure(block(width: width, body)).height
  let (low, high) = (width / 2, width)
  let most = height(width) + 0.1pt
  while high - low > 1pt {
    let middle = (low + high) / 2
    if height(middle) <= most { high = middle } else { low = middle }
  }
  block(above: 0pt, below: 0pt, width: high, body)
}

// Links, which look like the text around them

#let bare(address) = address.trim(regex("https?://"), at: start).trim("/", at: end)
#let web(address) = if address.contains("://") { address } else { "https://" + address }
#let telephone(number, body) = {
  let main = number.replace(regex("(?i)[\\s,]*(ext\\.?|x)\\s*\\d+$"), "").replace("(0)", "")
  if main.match(regex("^\\+?[\\d\\s().-]{6,}$")) == none { return body }
  link("tel:" + main.replace(regex("[^\\d+]"), ""), body)
}
#let linked(body) = {
  show regex("(https?://|[\\w.+-]+@)?[\\w-]+(\\.[\\w-]+)*\\.[a-z]{2,}(/[^\\s]*[\\w/])?"): it => {
    link(if it.text.contains("@") { "mailto:" + it.text } else { web(it.text) }, it)
  }
  body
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
  title: if embargoed { document-embargo + ": " } + if d.headline != "" { qm.str(d.headline) } else { "News release" },
  author: qm.str(d.from.name),
  banner: banner,
  running: if d.headline != "" { on-one-line(qm.ink(d, "headline"), kit.size.small) },
  continued: text(size: kit.size.note)[— more —],
)

#let nameplate = if organization != none and not (d.from.logo != none and d.from.logo_has_name) {
  set par(leading: 0.4em)
  let face = (font: kit.display, weight: "medium")
  layout(column => text(
    ..face,
    size: fitting(qm.str(d.from.name), size.nameplate, column.width, ..face),
    organization,
  ))
}
#let logo = if d.from.logo != none {
  kit.bounded((..size) => qm.image(d.from, "logo", decorative: true, ..size), height: 34pt)
}

#kit.opening(letterhead: context {
  let label = [News release]
  let mark = measure(logo)
  let cells = (
    if logo != none { (mark.width + 12pt, logo) },
    (1fr, nameplate),
    (measure(label).width + 2pt, label),
  ).filter(cell => cell != none)
  block(width: 100%, above: 0pt, below: 0pt, stroke: (bottom: kit.rule), inset: (bottom: 11pt), grid(
    columns: cells.map(cell => cell.first()),
    rows: if logo != none { mark.height } else { auto },
    align: horizon,
    ..cells.map(cell => cell.last()),
  ))
})

// When the news may be used, then whom to ring

#let contacts = {
  let part(row, key, draw: body => body) = if row.at(key) != "" { draw(qm.ink(row, key)) }
  (
    ..d.contacts.map(row => ([Media contact], kit.lines(
      (part(row, "name"), part(row, "title")).filter(part => part != none).join[, ],
      part(row, "phone", draw: body => telephone(qm.str(row.phone), body)),
      part(row, "email", draw: body => link("mailto:" + qm.str(row.email), body)),
    ))),
    ([Pictures], if d.pictures != "" { linked(qm.ink(d, "pictures")) }),
  ).filter(group => group.last() != none).map(((name, body)) => kit.lines(strong(name), kit.held(body, half)))
}

#{
  set text(size: kit.size.note)
  set par(leading: kit.leading.note, spacing: kit.leading.note)
  if release-line != none { block(above: 12pt, below: 0pt, text(size: kit.size.body, release-line)) }
  if contacts.len() > 0 {
    block(above: 15pt, below: 0pt, grid(columns: (half, half), column-gutter: 24pt, row-gutter: 11pt, ..contacts))
  }
}

#context {
  if d.headline != "" {
    set par(leading: 0.42em)
    let face = (font: kit.display, weight: "medium")
    let size = fitting(qm.str(d.headline), size.headline, page.measure, ..face)
    block(above: 24pt, below: 0pt, heading(level: 1, balanced(text(..face, size: size, qm.ink(d, "headline")), page.measure)))
  }
  if d.subhead != "" {
    set par(leading: 0.55em)
    let size = fitting(qm.str(d.subhead), size.subhead, page.measure)
    block(above: 12pt, below: 0pt, balanced(text(size: size, qm.ink(d, "subhead")), page.measure))
  }
}

#if d.headline != "" or d.subhead != "" { v(20pt, weak: true) }

#set heading(offset: 1)

// The kit opens the ending with a paragraph's space, so the rest of the room over About and over
// ### is inside each.
#let over = kit.leading.body + kit.gap

#let about = if d.from.about != "" or d.from.website != "" {
  set text(size: kit.size.note)
  set par(leading: kit.leading.note, spacing: kit.leading.note + 4pt)
  block(above: over, below: 0pt, inset: (top: 1.5 * kit.pitch.body - over), {
    if organization != none { block(above: 0pt, below: kit.leading.note + 1pt, strong[About #organization]) }
    qm.ink(d, "from.about")
    if d.from.about != "" { parbreak() }
    if d.from.website != "" { link(web(qm.str(d.from.website)), qm.region("from.website", bare(qm.str(d.from.website)))) }
  })
}

#kit.body(
  if written [#if dateline != none [#dateline — ]#message],
  none,
  about,
  if written { block(above: over, below: 0pt, width: 100%, inset: (top: 1.5 * kit.pitch.body - over), align(center)[\#\#\#]) },
)
