#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/money-kit:0.1.0" as money-kit

#let d = qm.data

#let ink = rgb("#201B18")
#let claret = rgb("#7A2335")
#let serif = "Alegreya"
#let caps = "Alegreya SC"

#let formats = (
  page: (margin: 54pt, logo: (width: 144pt, height: 44pt), title: 46pt, least-title: 30pt, head: 21pt, least-head: 18pt, dish: 13pt, text: 11pt, mark: 9.5pt, welcome: 324pt),
  card_5x7: (margin: 36pt, logo: (width: 100pt, height: 30pt), title: 34pt, least-title: 22pt, head: 16pt, least-head: 15pt, dish: 12pt, text: 10.5pt, mark: 9.5pt, welcome: 216pt),
)
#let papers = (
  us_letter: (name: "us-letter", width: 8.5in, height: 11in),
  a4: (name: "a4", width: 595.28pt, height: 841.89pt),
  card_5x7: (width: 5in, height: 7in),
)
#let small = 9pt
// The dishes of a choice up to this long stay on one side, so that a guest sees all of it.
#let short-choice = 6
#let note-size = 10pt
// The masthead's spaces under the logo and above the subtitle, the date, the welcome and the rule.
#let masthead-gaps = (logo: 12pt, subtitle: 15pt, date: 8pt, welcome: 14pt, rule: 18pt)
#let device-length = 36pt
#let hairline = 0.5pt + claret
#let column-gutter = 36pt
#let dish-gap = 11pt
#let section-gap = 24pt
// How far the gaps between dishes and between sections open where a side has room to spare.
#let most-air = 1.7
#let foot-gap = 16pt
#let narrow-measure = 324pt
#let slack = 2pt
// A one-sided menu's slack, above the masthead and below the courses: the optical centre.
#let centre-above = 2fr
#let centre-below = 3fr

#let mark-words = (
  vegetarian: (code: "v", word: "vegetarian"),
  vegan: (code: "vg", word: "vegan"),
  gluten_free: (code: "gf", word: "gluten-free"),
  dairy_free: (code: "df", word: "dairy-free"),
  contains_tree_nuts: (code: "n", word: "contains tree nuts"),
  contains_peanuts: (code: "p", word: "contains peanuts"),
  spicy: (code: "", word: "spicy"),
)
#let advisories = (
  us_food_code: [These items are served raw or undercooked, or contain (or may contain) raw or undercooked ingredients. Consuming raw or undercooked meats, poultry, seafood, shellfish, or eggs may increase your risk of foodborne illness.],
  "none": [served raw or undercooked],
)

#let card = d.format.value == "card_5x7"
#let two-columns = d.format.value == "page" and d.format.layout == "two_columns"
#let size = formats.at(if card { "card_5x7" } else { "page" })
// A document may write an enum's blank, "", so each setting falls back to its default.
#let paper = papers.at(if card { "card_5x7" } else if d.paper == "a4" { "a4" } else { "us_letter" })
#let page-height = paper.height
#let measure-width = paper.width - 2 * size.margin
#let column-width = if two-columns { (measure-width - column-gutter) / 2 } else { calc.min(narrow-measure, measure-width) }
#let advisory = if d.raw_food_advisory == "none" { "none" } else { "us_food_code" }

#let currency = if d.currency != "" { d.currency } else { "USD" }
#let number-style = if d.decimal_mark == "comma" { "continental" } else { "en" }
#let price-text(price) = money-kit.money(price, currency: currency, style: number-style, whole: true, symbol: d.price_style == "with_symbol")

// A dish's prices in the order of its section's sizes, `none` where it does not come in one.
#let prices-of(dish) = {
  let prices = (dish.price, ..dish.other_prices)
  while prices.len() > 0 and prices.last() == none { let _ = prices.pop() }
  prices
}
#let sizes-of(section) = section.sizes.filter(size => size != "")
#let dishes-of(section) = section.dishes.filter(dish => dish.name != "" or dish.description != "" or prices-of(dish).len() > 0)
#let sections = d.sections.filter(s => s.title != "" or s.note != "" or dishes-of(s).len() > 0)

