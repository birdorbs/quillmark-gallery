// The billing kit: one design for a business's paperwork, from quote to receipt.
// A plate sets the page with `sheet`, then builds it from the parts below, top to bottom:
// `band` holding `masthead` and `facts`, then `items-table` with its `closing` and `foot`.
// A name that opens with an underscore is the kit's own, and no plate calls it.

#import "@local/quillmark-helper:0.2.0" as qm

// Palette

#let palette = (
  text: rgb("#1c2522"),
  accent: rgb("#2c5845"),
  cream: rgb("#f3efe6"),
  muted: rgb("#5c6460"),
  hairline: rgb("#d6cfc1"),
)

// Typefaces and the type scale

#let serif = "Instrument Serif"
#let sans = "Figtree"

#let size = (label: 7pt, small: 8.5pt, body: 9.5pt, lead: 15pt, name: 21pt, figure: 26pt, word: 34pt)

// Measures. Space between parts is a multiple of `unit`.

#let unit = 6pt
#let gutter = 2 * unit
#let rule = (strong: 0.8pt + palette.text, light: 0.5pt + palette.hairline, accent: 1.6pt + palette.accent)
#let papers = (us_letter: "us-letter", a4: "a4")
#let margins = (left: 0.8in, right: 0.8in, top: 0.55in, bottom: 0.75in)

// The page's grid. `aside` is the width of the three number columns of a line-items table;
// the totals, the second cell of the foot and the facts of the band all start on its left edge.
#let widths = (date: 0.9in, quantity: 0.7in, rate: 1.1in, amount: 1.3in, fact: 1.2in)
#let aside = widths.quantity + widths.rate + widths.amount
#let tracks = (party: 1fr, fact: widths.fact - gutter, figure: aside - widths.fact)

/// The address window of DIN 5008 form B: 85 by 45 mm, 20 mm from the paper's left edge and
/// 45 mm from its top, the address `inset` 5 mm inside it under a `lead` of 17.7 mm kept for
/// the return line.
#let din-window = (top: 45mm, left: 20mm, width: 85mm, height: 45mm, inset: 5mm, lead: 17.7mm)

#let _aside = state("billing-kit-aside", aside)

// Dates

/// Patterns for `qm.ink(d, "issued", kit.dates.short)` and `datetime.display`. Typst writes
/// month names in English only, so a page in another language takes `numeric` or `iso`.
#let dates = (
  long: "[month repr:long] [day padding:none], [year]",
  short: "[month repr:short] [day padding:none], [year]",
  ledger: "[month repr:short] [day padding:none]",
  numeric: "[day].[month].[year]",
  iso: "[year]-[month]-[day]",
)

// Payment terms

/// The days each id of the shared `terms` enum gives the client to pay.
#let terms = (
  due_on_receipt: 0,
  net_7: 7,
  net_10: 10,
  net_14: 14,
  net_15: 15,
  net_30: 30,
  net_45: 45,
  net_60: 60,
  net_90: 90,
)

/// The days of a term: an id of `terms`, a count of days, or the value of a `terms` field
/// whose `other` variant carries `days`. `none` where there is no answer.
#let terms-days(term) = {
  if type(term) == int { return term }
  if type(term) == dictionary {
    return if term.value == "other" { term.at("days", default: none) } else { terms-days(term.value) }
  }
  if type(term) == str { terms.at(term, default: none) }
}

/// A term in words: `Net 30`, `Due on receipt`. `receipt` and `net` replace the wording.
#let terms-words(term, receipt: "Due on receipt", net: days => "Net " + str(days)) = {
  let days = terms-days(term)
  if days == none { none } else if days == 0 { receipt } else { net(days) }
}

/// The day payment is due: `issued` plus the term's days. `none` while either is blank.
#let due-date(issued, term) = {
  let days = terms-days(term)
  if issued != none and days != none { issued + duration(days: days) }
}

// Money and quantities

