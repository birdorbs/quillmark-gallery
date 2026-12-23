// The billing kit: one design for a business's paperwork, from quote to receipt.
// A plate sets the page with `sheet`, then builds it from the parts below, top to bottom:
// `band` holding `masthead` and `facts`, `items-table`, `totals`, `stamp`, `foot`.

#import "@local/quillmark-helper:0.2.0" as qm

// Palette

#let ink = rgb("#1c2522")
#let accent = rgb("#2c5845")
#let cream = rgb("#f3efe6")
#let muted = rgb("#5c6460")
#let hairline = rgb("#d6cfc1")

// Typefaces and the type scale

#let serif = "Instrument Serif"
#let sans = "Figtree"

#let size = (label: 7pt, small: 8.5pt, body: 9.5pt, total: 15pt, name: 21pt, figure: 26pt, word: 44pt)

// Measures. Space between parts is a multiple of `unit`.

#let unit = 6pt
#let rule = (strong: 0.8pt + ink, light: 0.5pt + hairline)
#let papers = (us_letter: "us-letter", a4: "a4")
#let margins = (left: 0.8in, right: 0.8in, top: 0.7in, bottom: 0.95in)

// Money and quantities

// Each currency's symbol and the decimal places of its minor unit. A symbol several currencies
// share is printed bare; the page names the code once, beside the amount due.
#let currencies = (
  USD: (symbol: "$", decimals: 2),
  EUR: (symbol: "€", decimals: 2),
  GBP: (symbol: "£", decimals: 2),
  CAD: (symbol: "$", decimals: 2),
  AUD: (symbol: "$", decimals: 2),
  NZD: (symbol: "$", decimals: 2),
  CHF: (symbol: "CHF", decimals: 2),
  JPY: (symbol: "¥", decimals: 0),
  CNY: (symbol: "¥", decimals: 2),
  INR: (symbol: "INR", decimals: 2),
  SGD: (symbol: "$", decimals: 2),
  HKD: (symbol: "$", decimals: 2),
  MXN: (symbol: "$", decimals: 2),
  BRL: (symbol: "R$", decimals: 2),
  SEK: (symbol: "kr", decimals: 2),
  NOK: (symbol: "kr", decimals: 2),
  DKK: (symbol: "kr", decimals: 2),
  PLN: (symbol: "zł", decimals: 2),
  ZAR: (symbol: "R", decimals: 2),
)

// How a number is written: `en` 1,234.50, `continental` 1.234,50, `swiss` 1’234.50.
// `trailing` puts the currency after the number, as in 1.234,50 €.
#let styles = (
  en: (group: ",", decimal: ".", trailing: false),
  continental: (group: ".", decimal: ",", trailing: true),
  swiss: (group: "’", decimal: ".", trailing: false),
)

#let minus = "−"
#let nbsp = "\u{00A0}"

#let decimals-of(currency) = currencies.at(currency, default: (decimals: 2)).decimals

// A float one millionth of a unit short of a half rounds as the half it stands for.
#let round-half-up(x) = int(calc.round(calc.abs(x) + 1e-6))

/// An amount rounded to the currency's minor unit, for sums that must add up as printed.
#let round-money(x, currency: "USD") = {
  let scale = calc.pow(10, decimals-of(currency))
  let rounded = round-half-up(x * scale) / scale
  if x < 0 { -rounded } else { rounded }
}

// The digits of a non-negative number at a fixed count of decimal places, grouped in threes.
#let digits(x, places, style) = {
  let marks = styles.at(style)
  let scale = calc.pow(10, places)
  let minor = round-half-up(x * scale)
  let whole = str(calc.quo(minor, scale))
  let groups = ()
  while whole.len() > 3 {
    groups.insert(0, whole.slice(whole.len() - 3))
    whole = whole.slice(0, whole.len() - 3)
  }
  groups.insert(0, whole)
  let fraction = str(calc.rem(minor, scale))
  groups.join(marks.group) + if places > 0 { marks.decimal + "0" * (places - fraction.len()) + fraction }
}

// The fewest decimal places, from `least` to `most`, that write x as it rounds at `most`.
#let places-of(x, least, most) = {
  let minor = round-half-up(x * calc.pow(10, most))
  let places = most
  while places > least and calc.rem(minor, 10) == 0 {
    minor = calc.quo(minor, 10)
    places -= 1
  }
  places
}

