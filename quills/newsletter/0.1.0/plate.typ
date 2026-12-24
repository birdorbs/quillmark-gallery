#import "@local/quillmark-helper:0.2.0" as qm

#let d = qm.data

#let ink-color = rgb("#1E2329")
#let slate = rgb("#2B4C6F")
#let muted = rgb("#4F5964")
#let wash = rgb("#E3E9EF")
#let hairline-color = rgb("#AEB7C0")

#let display = "DM Serif Display"
#let serif = "DM Serif Text"
#let sans = "Atkinson Hyperlegible"
#let sans-cap = 0.668em
#let serif-cap-ratio = 0.66
#let serif-cap = serif-cap-ratio * 1em

#let nameplate-largest = 46pt
#let nameplate-smallest = 34pt
#let lead-sizes = (30pt, 27pt, 24pt)
#let lead-lines = 3
#let headline-size = 17pt
#let quote-size = 14pt
#let day-size = 18pt
#let body-size = 10.5pt
#let small-size = 8.5pt
#let body-cap = body-size * 0.668
#let small-cap = small-size * 0.668

#let body-pitch = 15pt
#let event-pitch = 13pt
#let small-pitch = 11pt
#let notice-head-pitch = 17pt
#let quote-pitch = 18pt
#let nameplate-pitch = 1.05
#let descender = 0.3
#let headline-pitch = 1.08

#let margin = 0.6in
#let gutter = 0.25in
#let measure-one = 4.75in
#let logo-box = (width: 36mm, height: 24mm)
#let logo-gap = 6mm
#let tile-size = 12mm
#let tile-split = 0.62
#let tile-gap = 3.5mm
#let row-height = 15mm
#let band-head = 9mm

#let between-parts = 18pt
#let within-part = 6pt
#let half-line = body-pitch / 2
#let rule-lift = 4pt
#let label-gap = 5pt
#let folio-above = 14pt
#let kicker-gap = 11pt
#let entry-gap = 8pt
#let stack-gap = 10pt
#let notice-foot = 11pt
#let rule-gap = 9pt
#let subhead-above = 14pt
#let quote-above = 12pt
#let quote-below = 14pt
#let band-above = 12pt
#let band-below = 16pt
#let label-columns = 12pt
#let role-gap = 0.6em
#let tracking = 0.08em
#let heavy-rule = 3pt
#let rule = 1pt
#let tile-rule = 0.75pt
#let hairline = 0.5pt
#let underline-drop = 2pt

#let fit-slack = 0.995
#let byline-gap(size) = within-part + size * 0.22
#let text-gap(size) = within-part + size * 0.5

#let papers = (us_letter: (name: "us-letter", width: 8.5in, day-first: false), a4: (name: "a4", width: 210mm, day-first: true))
#let paper = papers.at(d.paper, default: papers.us_letter)
#let two-column = d.layout != "one_column"
#let text-width = paper.width - 2 * margin
#let column-width = if two-column { (text-width - gutter) / 2 } else { measure-one }
#let one-column-inset = (text-width - measure-one) / 2
#let calendar-text-width = column-width - tile-size - tile-gap
#let photo-tallest = column-width
#let photo-smallest = column-width / 2

#let pitch(size, cap: sans-cap) = size - cap
#let para-gap = pitch(1.5 * body-pitch, cap: body-cap)
#let label(body, fill: slate) = text(size: small-size, weight: "bold", tracking: tracking, fill: fill, upper(body))
#let label-text(body, fill: slate) = if body != none {
  set par(leading: pitch(small-pitch, cap: small-cap))
  label(body, fill: fill)
}
#let small(body, fill: muted) = text(size: small-size, fill: fill, body)
#let joined(parts, sep: [ #sym.dot.c ]) = parts.filter(part => part != none).join(sep)
#let present(value) = value != "" and value != none
#let trimmed(body) = {
  if type(body) != content or not body.has("children") { return body }
  let children = body.children
  while children.len() > 0 and children.last().func() in (linebreak, parbreak, [ ].func()) {
    let _ = children.pop()
  }
  children.join()
}

