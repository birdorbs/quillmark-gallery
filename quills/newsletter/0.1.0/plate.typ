#import "@local/quillmark-helper:0.2.0" as qm

#let d = qm.data

#let ink-color = rgb("#1E2329")
#let slate = rgb("#2B4C6F")
#let muted = rgb("#4F5964")
#let hairline-color = rgb("#AEB7C0")

#let serif = "DM Serif Display"
#let sans = "Atkinson Hyperlegible"
#let sans-cap = 0.668em
#let serif-cap = 0.66em

#let nameplate-largest = 40pt
#let nameplate-smallest = 25pt
#let lead-size = 24pt
#let headline-size = 17pt
#let quote-size = 14pt
#let body-size = 10.5pt
#let small-size = 8.5pt

#let margin = 0.6in
#let gutter = 0.25in
#let measure-one = 4.75in
#let logo-box = (width: 36mm, height: 24mm)
#let tile-size = 12mm
#let row-height = 15mm
#let between-parts = 18pt
#let within-part = 6pt
#let heavy-rule = 3pt
#let hairline = 0.5pt

#let papers = (us_letter: (name: "us-letter", width: 8.5in), a4: (name: "a4", width: 210mm))
#let paper = papers.at(d.paper, default: papers.us_letter)
#let one-column-inset = (paper.width - 2 * margin - measure-one) / 2
#let two-column = d.layout != "one_column"

#let pitch(size, cap: sans-cap) = size - cap
#let label-text(body, fill: slate) = text(size: small-size, weight: "bold", tracking: 0.08em, fill: fill, upper(body))
#let small(body, fill: muted) = text(size: small-size, fill: fill, body)
#let joined(parts, sep: [ #sym.dot.c ]) = parts.filter(part => part != none).join(sep)
#let whole(body) = if body != none { box(body) }
#let present(value) = value != "" and value != none
#let trimmed(body) = {
  if type(body) != content or not body.has("children") { return body }
  let children = body.children
  while children.len() > 0 and children.last().func() in (linebreak, parbreak, [ ].func()) {
    let _ = children.pop()
  }
  children.join()
}

#let balanced(body) = layout(region => {
  let natural = measure(body).width
  if natural <= region.width { return body }
  let lines = measure(block(width: region.width, body)).height
  let (narrow, wide) = (region.width / 2, region.width)
  for _ in range(9) {
    let middle = (narrow + wide) / 2
    if measure(block(width: middle, body)).height > lines { narrow = middle } else { wide = middle }
  }
  block(width: wide, body)
})

#let name = if present(d.title) { qm.str(d.title) } else { "Newsletter" }

#set document(title: name, author: if present(d.from.name) { qm.str(d.from.name) } else { () })
#set text(font: sans, size: body-size, fill: ink-color, lang: "en", hyphenate: false)
#set par(leading: pitch(15pt), spacing: pitch(22.5pt), justify: false)
#show heading: set text(weight: "regular")
#show heading: set block(above: 0pt, below: 0pt)
#show heading.where(level: 3): it => block(above: 14pt, below: 6pt, sticky: true, text(size: body-size, weight: "bold", it.body))
#show heading.where(level: 4): it => block(above: 12pt, below: 6pt, sticky: true, text(size: body-size, weight: "bold", style: "italic", it.body))
#show link: underline.with(stroke: 0.5pt + slate, offset: 2pt)
#show list: set block(above: 7.5pt + sans-cap, below: 7.5pt + sans-cap)
#show enum: set block(above: 7.5pt + sans-cap, below: 7.5pt + sans-cap)

#let issue-date = if present(d.edition) { qm.ink(d, "edition") } else if d.issued != none {
  qm.ink(d, "issued", "[month repr:long] [year]")
}
#let issue-line = joined((
  if present(d.volume) [Vol. #qm.ink(d, "volume")],
  if present(d.number) [No. #qm.ink(d, "number")],
  issue-date,
))

#set page(
  paper: paper.name,
  margin: margin,
  header: context if here().page() > 1 {
    set text(size: small-size, fill: muted)
    set par(leading: pitch(11pt))
    block(below: 0pt, grid(
      columns: (1fr, auto),
      column-gutter: 12pt,
      text(font: serif, size: body-size, fill: ink-color, qm.ink(d, "title")),
      joined((issue-date, counter(page).display("1 of 1", both: true))),
    ))
    v(4pt, weak: false)
    line(length: 100%, stroke: hairline + hairline-color)
  },
)

#let tile(day, region: none) = {
  let face = grid(
    columns: (tile-size,),
    rows: (tile-size * 0.62, tile-size * 0.38),
    stroke: 0.75pt + slate,
    align: center + horizon,
    text(size: quote-size, weight: "bold", day.display("[day padding:none]")),
    grid.cell(fill: slate, text(size: small-size, weight: "bold", tracking: 0.08em, fill: white, upper(day.display("[month repr:short]")))),
  )
  if region == none { face } else { qm.region(region, face) }
}