/// Each currency's symbol and the decimal places of its minor unit. A symbol several
/// currencies share is printed bare; the page names the code once, beside its headline figure.
/// `leading` is what stands before the number where the symbol itself is only ever written after.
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
  SEK: (symbol: "kr", leading: "SEK", decimals: 2),
  NOK: (symbol: "kr", leading: "NOK", decimals: 2),
  DKK: (symbol: "kr", leading: "DKK", decimals: 2),
  PLN: (symbol: "zł", leading: "PLN", decimals: 2),
  ZAR: (symbol: "R", decimals: 2),
)

/// How a number is written: `en` 1,234.50, `continental` 1.234,50, `swiss` 1’234.50,
/// `plain` 1 234.50 (the amount of a Swiss payment part). `trailing` puts the currency after
/// the number, as in 1.234,50 €. Wherever a style is named, a dictionary of these three keys
/// serves as well.
#let styles = (
  en: (group: ",", decimal: ".", trailing: false),
  continental: (group: ".", decimal: ",", trailing: true),
  swiss: (group: "’", decimal: ".", trailing: false),
  plain: (group: "\u{00A0}", decimal: ".", trailing: false),
)

#let _minus = "−"
#let _nbsp = "\u{00A0}"

// Above this a float no longer holds every whole number, and `int` soon refuses it.
#let _exact-limit = 9e15

#let _marks(style) = if type(style) == dictionary { styles.en + style } else { styles.at(style) }

#let _decimals-of(currency) = currencies.at(currency, default: (decimals: 2)).decimals

// A float one millionth of a unit short of a half rounds as the half it stands for.
#let _round-half-up(x) = int(calc.round(calc.abs(x) + 1e-6))

/// An amount rounded to the currency's minor unit, half away from zero, for sums that must
/// add up as printed.
#let round-money(x, currency: "USD") = {
  let scale = calc.pow(10, _decimals-of(currency))
  if calc.abs(x) * scale >= _exact-limit { return x }
  let rounded = _round-half-up(x * scale) / scale
  if x < 0 { -rounded } else { rounded }
}

// The digits of |x| at a fixed count of decimal places, grouped in threes.
#let _digits(x, places, style) = {
  let marks = _marks(style)
  let scale = calc.pow(10, places)
  let exact = calc.abs(x) * scale < _exact-limit
  let minor = if exact { _round-half-up(x * scale) } else { 0 }
  let whole = if exact { str(calc.quo(minor, scale)) } else { str(calc.round(calc.abs(x))).split(".").first() }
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
#let _places-of(x, least, most) = {
  let places = most
  while places > least and calc.abs(x) * calc.pow(10, places) >= _exact-limit { places -= 1 }
  if calc.abs(x) * calc.pow(10, places) >= _exact-limit { return places }
  let minor = _round-half-up(x * calc.pow(10, places))
  while places > least and calc.rem(minor, 10) == 0 {
    minor = calc.quo(minor, 10)
    places -= 1
  }
  places
}

#let _sign(x, number) = if x < 0 and number.find(regex("[1-9]")) != none { _minus }

/// An amount as a string: `$1,234.50`, `1.234,50 €`, `CHF 1’234.50`, `¥1,235`, `−$80.00`.
/// A symbol of two letters or more stands apart from the number: `CHF −80.00`, `SEK 80.00`.
/// `exact: true` keeps up to six decimal places where the amount has them, for a unit rate.
/// `symbol: false` prints the number alone.
#let money(x, currency: "USD", style: "en", exact: false, symbol: true) = {
  let entry = currencies.at(currency, default: (symbol: currency, decimals: 2))
  let marks = _marks(style)
  let places = if exact { _places-of(x, entry.decimals, 6) } else { entry.decimals }
  let number = _digits(x, places, style)
  let sign = _sign(x, number)
  let mark = if marks.trailing { entry.symbol } else { entry.at("leading", default: entry.symbol) }
  if not symbol or mark == "" {
    sign + number
  } else if marks.trailing {
    sign + number + _nbsp + mark
  } else if mark.find(regex("^\p{L}{2,}$")) != none {
    mark + _nbsp + sign + number
  } else {
    sign + mark + number
  }
}

/// A quantity as a string: whole where it is whole, else up to six decimal places.
#let quantity(x, style: "en") = {
  let number = _digits(x, _places-of(x, 0, 6), style)
  _sign(x, number) + number
}