// The parts joined by `sep`, as many to a line as fit in `width`, with no `sep` at a line's end.
#let run-on(parts, width, sep: [ #sym.dot.c ]) = {
  let parts = parts.filter(part => part != none)
  if parts.len() == 0 { return none }
  context {
    let lines = ((parts.first(),),)
    for part in parts.slice(1) {
      if measure((lines.last() + (part,)).join(sep)).width <= width { lines.last().push(part) } else { lines.push((part,)) }
    }
    lines.map(line => line.join(sep)).join(linebreak())
  }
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
#set par(leading: pitch(body-pitch), spacing: para-gap, justify: false)
#show heading: set text(weight: "regular")
#show heading: set block(above: 0pt, below: 0pt)
#show heading: it => if it.level < 3 { it } else {
  block(above: subhead-above, below: within-part, sticky: true, text(
    size: body-size,
    weight: "bold",
    style: if it.level > 3 { "italic" } else { "normal" },
    it.body,
  ))
}
#show link: underline.with(stroke: hairline + slate, offset: underline-drop)
// An email or web address typed in a body or an action is kept whole, so it never breaks at a hyphen or a slash. One
// too wide for the text it stands in (an article's column, a notice's box) in bold prints in regular weight; one too
// wide even so may break at a hyphen of its own. No character is ever added. Each part of the page sets its own width.
#let address-pattern = regex("\\S+@\\S+|\\S*://\\S+|[\\w-]+(\\.[\\w-]+)+/\\S*")
#let notice-inner = column-width - 2 * stack-gap
// Its hyphens stay out of the boxes, since Word prints one in a box as U+2011.
#let whole(address) = {
  show "-": hyphen => hide(sym.wj) + hyphen + hide(sym.wj)
  show regex("[^-]+"): box
  address
}
#let address-fit(word, width) = {
  if measure(word).width <= width { whole(word) }
  else if measure(text(weight: "regular", word)).width <= width { text(weight: "regular", whole(word)) }
  else { word }
}
#let addresses-within(width, body) = {
  show address-pattern: it => context address-fit(it, width)
  body
}
// The widest piece of a word, where it may break at a hyphen of its own.
#let widest-piece(word, style: text) = {
  let pieces = word.split("-")
  calc.max(..pieces.enumerate().map(((i, part)) => measure(style(if i < pieces.len() - 1 { part + "-" } else { part })).width))
}
// A time's "am" or "pm" stays on the line with its number.
#show regex("\\d ((am|pm)\\b|a\\.m\\.|p\\.m\\.)"): it => it.text.split(" ").join([ ] + hide(sym.wj))
#show list: set block(above: half-line + sans-cap, below: half-line + sans-cap)
#show enum: set block(above: half-line + sans-cap, below: half-line + sans-cap)
#set table(stroke: (_, y) => (bottom: if y == 0 { rule + slate } else { hairline + hairline-color }), inset: (left: 0pt, right: label-columns, y: rule-lift))
#show table: set par(leading: pitch(event-pitch))
#show table.cell.where(y: 0): set text(weight: "bold", fill: slate)
#show quote.where(block: true): it => block(inset: (left: stack-gap), stroke: (left: rule + slate), outset: (y: rule-lift), it.body)
#show footnote.entry: set text(size: small-size)
#show footnote.entry: set par(leading: pitch(small-pitch, cap: small-cap))
#set footnote.entry(indent: 0pt)
#show footnote.entry: it => { show super: mark => mark + h(0.3em); it }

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
    set par(leading: pitch(small-pitch, cap: small-cap))
    block(below: 0pt, grid(
      columns: (1fr, auto),
      column-gutter: label-columns,
      text(font: serif, size: body-size, fill: ink-color, qm.ink(d, "title")),
      joined((issue-date, counter(page).display("1 of 1", both: true))),
    ))
    v(rule-lift, weak: false)
    line(length: 100%, stroke: hairline + hairline-color)
  },
)