#for section in sections {
  let most = calc.max(0, ..dishes-of(section).map(dish => prices-of(dish).len()))
  if most > calc.max(1, sizes-of(section).len()) {
    qm.warn(section.at("$path") + "sizes", "A dish here has more prices than the section has sizes, so a guest cannot tell what each is for. Name a size for each price.")
  }
}

// The marks a dish prints, in the roster's order: VG stands for V, and the asterisk is apart.
#let marks-of(dish) = {
  let held = mark-words.keys().filter(id => id in dish.marks)
  if "vegan" in held { held.filter(id => id != "vegetarian") } else { held }
}
#let raw-of(dish) = "raw_or_undercooked" in dish.marks

#let every-dish = sections.map(dishes-of).flatten()
#let any-raw = every-dish.any(raw-of)
#let used-ids = mark-words.keys().filter(id => every-dish.any(dish => id in marks-of(dish)))

#let chilli(h) = box(height: h, width: 0.78 * h, {
  place(curve(
    fill: ink,
    curve.move((0.36 * h, 0.30 * h)),
    curve.cubic((0.66 * h, 0.24 * h), (0.80 * h, 0.42 * h), (0.70 * h, 0.62 * h)),
    curve.cubic((0.58 * h, 0.86 * h), (0.32 * h, 0.99 * h), (0.02 * h, 1.0 * h)),
    curve.cubic((0.22 * h, 0.90 * h), (0.32 * h, 0.74 * h), (0.28 * h, 0.54 * h)),
    curve.cubic((0.25 * h, 0.42 * h), (0.26 * h, 0.33 * h), (0.36 * h, 0.30 * h)),
    curve.close(),
  ))
  place(curve(
    fill: ink,
    curve.move((0.24 * h, 0.34 * h)),
    curve.cubic((0.36 * h, 0.18 * h), (0.60 * h, 0.18 * h), (0.70 * h, 0.36 * h)),
    curve.cubic((0.56 * h, 0.28 * h), (0.40 * h, 0.28 * h), (0.24 * h, 0.34 * h)),
    curve.close(),
  ))
  place(curve(
    stroke: (paint: ink, thickness: 0.075 * h, cap: "round"),
    curve.move((0.47 * h, 0.24 * h)),
    curve.cubic((0.48 * h, 0.12 * h), (0.56 * h, 0.05 * h), (0.68 * h, 0.04 * h)),
  ))
})

#let mark-glyph(id) = if id == "spicy" { chilli(0.8em) } else {
  text(font: caps, tracking: 0.04em, mark-words.at(id).code)
}

// Centred lines of near equal length: the narrowest measure that keeps the line count, with
// `slack` so that a word processor's own metrics do not push a word onto a line of its own.
#let balanced(body) = layout(region => {
  let tall = measure(body, width: region.width).height
  let (narrow, wide) = (region.width / 2, region.width)
  for _ in range(7) {
    let middle = (narrow + wide) / 2
    if measure(body, width: middle).height > tall { narrow = middle } else { wide = middle }
  }
  align(center, block(width: calc.min(wide + slack, region.width), body))
})

#set document(
  title: if d.title != "" { qm.str(d.title) } else { "Menu" },
  author: if d.venue.name != "" { qm.str(d.venue.name) } else { qm.str(d.title) },
)
#set text(font: serif, size: size.text, fill: ink, lang: "en", hyphenate: false)
#set par(leading: 0.58em, spacing: 0.7em, justify: false)