/// A percentage as a string: `8.875%`, or `19 %` in a trailing style.
#let percent(x, style: "en") = {
  quantity(x, style: style) + if _marks(style).trailing { _nbsp } + "%"
}

/// Each row's amount: the number at `quantity` times the number at `rate`, rounded to the
/// currency's minor unit.
#let line-amounts(rows, currency: "USD", quantity: "quantity", rate: "rate") = rows.map(row => round-money(
  row.at(quantity) * row.at(rate),
  currency: currency,
))

/// What a document's amounts come to, each figure rounded as it is printed:
/// `subtotal`, `discount` (of the subtotal), `tax` (on the subtotal less the discount),
/// `total`, `paid`, `settlement` (the final payment, where `settled` says the rest was paid),
/// `balance` (below zero where more was paid than charged), and the two rates as given.
#let sums(amounts, currency: "USD", discount-rate: 0, tax-rate: 0, paid: 0, settled: false) = {
  let round = round-money.with(currency: currency)
  let subtotal = round(amounts.sum(default: 0))
  let discount = round(subtotal * discount-rate / 100)
  let tax = round((subtotal - discount) * tax-rate / 100)
  let total = round(subtotal - discount + tax)
  let paid = round(paid)
  let settlement = if settled { calc.max(0, round(total - paid)) } else { 0 }
  (
    subtotal: subtotal,
    discount-rate: discount-rate,
    discount: discount,
    tax-rate: tax-rate,
    tax: tax,
    total: total,
    paid: paid,
    settlement: settlement,
    balance: round(total - paid - settlement),
  )
}

// Text

// Whether content prints nothing: a blank field, or only the breaks around one.
#let _blank(body) = {
  if body == none or body == "" or body == [] { return true }
  if type(body) != content { return false }
  if body.func() in (linebreak, parbreak, [ ].func()) { return true }
  if body.has("children") { return body.children.all(_blank) }
  if body.has("child") { return _blank(body.child) }
  if body.func() == text { return body.text == "" }
  false
}

// A `lines` field typed with a closing newline ends in a break, which would open a gap
// before whatever follows it.
#let _trimmed(body) = {
  if type(body) != content or not body.has("children") { return body }
  let children = body.children
  while children.len() > 0 and children.last().func() in (linebreak, parbreak, [ ].func()) {
    let _ = children.pop()
  }
  children.join()
}

/// A tracked small-cap label, the kit's recurring device.
#let caps(body) = text(
  size: size.label,
  weight: "semibold",
  tracking: 0.12em,
  fill: palette.muted,
  number-width: "proportional",
  upper(body),
)

/// A label over its value, the cell `facts` and `foot` are made of. It is `none` where the
/// value is blank, so a label never prints over nothing.
#let fact(name, body) = if not _blank(body) {
  block(above: 0pt, below: unit, caps(name))
  block(above: 0pt, below: 0pt, body)
}

/// Facts one under another in a single cell of `facts`. The blank ones are left out.
#let stacked(..cells) = {
  let cells = cells.pos().filter(cell => not _blank(cell))
  if cells.len() > 0 { stack(spacing: 2 * unit, ..cells) }
}

/// The body at its own size where its cell is wide enough, else scaled down to the cell's width.
#let fit(body) = layout(cell => {
  let natural = measure(body)
  if natural.width <= cell.width { body } else {
    scale(cell.width / natural.width * 100%, origin: top + left, reflow: true, body)
  }
})

/// The parts that exist, one to a line. `none` where none does.
#let lines(..parts) = parts.pos().map(_trimmed).filter(part => not _blank(part)).join(linebreak())

#let _region(field, body) = if field == none { body } else { qm.region(field, body) }

/// A row's field `key` claimed for `body`, so a click on a computed cell opens that field.
#let claim(row, key, body) = qm.region(row.at("$path") + key, body)

/// A person or organisation from the shared party record: `name` in semibold, then the
/// fields at `keys` that the record has and that are filled, the address in the muted tone.
#let party(record, keys: ("attention", "address", "tax_id")) = {
  set par(leading: 0.55em)
  lines(
    if record.at("name", default: "") != "" { text(weight: "semibold", qm.ink(record, "name")) },
    ..keys
      .filter(key => record.at(key, default: "") != "")
      .map(key => if key == "address" { text(fill: palette.muted, qm.ink(record, key)) } else { qm.ink(record, key) }),
  )
}