#let tile(day, region: none) = {
  let face = grid(
    columns: (tile-size,),
    rows: (tile-size * tile-split, tile-size * (1 - tile-split)),
    stroke: tile-rule + slate,
    align: center + horizon,
    text(font: serif, size: day-size, top-edge: "cap-height", bottom-edge: "baseline", day.display("[day padding:none]")),
    grid.cell(fill: wash, text(size: small-size, weight: "bold", tracking: tracking, fill: slate, upper(day.display("[month repr:short]")))),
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
    let room = text-width - if mark != none { measure(mark).width + logo-gap } else { 0pt }
    let set-name(size) = text(font: display, size: size, qm.ink(d, "title"))
    let size = nameplate-largest
    let wrap = false
    if has-title {
      let natural = measure(set-name(nameplate-largest)).width
      if natural > room {
        size = calc.max(nameplate-smallest, nameplate-largest * (room / natural) * fit-slack)
        if natural / nameplate-largest * size > room {
          wrap = true
          let two-lines = measure(set-name(size)).height + size * nameplate-pitch
          if measure(block(width: room, { set par(leading: pitch(size * nameplate-pitch, cap: serif-cap)); set-name(size) })).height > two-lines + 1pt {
            qm.warn("title", "This name is too long to print in two lines at the head of the page, so it takes three. Shorten it, or use a smaller logo.")
          }
        }
      }
    }
    // What follows the name (the tagline, or else the folio line) starts under its descenders, which in DM Serif
    // Display reach about 0.3 em below the baseline.
    let under-name = descender * size + label-gap
    let words = {
      if has-title {
        set par(leading: pitch(size * nameplate-pitch, cap: serif-cap))
        let name-heading = heading(level: 1, set-name(size))
        if wrap { balanced(name-heading) } else { name-heading }
        if tagline == none { block(above: 0pt, below: 0pt, height: under-name - stack-gap) }
      }
      if tagline != none {
        block(above: if has-title { under-name } else { 0pt }, text(size: body-size, fill: muted, tagline))
      }
    }
    if mark != none or has-title or tagline != none {
      block(below: folio-above, grid(
        columns: if mark != none { (auto, 1fr) } else { (1fr,) },
        column-gutter: logo-gap,
        align: horizon,
        ..(if mark != none { (mark,) } else { () }),
        words,
      ))
    }
  }
  let publisher = qm.ink(d.from, "name")
  if publisher != none or issue-line != none {
    block(below: label-gap, grid(
      columns: (1fr, auto),
      column-gutter: label-columns,
      label-text(publisher, fill: ink-color),
      label-text(issue-line, fill: ink-color),
    ))
  }
  block(above: 0pt, below: 0pt, line(length: 100%, stroke: heavy-rule + slate))
}

#let range-end = if paper.day-first { "[day padding:none] [month repr:short]" } else { "[month repr:short] [day padding:none]" }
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
    let end = last.display(if last.year() == first.year() { range-end } else { range-end + if paper.day-first { " [year]" } else { ", [year]" } })
    [#qm.region(path + "date", weekday(first)) to #qm.region(path + "until")[#weekday(last)#if not paper.day-first [,] #end]]
  }
  block(breakable: false, grid(
    columns: (tile-size, 1fr),
    column-gutter: tile-gap,
    block(height: row-height, if first != none { tile(first, region: path + "date") }),
    pad(bottom: stack-gap, {
      if present(row.event) {
        block(below: pitch(small-pitch, cap: small-cap), {
          set par(leading: pitch(event-pitch))
          strong(qm.ink(row, "event"))
        })
      }
      set par(leading: pitch(small-pitch, cap: small-cap))
      small({
        joined((run-on((when, qm.ink(row, "time")), calendar-text-width), qm.ink(row, "place")), sep: linebreak())
      })
    }),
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
  block(above: band-above, below: 0pt, breakable: false, {
    let head = block(height: band-head, below: 0pt, align(horizon, heading(level: 2, text(font: serif, size: quote-size)[Dates])))
    if two-column {
      let split = calc.ceil(ordered.len() / 2)
      head
      block(above: 0pt, below: 0pt, grid(columns: (1fr, 1fr), column-gutter: gutter, stack-of(ordered.slice(0, split)), stack-of(ordered.slice(split))))
    } else {
      block(above: 0pt, below: 0pt, pad(x: one-column-inset, { head; stack-of(ordered) }))
    }
    block(above: rule-lift, below: 0pt, line(length: 100%, stroke: hairline + hairline-color))
  })
}

#let pull-quote(card) = block(above: quote-above, below: quote-below, breakable: false, width: 100%, {
  line(length: 100%, stroke: rule + slate)
  block(above: rule-gap, below: rule-gap, {
    set par(leading: pitch(quote-pitch, cap: serif-cap))
    balanced(text(font: serif, style: "italic", size: quote-size, fill: slate, qm.ink(card, "pull_quote")))
  })
  line(length: 100%, stroke: rule + slate)
})

