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

// Typefaces: Source Serif 4 at its optical sizes, Source Sans 3 for what is scanned. Below about
// 30 pt a display cut's hairlines break up in print, so Subhead sets only the page's 28 pt title
// and every smaller title is SmText.

#let font = (display: "Source Serif 4 Subhead", text: "Source Serif 4 SmText", sans: "Source Sans 3")

// Formats and their type scales. A card is landscape with quarter-inch margins; a page is
// portrait on the chosen paper.

#let scales = (
  small: (title: 14pt, numeral: 12pt, body: 8.5pt, label: 7.5pt, aside: 8pt, ruling: 0.25in),
  card: (title: 18pt, numeral: 14pt, body: 10pt, label: 7.5pt, aside: 8pt, ruling: 0.25in),
  large: (title: 20pt, numeral: 14pt, body: 11pt, label: 7.5pt, aside: 8pt, ruling: 0.25in),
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
#let title-font = if is-page { font.display } else { font.text }

// Measures

#let margin = if is-page { 0.75in } else { 0.25in }
#let gutter = if is-page { 24pt } else { 12pt }
#let ingredients-share = if is-page { 38% } else { 100% / 3 }
#let hairline = 0.5pt + palette.hairline
#let ruling = 0.5pt + palette.ruling
#let tracking = 0.09em
// The air between lines, rows, steps and parts. A recipe takes the most open that fits the front
// whole, with lines to spare for Word (`slack`). One that continues all the same takes the more
// open of the last two that its back holds.
#let airs = (
  (leading: 0.5em, rows-leading: 0.36em, row: 0.5, step: 1.15, part: 1.1, head: 1.25, source: 0.55, fact: 0.55em, slack: 1.5),
  (leading: 0.46em, rows-leading: 0.34em, row: 0.45, step: 0.95, part: 1.0, head: 1.0, source: 0.5, fact: 0.5em, slack: 1.5),
  (leading: 0.42em, rows-leading: 0.32em, row: 0.4, step: 0.75, part: 0.9, head: 0.9, source: 0.48, fact: 0.45em, slack: 0),
)
#let note-gap = 0.75 * s.body // paragraphs of the note
#let table-inset = 0.4 * s.body // a note's table row and its rule
#let heading-gap = 0.6 * s.body // a group heading and its first row
#let label-gap = 1.2 * s.body // a column's label and what it labels
#let amount-gap = 0.4em // an amount and its words
#let item-indent = 0.8em // an ingredient's second line
#let numeral-gap = 4pt // a step's numeral and its text
#let fact-gap = 1.6em // facts side by side
#let fact-leading = 0.8em // rows of a wrapped facts strip
#let beside-gap = 0.45em // the oven and what prints beside it
#let word-gap = 0.6em // a heading and the CONTINUED after it
#let corner-gap = 1em // the title and its category
#let rule-gap = 0.5em // a blank's label and its rule
#let kitchen-rule = if is-page { 2.6in } else { 1.8in } // From the kitchen of ___
// Room the front leaves unfilled, so Word, whose lines break a little earlier, still ends it
// where the PDF does: two body lines on a page's first page, and one on a card's front when the
// card continues. A card that fits whole has nothing after it to push.
#let word-slack = if is-page { 2 * s.body } else { 0pt }
#let continued-slack = if is-page { 0pt } else { s.body }
// What it costs the back's balance to split a group between its columns.
#let mid-group-penalty = 3 * s.body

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

// A whole number of 10 000 or more is grouped in threes by a narrow space.
#let whole-number(n) = {
  let digits = str(int(n))
  if n < 10000 { return digits }
  let grouped = ""
  for (i, digit) in digits.clusters().enumerate() {
    if i > 0 and calc.rem(digits.len() - i, 3) == 0 { grouped += thin }
    grouped += digit
  }
  grouped
}

#let decimal(x, places) = {
  let rounded = calc.round(float(x), digits: places)
  let whole = calc.trunc(rounded)
  if rounded == whole { whole-number(whole) } else { whole-number(whole) + str(rounded).slice(str(int(whole)).len()) }
}

#let amount(x, unit) = {
  let key = _unit-key(unit)
  let x = float(x)
  if key in _metric { return decimal(x, 3) }
  let whole = calc.floor(x)
  let part = x - whole
  if part < 0.02 and whole > 0 { return whole-number(whole) }
  if part > 0.98 { return whole-number(whole + 1) }
  let lead = if whole > 0 { whole-number(whole) } else { "" }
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