/// The first letters of the first two words of a name, for the monogram: `LP` for
/// Lumen & Pine Studio. Particles count as words, so van der Berg gives `VD`.
#let initials(name) = {
  if name == none { return "" }
  let letters = name.split(regex("\s+")).filter(word => word.find(regex("^[\p{L}\p{N}]")) != none).map(word => upper(word.clusters().first()))
  letters.slice(0, calc.min(2, letters.len())).join(default: "")
}

/// The headline figure of a document, such as the amount due: a label over the amount in the
/// serif, scaled down where its cell is narrower, with an optional line of small type beneath.
/// `none` where the figure is blank.
#let headline(name, body, note: none) = if not _blank(body) {
  block(above: 0pt, below: unit, caps(name))
  block(above: 0pt, below: 0pt, fit(text(font: serif, size: size.figure, fill: palette.accent, body)))
  if not _blank(note) { block(above: unit, below: 0pt, text(size: size.small, fill: palette.muted, note)) }
}

/// The headline for what is owed. A balance below zero prints as a credit, without its sign.
/// `settled: true` adds the settled line under a balance of exactly zero. `currency` names the
/// code beside the label. `labels` replaces any of the three wordings (`due`, `credit`,
/// `settled`). `claims` names the fields a click on the `amount` and on the `currency` opens;
/// `none` for one the schema lacks.
#let amount-due(balance, format, currency: none, settled: false, labels: (:), claims: (:)) = {
  let labels = (due: "Amount due", credit: "Credit balance", settled: "Paid in full") + labels
  let claims = (amount: "items", currency: "currency") + claims
  headline(
    {
      if balance < 0 { labels.credit } else { labels.due }
      if currency != none [ · #_region(claims.currency, currency)]
    },
    _region(claims.amount, format(calc.abs(balance))),
    note: if settled and balance == 0 { labels.settled },
  )
}

/// A rubber stamp, tilted: a word in tracked capitals over an optional line of detail.
#let stamp(word, detail: none, tone: palette.accent) = rotate(-7deg, box(
  stroke: 1.6pt + tone,
  radius: 4pt,
  inset: (x: 1.5 * unit, y: unit),
  align(center, stack(
    spacing: 5pt,
    text(size: size.lead, weight: "bold", tracking: 0.22em, fill: tone, upper(word) + h(-0.22em)),
    ..if detail != none {
      (text(size: size.label, weight: "semibold", tracking: 0.14em, fill: tone, upper(detail) + h(-0.14em)),)
    },
  )),
))

// Page