#let plain(it) = {
  if it == none { return "" }
  if type(it) == str { return it }
  let kind = it.func()
  if kind == text { it.text }
  else if kind == smartquote { if it.double { "\"" } else { "'" } }
  else if kind in ([ ].func(), linebreak, parbreak) { " " }
  else if it.has("children") { it.children.map(plain).sum(default: "") }
  else if it.has("body") { plain(it.body) }
  else { "" }
}
#let words-of(it) = lower(plain(it)).replace(regex("[^\p{L}\p{N}]+"), " ").trim()

// The subheads typed in a body, as levels 3 and down in the order of their depths, none more than a level below the
// heading before it, so no level is skipped.
#let ranked(body) = {
  let children = if body.has("children") { body.children } else { (body,) }
  let depths = children.filter(child => child.func() == heading).map(child => child.depth).dedup().sorted()
  let previous = 2
  let out = ()
  for child in children {
    if child.func() == heading {
      let level = calc.min(3 + depths.position(depth => depth == child.depth), previous + 1)
      previous = level
      out.push(heading(level: level, child.body))
    } else { out.push(child) }
  }
  out
}

#let paragraphs(body) = {
  let children = ranked(body)
  let groups = ((),)
  for child in children {
    if child.func() == parbreak { groups.push(()) } else { groups.at(-1).push(child) }
  }
  groups.filter(group => group.any(child => child.func() != [ ].func()))
}
#let is-prose(group) = group.all(child => child.func() not in (heading, list.item, enum.item, terms.item, image, figure, table, quote, raw))

// The columns are filled by arithmetic, from the measured height of each piece of the flow, before anything is set. No
// choice reads a position from the last layout, so the page cannot fail to settle.
//
// A piece is `body`, its `height`, the `gap` above it, whether it `keep`s with the next piece, and whether it is
// `whole` or breaks between lines. `at` is how far the columns are filled: a column's index, the depth reached in it,
// the `white` left at the feet of columns before it, and whether any piece ran `over` a column's foot. `tall` gives a
// column's height from its index.
#let height(body) = measure(block(width: column-width, body)).height
#let piece(body, gap: between-parts, keep: false, whole: true) = (body: body, height: height(body), gap: gap, keep: keep, whole: whole)
#let start = (column: 0, y: 0pt, white: 0pt, over: false)