// Two days or more count in days: 4320 minutes is 3 days.
#let duration(minutes) = {
  let days = if minutes >= 2 * 1440 { calc.quo(minutes, 1440) } else { 0 }
  let hours = calc.quo(minutes - days * 1440, 60)
  let rest = calc.rem(minutes, 60)
  let parts = ()
  if days > 0 { parts.push(str(days) + nbsp + "days") }
  if hours > 0 { parts.push(str(hours) + nbsp + "hr") }
  if rest > 0 { parts.push(str(rest) + nbsp + "min") }
  parts.join(" ")
}

// The conventional table that British and American books share: Celsius, Fahrenheit, gas mark.
#let _oven-table = (
  (110, 225, "¼"), (120, 250, "½"), (130, 250, "½"), (140, 275, "1"), (150, 300, "2"), (170, 325, "3"),
  (180, 350, "4"), (190, 375, "5"), (200, 400, "6"), (220, 425, "7"), (230, 450, "8"), (240, 475, "9"),
)

// A temperature inside the table takes the row nearest it in its own scale; of two rows as near,
// the one nearer its exact conversion, so 160 °C reads as 325 °F and Gas 3.
#let oven-row(value, celsius) = {
  let own = if celsius { 0 } else { 1 }
  let exact = if celsius { value * 9 / 5 + 32 } else { (value - 32) * 5 / 9 }
  if value < _oven-table.first().at(own) or value > _oven-table.last().at(own) { return none }
  _oven-table.sorted(key: row => (calc.abs(row.at(own) - value), calc.abs(row.at(1 - own) - exact))).first()
}

// The gas marks by Fahrenheit, from the same table.
#let _gas-marks = _oven-table.map(row => (row.at(1), row.at(2))).dedup()

#let gas-mark(fahrenheit) = {
  if fahrenheit < _gas-marks.first().first() - 12 or fahrenheit > _gas-marks.last().first() + 12 { return none }
  let nearest = _gas-marks.sorted(key: mark => calc.abs(mark.first() - fahrenheit)).first()
  "Gas" + nbsp + nearest.last()
}

#let degrees(value, scale) = decimal(value, 0) + thin + "°" + scale

// What prints beside the oven: the other scale or a gas mark from the table, or nothing.
// Outside the table, the exact conversion rounded as recipes do.
#let oven-aside(value, unit, also) = {
  if also == "neither" { return none }
  let celsius = unit == "celsius"
  let fahrenheit = if celsius { value * 9 / 5 + 32 } else { value }
  let row = oven-row(value, celsius)
  if also == "gas_mark" { return if row != none { "Gas" + nbsp + row.last() } else { gas-mark(fahrenheit) } }
  if row != none { return if celsius { degrees(row.at(1), "F") } else { degrees(row.at(0), "C") } }
  if celsius { degrees(calc.round(fahrenheit / 25) * 25, "F") } else { degrees(calc.round((value - 32) * 5 / 9 / 10) * 10, "C") }
}

// Type

// Greek capitals drop the tonos, so a label is uppercased without it.
#let _tonos = (
  "ά": "Α", "έ": "Ε", "ή": "Η", "ί": "Ι", "ό": "Ο", "ύ": "Υ", "ώ": "Ω", "ΐ": "Ϊ", "ΰ": "Ϋ",
  "Ά": "Α", "Έ": "Ε", "Ή": "Η", "Ί": "Ι", "Ό": "Ο", "Ύ": "Υ", "Ώ": "Ω",
)
#let label(body) = {
  show regex("[" + _tonos.keys().join() + "]"): it => _tonos.at(it.text)
  text(font: font.sans, size: s.label, weight: "semibold", tracking: tracking, fill: palette.muted, upper(body))
}

#let aside(body) = text(font: font.text, style: "italic", size: s.aside, fill: palette.muted, body)

#let numeral(n) = text(font: font.sans, size: s.numeral, weight: "semibold", fill: palette.accent, str(n))

#let amount-style(body) = text(font: font.sans, weight: "semibold", number-width: "tabular", body)

#let writing-line(width) = box(width: width, height: 0pt, line(length: 100%, stroke: ruling))

// Document

#let title = qm.str(d.title)
#let blank-title = title == ""