/// Sets the page, the text and the document's title. Use it as `#show: kit.sheet.with(..)`.
/// `sender` and `running-title` print in the footer of every page, and in a header from the
/// second page on. `page-label` words the page count, which prints once there is a second page.
/// `footer: false` prints no footer. `margin` overrides any side of `margins`.
#let sheet(
  paper: "us_letter",
  title: none,
  author: none,
  lang: "en",
  sender: none,
  running-title: none,
  page-label: (n, total) => [Page #n of #total],
  footer: true,
  margin: (:),
  body,
) = {
  set document(title: title, author: if author == none or author == "" { () } else { author })
  set page(
    paper: papers.at(paper, default: papers.us_letter),
    margin: margins + margin,
    header-ascent: 3 * unit,
    footer-descent: 3 * unit,
    header: context if here().page() > 1 {
      set text(size: size.small, fill: palette.muted)
      grid(
        columns: (1fr, auto),
        column-gutter: 4 * unit,
        align: (left + bottom, right + bottom),
        fit(text(font: serif, size: size.lead, fill: palette.text, sender)),
        running-title,
      )
      v(-unit / 2)
      line(length: 100%, stroke: rule.light)
    },
    footer: context {
      let slipped = query(<billing-kit-slip>).any(mark => mark.location().page() == here().page())
      if not footer or slipped { return }
      set text(size: size.label, fill: palette.muted)
      let pages = counter(page).final().first()
      line(length: 100%, stroke: rule.light)
      v(-2pt)
      grid(
        columns: (1fr, auto, 1fr),
        column-gutter: 2 * unit,
        align: (left, center, right),
        fit(sender),
        if pages > 1 { page-label(counter(page).display("1"), [#pages]) },
        align(right, fit(running-title)),
      )
    },
  )
  set text(font: sans, size: size.body, fill: palette.text, lang: lang, number-type: "lining")
  set par(leading: 0.6em, spacing: 0.9em)
  set strong(delta: 200)
  show heading: set text(size: size.body, weight: "semibold")
  show heading: set block(above: 2 * unit, below: unit)
  body
}

#let _band(body, depth: auto, below: 3.5 * unit) = context block(
  width: 100%,
  height: if depth == auto { auto } else { depth - page.margin.top },
  fill: palette.cream,
  outset: (left: page.margin.left, right: page.margin.right, top: page.margin.top),
  inset: (bottom: if depth == auto { 3 * unit } else { 0pt }),
  above: 0pt,
  below: below,
  body,
)

/// The cream field that opens the first page, bleeding to the top and side edges.
#let band(body) = _band(body)

/// The head of the first page: a mark and the sender on the left, the document's word and
/// number on the right, the sender's `details` beneath on the left margin.
/// The monogram is drawn from `initials`. `mark` replaces it with a logo: a function that
/// takes `image`'s size arguments, such as `qm.image.with(d.from, "logo", decorative: true)`.
/// The logo is held inside 30 pt by 120 pt, and one wider than two and a half times its
/// height is a wordmark, which says the name, so the name is not printed beside it.
#let masthead(word, number: none, name: none, initials: "", mark: none, details: none) = context {
  let seat = 5 * unit
  let logo = if mark != none { mark(height: seat) }
  let wordmark = false
  if logo != none {
    let natural = measure(logo).width
    wordmark = natural > 2.5 * seat
    if natural > 4 * seat { logo = mark(width: 4 * seat) }
  }
  let badge = if logo != none { logo } else if initials != "" {
    box(
      width: seat,
      height: seat,
      radius: 50%,
      fill: palette.accent,
      align(center + horizon, text(font: serif, size: size.lead, fill: palette.cream, baseline: -0.5pt, initials)),
    )
  }
  let title = {
    show heading: set text(
      font: serif,
      style: "italic",
      weight: "regular",
      size: size.word,
      fill: palette.accent,
      top-edge: "cap-height",
      bottom-edge: "baseline",
    )
    show heading: set block(above: 0pt, below: 0pt)
    heading(level: 1, word)
  }
  let name = if not wordmark and not _blank(name) { text(font: serif, size: size.name, name) }
  let number = text(weight: "medium", tracking: 0.04em, number)
  grid(
    columns: (auto, 1fr, calc.max(measure(title).width, measure(number).width) + unit),
    column-gutter: (if badge != none and name != none { 2 * unit } else { 0pt }, 3 * unit),
    row-gutter: 1.5 * unit,
    align: (left + horizon, left + horizon, right + top),
    if badge != none { block(height: seat, align(horizon, badge)) },
    {
      set par(leading: 0.5em)
      name
    },
    block(height: seat, align(bottom, title)),
    ..if not _blank(details) or not _blank(number) {
      (
        grid.cell(colspan: 2, align: left + top, text(size: size.small, fill: palette.muted, details)),
        number,
      )
    },
  )
}

/// A row of labelled facts. Blank cells are left out, each with its column, so the rest close
/// up to the left margin. Without `columns` the cells share the width. `figure` is set flush
/// right in a last column on the page's grid, for a `headline`; `stamp` hangs beneath it and
/// takes no room, so a status never moves what follows.
#let facts(..cells, columns: auto, figure: none, stamp: none) = {
  let cells = cells.pos()
  let widths = if columns == auto { (1fr,) * cells.len() } else { columns }
  let kept = cells.zip(widths).filter(pair => not _blank(pair.first()))
  let cells = kept.map(pair => pair.first())
  let widths = kept.map(pair => pair.last())
  if not _blank(figure) or stamp != none {
    if widths.all(width => type(width) != fraction) {
      cells.push(none)
      widths.push(1fr)
    }
    cells.push(align(right, {
      figure
      if stamp != none { place(right, dx: -unit / 2, dy: if _blank(figure) { 0pt } else { 2 * unit }, stamp) }
    }))
    widths.push(tracks.figure)
  }
  if cells.len() == 0 { return }
  block(above: 3 * unit, below: 0pt, grid(columns: widths, column-gutter: gutter, ..cells))
}

