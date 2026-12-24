#import "@local/quillmark-helper:0.2.0" as qm

#let d = qm.data

// Palette: one accent, for step numerals and group headings.

#let palette = (
  ink: rgb("#221e1b"),
  muted: rgb("#6b625b"),
  hairline: rgb("#d6cdc4"),
  ruling: rgb("#b3a89e"),
  accent: rgb("#a8432a"),
)

// Typefaces: Source Serif 4 at its optical sizes for the title and the method, Source Sans 3
// for what is scanned.

#let font = (title: "Source Serif 4 Subhead", text: "Source Serif 4 SmText", sans: "Source Sans 3")

// Formats and their type scales. A card is landscape with quarter-inch margins; a page is
// portrait on the chosen paper.

#let scales = (
  small: (title: 13pt, numeral: 12pt, body: 8.5pt, label: 7.5pt, aside: 8pt, ruling: 0.25in),
  card: (title: 16pt, numeral: 14pt, body: 10pt, label: 7.5pt, aside: 8pt, ruling: 0.25in),
  large: (title: 16pt, numeral: 14pt, body: 11pt, label: 7.5pt, aside: 8pt, ruling: 0.25in),
  page: (title: 28pt, numeral: 20pt, body: 13pt, label: 9pt, aside: 11pt, ruling: 20pt),
)

#let formats = (
  card_3x5: (width: 5in, height: 3in, scale: scales.small),
  card_4x6: (width: 6in, height: 4in, scale: scales.card),
  card_a6: (width: 148mm, height: 105mm, scale: scales.card),
  card_5x7: (width: 7in, height: 5in, scale: scales.large),
)

#let papers = (us_letter: "us-letter", a4: "a4")

#let is-page = d.format == "page"
#let format = formats.at(d.format, default: formats.card_4x6)
#let s = if is-page { scales.page } else { format.scale }

// Measures

#let margin = if is-page { 0.75in } else { 0.25in }
#let gutter = if is-page { 24pt } else { 12pt }
#let ingredients-share = if is-page { 38% } else { 100% / 3 }
#let hairline = 0.5pt + palette.hairline
#let ruling = 0.5pt + palette.ruling
#let leading = 0.42em
#let row-gap = 0.4 * s.body
#let step-gap = 0.75 * s.body
#let part-gap = 0.9 * s.body

// Words

#let nbsp = "\u{a0}"
#let thin = "\u{202f}"
#let dash = "\u{2013}"

// Quantities. A metric amount prints as a decimal; any other prints its fraction as a glyph.

#let _metric = (
  "g", "kg", "mg", "ml", "cl", "dl", "l",
  "gram", "gramme", "kilogram", "kilogramme", "milligram", "milligramme",
  "litre", "liter", "millilitre", "milliliter", "centilitre", "centiliter", "decilitre", "deciliter",
)
#let _spoons = ("cup", "c", "tsp", "tbsp", "tbs", "tbl", "t", "teaspoon", "tablespoon", "dessertspoon")
#let _fractions = (
  (1 / 8, "⅛"), (1 / 4, "¼"), (1 / 3, "⅓"), (3 / 8, "⅜"), (1 / 2, "½"),
  (5 / 8, "⅝"), (2 / 3, "⅔"), (3 / 4, "¾"), (7 / 8, "⅞"),
)

#let _unit-key(unit) = {
  let key = lower(qm.str(unit)).trim().trim(".", at: end)
  if key.len() > 2 and key.ends-with("s") and key.slice(0, -1) in _metric + _spoons { key.slice(0, -1) } else { key }
}

#let decimal(x, places) = {
  let rounded = calc.round(float(x), digits: places)
  if rounded == calc.round(rounded) { str(int(rounded)) } else { str(rounded) }
}

#let amount(x, unit) = {
  let key = _unit-key(unit)
  let x = float(x)
  if key in _metric { return decimal(x, 3) }
  let whole = calc.floor(x)
  let part = x - whole
  if part < 0.02 and whole > 0 { return str(int(whole)) }
  if part > 0.98 { return str(int(whole) + 1) }
  let lead = if whole > 0 { str(int(whole)) } else { "" }
  for (value, glyph) in _fractions {
    if calc.abs(part - value) <= 0.02 { return lead + glyph }
  }
  if key == "" or key in _spoons {
    if calc.abs(part - 0.3) < 1e-6 { return lead + "⅓" }
    if calc.abs(part - 0.7) < 1e-6 { return lead + "⅔" }
  }
  decimal(x, 2)
}