// Parts of a foot line, joined by middle dots. The parts are packed whole into centred lines
// of near equal length, as `balanced` sets a paragraph, and the dots stand only between parts
// on one line, so no line starts or ends on a dot. A part wider than the measure (a long
// address or website) takes lines of its own and wraps where it may. No part is boxed: each
// line is set at least `slack` short of the measure, so Typst never breaks inside a part that
// fits, and a box would reach Word with its hyphens and spaces made non-breaking (U+2011,
// U+00A0), which then copy out as characters the writer did not type.
#let dot = [#h(0.45em)\u{B7}#h(0.45em)]
#let dot-lines(parts) = layout(region => {
  let sizes = parts.map(part => measure(part))
  let widths = sizes.map(size => size.width)
  let joint = measure(dot).width
  // A part already set over lines of its own (a long website) is as wide as the measure.
  let one-line = 2 * measure(dot).height
  let wide(i) = widths.at(i) + slack > region.width or sizes.at(i).height > one-line
  // The lines a greedy fill makes at `limit`, as arrays of part indices.
  let fill(limit) = {
    let lines = ((0,),)
    let run = widths.at(0)
    for i in range(1, parts.len()) {
      if wide(i) or wide(lines.last().last()) or run + joint + widths.at(i) + slack > limit {
        lines.push((i,))
        run = widths.at(i)
      } else {
        lines.last().push(i)
        run += joint + widths.at(i)
      }
    }
    lines
  }
  let count = fill(region.width).len()
  let (narrow, wide-limit) = (0pt, region.width)
  for _ in range(9) {
    let middle = (narrow + wide-limit) / 2
    if fill(middle).len() > count { narrow = middle } else { wide-limit = middle }
  }
  align(center, par(fill(wide-limit).map(line => line.map(i => parts.at(i)).join(dot)).join(linebreak())))
})

// Each entry of the key is a part of `dot-lines`, kept whole, so a mark never ends a line
// apart from its word.
#let key(ids, raw) = {
  let entries = ids.map(id => [#mark-glyph(id)#h(0.3em)#mark-words.at(id).word])
  if raw and advisory == "none" { entries.push(qm.region("raw_food_advisory")[\*#h(0.2em)#advisories.at("none")]) }
  if entries.len() > 0 { dot-lines(entries) }
  if raw and advisory == "us_food_code" {
    qm.region("raw_food_advisory", balanced(par[\*#h(0.15em)#advisories.us_food_code]))
  }
}

// A website kept whole where it fits the measure. One longer than the measure is packed, piece
// by piece, into lines that fit, joined by explicit line breaks: it breaks only before a dot or
// a single slash, never at its own hyphens, which a reader would take for hyphenation, and
// nothing but the break is added to what copies out.
#let website(v) = context {
  let site = qm.ink(v, "website")
  let room = measure-width - slack
  if measure(site).width <= room { return site }
  let pieces = ()
  for c in qm.str(v.website).clusters() {
    let after-slash = pieces.len() > 0 and pieces.last().ends-with("/")
    if pieces.len() > 0 and (c == "." or c == "/") and not after-slash { pieces.push(c) }
    else if pieces.len() > 0 { pieces.last() += c }
    else { pieces.push(c) }
  }
  if pieces.any(piece => measure(piece).width > room) { return site }
  let lines = ("",)
  for piece in pieces {
    if lines.last() != "" and measure(lines.last() + piece).width > room { lines.push(piece) }
    else { lines.last() += piece }
  }
  qm.region("venue.website", lines.join(linebreak()))
}

// The venue's filled parts, for one dotted foot line.
#let venue-parts = {
  let v = d.venue
  let address = qm.str(v.address).split("\n").map(line => line.trim()).filter(line => line != "")
  (
    qm.ink(v, "name"),
    if address.len() > 0 { qm.region("venue.address", address.join(", ")) },
    // A part of `dot-lines`, so the number is never broken at its own hyphens or spaces.
    if v.phone != "" { qm.ink(v, "phone") },
    if v.website != "" { website(v) },
    qm.ink(v, "hours"),
  ).filter(part => part != none and part != "")
}

#let foot(ids, raw) = {
  set text(size: small)
  set par(leading: 0.42em, spacing: 0.5em)
  set align(center)
  if ids.len() > 0 or raw {
    block(above: 0pt, below: 8pt, line(length: 100%, stroke: hairline))
    key(ids, raw)
  }
}

#let colophon = if d.note != "" or venue-parts.len() > 0 {
  set text(size: note-size)
  set par(leading: 0.45em, spacing: 0.7em)
  set align(center)
  if d.note != "" { text(style: "italic", qm.ink(d, "note")) }
  if venue-parts.len() > 0 { dot-lines(venue-parts) }
}

// The room the key and the advisory take at the foot of every side, made for all the marks
// the menu uses, so that every side keeps the same height.
#let foot-room() = {
  let reserve = measure(block(width: measure-width, foot(used-ids, any-raw))).height
  if reserve > 0pt { reserve + foot-gap } else { 0pt }
}

#show: body => context {
  let room = foot-room()
  set page(
    ..if card { (width: paper.width, height: paper.height) } else { (paper: paper.name) },
    margin: (x: size.margin, top: size.margin, bottom: size.margin + room),
    footer-descent: 0pt,
    footer: context {
      let side = here().page()
      let marked = query(<menu-dish>).filter(m => m.location().page() == side).map(m => m.value)
      let ids = used-ids.filter(id => marked.any(m => id in m.marks))
      let raw = marked.any(m => m.raw)
      block(height: room, width: 100%, align(bottom, foot(ids, raw)))
    },
  )
  body
}

// Every heading is centred, so it is balanced like the dishes and never ends on one word.
#show heading: it => block(above: 0pt, below: 0pt, sticky: true, balanced(it.body))
#let section-level = if d.title != "" { 2 } else { 1 }

#let device = align(center, line(length: device-length, stroke: hairline))

#let logo = if d.venue.logo != none {
  let draw = qm.image.with(d.venue, "logo", decorative: d.title != "")
  context {
    let tall = draw(height: size.logo.height)
    if measure(tall).width <= size.logo.width { tall } else { draw(width: size.logo.width) }
  }
}