/// An amount as a string: `$1,234.50`, `1.234,50 €`, `CHF 1’234.50`, `¥1,235`, `−$80.00`.
/// A symbol of two letters or more stands apart from the number: `CHF −80.00`, `kr 80.00`.
/// `exact: true` keeps up to four decimal places where the amount has them, for a unit rate.
/// `symbol: false` prints the number alone.
#let money(x, currency: "USD", style: "en", exact: false, symbol: true) = {
  let entry = currencies.at(currency, default: (symbol: currency, decimals: 2))
  let places = if exact { places-of(x, entry.decimals, 4) } else { entry.decimals }
  let number = digits(x, places, style)
  let sign = if x < 0 and number.find(regex("[1-9]")) != none { minus }
  if not symbol or entry.symbol == "" {
    sign + number
  } else if styles.at(style).trailing {
    sign + number + nbsp + entry.symbol
  } else if entry.symbol.find(regex("^\p{L}{2,}$")) != none {
    entry.symbol + nbsp + sign + number
  } else {
    sign + entry.symbol + number
  }
}

/// A quantity as a string: whole where it is whole, else up to three decimal places.
#let quantity(x, style: "en") = {
  (if x < 0 { minus }) + digits(x, places-of(x, 0, 3), style)
}

/// A percentage as a string: `8.875%`, or `19 %` in the continental style.
#let percent(x, style: "en") = {
  quantity(x, style: style) + if styles.at(style).trailing { nbsp } + "%"
}

/// Each row's amount: its quantity times its rate, rounded to the currency's minor unit.
#let line-amounts(rows, currency: "USD") = rows.map(row => round-money(row.quantity * row.rate, currency: currency))

// Text

/// A tracked small-cap label, the kit's recurring device.
#let label(body) = text(
  size: size.label,
  weight: "semibold",
  tracking: 0.12em,
  fill: muted,
  number-width: "proportional",
  upper(body),
)

/// A label over its value, the cell `facts` and `foot` are made of.
#let fact(name, body) = {
  block(above: 0pt, below: unit, label(name))
  block(above: 0pt, below: 0pt, body)
}

// A `lines` field typed with a closing newline ends in a break, which would open a gap
// before whatever follows it.
#let trimmed(body) = {
  if type(body) != content or not body.has("children") { return body }
  let children = body.children
  while children.len() > 0 and children.last().func() in (linebreak, parbreak, [ ].func()) {
    let _ = children.pop()
  }
  children.join()
}

/// The body at its own size where its cell is wide enough, else scaled down to the cell's width.
#let fit(body) = layout(cell => {
  let natural = measure(body)
  if natural.width <= cell.width { body } else {
    scale(cell.width / natural.width * 100%, origin: top + left, reflow: true, body)
  }
})

/// The parts that exist, one to a line. `none` where none does.
#let lines(..parts) = parts.pos().map(trimmed).filter(part => part != none).join(linebreak())

/// The first letters of the first two words of a name, for the monogram.
#let initials(name) = {
  if name == none { return "" }
  let letters = name.split(regex("\s+")).filter(word => word.find(regex("^[\p{L}\p{N}]")) != none).map(word => upper(word.clusters().first()))
  letters.slice(0, calc.min(2, letters.len())).join(default: "")
}

// Page

/// Sets the page, the text and the document's title. Use it as `#show: kit.sheet.with(..)`.
/// `sender` and `running-title` print in the footer of every page, and in a header from the
/// second page on. `margin` overrides any side of `margins`.
#let sheet(
  paper: "us_letter",
  title: none,
  author: none,
  lang: "en",
  sender: none,
  running-title: none,
  margin: (:),
  body,
) = {
  set document(title: title, author: if author == none or author == "" { () } else { author })
  set page(
    paper: papers.at(paper, default: papers.us_letter),
    margin: margins + margin,
    header-ascent: 3 * unit,
    footer-descent: 4 * unit,
    header: context if here().page() > 1 {
      set text(size: size.small, fill: muted)
      grid(
        columns: (1fr, auto),
        align: (left + bottom, right + bottom),
        text(font: serif, size: 13pt, fill: ink, sender),
        running-title,
      )
      v(-unit / 2)
      line(length: 100%, stroke: rule.light)
    },
    footer: context {
      set text(size: 7.5pt, fill: muted)
      let pages = counter(page).final().first()
      line(length: 100%, stroke: rule.light)
      v(-2pt)
      grid(
        columns: (1fr, auto, 1fr),
        align: (left, center, right),
        sender,
        if pages > 1 [Page #counter(page).display("1 of 1", both: true)],
        running-title,
      )
    },
  )
  set text(font: sans, size: size.body, fill: ink, lang: lang, number-type: "lining")
  set par(leading: 0.6em, spacing: 0.9em)
  set strong(delta: 200)
  show heading.where(level: 1): set text(
    font: serif,
    style: "italic",
    weight: "regular",
    size: size.word,
    fill: accent,
    top-edge: "cap-height",
    bottom-edge: "baseline",
  )
  show heading.where(level: 1): set block(above: 0pt, below: 0pt)
  body
}

/// The cream field that opens the first page, bleeding to the top and side edges.
#let band(body) = context block(
  width: 100%,
  fill: cream,
  outset: (left: page.margin.left, right: page.margin.right, top: page.margin.top),
  inset: (bottom: 4 * unit),
  below: 5 * unit,
  body,
)