#set document(title: if blank-title { "Recipe card" } else { title })
#set text(font: font.text, size: s.body, fill: palette.ink, lang: "en", hyphenate: false)
#set block(spacing: 0pt)
#show heading.where(level: 1): set text(font: title-font, size: s.title, weight: "semibold", fill: palette.ink)
// The title keeps no spacing of its own: the head sets every gap around it.
#show heading.where(level: 1): set block(above: 0pt, below: 0pt)

// The small repeat of the title over a card's back and a page's second page.
#let running-title = {
  if not blank-title { text(font: font.text, weight: "semibold", qm.ink(d, "title")) + h(word-gap) }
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

#let fact(air, name, value) = box(stack(spacing: air.fact, label(name), text(font: font.sans, value)))

// A yield of 0 means none was meant, and prints nothing.
#let serves = lower(qm.str(d.makes_unit)).trim() in ("servings", "serving", "serves", "people", "person", "persons", "portions", "portion")
#let yield = if d.makes != none and d.makes > 0 {
  let unit = qm.str(d.makes_unit)
  let count = range-of(d.makes, d.makes_to, unit, "makes", "makes_to")
  if serves or unit == "" { count } else [#count#nbsp#qm.ink(d, "makes_unit")]
}

#let time(key) = if d.at(key) > 0 { duration(d.at(key)) }
#let typed-times = ("prep_minutes", "cook_minutes", "rest_minutes").filter(key => d.at(key) > 0)
#let total = if typed-times.len() > 1 { duration(typed-times.map(key => d.at(key)).sum()) }

// An oven of 0 means none was meant, as with the yield.
#let oven = if d.oven != none and d.oven > 0 {
  let scale = if d.temperature_unit == "celsius" { "C" } else { "F" }
  let beside = oven-aside(d.oven, d.temperature_unit, d.also_show)
  text(weight: "semibold", qm.region("oven", decimal(d.oven, 0)) + qm.region("temperature_unit", thin + "°" + scale))
  if beside != none { h(beside-gap) + qm.region("also_show", beside) }
}

// Each fact: its label, its value or none, the field a click opens, and whether a form rules it
// when empty. The yield's label claims its unit; its figures claim their own fields.
#let facts = (
  (name: qm.region("makes_unit", if serves [Serves] else [Makes]), value: yield, field: "makes", ruled: true),
  (name: [Prep], value: time("prep_minutes"), field: "prep_minutes", ruled: true),
  (name: [Cook], value: time("cook_minutes"), field: "cook_minutes", ruled: true),
  (name: [Rest], value: time("rest_minutes"), field: "rest_minutes", ruled: false),
  (name: [Total], value: total, field: "prep_minutes", ruled: false, total: true),
  (name: [Oven], value: oven, field: "oven", ruled: true),
)

// While a column is ruled for the hand, so are the facts left empty: one row in which a typed
// fact prints beside its label and an empty one gets a rule. A total waits until every time it
// would add is typed, since a hand fills the rest.
#let form = (d.ingredients.len() == 0 or d.steps.len() == 0) and facts.any(f => f.ruled and f.value == none)