// Sets `size` of text or a whole block, under `lead` of pieces that stay with it. Text keeps two lines at the foot of
// a column and two at the head of the next.
#let put(at, tall, gap, lead, size, whole) = {
  let y = if at.y == 0pt { 0pt } else { at.y + gap }
  let room = tall(at.column) - y - lead + 0.1pt
  if size <= room { return (..at, y: y + lead + size) }
  let lines = calc.round((size - body-cap) / body-pitch) + 1
  let kept = if whole { 0 } else { calc.min(calc.floor((room - body-cap) / body-pitch) + 1, lines - 2) }
  let next = (..at, column: at.column + 1, y: 0pt)
  if kept >= 2 { return put(next, tall, 0pt, 0pt, size - kept * body-pitch, whole) }
  if at.y == 0pt and tall(at.column + 2) <= tall(at.column) { return (..at, y: y + lead + size, over: true) }
  put((..next, white: at.white + calc.max(tall(at.column) - at.y - 2 * body-pitch, 0pt)), tall, gap, lead, size, whole)
}
#let fill(at, tall, pieces) = {
  let (gap, lead) = (none, 0pt)
  for (i, piece) in pieces.enumerate() {
    if gap == none { gap = piece.gap } else { lead += piece.gap }
    if piece.keep and i < pieces.len() - 1 { lead += piece.height } else {
      at = put(at, tall, gap, lead, piece.height, piece.whole)
      (gap, lead) = (none, 0pt)
    }
  }
  at
}

