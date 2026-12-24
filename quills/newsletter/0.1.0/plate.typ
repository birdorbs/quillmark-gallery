#import "@local/quillmark-helper:0.2.0" as qm

#let d = qm.data

#let ink-color = rgb("#1E2329")
#let slate = rgb("#2B4C6F")
#let muted = rgb("#4F5964")
#let hairline-color = rgb("#AEB7C0")

#let display = "DM Serif Display"
#let serif = "DM Serif Text"
#let sans = "Atkinson Hyperlegible"
#let sans-cap = 0.668em
#let serif-cap-ratio = 0.66
#let serif-cap = serif-cap-ratio * 1em

#let nameplate-largest = 46pt
#let nameplate-smallest = 34pt
#let lead-size = 24pt
#let headline-size = 17pt
#let quote-size = 14pt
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

#let papers = (us_letter: (name: "us-letter", width: 8.5in), a4: (name: "a4", width: 210mm))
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
#let label-text(body, fill: slate) = if body != none {
  set par(leading: pitch(small-pitch, cap: small-cap))
  text(size: small-size, weight: "bold", tracking: tracking, fill: fill, upper(body))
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

// The parts kept whole and joined by dots, as many to a line as fit in `width`, with no dot at a line's end.
#let run-on(parts, width) = {
  let parts = parts.filter(part => part != none).map(box)
  if parts.len() == 0 { return none }
  context {
    let lines = ((parts.first(),),)
    for part in parts.slice(1) {
      if measure((lines.last() + (part,)).join([ #sym.dot.c ])).width <= width { lines.last().push(part) } else { lines.push((part,)) }
    }
    lines.map(line => line.join([ #sym.dot.c ])).join(linebreak())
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

// A mark is an empty box in a line; `room-at` reads from the last layout how much of its column is left below that
// line's baseline. On a balanced first page the columns end at the height the balance gave them.
#let mark(name, live) = if live { box[#metadata(name)#label(name)] }
#let column-bottom(at) = {
  let balance = query(<newsletter-balance>)
  if at.page == 1 and balance.len() > 0 and type(balance.first().value.height) == length {
    balance.first().value.top + balance.first().value.height
  } else {
    page.height - margin
  }
}
#let room-at(name) = {
  let found = query(label(name))
  if found.len() == 0 { return none }
  let at = found.first().location().position()
  (room: column-bottom(at) - at.y, full: page.height - margin - at.y, page: at.page, left: two-column and at.x < page.width / 2)
}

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
#let address-fit(word, width) = {
  if measure(word).width <= width { box(word) }
  else if measure(text(weight: "regular", word)).width <= width { box(text(weight: "regular", word)) }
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
#show regex("\\d ((am|pm)\\b|a\\.m\\.|p\\.m\\.)"): it => it.text.replace(" ", "\u{a0}")
#show list: set block(above: half-line + sans-cap, below: half-line + sans-cap)
#show enum: set block(above: half-line + sans-cap, below: half-line + sans-cap)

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
    text(size: quote-size, weight: "bold", day.display("[day padding:none]")),
    grid.cell(fill: slate, text(size: small-size, weight: "bold", tracking: tracking, fill: white, upper(day.display("[month repr:short]")))),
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
      block(below: stack-gap, grid(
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
    column-gutter: tile-gap,
    block(height: row-height, if first != none { tile(first, region: path + "date") }),
    {
      block(below: pitch(small-pitch, cap: small-cap), {
        set par(leading: pitch(event-pitch))
        qm.ink(row, "event")
      })
      set par(leading: pitch(small-pitch, cap: small-cap))
      small({
        run-on((when, qm.ink(row, "time")), calendar-text-width)
        if present(row.place) { linebreak(); qm.ink(row, "place") }
      })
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
#let is-prose(group) = group.all(child => child.func() not in (heading, list.item, enum.item, terms.item, image, figure, table))

// The photo goes under the headline when headline, photo and two lines of text fit in the column, otherwise after the
// first paragraph that leaves room for it. Its slots leave out the last paragraph when another article follows,
// where the photo would seem to belong to that one.
#let photo-place(key, slots, top-need, need) = {
  let top = room-at(key + "-top")
  if slots.len() == 0 { return "top" }
  if top == none { return slots.first() }
  if top.room >= top-need { return "top" }
  for i in slots {
    let here = room-at(key + "-p" + str(i))
    if here != none and here.room >= need { return i }
  }
  "top"
}

// The pull quote goes at the first of its places that has room for it, or at the first place if none has.
#let quote-place(key, places, need, photo-at, photo-need) = {
  for i in places {
    let here = room-at(key + "-p" + str(i))
    if here == none { return places.first() }
    if here.room - (if photo-at == i { photo-need } else { 0pt }) >= need { return i }
  }
  places.first()
}

#let article(card, key, live, lead: false, last: true) = {
  let size = if lead { lead-size } else { headline-size }
  let body = card.at("$body", default: "")
  let parts = if body == "" { () } else { paragraphs(body) }
  let prose = range(parts.len()).filter(i => is-prose(parts.at(i)))
  let has-kicker = present(card.section)
  let has-head = present(card.headline)
  let has-byline = present(card.byline)
  let top-mark = mark(key + "-top", live)
  show: addresses-within.with(column-width)

  // The pull quote's places, after paragraphs of text, best first: after the second paragraph (the first, of two),
  // or the nearest place not beside the paragraph the quote is taken from; then the later such places.
  let places = ()
  if present(card.pull_quote) {
    let count = prose.len()
    let usual = if count >= 3 { 1 } else if count == 2 { 0 } else { none }
    if usual == none {
      qm.warn(card.at("$path") + "pull_quote", "A pull quote prints after the article's second paragraph, and this article has fewer than two, so it prints none. Write a second paragraph or leave the quote blank.")
    } else {
      let wanted = words-of(card.pull_quote)
      let source = range(count).find(j => wanted != "" and words-of(parts.at(prose.at(j)).join()).contains(wanted))
      let open(j) = prose.at(j) < parts.len() - 1
      let apart = range(count).filter(j => open(j) and (source == none or (j != source and j + 1 != source)))
      let first = if apart.len() > 0 { apart.sorted(key: j => calc.abs(j - usual) * 100 - j).first() } else if open(usual) { usual }
      if first != none {
        places = ((first,) + apart.filter(j => j > first)).map(j => prose.at(j))
      }
    }
  }

  let head = {
    if has-kicker {
      block(below: label-gap, sticky: true, label-text[#top-mark#qm.ink(card, "section")])
    }
    if has-head {
      set par(leading: pitch(size * headline-pitch, cap: serif-cap))
      let words = qm.str(card.headline).split(" ")
      context {
        let widest = calc.max(..words.map(word => measure(text(font: serif, size: size, word)).width))
        set text(hyphenate: true) if widest > column-width
        balanced(heading(level: 2, text(font: serif, size: size)[#if not has-kicker { top-mark }#qm.ink(card, "headline")]))
      }
    }
    if has-byline {
      block(above: byline-gap(size), sticky: true, small[#if not (has-kicker or has-head) { top-mark }#qm.ink(card, "byline")])
    }
  }
  let after-head = if has-byline or not has-head { stack-gap } else { text-gap(size) }
  block(above: between-parts, below: 0pt, sticky: true, head)

  context {
    let overwide = plain(body).split(regex("\\s+")).filter(word => word != "" and widest-piece(word) > column-width)
    if overwide.len() > 0 {
      qm.warn(card.at("$path") + "$body", "A word in this article, such as an email or web address, is wider than the column, so it runs past the column's edge. Shorten it.")
    }
    let picture = qm.image(card, "photo", width: 100%)
    let photo = none
    let photo-need = 0pt
    let top-need = 0pt
    if picture != none {
      let path = card.at("$path") + "photo"
      let natural = measure(block(width: column-width, picture)).height
      let photo-of(height) = block(above: after-head, below: 0pt, breakable: false, sticky: true, {
        if height < natural { block(width: column-width * (height / natural), picture) } else { picture }
        if present(card.caption) {
          block(above: label-gap, {
            set par(leading: pitch(small-pitch, cap: small-cap))
            small(qm.ink(card, "caption"))
          })
        }
      })
      let shown = calc.min(natural, photo-tallest)
      let caption-height = measure(block(width: column-width, photo-of(shown))).height - shown
      let first-cap = if has-kicker or not has-head { small-cap } else { size * serif-cap-ratio }
      let around = measure(block(width: column-width, head)).height - first-cap + after-head + caption-height + para-gap + 2 * body-pitch
      // On the first page the columns stand under the dates, so a photo that would push its headline off the page
      // prints smaller under the headline instead, down to half the column's width.
      let top = room-at(key + "-top")
      let squeezed = top != none and top.page == 1 and top.full < around + shown and top.full >= around + photo-smallest
      if squeezed {
        shown = top.full - around - 1pt
        qm.warn(path, "This photo prints smaller than the column so that its article can start on the first page, under the dates. Crop it wider, or list fewer dates, to print it across the column.")
      } else if natural > photo-tallest {
        qm.warn(path, "This photo is taller than the column is wide, so it prints smaller and narrower than the column. Crop it wider to fill the column.")
      }
      photo = photo-of(shown)
      photo-need = para-gap + shown + caption-height
      top-need = around + shown
    }
    let slots = if last or prose.len() < 2 { prose } else { prose.slice(0, -1) }
    let photo-at = if photo == none { none } else { photo-place(key, slots, top-need, photo-need) }
    if photo-at == "top" { photo }
    let quote-need = quote-above + measure(block(width: column-width, pull-quote(card))).height

    block(above: if photo-at == "top" { para-gap } else { after-head }, below: 0pt, {
      for (i, part) in parts.enumerate() {
        if i in prose { (part + (mark(key + "-p" + str(i), live),)).join() } else { part.join() }
        parbreak()
        if photo-at == i { block(above: para-gap, below: para-gap, photo) }
        if i in places and quote-place(key, places, quote-need, photo-at, photo-need) == i { pull-quote(card) }
      }
    })
  }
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
    if present(card.action) { block(above: half-line, balanced(text(weight: "bold", qm.ink(card, "action")))) }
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

// The contact box stays whole where it fits, and where breaking it would carry its last entries over a page. It
// breaks between entries only from a left column into the right, its head kept with the first entry and the last two
// entries kept together. Ending a left column on a later page, it moves to the empty right one if that evens them.
#let contact-box(live) = {
  let from = d.from
  let people = d.contacts.filter(person => present(person.name) or present(person.role))
  let reach = (qm.ink(from, "email"), qm.ink(from, "phone"), qm.ink(from, "website"))
  let address = trimmed(qm.ink(from, "address"))
  let group = present(from.name) or address != none or reach.any(part => part != none)
  if not (group or people.len() > 0) { return }
  let entry(i, person) = block(above: if i == 0 { stack-gap } else { entry-gap }, below: 0pt, breakable: false, sticky: i == 0 or i == people.len() - 2, {
    set par(leading: pitch(small-pitch, cap: small-cap))
    joined((
      if present(person.role) { box(label-text(qm.ink(person, "role"))) },
      if present(person.name) { box(qm.ink(person, "name")) },
    ), sep: h(role-gap))
    let ways = (qm.ink(person, "email"), qm.ink(person, "phone"))
    if ways.any(part => part != none) { linebreak(); small(run-on(ways, column-width)) }
  })
  let contents(whole) = block(above: between-parts, below: 0pt, width: 100%, breakable: not whole, {
    block(below: 0pt, sticky: true, {
      line(length: 100%, stroke: heavy-rule + slate)
      block(above: stack-gap, below: 0pt, heading(level: 2, text(font: serif, size: quote-size)[Contact us]))
    })
    if group {
      block(above: entry-gap, below: 0pt, breakable: false, sticky: people.len() > 0, {
        if present(from.name) { block(below: within-part, strong(qm.ink(from, "name"))) }
        set par(leading: pitch(small-pitch, cap: small-cap))
        small(fill: ink-color, joined((address, run-on(reach, column-width)), sep: linebreak()))
      })
    }
    for (i, person) in people.enumerate() { entry(i, person) }
  })
  if live { block(above: 0pt, below: 0pt, height: 0pt)[#metadata("contact")<newsletter-before-contact>] }
  context {
    let height = measure(block(width: column-width, contents(true))).height
    let found = query(<newsletter-before-contact>)
    if found.len() == 0 { return contents(false) }
    let at = found.first().location().position()
    let left = two-column and at.x < page.width / 2
    let fits = between-parts + height <= column-bottom(at) - at.y
    let even = left and at.page > 1 and at.y - margin >= height / 2
    if even { colbreak() }
    if not (fits or left) {
      qm.warn(if people.len() > 0 { "contacts" } else { "from" }, "The contact box does not fit under the issue's last article or notice, so it prints alone on a page of its own. Shorten an article or a notice, or list fewer contacts, to bring it onto the page before.")
    }
    contents(fits or even or not left)
  }
}

#let cards = d.at("$cards", default: ())
#let first-article = cards.position(card => card.at("$kind") == "article")
#let flow(live) = {
  for (i, card) in cards.enumerate() {
    let kind = card.at("$kind")
    let next = cards.at(i + 1, default: none)
    if kind == "article" {
      article(card, "newsletter-" + str(i), live, lead: i == first-article, last: next == none or next.at("$kind") != "article")
    }
    else if kind == "notice" { notice(card) }
  }
  addresses-within(column-width, contact-box(live))
}

// A one-page issue is balanced: the columns take half the flow's length, raised by what overflowed in the last layout,
// and are left unbalanced if that would pass the foot of the page.
#let balanced-columns = context {
  let top = here().position().y
  let space = page.height - margin - top
  let before = query(<newsletter-end>)
  let height = none
  if before.len() > 0 and before.first().value == "off" {
    height = "off"
  } else {
    let single = measure(block(width: column-width, flow(false))).height
    if single <= 2 * space - 4 * body-pitch {
      height = single / 2 + body-pitch
      if before.len() > 0 and type(before.first().value) == length {
        let last = before.first().value
        let end = before.first().location().position()
        let over = if end.page > 1 { space } else if end.x < page.width / 2 { 0pt } else { end.y - top - last }
        height = if over > 1pt { last + over / 2 + body-pitch } else { last }
      }
      if height > space { height = "off" }
    }
  }
  let balance = if type(height) == length { height } else { none }
  [#metadata((top: top, height: balance))<newsletter-balance>]
  block(height: if balance == none { auto } else { balance }, width: 100%, columns(2, gutter: gutter, {
    flow(true)
    block(above: 0pt, below: 0pt, height: 0pt)[#metadata(height)<newsletter-end>]
  }))
}

#addresses-within(text-width, nameplate())
#addresses-within(calendar-text-width, dates-band())

#block(above: band-below, {
  if two-column { balanced-columns } else { pad(x: one-column-inset, flow(true)) }
})