#let facts-strip(air) = if form {
  let cells = facts.filter(f => if f.at("total", default: false) {
    f.value != none and facts.all(g => not (g.ruled and g.field.ends-with("_minutes") and g.value == none))
  } else { f.ruled or f.value != none })
  let cell(f) = if f.value == none {
    qm.region(f.field, [#label(f.name)#h(rule-gap)#box(width: 1fr, line(length: 100%, stroke: ruling))])
  } else {
    let shown = [#label(f.name)#h(rule-gap)#text(font: font.sans, f.value)]
    if f.field == "makes" { shown } else { qm.region(f.field, shown) }
  }
  grid(
    columns: cells.map(f => if f.value == none { 1fr } else { auto }),
    column-gutter: fact-gap,
    // Text ends at its baseline, so bottom alignment sets every label on one line.
    align: bottom,
    ..cells.map(cell),
  )
} else {
  let shown = facts.filter(f => f.value != none).map(f => {
    let one = fact(air, f.name, f.value)
    if f.field == "makes" { one } else { qm.region(f.field, one) }
  })
  // One row of facts is a grid, which Word keeps as a table; a strip too wide for one row wraps.
  if shown.len() > 0 {
    layout(size => {
      let row = grid(columns: shown.len(), column-gutter: fact-gap, ..shown)
      if measure(row).width <= size.width { row } else {
        par(leading: fact-leading, shown.join(box() + h(fact-gap, weak: true)))
      }
    })
  }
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

// An amount of 0 is never meant, and prints as a blank does.
#let amounts = d.ingredients.map(row => {
  let path = row.at("$path")
  let typed(x) = if x != none and x > 0 { x }
  range-of(typed(row.quantity), typed(row.quantity_to), row.unit, path + "quantity", path + "quantity_to")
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
    column-gutter: amount-gap,
    align(end, amount-style(amounts.at(i))),
    par(hanging-indent: item-indent, text(font: font.sans)[#words#if note != none [, #note]]),
  ))
}

// A heading after another group carries the hairline above it, so the two never part. Repeated
// at the head of a column the group continues into, it says CONTINUED, so it reads as the same part.
#let group-heading(air, i, ruled, continued) = block(
  sticky: true,
  width: 100%,
  inset: if ruled { (top: air.part * s.body) } else { 0pt },
  stroke: if ruled { (top: hairline) } else { none },
  {
    text(font: font.sans, weight: "semibold", fill: palette.accent, qm.ink(d.ingredients.at(groups.at(i).last()), "group"))
    // CONTINUED holds to the heading's last word, so a long heading wraps before it.
    if continued { hide(sym.wj) + box(h(word-gap) + label[continued]) }
  },
)

#let hairline-gap(air) = {
  v(air.part * s.body, weak: true)
  line(length: 100%, stroke: hairline)
  v(air.part * s.body, weak: true)
}

#let ingredient-list(air, first, last, width) = {
  set par(leading: air.rows-leading)
  for i in range(first, last) {
    let group = groups.at(i)
    let starts = group != none and (i == first or groups.at(i - 1) != group)
    if starts and i > first { v(air.part * s.body, weak: true) }
    if starts { group-heading(air, i, i > first, i > group.last()); v(heading-gap) } else if i > first { v(air.row * s.body) }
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
  body-indent: numeral-gap,
)

#let method(air, first, last) = if last > first {
  enum(spacing: air.step * s.body, start: first + 1, tight: false, ..range(first, last).map(i => enum.item(i + 1, qm.ink(d, "steps." + str(i)))))
}

#let body = d.at("$body", default: "")
// Typst's own footnotes land at the foot of the card, outside what the split below measures, so
// they print nothing and take no room; the note prints its own after its words.
#show footnote.entry: none
#set footnote.entry(separator: none, clearance: 0pt, gap: 0pt)

// The footnotes in a body, read from the body itself: a query for them would have to settle
// against the split that measures them.
#let notes-in(part) = {
  if type(part) == array { part.map(notes-in).flatten() }
  else if type(part) != content { () }
  else if part.func() == footnote { (part,) }
  else { notes-in(part.fields().values()) }
}

// The note keeps apart from the method and the ingredients: its lists count in plain figures, its
// headings are the size of its words, and its tables are ruled as the card is.
#let note = if qm.str(body).trim() != "" {
  let notes = notes-in(body)
  set par(spacing: note-gap)
  set block(spacing: note-gap)
  set enum(numbering: "1.", body-indent: 0.5em, spacing: auto)
  set heading(offset: 1)
  show heading: set text(size: s.body)
  show quote: set block(spacing: note-gap)
  set table(
    inset: (x, _) => (left: if x > 0 { gutter } else { 0pt }, right: 0pt, y: table-inset),
    stroke: (x: none, top: none, bottom: hairline),
  )
  show table: set text(number-width: "tabular")
  show table.cell.where(y: 0): set text(weight: "semibold")
  // A second mark for the same note holds only its label.
  show footnote: it => super(str(1 + notes.position(one => it.body in (one.body, one.at("label", default: none)))))
  set text(fill: palette.muted)
  body
  for (i, one) in notes.enumerate() { par[#super(str(i + 1)) #one.body] }
}

// The blank's ruled columns, one rule to a written line. As a grid's row borders, they stay
// in place in Word. A click on one opens its field.

#let ruled(name, height, field) = qm.region(field, {
  label(name)
  let count = calc.floor((height - measure(label(name)).height) / s.ruling)
  grid(columns: 100%, rows: s.ruling, stroke: (bottom: ruling), ..range(count).map(_ => []))
})