// An article as every order its pieces may take, best first. `space` is the height of the first page's columns.
#let article(card, space, lead: false, last: true) = {
  let path = card.at("$path")
  let set-headline(size) = {
    set par(leading: pitch(size * headline-pitch, cap: serif-cap))
    text(font: serif, size: size, qm.ink(card, "headline"))
  }
  // The lead's headline takes the largest size that sets it in few enough lines.
  let size = if not lead { headline-size } else {
    lead-sizes.find(size => height(set-headline(size)) <= size * (headline-pitch * (lead-lines - 1) + 1))
  }
  if size == none { size = lead-sizes.last() }
  let body = card.at("$body", default: "")
  let parts = if body == "" { () } else { paragraphs(body) }
  let prose = range(parts.len()).filter(i => is-prose(parts.at(i)))
  let has-kicker = present(card.section)
  let has-head = present(card.headline)
  let has-byline = present(card.byline)
  let wrapped(body) = addresses-within(column-width, body)
  // A short paragraph that ends in a colon stays with the list after it.
  let opens(i) = {
    let words = plain(parts.at(i).join())
    i in prose and i < parts.len() - 1 and i + 1 not in prose and words.len() < 240 and words.trim().ends-with(":")
  }

  let heads(i) = parts.at(i).all(child => child.func() in (heading, [ ].func()))

  // The pull quote's places, after paragraphs of text, best first: after the second paragraph (the first, of two),
  // or the nearest place not beside the paragraph the quote is taken from; then the later such places.
  let places = ()
  let notes = none
  if present(card.pull_quote) {
    let count = prose.len()
    let usual = if count >= 3 { 1 } else if count == 2 { 0 } else { none }
    if usual == none {
      notes += qm.warn(path + "pull_quote", "A pull quote prints after the article's second paragraph, and this article has fewer than two, so it prints none. Write a second paragraph or leave the quote blank.")
    } else {
      let wanted = words-of(card.pull_quote)
      let source = range(count).find(j => wanted != "" and words-of(parts.at(prose.at(j)).join()).contains(wanted))
      let open(j) = prose.at(j) < parts.len() - 1 and not opens(prose.at(j))
      let apart = range(count).filter(j => open(j) and (source == none or (j != source and j + 1 != source)))
      let first = if apart.len() > 0 { apart.sorted(key: j => calc.abs(j - usual) * 100 - j).first() } else if open(usual) { usual }
      if first != none {
        places = ((first,) + apart.filter(j => j > first)).map(j => prose.at(j))
      }
    }
  }
  let overwide = plain(body).split(regex("\\s+")).filter(word => word != "" and widest-piece(word) > column-width)
  if overwide.len() > 0 {
    notes += qm.warn(path + "$body", "A word in this article, such as an email or web address, is wider than the column, so it runs past the column's edge. Shorten it.")
  }

  let has-any = has-kicker or has-head or has-byline
  let after-head = if not has-any { between-parts } else if has-byline or not has-head { stack-gap } else { text-gap(size) }
  let head = if has-any {
    piece(keep: true, wrapped(block(above: between-parts, below: after-head, sticky: true, {
      if has-kicker { block(below: kicker-gap, sticky: true, label-text(qm.ink(card, "section"))) }
      if has-head {
        set par(leading: pitch(size * headline-pitch, cap: serif-cap))
        let widest = calc.max(..qm.str(card.headline).split(" ").map(word => measure(text(font: serif, size: size, word)).width))
        set text(hyphenate: true) if widest > column-width
        balanced(heading(level: 2, text(font: serif, size: size, qm.ink(card, "headline"))))
      }
      if has-byline { block(above: byline-gap(size), sticky: true, small(qm.ink(card, "byline"))) }
    })))
  }

  let texts = ()
  for (i, part) in parts.enumerate() {
    let part = part.join()
    let part = wrapped(if opens(i) { block(sticky: true, part) } else if i == 0 and head == none { block(above: between-parts, part) } else { part })
    let before = if i > 0 { texts.last() } else { head }
    let own = height(part)
    // A list, a table or a quotation is kept whole unless it is long.
    let whole = i not in prose and not heads(i) and own <= page.height / 4
    let part = if whole { block(breakable: false, part) } else { part }
    texts.push((
      body: part,
      height: own,
      gap: if before == none { between-parts } else { height(before.body + parbreak() + part) - before.height - own },
      keep: opens(i) or heads(i),
      whole: whole,
    ))
  }

  let photo = none
  let picture = qm.image(card, "photo", width: 100%)
  if picture != none {
    let natural = height(picture)
    let photo-of(shown, above: para-gap) = wrapped(block(above: above, below: para-gap, breakable: false, sticky: true, {
      if shown < natural { block(width: column-width * (shown / natural), picture) } else { picture }
      if present(card.caption) {
        block(above: label-gap, {
          set par(leading: pitch(small-pitch, cap: small-cap))
          small(qm.ink(card, "caption"))
        })
      }
    }))
    let shown = calc.min(natural, photo-tallest)
    // The first page's columns stand under the dates, so a photo too tall for them prints smaller, down to half the
    // column's width, with its headline above it and the text that has to stay under it below.
    let under = 0pt
    for (i, part) in texts.enumerate() {
      let short = part.whole or part.keep or part.height < 3 * body-pitch
      under += if i == 0 { para-gap } else { part.gap }
      under += if short { part.height } else { 2 * body-pitch }
      if not part.keep { break }
    }
    let around = after-head + under + if head != none { head.height } else { 0pt }
    let room = space - (height(photo-of(shown)) - shown) - around
    if lead and room < shown and room >= photo-smallest {
      shown = room
      notes += qm.warn(path + "photo", "This photo prints smaller than the column so that its article can start on the first page, under the dates. Crop it wider, or list fewer dates, to print it across the column.")
    } else if natural > photo-tallest {
      notes += qm.warn(path + "photo", "This photo is taller than the column is wide, so it prints smaller and narrower than the column. Crop it wider to fill the column.")
    }
    photo = above => piece(photo-of(shown, above: above), gap: above, keep: true)
  }
  let quote = if places.len() > 0 { piece(wrapped(pull-quote(card)), gap: quote-above) } else { places = (none,) }

  // The photo goes under the headline, or else after a paragraph; not after the last when another article follows,
  // where it would seem to belong to that one.
  let photo-places = if photo == none { (none,) } else { ("top",) + (if last or prose.len() < 2 { prose } else { prose.slice(0, -1) }).filter(i => not opens(i)) }
  let order(photo-at, quote-at) = {
    ()
    if head != none { (head,) }
    if photo-at == "top" { (photo(after-head),) }
    for (i, part) in texts.enumerate() {
      (if i == 0 and photo-at == "top" { (..part, gap: para-gap) } else { part },)
      if photo-at == i { (photo(para-gap),) }
      if quote-at == i { (quote,) }
    }
  }
  (notes: notes, orders: photo-places.map(photo-at => places.map(quote-at => order(photo-at, quote-at))).join())
}