/// The head of a page that travels in a window envelope: the band, cut off level with the
/// window, holding `head` (a `masthead`); under it the address where the window shows it, with
/// `return-line` in small type above it, and `beside` (a `facts` or a `stacked`) on the grid's
/// `aside` line. `window` overrides any measure of `din-window`, each taken from the paper's
/// edges, so they hold under any `margin`.
#let window-head(head, address, return-line: none, beside: none, window: (:)) = {
  let window = din-window + window
  _band(head, depth: window.top, below: 0pt)
  context block(width: 100%, height: window.height, above: 0pt, below: 4 * unit, {
    let x = window.left + window.inset - page.margin.left
    let width = window.width - window.inset
    place(top + left, dx: x, dy: unit, block(width: width, {
      set text(size: size.label, fill: palette.muted)
      fit(return-line)
    }))
    place(top + left, dx: x, dy: window.lead, block(width: width, height: window.height - window.lead, clip: true, address))
    let right-hand = window.left + window.width / 2 > page.width / 2
    place(
      top + if right-hand { left } else { right },
      dy: window.lead,
      block(width: if right-hand { x - gutter } else { _aside.get() }, beside),
    )
  })
}

// Line items

/// One column of `items-table`: its heading, and the function that prints a cell from
/// `(row, index)`. `width` is a fraction of the space left, or a length the column starts at
/// and grows from when a cell is wider.
#let column(heading, cell, width: auto, align: left) = (heading: heading, cell: cell, width: width, align: align)

/// The description column: the row's `key`, with its `detail` beneath in small type.
#let description-column(heading: "Description", key: "description", detail: "detail", width: 1fr) = column(
  heading,
  width: width,
  (row, i) => {
    set par(leading: 0.5em)
    text(weight: "medium", qm.ink(row, key))
    if row.at(detail, default: "") != "" {
      linebreak()
      text(size: size.small, fill: palette.muted, qm.ink(row, detail))
    }
  },
)

/// A column printing the day at `key`.
#let date-column(heading: "Date", key: "date", format: dates.ledger, width: widths.date) = column(
  heading,
  width: width,
  (row, i) => qm.ink(row, key, format),
)

/// A column printing the number at `key` as a quantity.
#let quantity-column(heading: "Qty", key: "quantity", style: "en", width: widths.quantity) = column(
  heading,
  width: width,
  align: right,
  (row, i) => claim(row, key, quantity(row.at(key), style: style)),
)

/// A column printing the amount at `key` through `format`, a function of the number such as
/// a `money.with(..)`. `exact: true` asks `format` for a unit rate's extra decimal places.
#let money-column(heading, key, format, exact: false, width: widths.rate) = column(
  heading,
  width: width,
  align: right,
  (row, i) => claim(row, key, if exact { format(row.at(key), exact: true) } else { format(row.at(key)) }),
)

/// A column printing a computed amount, `amounts.at(index)`, through `format`.
/// A click on it opens the row's field `claim`.
#let amount-column(amounts, format, heading: "Amount", claim: "rate", width: widths.amount) = column(
  heading,
  width: width,
  align: right,
  (row, i) => qm.region(row.at("$path") + claim, format(amounts.at(i))),
)

/// The foot of the last page: labelled cells under a short accent rule. Blank cells are left
/// out, and with no cell there is no foot. Two cells sit on the page's grid, the second on
/// the `aside` line; any other count shares the width, unless `columns` says otherwise.
#let foot(..cells, columns: auto) = {
  let cells = cells.pos().filter(cell => not _blank(cell))
  if cells.len() == 0 { return }
  line(length: 22pt, stroke: rule.accent)
  block(above: 2 * unit, below: 0pt, context {
    let paired = columns == auto and cells.len() == 2
    grid(
      columns: if paired { (1fr, _aside.get()) } else if columns == auto { (1fr,) * cells.len() } else { columns },
      column-gutter: if paired { 0pt } else { gutter },
      ..if paired { (pad(right: gutter, cells.first()), cells.last()) } else { cells },
    )
  })
}

