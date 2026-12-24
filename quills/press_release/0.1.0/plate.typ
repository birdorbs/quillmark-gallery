#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/letter-kit:0.1.0" as kit

#let size = (nameplate: 15pt, headline: 26pt, subhead: 13pt, release: 9pt, embargo: 10.5pt, reach: 9pt)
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

#let document-embargo = "EMBARGOED" + if until != none {
  " until " + clock(until) + if d.release.time_zone != "" { " " + qm.str(d.release.time_zone) } + ", " + until.display(page.date)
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
      qm.warn("date", "The embargo lifts on " + lifts.display(page.date) + " and the dateline says " + d.date.display(page.date) + ". Check that both are meant.")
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
    grid(columns: 1fr, stroke: (y: kit.rule), inset: (y: band-inset), upper(qm.region("release.value")[For immediate release]))
  }
}

// `body` at `size`, or smaller where that would take a second line.
#let on-one-line(body, size) = layout(column => {
  let natural = measure(text(size: size, body)).width
  text(size: size * calc.min(1, 0.99 * column.width / calc.max(natural, 1pt)), body)
})

// The embargo again, for the head of every later page: pages part.
#let banner = if embargoed {
  set text(font: kit.sans, weight: "medium", tracking: 0.06em, fill: white)
  // The width is written out for Word, which would stop a fraction at the text column.
  let across = page.measure + page.gutter + page.aside
  grid(columns: across, fill: kit.accent, inset: (x: 12pt, y: 5.8pt), on-one-line(upper(embargo), size.release))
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
  // The space before the words is room for Word, which sets the line a little wider.
  page-label: (page, pages) => [#h(8pt)Page~#page~of~#pages],
  continued: text(size: kit.size.note, fill: kit.muted)[— more —],
)

#let nameplate = if organization != none and not (d.from.logo != none and d.from.logo_has_name) {
  show "&": set text(fill: kit.accent)
  set par(leading: 0.4em)
  let face = (font: kit.display, weight: "medium")
  layout(column => text(
    ..face,
    size: fitting(qm.str(d.from.name), size.nameplate, column.width, ..face),
    organization,
  ))
}
#let logo = if d.from.logo != none {
  kit.bounded((..size) => qm.image(d.from, "logo", decorative: true, ..size), height: 36pt)
}

#let label = text(font: kit.sans, size: size.release, weight: "medium", tracking: 0.06em, fill: kit.accent, upper[News release])

#kit.opening(letterhead: if logo != none and nameplate != none {
  context {
    let mark = measure(logo).width + 12pt
    grid(
      columns: (mark, page.measure - mark, 1fr),
      column-gutter: (0pt, page.gutter),
      align: left + bottom,
      logo, nameplate, label,
    )
  }
} else {
  grid(
    columns: (page.measure, 1fr),
    column-gutter: page.gutter,
    align: left + bottom,
    logo + nameplate, label,
  )
})

#kit.across({
  release-line
  context {
    if d.headline != "" {
      set par(leading: 0.36em)
      let across = page.measure + page.gutter + page.aside
      let face = (font: kit.display, weight: "medium")
      let size = fitting(qm.str(d.headline), size.headline, across, ..face)
      block(above: 24pt, below: 0pt, heading(level: 1, balanced(text(..face, size: size, qm.ink(d, "headline")), across)))
    }
    if d.subhead != "" {
      set par(leading: 0.5em)
      let across = page.measure + page.gutter
      let size = fitting(qm.str(d.subhead), size.subhead, across)
      block(above: 16pt, below: 0pt, balanced(text(size: size, fill: kit.muted, qm.ink(d, "subhead")), across))
    }
  }
})

#v(kit.gap)

// The narrow column: whom to ring

#let practical = context {
  let width = page.aside
  let details = d.contacts.map(row => (qm.str(row.phone), qm.str(row.email))).flatten()
  // One size for every number and address: the largest that holds them on a line, down to the
  // kit's small type.
  let reach = calc.clamp(
    calc.min(..details.map(value => {
      let natural = measure(text(font: kit.sans, size: size.reach, value)).width
      size.reach * calc.min(1, 0.99 * width / calc.max(natural, 1pt))
    }), size.reach) / 1pt,
    kit.size.small / 1pt,
    size.reach / 1pt,
  ) * 1pt
  set text(font: kit.sans, size: reach, fill: kit.ink)
  set par(leading: kit.leading.small, spacing: kit.leading.small)
  // An address breaks after its @ and its slashes, and a word wider than the column anywhere.
  let held(value, body) = {
    show regex("[@/]\\b"): it => it + box()
    let words = value.split(regex("[\\s@/-]+")).dedup()
    words.filter(word => measure(word).width > width).fold(body, (body, word) => {
      show word: it => {
        show regex("."): it => it + box()
        it
      }
      body
    })
  }
  let part(row, key, draw: body => body) = {
    let value = qm.str(row.at(key))
    if value != "" { draw(held(value, qm.ink(row, key))) }
  }
  let small = text.with(size: kit.size.small, fill: kit.muted)
  let contacts = d.contacts.map(row => kit.lines(
    part(row, "name", draw: text.with(weight: "medium")),
    part(row, "title", draw: small),
    part(row, "phone", draw: body => telephone(qm.str(row.phone), body)),
    part(row, "email", draw: body => link("mailto:" + qm.str(row.email), body)),
  )).filter(contact => contact != none)
  let labelled(name, body) = if body != none { kit.lines(kit.label(name), body) }
  let groups = (
    ..contacts.enumerate().map(((i, contact)) => if i > 0 { contact } else {
      labelled(if contacts.len() == 1 [Media contact] else [Media contacts], contact)
    }),
    labelled([Pictures], part(d, "pictures", draw: linked)),
  ).filter(group => group != none)
  groups.map(group => block(above: 0pt, below: kit.leading.small + 9pt, group)).join()
}

// Beside the first lines of the text, its first label on their baseline.
#place(left, dy: kit.cap.serif * kit.size.body - kit.cap.sans * kit.size.label, block(
  width: page.measure + page.gutter + page.aside,
  grid(columns: (page.measure, 1fr), column-gutter: page.gutter, [], practical),
))

#set heading(offset: 1)

#let about = if d.from.about != "" or d.from.website != "" {
  set text(size: kit.size.note)
  set par(leading: kit.leading.note, spacing: kit.leading.note + 4pt)
  block(above: 2 * kit.pitch.body, below: 0pt, stroke: (top: kit.rule), inset: (top: 10pt), width: 100%, {
    if organization != none { block(above: 0pt, below: kit.leading.note + 2pt, kit.label[About #organization]) }
    qm.ink(d, "from.about")
    if d.from.about != "" { parbreak() }
    if d.from.website != "" { link(web(qm.str(d.from.website)), qm.ink(d, "from.website")) }
  })
}

// The kit opens the ending with a paragraph's space, so the rest of the room over ### is inside it.
#let over = kit.leading.body + kit.gap

#kit.body(
  if written [#if dateline != none [#dateline — ]#message],
  none,
  about,
  if written { block(above: over, below: 0pt, width: 100%, inset: (top: 1.5 * kit.pitch.body - over), align(center, text(fill: kit.muted)[\#\#\#])) },
)