/// The head of the first page: a mark and the sender on the left, the document's word and
/// number on the right. `mark` is a logo to print in place of the monogram drawn from `initials`.
#let masthead(word, number: none, name: none, initials: "", mark: none, details: none) = {
  let monogram = box(
    width: 5 * unit,
    height: 5 * unit,
    radius: 50%,
    fill: accent,
    align(center + horizon, text(font: serif, size: 15pt, fill: cream, baseline: -0.5pt, initials)),
  )
  let badge = if mark != none { mark } else if initials != "" { monogram }
  let title = heading(level: 1, word)
  let number = text(size: 9pt, weight: "medium", tracking: 0.04em, number)
  let name = text(font: serif, size: size.name, name)
  context grid(
    columns: (auto, 1fr, calc.max(measure(title).width, measure(number).width) + 2 * unit),
    column-gutter: (if badge != none { 2 * unit } else { 0pt }, 2 * unit),
    align: (left + top, left + top, right + top),
    badge,
    {
      set par(leading: 0.5em)
      layout(cell => if measure(name, width: cell.width).height > 5 * unit {
        block(below: 1.5 * unit, name)
      } else {
        block(below: 1.5 * unit, height: 5 * unit, align(horizon, name))
      })
      text(size: size.small, fill: muted, details)
    },
    {
      block(height: 5 * unit, below: 2.5 * unit, align(bottom, title))
      number
    },
  )
}

/// A row of labelled facts. With `columns`, a `none` cell leaves its column empty;
/// without, the cells that exist share the width.
#let facts(..cells, columns: auto) = {
  let cells = if columns == auto { cells.pos().filter(cell => cell != none) } else { cells.pos() }
  if cells.len() == 0 { return }
  block(above: 4 * unit, below: 0pt, grid(
    columns: if columns == auto { (1fr,) * cells.len() } else { columns },
    column-gutter: 3 * unit,
    ..cells,
  ))
}

// Line items

/// One column of `items-table`: its heading, and the function that prints a cell from
/// `(row, index)`. `width` is a fraction of the space left, or a length the column starts at
/// and grows from when a cell is wider.
#let column(heading, cell, width: auto, align: left) = (heading: heading, cell: cell, width: width, align: align)

/// The description column: the row's `description`, with its `detail` beneath in small type.
#let description-column(heading: "Description", width: 1fr) = column(heading, width: width, (row, i) => {
  text(weight: "medium", qm.ink(row, "description"))
  if row.at("detail", default: "") != "" {
    linebreak()
    text(size: size.small, fill: muted, qm.ink(row, "detail"))
  }
})

/// A column printing the number at `key` as a quantity.
#let quantity-column(heading: "Qty", key: "quantity", style: "en", width: 0.7in) = column(
  heading,
  width: width,
  align: right,
  (row, i) => qm.region(row.at("$path") + key, quantity(row.at(key), style: style)),
)

/// A column printing the amount at `key` through `format`, a `money.with(..)`.
#let money-column(heading, key, format, width: 1in) = column(
  heading,
  width: width,
  align: right,
  (row, i) => qm.region(row.at("$path") + key, format(row.at(key), exact: true)),
)

/// A column printing a computed amount, `amounts.at(index)`, through `format`.
/// A click on it opens the row's field `claim`.
#let amount-column(amounts, format, heading: "Amount", claim: "rate", width: 1.1in) = column(
  heading,
  width: width,
  align: right,
  (row, i) => qm.region(row.at("$path") + claim, format(amounts.at(i))),
)

/// The foot of the last page: labelled cells under a short accent rule. `none` cells are left
/// out, and with no cell there is no foot.
#let foot(..cells, columns: auto) = {
  let cells = cells.pos().filter(cell => cell != none)
  if cells.len() == 0 { return }
  line(length: 22pt, stroke: 1.6pt + accent)
  set text(size: 9pt)
  block(above: 2 * unit, below: 0pt, grid(
    columns: if columns == auto { (1fr,) * cells.len() } else { columns },
    column-gutter: 3 * unit,
    ..cells,
  ))
}