// A range prints as an en-dash pair when its top is above its bottom; otherwise its top is
// ignored with a warning.
#let range-of(low, high, unit, low-field, high-field) = {
  if low == none and high == none { return none }
  if low == none {
    return qm.warn(high-field, "Put the amount in the first box; Up to is only the top of a range.") + qm.region(high-field, amount(high, unit))
  }
  let shown = qm.region(low-field, amount(low, unit))
  if high == none { return shown }
  if high <= low {
    return qm.warn(high-field, "The top of this range is not above its bottom, so the card prints the bottom alone.") + shown
  }
  shown + qm.region(high-field, dash + amount(high, unit))
}

// Times and temperatures

#let duration(minutes) = {
  let hours = calc.quo(minutes, 60)
  let rest = calc.rem(minutes, 60)
  let parts = ()
  if hours > 0 { parts.push(str(hours) + nbsp + "hr") }
  if rest > 0 { parts.push(str(rest) + nbsp + "min") }
  parts.join(" ")
}

#let _gas-marks = ((225, "¼"), (250, "½"), (275, "1"), (300, "2"), (325, "3"), (350, "4"), (375, "5"), (400, "6"), (425, "7"), (450, "8"), (475, "9"))

#let gas-mark(fahrenheit) = {
  if fahrenheit < 225 - 12 or fahrenheit > 475 + 12 { return none }
  let nearest = _gas-marks.sorted(key: mark => calc.abs(mark.first() - fahrenheit)).first()
  "Gas" + nbsp + nearest.last()
}

#let degrees(value, scale) = decimal(value, 0) + thin + "°" + scale

// What prints beside the oven: the other scale rounded as recipes do, a gas mark, or nothing.
#let oven-aside(value, unit, also) = {
  let celsius = unit == "celsius"
  let fahrenheit = if celsius { value * 9 / 5 + 32 } else { value }
  if also == "gas_mark" { return gas-mark(fahrenheit) }
  if also == "neither" { return none }
  if celsius { degrees(calc.round(fahrenheit / 25) * 25, "F") } else { degrees(calc.round((value - 32) * 5 / 9 / 10) * 10, "C") }
}

// Type

#let label(body) = text(font: font.sans, size: s.label, weight: "semibold", tracking: 0.09em, fill: palette.muted, upper(body))

#let aside(body) = text(font: font.text, style: "italic", size: s.aside, fill: palette.muted, body)

#let numeral(n) = text(font: font.sans, size: s.numeral, weight: "semibold", fill: palette.accent, str(n))

#let amount-style(body) = text(font: font.sans, weight: "semibold", number-width: "tabular", body)

#let writing-line(width) = box(width: width, height: 0pt, line(length: 100%, stroke: ruling))

// Document

#let title = qm.str(d.title)
#let blank-title = title == ""

#set document(title: if blank-title { "Recipe card" } else { title }, author: qm.str(d.source))
#set text(font: font.text, size: s.body, fill: palette.ink, lang: "en", hyphenate: false)
#set par(leading: leading, spacing: leading)
#set block(spacing: 0pt)
#show heading.where(level: 1): set text(font: font.title, size: s.title, weight: "semibold", fill: palette.ink)

// The small repeat of the title over a card's back and a page's second page.
#let running-title = {
  if not blank-title { text(font: font.title, weight: "semibold", qm.ink(d, "title")) + h(0.6em) }
  label[continued]
}

#set page(
  ..if is-page { (paper: papers.at(d.paper, default: "us-letter")) } else { (width: format.width, height: format.height) },
  margin: margin,
  header: if is-page { context if here().page() > 1 { running-title } },
  // A click on the card's empty ground opens the format, and on a page's margin the paper.
  background: {
    let clear(width, height) = rect(width: width, height: height, stroke: none, fill: white.transparentize(100%))
    if is-page { place(qm.region("paper", clear(100%, 100%))) }
    place(dx: margin, dy: margin, qm.region("format", clear(100% - 2 * margin, 100% - 2 * margin)))
  },
)

// The facts strip: tracked labels over values. It wraps between whole facts, never inside one.

#let fact(name, value) = box(stack(spacing: 0.45em, label(name), text(font: font.sans, value)))

#let yield = if d.makes != none {
  let unit = qm.str(d.makes_unit)
  let serves = lower(unit).trim() in ("servings", "serving", "people", "portions", "portion")
  let count = range-of(d.makes, d.makes_to, unit, "makes", "makes_to")
  fact(
    qm.region("makes_unit", if serves [Serves] else [Makes]),
    if serves or unit == "" { count } else [#count#nbsp#qm.ink(d, "makes_unit")],
  )
}

#let times = (
  (key: "prep_minutes", name: [Prep]),
  (key: "cook_minutes", name: [Cook]),
  (key: "rest_minutes", name: [Rest]),
).filter(part => d.at(part.key) > 0)