#let nameplate() = {
  let logo = d.from.logo
  let tagline = qm.ink(d, "tagline")
  let has-title = present(d.title)
  context {
    let mark = if logo != none {
      let tall = qm.image(d.from, "logo", decorative: true, height: logo-box.height)
      if measure(tall).width > logo-box.width { qm.image(d.from, "logo", decorative: true, width: logo-box.width) } else { tall }
    }
    let room = page.width - 2 * margin - if mark != none { measure(mark).width + 6mm } else { 0pt }
    let size = nameplate-largest
    if has-title {
      let natural = measure(text(font: serif, size: nameplate-largest, qm.ink(d, "title"))).width
      if natural > room {
        let fitted = nameplate-largest * (room / natural) * 0.995
        size = calc.max(nameplate-smallest, fitted)
        if fitted < nameplate-smallest {
          qm.warn("title", "This name is too long to print on one line at the head of the page, so it wraps. Shorten it, or use a smaller logo.")
        }
      }
    }
    let words = {
      if has-title {
        set par(leading: pitch(size * 1.05, cap: serif-cap))
        heading(level: 1, text(font: serif, size: size, qm.ink(d, "title")))
      }
      if tagline != none {
        block(above: 8pt, text(size: body-size, fill: muted, tagline))
      }
    }
    if mark != none or has-title or tagline != none {
      block(below: 10pt, grid(
        columns: if mark != none { (auto, 1fr) } else { (1fr,) },
        column-gutter: 6mm,
        align: horizon,
        ..(if mark != none { (mark,) } else { () }),
        words,
      ))
    }
  }
  let publisher = qm.ink(d.from, "name")
  if publisher != none or issue-line != none {
    block(below: 5pt, grid(
      columns: (1fr, auto),
      column-gutter: 12pt,
      label-text(publisher, fill: ink-color),
      label-text(issue-line, fill: ink-color),
    ))
  }
  block(below: 0pt, line(length: 100%, stroke: heavy-rule + slate))
}

#let weekday(day) = day.display("[weekday]")
#let calendar-row(row) = {
  let path = row.at("$path")
  let first = row.date
  let last = row.until
  if first != none and last != none and last < first {
    qm.warn(path + "until", "The last day is before the first, so only the first day is printed. Check both dates.")
    last = none
  }
  if last == first { last = none }
  let when = if first == none { none } else if last == none {
    qm.region(path + "date", weekday(first))
  } else {
    let end = last.display(if last.year() == first.year() { "[month repr:short] [day padding:none]" } else { "[month repr:short] [day padding:none], [year]" })
    [#qm.region(path + "date", weekday(first)) to #qm.region(path + "until")[#weekday(last), #end]]
  }
  block(breakable: false, grid(
    columns: (tile-size, 1fr),
    column-gutter: 3.5mm,
    block(height: row-height, if first != none { tile(first, region: path + "date") }),
    {
      set par(leading: pitch(11pt))
      block(below: 3pt, {
        set par(leading: pitch(13pt))
        qm.ink(row, "event")
      })
      small(joined((whole(when), whole(qm.ink(row, "time")))))
      if present(row.place) { linebreak(); small(qm.ink(row, "place")) }
    },
  ))
}

#let dates-band() = {
  let rows = d.calendar.filter(row => present(row.event) or row.date != none)
  if rows.len() == 0 { return }
  let dated = rows.filter(row => row.date != none).sorted(key: row => row.date)
  let undated = rows.filter(row => row.date == none)
  for row in undated {
    qm.warn(row.at("$path") + "date", "This date has no day, so it prints last, without a date. Give its day as YYYY-MM-DD.")
  }
  let ordered = dated + undated
  let stack-of(part) = stack(spacing: 0pt, ..part.map(calendar-row))
  block(above: 12pt, below: 0pt, breakable: false, {
    let head = block(height: 9mm, below: 0pt, align(horizon, heading(level: 2, text(font: serif, size: quote-size)[Dates])))
    if two-column {
      let split = calc.ceil(ordered.len() / 2)
      head
      grid(columns: (1fr, 1fr), column-gutter: gutter, stack-of(ordered.slice(0, split)), stack-of(ordered.slice(split)))
    } else {
      pad(x: one-column-inset, { head; stack-of(ordered) })
    }
    v(4pt, weak: false)
    line(length: 100%, stroke: hairline + hairline-color)
  })
}

#let pull-quote(card) = block(
  above: 12pt,
  below: 14pt,
  breakable: false,
  width: 100%,
  inset: (y: 9pt),
  stroke: (top: 1pt + slate, bottom: 1pt + slate),
  {
    set par(leading: pitch(18pt, cap: serif-cap))
    balanced(text(font: serif, style: "italic", size: quote-size, fill: slate, qm.ink(card, "pull_quote")))
  },
)

#let paragraphs(body) = {
  let children = if body.has("children") { body.children } else { (body,) }
  let groups = ((),)
  for child in children {
    if child.func() == parbreak { groups.push(()) } else { groups.at(-1).push(child) }
  }
  groups.filter(group => group.any(child => child.func() != [ ].func()))
}