#let headed = logo != none or d.title != "" or d.subtitle != "" or d.held_on != none or d.at("$body", default: "") != ""

#let masthead = {
  set align(center)
  if logo != none { block(above: 0pt, below: if d.title != "" { masthead-gaps.logo } else { 0pt }, logo) }
  if d.title != "" {
    // The name is set as large as one line holds, and wraps only at the least size.
    layout(region => {
      let set-at(s) = text(font: caps, size: s, tracking: 0.02em, qm.ink(d, "title"))
      let natural = measure(set-at(size.title)).width
      let fit = size.title * calc.min(1, (region.width - slack) / natural)
      heading(level: 1, set-at(calc.max(size.least-title, fit)))
    })
  }
  if d.subtitle != "" { block(above: masthead-gaps.subtitle, below: 0pt, balanced(text(style: "italic", size: size.dish, qm.ink(d, "subtitle")))) }
  if d.held_on != none {
    block(above: if d.subtitle != "" { masthead-gaps.date } else { masthead-gaps.subtitle }, below: 0pt, text(font: caps, tracking: 0.05em, lower(qm.ink(d, "held_on", "[weekday repr:long], [month repr:long] [day padding:none], [year]"))))
  }
  let welcome = d.at("$body", default: "")
  if welcome != "" { block(above: masthead-gaps.welcome, below: 0pt, width: calc.min(size.welcome, measure-width), balanced(welcome)) }
  if headed { block(above: masthead-gaps.rule, below: 0pt, device) }
}

// A name centred on the column's axis, its asterisk and marks hanging to its right, where
// the line has room for them on both sides; otherwise the whole line is centred.
#let hung(name, tail) = layout(region => {
  let width = measure(tail).width
  if measure(name).width + 2 * width > region.width {
    balanced(par(name + tail))
  } else {
    align(center, par(h(width) + name + tail))
  }
})