#let oven = if d.oven != none {
  let scale = if d.temperature_unit == "celsius" { "C" } else { "F" }
  let beside = oven-aside(d.oven, d.temperature_unit, d.also_show)
  qm.region("oven", fact([Oven], {
    text(weight: "semibold", qm.region("oven", decimal(d.oven, 0)) + qm.region("temperature_unit", thin + "°" + scale))
    if beside != none { h(0.45em) + qm.region("also_show", beside) }
  }))
}

#let facts = (
  yield,
  ..times.map(part => qm.region(part.key, fact(part.name, duration(d.at(part.key))))),
  if times.len() > 1 { qm.region("prep_minutes", fact([Total], duration(times.map(part => d.at(part.key)).sum()))) },
  oven,
).filter(f => f != none)

#let fact-gap = 1.6em

// One row of facts is a grid, which Word keeps as a table; a strip too wide for one row wraps.
#let facts-strip = if facts.len() > 0 {
  layout(size => {
    let row = grid(columns: facts.len(), column-gutter: fact-gap, ..facts)
    if measure(row).width <= size.width { row } else {
      par(leading: 0.8em, facts.join([#sym.zws#h(fact-gap, weak: true)]))
    }
  })
} else if d.ingredients.len() == 0 or d.steps.len() == 0 {
  let cell(name) = [#label(name)#h(0.5em)#box(width: 1fr, line(length: 100%, stroke: ruling))]
  grid(columns: (1fr,) * 4, column-gutter: fact-gap, ..([Serves], [Prep], [Cook], [Oven]).map(cell))
}

// Ingredients. A row's group carries on until another is typed. Its heading prints where the
// group starts, and again at the top of any column that continues it.

#let groups = {
  let current = none
  let found = ()
  for (i, row) in d.ingredients.enumerate() {
    let typed = qm.str(row.group).trim()
    if typed != "" and (current == none or typed != current.first()) { current = (typed, i) }
    found.push(current)
  }
  found
}

#let amounts = d.ingredients.map(row => {
  let path = row.at("$path")
  range-of(row.quantity, row.quantity_to, row.unit, path + "quantity", path + "quantity_to")
})

// The amount column is as wide as the widest amount, so every column of the recipe aligns alike.
#let amount-width() = calc.max(
  ..("00", ..amounts.filter(a => a != none)).map(a => measure(amount-style(a)).width),
)

#let ingredient(i, width) = {
  let row = d.ingredients.at(i)
  let words = (qm.ink(row, "unit"), qm.ink(row, "item")).filter(w => w != none).join(" ")
  let note = qm.ink(row, "note")
  block(breakable: false, grid(
    columns: (width, 1fr),
    column-gutter: 0.4em,
    align(end, amount-style(amounts.at(i))),
    par(hanging-indent: 0.8em, text(font: font.sans)[#words#if note != none [, #note]]),
  ))
}

// A heading after another group carries the hairline above it, so the two never part.
#let group-heading(i, ruled) = block(
  sticky: true,
  width: 100%,
  inset: if ruled { (top: part-gap) } else { 0pt },
  stroke: if ruled { (top: hairline) } else { none },
  text(font: font.sans, weight: "semibold", fill: palette.accent, qm.ink(d.ingredients.at(groups.at(i).last()), "group")),
)

#let hairline-gap = {
  v(part-gap, weak: true)
  line(length: 100%, stroke: hairline)
  v(part-gap, weak: true)
}

#let ingredient-list(first, last, width) = {
  set par(leading: 0.32em)
  for i in range(first, last) {
    let group = groups.at(i)
    let starts = group != none and (i == first or groups.at(i - 1) != group)
    if starts and i > first { v(part-gap, weak: true) }
    if starts { group-heading(i, i > first); v(row-gap * 1.5) } else if i > first { v(row-gap) }
    ingredient(i, width)
  }
}

// The method: an enum, numbered in the accent with each numeral on its step's baseline.

#set enum(
  numbering: n => context {
    let cap = measure(text(font: font.text, "H")).height
    box(width: measure(numeral(16)).width, align(end, text(top-edge: cap, numeral(n))))
  },
  number-align: end + top,
  indent: 0pt,
  body-indent: 4pt,
  spacing: step-gap,
)

#let method(first, last) = if last > first {
  enum(start: first + 1, tight: false, ..range(first, last).map(i => enum.item(i + 1, qm.ink(d, "steps." + str(i)))))
}

#let body = d.at("$body", default: "")
#let note = if qm.str(body).trim() != "" { text(fill: palette.muted, body) }

// The blank's ruled columns, one rule to a written line. As a grid's row borders, they stay
// in place in Word.

#let ruled(name, height) = {
  label(name)
  let count = calc.floor((height - measure(label(name)).height) / s.ruling)
  grid(columns: 100%, rows: s.ruling, stroke: (bottom: ruling), ..range(count).map(_ => []))
}