// A notice with a reply-by date carries its tile beside the text. When a word of it (an address, say) is wider than the
// text beside the tile, the tile moves under the text, beside its label, so the text takes the box's full width.
#let notice(card) = {
  let body = card.at("$body", default: "")
  if not (present(card.heading) or body != "" or present(card.action) or card.reply_by != none) { return }
  let path = card.at("$path")
  let dated = card.reply_by != none
  let words = {
    show: addresses-within.with(notice-inner)
    set par(leading: pitch(notice-head-pitch, cap: serif-cap))
    if present(card.heading) {
      block(below: text-gap(quote-size), heading(level: 2, text(font: serif, size: quote-size, qm.ink(card, "heading"))))
    }
    set par(leading: pitch(body-pitch))
    if body != "" { ranked(body).join() }
    if present(card.action) { block(above: half-line + sans-cap, balanced(text(weight: "bold", qm.ink(card, "action")))) }
  }
  let reply = if dated { tile(card.reply_by, region: path + "reply_by") }
  let edge = tile-rule + slate
  context {
    let split(value) = if value == none { () } else { value.split(regex("\\s+")).filter(word => word != "") }
    // Each word's width, and the width of its widest piece where it may break at a hyphen of its own.
    let widths(field, value, style) = split(value).map(word => {
      let width = measure(style(word)).width
      if width > notice-inner and word.match(address-pattern) != none { width = measure(text(word)).width }
      let piece = if width <= notice-inner { width } else { widest-piece(word) }
      (field: field, width: width, piece: piece)
    })
    let all = (
      widths("heading", qm.str(card.heading), word => text(font: serif, size: quote-size, word))
        + widths("$body", plain(body), word => text(word))
        + widths("action", qm.str(card.action), word => text(weight: "bold", word))
    )
    let widest = all.sorted(key: word => word.width).at(-1, default: (field: none, width: 0pt, piece: 0pt))
    let overflow = all.filter(word => word.piece > notice-inner)
    let side = if dated { calc.max(tile-size, measure(label-text[Reply by]).width) + stack-gap } else { 0pt }
    if overflow.len() > 0 {
      qm.warn(path + overflow.first().field, "A word in this notice, such as an email or web address, is wider than the box, so it runs past the border. Shorten it.")
    }
    let beside = dated and widest.width <= notice-inner - side
    block(above: between-parts, below: 0pt, breakable: false, width: 100%, if beside {
      grid(
        columns: (1fr, auto),
        inset: (x, y) => (top: stack-gap, bottom: notice-foot, left: if x == 0 { stack-gap } else { 0pt }, right: stack-gap),
        stroke: (x, y) => (top: edge, bottom: edge, left: if x == 0 { edge }, right: if x == 1 { edge }),
        words,
        {
          block(below: label-gap, label-text[Reply by])
          align(center, reply)
        },
      )
    } else {
      let rows = if dated { 2 } else { 1 }
      grid(
        columns: (1fr,),
        inset: (x, y) => (top: if y == 0 { stack-gap } else { half-line }, bottom: if y == rows - 1 { notice-foot } else { 0pt }, x: stack-gap),
        stroke: (x, y) => (top: if y == 0 { edge }, bottom: if y == rows - 1 { edge }, left: edge, right: edge),
        words,
        ..if dated {
          (grid(columns: (auto, 1fr), column-gutter: stack-gap, align: horizon, reply, label-text[Reply by]),)
        },
      )
    })
  }
}