/// The line-items table. It repeats its headings on each page it runs to, never splits a row,
/// and keeps `after` (the totals) on one page with the last row. `foot` is pinned to the bottom
/// of that page.
#let items-table(rows, ..columns, after: none, foot: none) = {
  let columns = columns.pos()
  let last = rows.len() - 1
  let headings = table.header(..columns.map(column => label(column.heading)))
  let cells(i) = columns.enumerate().map(((x, column)) => block(breakable: false, {
    (column.cell)(rows.at(i), i)
    if i == last - 1 and x == 0 [#metadata(none) <billing-kit-lead>]
  }))
  let tabular = text.with(number-width: "tabular")
  let widths() = columns.map(column => if type(column.width) != length { column.width } else {
    let cells = range(rows.len()).map(i => measure(tabular((column.cell)(rows.at(i), i))).width)
    calc.max(column.width, ..cells.map(width => width + 3 * unit))
  })
  let sheet(headed: true, ..children) = context tabular(table(
    columns: widths(),
    align: (x, _) => columns.at(x).align,
    stroke: (_, y) => (bottom: if headed and y == 0 { rule.strong } else { rule.light }),
    inset: (x: 0pt, y: 1.5 * unit),
    ..children,
  ))

  if last > 0 {
    block(above: 0pt, below: 0pt, sheet(headings, ..range(last).map(cells).flatten()))
  }
  layout(region => {
    let reserve = if foot == none { 0pt } else { measure(foot, width: region.width).height + 4 * unit }
    let closing = {
      if last == 0 {
        sheet(headings, ..cells(last))
      } else if last > 0 {
        context {
          let lead = query(selector(<billing-kit-lead>).before(here())).last()
          if lead.location().page() == here().page() {
            sheet(headed: false, ..cells(last))
          } else {
            sheet(headings, ..cells(last))
          }
        }
      }
      if after != none { block(width: 100%, above: 3 * unit, below: 0pt, after) }
      v(reserve)
    }
    let whole = measure(closing, width: region.width).height < region.height
    block(width: 100%, above: 0pt, below: 0pt, breakable: not whole, closing)
    if foot != none {
      v(-reserve, weak: false)
      v(1fr)
      block(breakable: false, foot)
    }
  })
}

// Totals

/// One line of `totals`. `kind` is `plain`, `credit` (in the accent, for a payment or a
/// discount), `total` (the sum, in the serif under a strong rule) or `due` (what is owed,
/// under a hairline).
#let total-row(name, value, kind: "plain") = (name: name, value: value, kind: kind)

/// The totals block: `total-row`s, top to bottom. A `none` row is left out.
#let totals(..rows, width: 2.8in) = {
  set text(number-width: "tabular")
  let cells = rows.pos().filter(row => row != none).map(row => {
    if row.kind == "total" {
      (
        grid.cell(colspan: 2, inset: (top: unit / 2), line(length: 100%, stroke: rule.strong)),
        text(font: serif, size: size.total, row.name),
        text(font: serif, size: size.total, row.value),
      )
    } else if row.kind == "due" {
      (
        grid.cell(colspan: 2, line(length: 100%, stroke: rule.light)),
        text(weight: "semibold", row.name),
        text(weight: "semibold", fill: accent, row.value),
      )
    } else if row.kind == "credit" {
      (text(fill: accent, row.name), text(fill: accent, row.value))
    } else {
      (text(fill: muted, row.name), row.value)
    }
  })
  block(width: width, grid(
    columns: (1fr, auto),
    align: (left + bottom, right + bottom),
    row-gutter: 1.5 * unit,
    ..cells.flatten(),
  ))
}

/// A rubber stamp, tilted: a word in tracked capitals over an optional line of detail.
#let stamp(word, detail: none, tone: accent) = rotate(-7deg, box(
  stroke: 1.6pt + tone,
  radius: 4pt,
  inset: (x: 10pt, y: 6pt),
  align(center, stack(
    spacing: 5pt,
    text(size: 17pt, weight: "bold", tracking: 0.22em, fill: tone, upper(word) + h(-0.22em)),
    ..if detail != none {
      (text(size: 6.5pt, weight: "semibold", tracking: 0.14em, fill: tone, upper(detail) + h(-0.14em)),)
    },
  )),
))