// The head: the title with its category in the corner, the source, the facts.

#let head = {
  let name = if blank-title {
    box(height: s.title * 0.72, width: 100%, align(bottom, line(length: 100%, stroke: ruling)))
  } else { heading(level: 1, qm.ink(d, "title")) }
  if d.category == "" { name } else {
    grid(columns: (1fr, auto), column-gutter: 1em, align: (start + bottom, end + top), name, label(qm.ink(d, "category")))
  }
  if d.source != "" {
    v(0.3 * s.title)
    aside[From #qm.ink(d, "source")]
  } else if blank-title {
    v(0.9em)
    aside[From the kitchen of] + h(0.4em) + writing-line(if is-page { 2.6in } else { 1.8in })
  }
  if facts-strip != none {
    v(0.9em)
    facts-strip
  }
  v(part-gap)
  line(length: 100%, stroke: hairline)
  v(part-gap)
}

#let row-count = d.ingredients.len()
#let step-count = d.steps.len()

// A page flows its two columns onto a second page under the running title.

#let page-format = context {
  let full = page.width - 2 * margin
  let left = (full - gutter) * ingredients-share
  let room = page.height - 2 * margin - measure(block(width: full, head)).height
  let column(name, filled, body) = if filled { label(name); v(row-gap * 3); body } else { ruled(name, room) }
  head
  grid(
    columns: (left, 1fr),
    column-gutter: gutter,
    column([Ingredients], row-count > 0, ingredient-list(0, row-count, amount-width())),
    column([Method], step-count > 0, {
      method(0, step-count)
      if note != none { hairline-gap; note }
    }),
  )
}

// A card fits whole ingredients, then whole steps and the note, into the front's columns, and
// runs the rest full width on its back.

#let card-format = context {
  let full = (width: page.width - 2 * margin, height: page.height - 2 * margin)
  let height(body, width) = measure(block(width: width, body)).height
  let room = full.height - height(head, full.width)
  let marker = aside[Continued on the back]
  let short = room - measure(marker).height - part-gap
  let left = (full.width - gutter) * ingredients-share
  let right = full.width - gutter - left
  let width = amount-width()

  let rows = row-count
  if height(ingredient-list(0, rows, width), left) > room {
    while rows > 0 and height(ingredient-list(0, rows, width), left) > short { rows -= 1 }
    let group = groups.at(rows, default: none)
    if group != none and rows - group.last() < 2 { rows = group.last() }
  }
  let steps = step-count
  let noted = note != none
  if height({ method(0, steps); if noted { hairline-gap; note } }, right) > room {
    noted = false
    while steps > 0 and height(method(0, steps), right) > short { steps -= 1 }
  }
  let left-rest = rows < row-count
  let right-rest = steps < step-count or (note != none and not noted)

  let column(name, filled, shown, rest, body) = {
    if not filled { return ruled(name, room) }
    if shown == 0 { return aside[#name on the back] }
    body
    if rest {
      v(part-gap)
      align(end, marker)
    }
  }

  head
  grid(
    columns: (left, right),
    column-gutter: gutter,
    column([Ingredients], row-count > 0, rows, left-rest and not right-rest, ingredient-list(0, rows, width)),
    column([Method], step-count > 0, steps + if noted { 1 } else { 0 }, right-rest, {
      method(0, steps)
      if noted { hairline-gap; note }
    }),
  )

  if not (left-rest or right-rest) { return }
  pagebreak()
  running-title
  hairline-gap
  if left-rest {
    let half = (full.width - gutter) / 2
    let mid-group(k) = groups.at(k) != none and groups.at(k) == groups.at(k - 1)
    let cost(k) = calc.max(
      height(ingredient-list(rows, k, width), half),
      height(ingredient-list(k, row-count, width), half),
    ) + if mid-group(k) { 2 * s.body } else { 0pt }
    let split = if row-count - rows < 4 { row-count } else { range(rows + 1, row-count).sorted(key: cost).first() }
    label[Ingredients, continued]
    v(row-gap * 3)
    grid(
      columns: (half, half),
      column-gutter: gutter,
      ingredient-list(rows, split, width), ingredient-list(split, row-count, width),
    )
    if right-rest { hairline-gap }
  }
  method(steps, step-count)
  if note != none and not noted {
    if steps < step-count { hairline-gap }
    note
  }
}

#if is-page { page-format } else { card-format }

#context if here().page() > 2 {
  if is-page {
    qm.warn("steps", "This recipe runs past two pages. Shorten the method or the note.")
  } else {
    qm.warn("steps", "This recipe runs past the back of the card. Shorten the method or the note, or choose a larger card or the page format.")
  }
}