#let dish-block(dish, sticky: false) = {
  let path = dish.at("$path")
  let marks = marks-of(dish)
  let prices = prices-of(dish)
  let name = text(size: size.dish, weight: "medium", qm.ink(dish, "name"))
  let tail = {
    if raw-of(dish) { qm.region(path + "marks", text(size: size.dish)[\*]) }
    if marks.len() > 0 {
      h(0.35em)
      qm.region(path + "marks", text(size: size.mark, marks.map(mark-glyph).join(h(0.3em))))
    }
  }
  let priced = if prices.len() > 0 {
    let glue(gap) = [#hide(sym.wj)#h(gap)#hide(sym.wj)]
    let set-price(i, price) = qm.region(
      path + if i == 0 { "price" } else { "other_prices" },
      text(weight: "medium", if price != none { price-text(price) } else [–]),
    )
    glue(0.5em)
    prices.enumerate().map(((i, price)) => set-price(i, price)).join([#glue(0.35em)\u{B7}#glue(0.35em)])
  }
  [#metadata((marks: marks, raw: raw-of(dish)))<menu-dish>]
  block(breakable: false, sticky: sticky, width: 100%, above: 0pt, below: 0pt, {
    if dish.description != "" {
      hung(name, tail)
      block(above: 5pt, below: 0pt, balanced(par(text(style: "italic", qm.ink(dish, "description")) + priced)))
    } else {
      balanced(par(name + tail + priced))
    }
  })
}

#let or-line(section, air) = block(above: 6pt * air, below: 6pt * air, sticky: dishes-of(section).len() <= short-choice, align(center, qm.region(section.at("$path") + "choose_one", text(style: "italic", fill: claret)[or])))

#let head-text(s, body) = text(font: caps, size: s, fill: claret, tracking: 0.03em, body)
// One size for every heading: the smaller one where any would wrap at the larger.
#let head-size() = {
  let wraps = sections.any(s => measure(head-text(size.head, qm.str(s.title))).width + slack > column-width)
  if wraps { size.least-head } else { size.head }
}

// A section as it stands in its column. `top` is true at the head of a column or page, where an
// untitled course needs no rule to part it from the one before.
#let section-block(section, top, air) = {
  let dishes = dishes-of(section)
  if section.title != "" {
    context heading(level: section-level, head-text(head-size(), qm.ink(section, "title")))
  } else if not top {
    block(above: 0pt, below: 0pt, sticky: true, device)
  }
  if section.note != "" {
    block(above: 9pt, below: 0pt, sticky: true, balanced(text(style: "italic", size: note-size, qm.ink(section, "note"))))
  }
  let sizes = sizes-of(section)
  if sizes.len() > 0 {
    block(above: 9pt, below: 0pt, sticky: true, qm.region(section.at("$path") + "sizes", {
      set text(size: note-size, weight: "medium", fill: claret)
      dot-lines(sizes.map(qm.str))
    }))
  }
  let opening = if section.title != "" or section.note != "" or sizes.len() > 0 or not top { 13pt } else { 0pt }
  for (i, dish) in dishes.enumerate() {
    if i == 0 { v(opening) } else if section.choose_one { or-line(section, air) } else { v(dish-gap * air) }
    // An "or" never opens a side.
    dish-block(dish, sticky: section.choose_one and i + 1 < dishes.len())
  }
}

#let stacked(list, air) = block(width: column-width, {
  set align(center)
  for (i, section) in list.enumerate() {
    if i > 0 { v(section-gap * air) }
    section-block(section, i == 0 or dishes-of(list.at(i - 1)).len() == 0, air)
  }
})

// A menu that fits on one side is set as one carte in the room above the closing note: the
// masthead and the courses together, a little above the middle, so that a short menu never
// leaves its name alone at the head of the sheet. A longer one runs from the head of each side.
#let one-sided() = card or counter(page).final().first() == 1
#context if one-sided() { v(centre-above) }

#if headed {
  masthead
  v(section-gap)
}

// The gaps' share that fills `room` with the tallest of `lists`, each a column of sections.
#let air-for(lists, room) = {
  let tall(air) = calc.max(..lists.map(list => measure(stacked(list, air)).height))
  let least = tall(1)
  let more = tall(2) - least
  if more <= 0pt or least >= room { 1 } else { calc.min(most-air, 1 + (room - least) / more) }
}