// The head: the title with its category in the corner, the source, the facts. A blank title is
// a labelled rule a full ruling below its label, room for the largest hand on the card.

#let head(air) = {
  let name = if blank-title {
    qm.region("title", stack(label[Recipe], box(height: s.ruling, width: 100%, align(bottom, line(length: 100%, stroke: ruling)))))
  } else { heading(level: 1, qm.ink(d, "title")) }
  if d.category == "" { name } else {
    grid(columns: (1fr, auto), column-gutter: corner-gap, align: (start + bottom, end + top), name, label(qm.ink(d, "category")))
  }
  if d.source != "" {
    v(air.source * s.title)
    aside[From #qm.ink(d, "source")]
  } else if blank-title {
    v(air.head * s.body)
    qm.region("source", aside[From the kitchen of] + h(rule-gap) + writing-line(kitchen-rule))
  }
  let strip = facts-strip(air)
  if strip != none {
    v(air.head * s.body)
    strip
  }
  v(air.part * s.body)
  line(length: 100%, stroke: hairline)
  v(air.part * s.body)
}

#let row-count = d.ingredients.len()
#let step-count = d.steps.len()

// The front fits whole ingredient rows into the left column, and whole steps, then the note, into
// the right. A column that does not fit whole gives up room for "Continued on the back" (on a
// page, "on page 2") at its foot. The rest goes on: a card's full width on its back, a page's two
// columns on page 2, both columns starting level under the running title.