#let article-body(card) = {
  let body = card.at("$body", default: "")
  let quote = present(card.pull_quote)
  let parts = if body == "" { () } else { paragraphs(body) }
  let after = if parts.len() >= 3 { 2 } else if parts.len() == 2 { 1 } else { none }
  if quote and after == none {
    qm.warn(card.at("$path") + "pull_quote", "A pull quote prints after the article's second paragraph, and this article has fewer than two, so it prints none. Write a second paragraph or leave the quote blank.")
  }
  set heading(offset: 2)
  for (i, part) in parts.enumerate() {
    part.join()
    parbreak()
    if quote and after == i + 1 { pull-quote(card) }
  }
}

#let article(card, lead: false) = {
  let size = if lead { lead-size } else { headline-size }
  block(above: between-parts, below: 0pt, sticky: true, {
    if present(card.section) {
      block(below: 5pt, sticky: true, label-text(qm.ink(card, "section")))
    }
    if present(card.headline) {
      set par(leading: pitch(size * 1.08, cap: serif-cap))
      balanced(heading(level: 2, text(font: serif, size: size, qm.ink(card, "headline"))))
    }
    if present(card.byline) {
      block(above: within-part + size * 0.22, sticky: true, small(qm.ink(card, "byline")))
    }
  })
  let photo = qm.image(card, "photo", width: 100%)
  if photo != none {
    block(above: 10pt, below: 0pt, breakable: false, sticky: true, {
      photo
      if present(card.caption) { block(above: 5pt, small(qm.ink(card, "caption"))) }
    })
  }
  block(above: 10pt, below: 0pt, article-body(card))
}

#let notice(card) = {
  if not (present(card.heading) or card.at("$body", default: "") != "" or present(card.action) or card.reply_by != none) { return }
  let dated = card.reply_by != none
  block(above: between-parts, below: 0pt, breakable: false, width: 100%, grid(
    columns: if dated { (1fr, auto) } else { (1fr,) },
    inset: (x, y) => (top: 10pt, bottom: 11pt, left: if x == 0 { 10pt } else { 0pt }, right: 10pt),
    stroke: (x, y) => (
      top: 0.75pt + slate,
      bottom: 0.75pt + slate,
      left: if x == 0 { 0.75pt + slate },
      right: if x == 1 or not dated { 0.75pt + slate },
    ),
    {
      if present(card.heading) {
        set par(leading: pitch(17pt, cap: serif-cap))
        block(below: 8pt, heading(level: 2, text(font: serif, size: quote-size, qm.ink(card, "heading"))))
      }
      {
        set heading(offset: 2)
        card.at("$body", default: "")
      }
      if present(card.action) { block(above: 7.5pt, strong(qm.ink(card, "action"))) }
    },
    ..if dated {
      (
        {
          block(below: 5pt, label-text[Reply by])
          align(center, tile(card.reply_by, region: card.at("$path") + "reply_by"))
        },
      )
    },
  ))
}

#let contact-box() = {
  let from = d.from
  let people = d.contacts.filter(person => present(person.name) or present(person.role))
  let reach = joined((whole(qm.ink(from, "email")), joined((whole(qm.ink(from, "phone")), whole(qm.ink(from, "website"))))), sep: linebreak())
  let address = trimmed(qm.ink(from, "address"))
  if not (present(from.name) or address != none or reach != none or people.len() > 0) { return }
  block(above: between-parts, below: 0pt, width: 100%, {
    block(below: 0pt, sticky: true, {
      line(length: 100%, stroke: heavy-rule + slate)
      block(above: 10pt, below: 0pt, heading(level: 2, text(font: serif, size: quote-size)[Contact us]))
    })
    if present(from.name) or address != none or reach != none {
      block(above: 8pt, below: 0pt, breakable: false, {
        if present(from.name) { block(below: 6pt, strong(qm.ink(from, "name"))) }
        set par(leading: pitch(11pt))
        small(fill: ink-color, joined((address, reach), sep: linebreak()))
      })
    }
    for (i, person) in people.enumerate() {
      block(above: if i == 0 { 10pt } else { 8pt }, below: 0pt, breakable: false, {
        set par(leading: pitch(11pt))
        let ways = joined((whole(qm.ink(person, "email")), whole(qm.ink(person, "phone"))))
        joined((
          if present(person.role) { whole(label-text(qm.ink(person, "role"))) },
          if present(person.name) { whole(qm.ink(person, "name")) },
        ), sep: h(0.6em))
        if ways != none { linebreak(); small(ways) }
      })
    }
  })
}

#let cards = d.at("$cards", default: ())
#let first-article = cards.position(card => card.at("$kind") == "article")
#let flow = {
  for (i, card) in cards.enumerate() {
    let kind = card.at("$kind")
    if kind == "article" { article(card, lead: i == first-article) }
    else if kind == "notice" { notice(card) }
  }
  contact-box()
}

#nameplate()
#dates-band()

#block(above: 16pt, {
  if two-column {
    columns(2, gutter: gutter, flow)
  } else {
    pad(x: one-column-inset, flow)
  }
})