// Two columns hold whole sections. Each side fills its left column and then its right, until
// the rest fits on one side above the closing note; that side is shared evenly between its
// columns.
#let two-column-sides(available-first, available, closing) = {
  let heights = sections.map(section => measure(block(width: column-width, section-block(section, false, 1))).height)
  let height-of(from, to) = if to <= from { 0pt } else {
    heights.slice(from, to).sum() + section-gap * (to - from - 1)
  }
  // The split of a side's sections that leaves the taller of its two columns shortest.
  let share(from, to) = {
    let best = none
    for split in range(from + 1, to + 1) {
      let tall = calc.max(height-of(from, split), height-of(split, to))
      if best == none or tall < best.tall { best = (split: split, tall: tall) }
    }
    best
  }
  let sides = ()
  let start = 0
  let room = available-first
  while start < sections.len() {
    let end = sections.len()
    let last-room = room - closing
    let rest = share(start, end)
    if rest.tall <= last-room {
      sides.push((start, rest.split, end))
      break
    }
    let split = start
    while split < end and height-of(start, split + 1) <= room { split += 1 }
    let stop = split
    while stop < end and height-of(split, stop + 1) <= room { stop += 1 }
    if split == start or stop == split { return none }
    if stop == end { stop -= 1 }
    sides.push((start, split, stop))
    start = stop
    room = available
  }
  // Two sides share the sections evenly, so the back is never left with one or two.
  if sides.len() == 2 {
    let taken = available - available-first
    let even = none
    for stop in range(1, sections.len()) {
      let (front, back) = (share(0, stop), share(stop, sections.len()))
      if front.tall > available-first or back.tall > available - closing { continue }
      let fullest = calc.max(front.tall + taken, back.tall + closing)
      if even == none or fullest < even.fullest {
        even = (fullest: fullest, sides: ((0, front.split, stop), (stop, back.split, sections.len())))
      }
    }
    if even != none { return even.sides }
  }
  sides
}

#let closing = if colophon != none { block(width: 100%, above: 0pt, below: 0pt, breakable: false, colophon) }

#context {
  let available = page-height - 2 * size.margin - foot-room()
  let first = available - if headed { measure(block(width: measure-width, masthead)).height + section-gap } else { 0pt }
  let after = if closing != none { measure(block(width: measure-width, closing)).height + section-gap } else { 0pt }
  // The gaps open only so far as leaves the closing note standing clear of the last dish.
  let spare = if closing != none { section-gap / 2 } else { 0pt }
  if not two-columns {
    let fits = measure(stacked(sections, 1)).height <= first - after
    return align(center, stacked(sections, if fits { air-for((sections,), first - after - spare) } else { 1 }))
  }
  let sides = two-column-sides(first, available, after)
  if sides == none {
    qm.warn("sections", "A section is taller than a column, so the two columns are not balanced. Split the longest section in two.")
    return columns(2, gutter: column-gutter, stacked(sections, 1))
  }
  for (i, (start, split, stop)) in sides.enumerate() {
    if i > 0 { pagebreak() }
    let lists = (sections.slice(start, split), sections.slice(split, stop)).filter(list => list.len() > 0)
    let room = (if i == 0 { first } else { available }) - if i == sides.len() - 1 { after + spare } else { 0pt }
    let air = air-for(lists, room)
    if lists.len() == 1 {
      align(center, stacked(lists.first(), air))
    } else {
      grid(columns: (column-width, column-width), column-gutter: column-gutter, ..lists.map(list => stacked(list, air)))
    }
  }
}

#if closing != none {
  v(section-gap)
  context v(if one-sided() { centre-below } else { 1fr })
  [#metadata(none)<menu-closing>]
  closing
} else {
  context v(if one-sided() { centre-below } else { 1fr })
}

#context {
  let sides = counter(page).final().first()
  if card and sides > 1 {
    qm.warn("sections", "This menu runs past one side of the card. Take out a dish or shorten the descriptions, or choose the page format.")
  } else if not card and sides > 2 {
    qm.warn("sections", if two-columns {
      "This menu runs past the back of the page. Take out a few dishes or shorten their descriptions."
    } else {
      "This menu runs past the back of the page. Take out a few dishes, or choose two columns."
    })
  } else if closing != none {
    let side = query(<menu-closing>).first().location().page()
    if side > 1 and query(<menu-dish>).all(m => m.location().page() != side) {
      qm.warn("note", "The note and the venue line run onto a side of their own. Take out a dish, or shorten the note.")
    }
  }
}