// The front, and the back or none, set with one air.
#let compose(air) = {
  let part-gap = air.part * s.body
  let head = head(air)
  let hairline-gap = hairline-gap(air)
  let ingredient-list = ingredient-list.with(air)
  let method = method.with(air)
  let lines(body) = {
    set par(leading: air.leading, spacing: air.leading)
    body
  }
  let full = (width: page.width - 2 * margin, height: page.height - 2 * margin)
  let height(body, width) = measure(block(width: width, lines(body))).height
  let room = full.height - height(head, full.width)
  let where = if is-page [on page 2] else [on the back]
  let marker = aside[Continued #where]
  let foot = measure(marker).height + part-gap
  let left = (full.width - gutter) * ingredients-share
  let right = full.width - gutter - left
  let width = amount-width()

  // A page labels its columns; a card leaves them to speak for themselves, unless one is ruled
  // under its label, so the typed one beside it is labelled too and the two start level.
  let labelled = is-page or row-count == 0 or step-count == 0
  let titled(name, body) = if labelled { label(name); v(label-gap); body } else { body }
  let space = room - word-slack - if labelled { measure(label[Ingredients]).height + label-gap } else { 0pt }
  // What a column that ends on the front may fill.
  let whole = space - air.slack * s.body
  let short = space - foot - continued-slack

  // Ingredients: a group heading never stays with fewer than two of its rows, and a part never
  // leaves a single row to start the continuation alone.
  let rows = row-count
  if height(ingredient-list(0, rows, width), left) > whole {
    while rows > 0 and height(ingredient-list(0, rows, width), left) > short { rows -= 1 }
    let group = groups.at(rows, default: none)
    if group != none and rows - group.last() < 2 { rows = group.last() }
    let part = groups.at(rows)
    let start = if part == none { 0 } else { part.last() }
    let end = range(rows, row-count).find(k => groups.at(k) != part)
    if (if end == none { row-count } else { end }) - rows == 1 and rows - start >= 3 { rows -= 1 }
  }

  // The method. A note with no method sits under the ruled method, given its room before the rules.
  let steps = step-count
  let noted = note != none
  if step-count == 0 {
    if noted and room - height(note, right) - part-gap - measure(label[Method]).height < 2 * s.ruling { noted = false }
  } else if height({ method(0, steps); if noted { hairline-gap; note } }, right) > whole {
    noted = false
    while steps > 0 and height(method(0, steps), right) > short { steps -= 1 }
    // A cook turns the card for two steps, not for one.
    if step-count - steps == 1 and steps >= 3 { steps -= 1 }
  }
  let left-rest = rows < row-count
  let right-rest = steps < step-count or (note != none and not noted)
  // Each column that continues says so at its foot, unless it already says "on the back". When
  // both do, the two markers share a row under the columns, so they sit level.
  let left-marked = left-rest and rows > 0
  let right-marked = right-rest and (steps > 0 or step-count == 0)
  let shared = left-marked and right-marked
  let continues = if not shared {
    v(part-gap)
    align(end, marker)
  }

  let ingredients-column = if row-count == 0 { ruled([Ingredients], room, "ingredients") } else {
    titled([Ingredients], if rows == 0 { aside[Ingredients #where] } else {
      ingredient-list(0, rows, width)
      if left-marked { continues }
    })
  }
  let method-column = if step-count == 0 {
    if noted {
      ruled([Method], room - height(note, right) - part-gap, "steps")
      v(part-gap)
      note
    } else if note != none {
      ruled([Method], room - foot, "steps")
      continues
    } else { ruled([Method], room, "steps") }
  } else {
    titled([Method], if steps == 0 { aside[Method #where] } else {
      method(0, steps)
      if noted { hairline-gap; note }
      if right-marked { continues }
    })
  }

  let markers = if shared { (align(end, marker),) * 2 } else { () }
  let front = lines({
    head
    grid(columns: (left, right), column-gutter: gutter, row-gutter: part-gap, ingredients-column, method-column, ..markers)
  })

  if not (left-rest or right-rest) { return (front: front, back: none) }
  let rest-of-note = if note != none and not noted {
    if steps < step-count { hairline-gap }
    note
  }

  if is-page {
    let back = grid(
      columns: (left, right),
      column-gutter: gutter,
      if left-rest { label[Ingredients, continued]; v(label-gap); ingredient-list(rows, row-count, width) },
      if right-rest { label[Method, continued]; v(label-gap); method(steps, step-count); rest-of-note },
    )
    return (front: front, back: lines(back))
  }

  let back = {
    running-title
    hairline-gap
    if left-rest {
      let half = (full.width - gutter) / 2
      let mid-group(k) = groups.at(k) != none and groups.at(k) == groups.at(k - 1)
      let sides(k) = (height(ingredient-list(rows, k, width), half), height(ingredient-list(k, row-count, width), half))
      // A split inside a group leaves at least two of its rows on each side.
      let group-end(k) = range(k, row-count).find(j => groups.at(j) != groups.at(k))
      let splits = range(rows + 1, row-count).filter(k => not mid-group(k) or (
        k - calc.max(rows, groups.at(k).last()) >= 2 and (if group-end(k) == none { row-count } else { group-end(k) }) - k >= 2
      ))
      // A split between groups is preferred, unless its shorter column is under a third of the
      // longer: then the balanced split wins.
      let between = splits.filter(k => not mid-group(k)).sorted(key: k => calc.max(..sides(k)))
      let lopsided = between.len() == 0 or {
        let (a, b) = sides(between.first())
        calc.min(a, b) < calc.max(a, b) / 3
      }
      let cost(k) = calc.max(..sides(k)) + if mid-group(k) and not lopsided { mid-group-penalty } else { 0pt }
      let split = if row-count - rows < 4 or splits.len() == 0 { row-count } else { splits.sorted(key: cost).first() }
      label[Ingredients, continued]
      v(label-gap)
      grid(
        columns: (half, half),
        column-gutter: gutter,
        ingredient-list(rows, split, width), ingredient-list(split, row-count, width),
      )
      if right-rest { hairline-gap }
    }
    // The method and note keep a measure of about 70 characters, so a cook finds their step. The
    // hairlines between the back's parts all run the card's full width.
    let back-measure = calc.min(full.width, 34 * s.body)
    block(width: back-measure, method(steps, step-count))
    if note != none and not noted {
      if steps < step-count { hairline-gap }
      block(width: back-measure, note)
    }
  }
  (front: front, back: lines(back))
}

#let recipe = context {
  let full = (width: page.width - 2 * margin, height: page.height - 2 * margin)
  let holds(back) = measure(block(width: full.width, back)).height <= full.height
  let composed = compose(airs.first())
  if composed.back != none {
    let closer = airs.slice(1).map(compose)
    composed = closer.find(c => c.back == none)
    if composed == none { composed = closer.find(c => holds(c.back)) }
    if composed == none { composed = closer.last() }
  }
  composed.front
  if composed.back != none {
    pagebreak()
    composed.back
  }
}

#recipe

#context if here().page() > 2 {
  if is-page {
    qm.warn("steps", "This recipe runs past two pages. Shorten the method or the note.")
  } else {
    qm.warn("steps", "This recipe runs past the back of the card. Shorten the method or the note, or choose a larger card or the page format.")
  }
}