/// A block for the bottom of the last page, `height` tall from the paper's bottom edge and as
/// wide as the paper, such as a payment slip. Its page prints no footer. Pass it to
/// `items-table` as `slip`, or end a page without a table with `#v(1fr)` and then the slip.
#let slip(height, body) = context block(
  width: 100%,
  height: height - page.margin.bottom,
  above: 4 * unit,
  below: 0pt,
  breakable: false,
  {
    [#metadata(none) <billing-kit-slip>]
    place(top + left, dx: -page.margin.left, block(width: page.width, height: height, body))
  },
)

/// The line-items table. It repeats its headings on each page it runs to, never splits a row,
/// and keeps `closing` (the totals) on one page with the last row. `summary` is a last row
/// under a strong rule, one cell for each column, for a sum under its own column. `foot` and
/// `slip` are pinned to the bottom of the last page.
#let items-table(rows, ..columns, summary: none, closing: none, foot: none, slip: none) = {
  let columns = columns.pos()
  let last = rows.len() - 1
  let headings = table.header(..columns.map(column => table.cell(inset: (top: 0pt, bottom: 1.5 * unit), caps(column.heading))))
  let cells(i) = columns.enumerate().map(((x, column)) => block(breakable: false, {
    (column.cell)(rows.at(i), i)
    if i == last - 1 and x == 0 [#metadata(none) <billing-kit-lead>]
  }))
  let tabular = text.with(number-width: "tabular")
  let widths() = columns.map(column => if type(column.width) != length { column.width } else {
    let cells = range(rows.len()).map(i => measure(tabular((column.cell)(rows.at(i), i))).width)
    calc.max(column.width, ..cells.map(width => width + 3 * unit))
  })
  let trailing(widths) = {
    let sum = 0pt
    for (column, width) in columns.zip(widths).rev() {
      if column.align != right or type(width) != length { break }
      sum += width
    }
    sum
  }
  let leaf(headed: true, summed: false, ..children) = context tabular(table(
    columns: widths(),
    align: (x, _) => columns.at(x).align,
    stroke: (_, y) => {
      let y = if headed { y } else { y + 1 }
      if summed and y == 2 { none } else if y == 0 or (summed and y == 1) { (bottom: rule.strong) } else { (bottom: rule.light) }
    },
    inset: (x: 0pt, y: 1.25 * unit),
    ..children,
  ))
  let sum-row = if summary != none and last >= 0 {
    columns.enumerate().map(((x, _)) => text(weight: "semibold", summary.at(x, default: none)))
  } else { () }
  let summed = sum-row.len() > 0

  context {
    let width = trailing(widths())
    if width > aside { _aside.update(width) }
  }
  if last > 0 {
    block(above: 0pt, below: 0pt, leaf(headings, ..range(last).map(cells).flatten()))
  }
  layout(region => {
    let pinned = if foot != none or slip != none {
      block(width: 100%, above: 0pt, below: 0pt, breakable: false, {
        if foot != none { block(above: 0pt, below: 0pt, foot) }
        slip
      })
    }
    let reserve = if pinned == none { 0pt } else { measure(pinned, width: region.width).height + 2.5 * unit }
    let end = {
      if last == 0 {
        leaf(summed: summed, headings, ..cells(last), ..sum-row)
      } else if last > 0 {
        context {
          let lead = query(selector(<billing-kit-lead>).before(here())).last()
          if lead.location().page() == here().page() {
            leaf(headed: false, summed: summed, ..cells(last), ..sum-row)
          } else {
            leaf(summed: summed, headings, ..cells(last), ..sum-row)
          }
        }
      }
      if closing != none { block(width: 100%, above: 2 * unit, below: 0pt, closing) }
      v(reserve)
    }
    let whole = measure(end, width: region.width).height < region.height
    block(width: 100%, above: 0pt, below: 0pt, breakable: not whole, end)
    if pinned != none {
      v(-reserve, weak: false)
      v(1fr)
      pinned
    }
  })
}

// Totals