#let contact-box() = {
  let from = d.from
  let people = d.contacts.filter(person => (person.name, person.role, person.email, person.phone).any(present))
  let reach = (qm.ink(from, "email"), qm.ink(from, "phone"), qm.ink(from, "website"))
  let address = trimmed(qm.ink(from, "address"))
  let group = present(from.name) or address != none or reach.any(part => part != none)
  if not (group or people.len() > 0) { return }
  let entry(i, person) = block(above: if i == 0 { stack-gap } else { entry-gap }, below: 0pt, {
    set par(leading: pitch(small-pitch, cap: small-cap))
    let who = (
      if present(person.role) { label(qm.ink(person, "role")) },
      if present(person.name) { qm.ink(person, "name") },
    )
    let ways = run-on((qm.ink(person, "email"), qm.ink(person, "phone")), column-width)
    joined((run-on(who, column-width, sep: h(role-gap)), if ways != none { small(ways) }), sep: linebreak())
  })
  block(above: between-parts, below: 0pt, width: 100%, breakable: false, {
    line(length: 100%, stroke: heavy-rule + slate)
    block(above: stack-gap, below: 0pt, heading(level: 2, text(font: serif, size: quote-size)[Contact us]))
    if group {
      block(above: entry-gap, below: 0pt, {
        if present(from.name) { block(below: within-part, strong(qm.ink(from, "name"))) }
        set par(leading: pitch(small-pitch, cap: small-cap))
        small(fill: ink-color, joined((address, run-on(reach, column-width)), sep: linebreak()))
      })
    }
    for (i, person) in people.enumerate() { entry(i, person) }
  })
}

#let cards = d.at("$cards", default: ())
#let first-article = cards.position(card => card.at("$kind") == "article")
#let per-page = if two-column { 2 } else { 1 }

// Sets the flow into columns of the heights `tall` gives, each article in its first order that leaves the least white.
#let arrange(tall, items) = {
  let at = start
  let out = ()
  for item in items {
    let best = none
    for order in item.orders {
      let end = fill(at, tall, order)
      if best == none or end.white < best.end.white - body-pitch { best = (end: end, order: order) }
      if end.white == at.white { break }
    }
    at = best.end
    out += (item.notes,) + best.order.map(piece => piece.body)
  }
  (at: at, body: out.join(parbreak()))
}

#let opening = {
  addresses-within(text-width, nameplate())
  addresses-within(calendar-text-width, dates-band())
}

#let flow = context {
  let page-tall = page.height - 2 * margin
  let space = page-tall - measure(block(width: text-width, opening)).height - band-below
  let items = for (i, card) in cards.enumerate() {
    if card.at("$kind") == "article" {
      let next = cards.at(i + 1, default: none)
      (article(card, space, lead: i == first-article, last: next == none or next.at("$kind") != "article"),)
    } else if card.at("$kind") == "notice" {
      let box = notice(card)
      if box != none { ((notes: none, orders: ((piece(box),),)),) }
    }
  }
  if items == none { items = () }
  let contact = {
    let box = contact-box()
    if box != none { piece(addresses-within(column-width, box)) }
  }

  // An issue that fits one page is balanced: its columns take the least height that holds it all. Two lines at the
  // page's foot are left for what the arithmetic cannot see, such as a footnote.
  if two-column {
    let all = items + if contact != none { ((notes: none, orders: ((contact,),)),) }
    let least = all.map(item => item.orders.first().map(piece => piece.height).sum(default: 0pt)).sum(default: 0pt) / 2
    let tall = least
    while tall <= space - 2 * body-pitch {
      let (at, body) = arrange(column => if column < 2 { tall } else { 0pt }, all)
      if at.column < 2 and not at.over { return block(height: tall, width: 100%, columns(2, gutter: gutter, body)) }
      tall += body-pitch / 2
    }
  }

  let tall(column) = if column < per-page { space } else { page-tall }
  let (at, body) = arrange(tall, items)
  if contact != none {
    let end = fill(at, tall, (contact,))
    let left = two-column and calc.even(at.column)
    // On a last page whose right column would be empty, the box moves there from the foot of the left one.
    if left and end.column == at.column and at.column > 0 and at.y >= contact.height / 2 { body += colbreak() }
    if end.column > at.column and calc.rem(end.column, per-page) == 0 {
      body += qm.warn(if d.contacts.len() > 0 { "contacts" } else { "from" }, "The contact box does not fit under the issue's last article or notice, so it prints alone on a page of its own. Shorten an article or a notice, or list fewer contacts, to bring it onto the page before.")
    }
    body += parbreak() + contact.body
  }
  if two-column { columns(2, gutter: gutter, body) } else { body }
}

#opening
#block(above: band-below, if two-column { flow } else { pad(x: one-column-inset, flow) })