/// One line of `totals`. `kind` is `plain`, `credit` (in the accent, for a payment or a
/// discount), `total` (the sum, in the serif under a strong rule) or `due` (what is owed,
/// under a hairline).
#let total-row(name, value, kind: "plain") = (name: name, value: value, kind: kind)

/// The totals block: `total-row`s, top to bottom. A `none` row is left out. At `width: auto`
/// it is `aside` wide, or as wide as the number columns that close the table above it where
/// they have grown past that.
#let totals(..rows, width: auto) = context {
  set text(number-width: "tabular")
  let cells = rows.pos().filter(row => row != none).map(row => {
    if row.kind == "total" {
      (
        grid.cell(colspan: 2, inset: (top: unit / 2), line(length: 100%, stroke: rule.strong)),
        text(font: serif, size: size.lead, row.name),
        text(font: serif, size: size.lead, row.value),
      )
    } else if row.kind == "due" {
      (
        grid.cell(colspan: 2, line(length: 100%, stroke: rule.light)),
        text(weight: "semibold", row.name),
        text(weight: "semibold", fill: palette.accent, row.value),
      )
    } else if row.kind == "credit" {
      (text(fill: palette.accent, row.name), text(fill: palette.accent, row.value))
    } else {
      (text(fill: palette.muted, row.name), row.value)
    }
  })
  block(width: if width == auto { _aside.get() } else { width }, grid(
    columns: (1fr, auto),
    column-gutter: gutter,
    align: (left + bottom, right + bottom),
    row-gutter: 1.25 * unit,
    ..cells.flatten(),
  ))
}

/// The rows of `totals` for what `sums` returned, printing only the rows that say something:
/// a subtotal where a discount or a tax follows it, a balance where something was paid.
/// A balance below zero is a credit. Spread it: `kit.totals(..kit.sum-rows(s, money))`.
/// `labels` replaces any wording (`subtotal`, `discount`, `tax`, `total`, `paid`, `settled`,
/// `balance`, `credit`). `claims` names the field a click on each row opens (`amounts`,
/// `discount`, `tax`, `paid`, `settled`); `none` for one the schema lacks.
#let sum-rows(sums, format, style: "en", labels: (:), claims: (:)) = {
  let labels = (
    subtotal: "Subtotal",
    discount: "Discount",
    tax: "Tax",
    total: "Total",
    paid: "Paid to date",
    settled: "Paid",
    balance: "Balance due",
    credit: "Credit balance",
  ) + labels
  let claims = (
    amounts: "items",
    discount: "discount_rate",
    tax: "tax_rate",
    paid: "amount_paid",
    settled: "status",
  ) + claims
  let rate(key, value) = [ (#_region(claims.at(key), percent(value, style: style)))]
  let received = sums.paid != 0 or sums.settlement != 0
  (
    if sums.discount-rate != 0 or sums.tax-rate != 0 {
      total-row(labels.subtotal, _region(claims.amounts, format(sums.subtotal)))
    },
    if sums.discount-rate != 0 {
      total-row(kind: "credit", labels.discount + rate("discount", sums.discount-rate), _region(claims.discount, format(-sums.discount)))
    },
    if sums.tax-rate != 0 {
      total-row(labels.tax + rate("tax", sums.tax-rate), _region(claims.tax, format(sums.tax)))
    },
    total-row(kind: "total", labels.total, _region(claims.amounts, format(sums.total))),
    if sums.paid != 0 {
      total-row(kind: "credit", labels.paid, _region(claims.paid, format(-sums.paid)))
    },
    if sums.settlement != 0 {
      total-row(kind: "credit", labels.settled, _region(claims.settled, format(-sums.settlement)))
    },
    if received {
      total-row(
        kind: "due",
        if sums.balance < 0 { labels.credit } else { labels.balance },
        _region(claims.amounts, format(calc.abs(sums.balance))),
      )
    },
  )
}

/// What follows the last row of a table: a note on the left under `note-title`, the `totals`
/// on the right. Either may be blank.
#let closing(note: none, totals: none, note-title: "Notes") = grid(
  columns: (1fr, auto),
  column-gutter: 4 * unit,
  fact(note-title, note),
  totals,
)
