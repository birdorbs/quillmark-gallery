// The billing kit: one design for a business's paperwork, from quote to paid invoice.
// A plate sets the page with `sheet`, then builds it from the parts below, top to bottom:
// `masthead`, `facts`, then `items-table` with its `closing` and `foot`.
// A name that opens with an underscore is the kit's own, and no plate calls it.

#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/money-kit:0.1.0": money, percent, quantity, round-money

// Palette

#let palette = (
  text: rgb("#1a1d1c"),
  accent: rgb("#2c5845"),
  muted: rgb("#565b59"),
  hairline: rgb("#c9cccb"),
  band: rgb("#f3efe6"),
  plain-band: rgb("#f1f2f1"),
)

// Typeface and the type scale

#let font = "Figtree"

#let size = (small: 9pt, body: 10pt, lead: 13pt, figure: 15pt, title: 20pt)

/// Sets the few words larger than the text, in semibold, as `kit.display(size.lead)[..]`: the
/// document's kind, the sender's name and the one amount a reader looks for.
#let display(size, body) = text(weight: "semibold", size: size, number-width: "proportional", body)

// Measures. Space between parts is a multiple of `unit`.

#let unit = 6pt
#let _gutter = 2 * unit
#let rule = (strong: 0.8pt + palette.text, light: 0.5pt + palette.hairline, signature: 0.5pt + palette.text)
#let _papers = (us_letter: "us-letter", a4: "a4")
#let _margins = (left: 1in, right: 1in, top: 0.8in, bottom: 0.8in)

// The page's grid. `aside` is the width of the three number columns of a line-items table;
// the particulars, the totals and the second cell of the foot all start on its left edge.
#let widths = (date: 0.9in, quantity: 0.6in, rate: 1in, amount: 1.15in)
#let aside = widths.quantity + widths.rate + widths.amount

// The address window of DIN 5008 form B: 85 by 45 mm, 20 mm from the paper's left edge and
// 45 mm from its top, the address `inset` 5 mm inside it under a `lead` of 17.7 mm kept for
// the return line.
#let _din-window = (top: 45mm, left: 20mm, width: 85mm, height: 45mm, inset: 5mm, lead: 17.7mm)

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

// The days each id of the shared `terms` enum gives the client to pay.
#let _terms = (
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

// The days of a term: an id of `_terms`, a count of days, or the value of a `terms` field
// whose `other` variant carries `days`. `none` where there is no answer.
#let _terms-days(term) = {
  if type(term) == int { return term }
  if type(term) == dictionary {
    return if term.value == "other" { term.at("days", default: none) } else { _terms-days(term.value) }
  }
  if type(term) == str { _terms.at(term, default: none) }
}

/// A term in words: `Net 30`, `Due on receipt`. `receipt` and `net` replace the wording.
#let terms-words(term, receipt: "Due on receipt", net: days => "Net " + str(days)) = {
  let days = _terms-days(term)
  if days == none { none } else if days == 0 { receipt } else { net(days) }
}

/// The day payment is due: `issued` plus the term's days. `none` while either is blank.
#let due-date(issued, term) = {
  let days = _terms-days(term)
  if issued != none and days != none { issued + duration(days: days) }
}

// Amounts

/// Each row's amount: the number at `quantity` times the number at `rate`, rounded to the
/// currency's minor unit. `none` where either is blank.
#let line-amounts(rows, currency: "USD", quantity: "quantity", rate: "rate") = rows.map(row => {
  let (count, price) = (row.at(quantity), row.at(rate))
  if count != none and price != none { round-money(count * price, currency: currency) }
})

/// What a document's amounts come to, each figure rounded as it is printed:
/// `subtotal`, `discount` (of the subtotal), `tax` (on the subtotal less the discount),
/// `total`, `paid`, `settlement` (the final payment, where `settled` says the rest was paid),
/// `balance` (below zero where more was paid than charged), and the two rates as given.
/// A blank amount counts for nothing.
#let sums(amounts, currency: "USD", discount-rate: 0, tax-rate: 0, paid: 0, settled: false) = {
  let round = round-money.with(currency: currency)
  let subtotal = round(amounts.filter(amount => amount != none).sum(default: 0))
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

/// What amounts under several tax rates come to. `rates` names the rate of each amount in order: a
/// percentage, or any string that names a supply no tax is added to. The discount is taken off each
/// rate's amounts, the tax is computed on what remains of them, and every figure is rounded as it
/// prints. `groups` holds one record for each rate, the percentages from the highest down and then the
/// strings in the order they first occur: `rate`, `base` (the taxable amount) and `tax`. The rest
/// are the figures `sums` returns, with `base` and `tax` for all the rates together and no
/// `tax-rate`. For `taxed-totals`.
#let sums-by-rate(amounts, rates, currency: "USD", discount-rate: 0, paid: 0) = {
  let round = round-money.with(currency: currency)
  let numeric(rate) = type(rate) in (int, float)
  let distinct = rates.dedup()
  let ordered = distinct.filter(numeric).sorted().rev() + distinct.filter(rate => not numeric(rate))
  let groups = ordered.map(rate => {
    let gross = round(amounts.zip(rates).filter(pair => pair.last() == rate and pair.first() != none).map(pair => pair.first()).sum(default: 0))
    let discount = round(gross * discount-rate / 100)
    let base = round(gross - discount)
    let tax = if numeric(rate) { round(base * rate / 100) } else { 0 }
    (rate: rate, gross: gross, discount: discount, base: base, tax: tax)
  })
  let over(key) = round(groups.map(group => group.at(key)).sum(default: 0))
  let total = round(over("base") + over("tax"))
  (
    groups: groups,
    subtotal: over("gross"),
    discount-rate: discount-rate,
    discount: over("discount"),
    base: over("base"),
    tax: over("tax"),
    total: total,
    paid: round(paid),
    balance: round(total - round(paid)),
  )
}

// Account numbers

/// The remainder by 97 of a string of digits and capital letters, each letter counted as the
/// number 10 to 35 it stands for: the check of ISO 7064 behind an IBAN and a creditor reference.
/// `none` where the string holds anything else.
#let mod-97(value) = {
  if value.find(regex("[^0-9A-Z]")) != none { return }
  let digit(it) = if it.find(regex("[0-9]")) != none { it } else { str(it.to-unicode() - 55) }
  value.clusters().map(digit).join(default: "").clusters().fold(0, (rest, it) => calc.rem(rest * 10 + int(it), 97))
}

/// Reads an IBAN from a `str`, typed with or without spaces: `text` as a bank's file holds it,
/// `printed` in groups of four, `country`, and whether it is `valid`, its shape and its two check
/// digits right. `none` where nothing was typed.
#let iban(value) = {
  let text = upper(value.replace(regex("\s"), ""))
  if text == "" { return }
  let shaped = text.find(regex("^[A-Z]{2}[0-9]{2}[0-9A-Z]{11,30}$")) != none
  (
    text: text,
    printed: text.clusters().chunks(4).map(chunk => chunk.join()).join(" "),
    country: text.clusters().slice(0, calc.min(2, text.clusters().len())).join(),
    valid: shaped and mod-97(text.slice(4) + text.slice(0, 4)) == 1,
  )
}

// Text

// Whether content prints nothing: a blank field, only the breaks around one, or a `qm.region`
// round nothing, which leaves its two `metadata` markers.
#let _blank(body) = {
  if body == none or body == "" or body == [] { return true }
  if type(body) != content { return false }
  if body.func() in (linebreak, parbreak, metadata, [ ].func()) { return true }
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

/// A label in small grey type.
#let label(body) = text(size: size.small, weight: "regular", fill: palette.muted, number-width: "proportional", body)

/// Lets a run of characters too long for its line break, such as an order number or a link with no
/// space in it: after a mark of its own, such as a hyphen, and anywhere in a part that is still too
/// long. A run that fits its line is left whole. The run itself is printed, never a copy of its
/// characters, since a click follows the run back to its field.
#let breaking(body) = layout(cell => {
  let wide(run) = measure(run).width > cell.width
  show regex("\S{10,}"): run => context if wide(run) {
    show regex("[^/.,:;-]*[/.,:;-]+|[^/.,:;-]+"): part => context {
      if wide(part) {
        show regex(".\p{M}*[/.,:;-]*"): letter => letter + box()
        part
      } else { part }
      box()
    }
    run
  } else { run }
  body
})

/// A label over its value, the cell `facts` and `foot` are made of. It is `none` where the
/// value is blank, so a label never prints over nothing.
#let fact(name, body) = if not _blank(body) {
  block(above: 0pt, below: unit, label(name))
  block(above: 0pt, below: 0pt, breaking(body))
}

/// Facts one under another in a single cell of `facts`. The blank ones are left out.
#let stacked(..cells) = {
  let cells = cells.pos().filter(cell => not _blank(cell))
  if cells.len() > 0 { stack(spacing: 2 * unit, ..cells) }
}

// Small type that must fit a line shrinks to 8 pt, no smaller.
#let _least-small = 8pt / size.small

// The body at its own size where its cell is wide enough, else scaled down to the cell's width. One
// that would go under `least` of its size takes that size and wraps.
#let _fit(body, least: 0) = layout(cell => {
  let natural = measure(body)
  if natural.width <= cell.width { body } else if cell.width < least * natural.width {
    set text(size: least * 1em)
    body
  } else {
    scale(cell.width / natural.width * 100%, origin: top + left, reflow: true, body)
  }
})

/// The parts that exist, one to a line. `none` where none does.
#let lines(..parts) = parts.pos().map(_trimmed).filter(part => not _blank(part)).join(linebreak())

#let _region(field, body) = if field == none { body } else { qm.region(field, body) }

/// A row's field `key` claimed for `body`, so a click on a computed cell opens that field.
#let claim(row, key, body) = qm.region(row.at("$path") + key, body)

/// A person or organisation from the shared party record: `name` in semibold, then the
/// fields at `keys` that the record has and that are filled.
#let party(record, keys: ("attention", "address", "tax_id")) = lines(
  if record.at("name", default: "") != "" { text(weight: "semibold", qm.ink(record, "name")) },
  ..keys.filter(key => record.at(key, default: "") != "").map(key => _trimmed(qm.ink(record, key))),
)

/// One line of `particulars`: a label and its value. `none` where the value is blank. `figure: true`
/// sets it larger under a hairline, for the one amount a reader looks for.
#let particular(name, value, figure: false) = if not _blank(value) { (name: name, value: value, figure: figure) }

/// The document's facts as a list, each label on the left and its value on the right edge, with a
/// `figure` last. `none` rows are left out, and it is `none` with no row.
#let particulars(..rows) = {
  let rows = rows.pos().filter(row => row != none)
  if rows.len() == 0 { return }
  let facts = rows.filter(row => not row.figure)
  block(above: 0pt, below: 0pt, width: 100%, {
    if facts.len() > 0 {
      grid(
        columns: (auto, 1fr),
        column-gutter: unit,
        row-gutter: unit,
        align: (left + top, right + top),
        ..facts.map(row => (text(fill: palette.muted, row.name), breaking(row.value))).flatten(),
      )
    }
    for row in rows.filter(row => row.figure) {
      if facts.len() > 0 { block(above: 1.25 * unit, below: 1.5 * unit, line(length: 100%, stroke: rule.light)) }
      set text(weight: "semibold", bottom-edge: "baseline", top-edge: "cap-height")
      grid(
        columns: (auto, 1fr),
        column-gutter: _gutter,
        align: (left + bottom, right + bottom),
        row.name, _fit(display(size.figure, row.value)),
      )
    }
  })
}

/// The particular for what is owed. A balance below zero prints as a credit, without its sign.
/// `currency` names the code beside the label. `labels` replaces either wording (`due`, `credit`).
/// `claims` names the fields a click on the `amount` and on the `currency` opens; `none` for one
/// the schema lacks.
#let amount-due(balance, format, currency: none, labels: (:), claims: (:)) = {
  let labels = (due: "Amount due", credit: "Credit balance") + labels
  let claims = (amount: "items", currency: "currency") + claims
  particular(
    figure: true,
    {
      if balance < 0 { labels.credit } else { labels.due }
      if currency != none [ (#_region(claims.currency, currency))]
    },
    _region(claims.amount, format(calc.abs(balance))),
  )
}

// Page

/// Sets the page, the text and the document's title. Use it as `#show: kit.sheet.with(..)`.
/// `sender` and `running-title` print in the footer of every page, and in a header from the
/// second page on. `page-label` words the page count, which prints once there is a second page: in the
/// footer, or in the header of a page whose `slip` leaves it no footer.
/// `footer: false` prints no footer. `margin` overrides any side of the kit's margins. `flipped: true` turns
/// the paper sideways.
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
  flipped: false,
  body,
) = {
  let slipped() = query(<billing-kit-slip>).any(mark => mark.location().page() == here().page())
  let count() = page-label(counter(page).display("1"), [#counter(page).final().first()])
  set document(title: title, author: if author == none or author == "" { () } else { author })
  set page(
    paper: _papers.at(paper, default: _papers.us_letter),
    flipped: flipped,
    margin: _margins + margin,
    header-ascent: 2 * unit,
    footer-descent: 3 * unit,
    header: context if here().page() > 1 {
      set text(size: size.small, fill: palette.muted)
      grid(
        columns: (1fr, auto),
        column-gutter: 4 * unit,
        align: (left + bottom, right + bottom),
        _fit(least: _least-small, text(weight: "semibold", fill: palette.text, sender)),
        if slipped() [#running-title · #count()] else { running-title },
      )
      v(-unit / 2)
      line(length: 100%, stroke: rule.light)
    },
    footer: context {
      if not footer or slipped() { return }
      set text(size: size.small, fill: palette.muted)
      grid(
        columns: (1fr, auto, 1fr),
        column-gutter: 2 * unit,
        align: (left, center, right),
        _fit(least: _least-small, sender),
        if counter(page).final().first() > 1 { count() },
        align(right, _fit(least: _least-small, running-title)),
      )
    },
  )
  set text(font: font, size: size.body, fill: palette.text, lang: lang, number-type: "lining")
  set par(leading: 0.55em, spacing: 0.9em)
  set strong(delta: 200)
  show heading: set text(size: size.body, weight: "semibold")
  show heading: set block(above: 2 * unit, below: unit)
  body
}

// The sender's name at the head of the page: on one line where seven tenths of `size.lead` holds
// it there, else on several, at a size that holds its widest word, no smaller than `size.body`.
#let _named(name) = layout(cell => {
  let set-at(size) = display(size, name)
  let width(body) = measure(body).width
  let whole = cell.width / width(set-at(size.lead))
  let word = cell.width / width({
    show " ": linebreak()
    set-at(size.lead)
  })
  let factor = if whole >= 0.7 { calc.min(1, whole) } else { calc.min(1, word) }
  breaking(set-at(calc.max(size.body, calc.floor(size.lead.pt() * factor * 2) / 2 * 1pt)))
})

/// The head of the first page, on the page's grid: the sender's `name` and `details` on the left,
/// beside its logo where there is one; on the `aside` line the document's `word`, large and in
/// `tone`, over its `number` and, for a document that is a draft or is paid, its `status`.
/// `mark` draws the logo: a function that takes `image`'s size arguments, such as
/// `qm.image.with(d.from, "logo", decorative: true)`. It is held inside 36 pt by 150 pt, and one
/// wider than twice its height is a wordmark, which says the name, so it stands
/// over the details and the name is not printed.
/// A page with no word for its kind passes `none` for `word`, and has no heading.
#let masthead(word, number: none, status: none, name: none, mark: none, details: none, tone: palette.accent) = context {
  let (tall, wide) = (6 * unit, 25 * unit)
  let logo = if mark != none { mark(height: tall) }
  let wordmark = false
  if logo != none {
    let natural = measure(logo).width
    wordmark = natural > 2 * tall
    if natural > wide { logo = mark(width: wide) }
  }
  let title = if word == none [] else {
    let natural = measure(display(size.title, word)).width
    show heading: set text(weight: "semibold", size: size.title * calc.min(1, aside / natural), top-edge: "cap-height", bottom-edge: "baseline", fill: tone)
    show heading: set block(above: 0pt, below: 0pt)
    heading(level: 1, word)
  }
  let filed = lines(
    if not _blank(number) { number },
    if not _blank(status) { text(weight: "semibold", fill: tone, status) },
  )
  let right = {
    title
    if not _blank(filed) { block(above: 2.25 * unit, below: 0pt, breaking(filed)) }
  }
  let sender = {
    if wordmark { block(above: 0pt, below: 1.25 * unit, logo) } else if not _blank(name) {
      block(above: 0pt, below: 1.25 * unit, {
        set text(top-edge: "cap-height")
        set par(leading: 0.3em)
        _named(name)
      })
    }
    if not _blank(details) { block(above: 0pt, below: 0pt, text(size: size.small, fill: palette.muted, breaking(details))) }
  }
  let badge = if logo != none and not wordmark { logo }
  block(above: 0pt, below: 4 * unit, width: 100%, grid(
    columns: (auto, 1fr, aside),
    column-gutter: (if badge != none { 2 * unit } else { 0pt }, 4 * unit),
    align: left + top,
    badge, sender, right,
  ))
}

/// The head of the first page on a pale band that runs to the paper's edges: `body` is the `masthead`
/// with the `facts` under it, or a `window-head`. It opens the page, and `fill` is a colour of `palette`.
#let head(body, fill: palette.band) = context block(
  width: 100%,
  above: 0pt,
  below: 6 * unit,
  fill: fill,
  outset: (left: page.margin.left, right: page.margin.right, top: page.margin.top, bottom: 3 * unit),
  body,
)

/// A row of cells, each a `fact`, a `stacked` or a `particulars`. Two cells sit on the page's grid,
/// the second on the `aside` line, and keep their places where one is blank. Of any other count the
/// cells share the width, or take `columns`; a blank one is left out with its column.
#let facts(..cells, columns: auto) = {
  let cells = cells.pos()
  if cells.all(_blank) { return }
  let paired = columns == auto and cells.len() == 2
  let widths = if paired { (1fr, aside) } else if columns == auto { (1fr,) * cells.len() } else { columns }
  let kept = if paired { range(2) } else { range(cells.len()).filter(i => not _blank(cells.at(i))) }
  block(above: 4 * unit, below: 4 * unit, width: 100%, grid(
    columns: kept.map(i => widths.at(i)),
    column-gutter: _gutter,
    ..kept.map(i => cells.at(i)),
  ))
}

/// A row of `fact`s of equal width between two hairlines, such as an order's dates and terms.
#let strip(..cells) = {
  let cells = cells.pos().filter(cell => not _blank(cell))
  if cells.len() == 0 { return }
  block(above: 4 * unit, below: 4 * unit, width: 100%, inset: (y: 1.25 * unit), stroke: (y: rule.light), grid(
    columns: (1fr,) * cells.len(),
    column-gutter: _gutter,
    ..cells,
  ))
}

/// The head of a page that travels in a window envelope: `head` (a `masthead`) above the window; the
/// address where the window shows it, with `return-line` in small type above it; and `beside`, a
/// `particulars`, across from it. `window` overrides any measure of the window of DIN 5008 form B,
/// each taken from the paper's edges, so they hold under any `margin`. An address too tall for the
/// window is set smaller; one that is still too tall at seven tenths of its size prints whole, past
/// the window, and warns at `field`.
#let window-head(head, address, return-line: none, beside: none, window: (:), field: "bill_to.address") = {
  let window = _din-window + window
  context {
    let band = window.top - page.margin.top
    let line = (page.width - page.margin.left - page.margin.right).length
    // A head too tall for the band above the window is set smaller, and wider, until it fits.
    let shrunk = (1, 0.95, 0.9, 0.85, 0.8, 0.75).find(factor => measure(width: line / factor, block(width: line / factor, head)).height * factor <= band + 3 * unit)
    block(width: 100%, height: band, above: 0pt, below: 0pt, if shrunk == 1 { head } else {
      let factor = if shrunk == none { 0.75 } else { shrunk }
      scale(factor * 100%, origin: top + left, reflow: true, block(width: line / factor, head))
    })
    let x = window.left + window.inset - page.margin.left
    let width = window.width - window.inset
    let depth = window.height - window.lead
    let at(factor) = block(width: width / factor, breaking(address))
    let fits(factor) = measure(at(factor)).height * factor <= depth
    let factor = (1, 0.95, 0.9, 0.85, 0.8, 0.75).find(fits)
    let warned = factor == none and not fits(0.7)
    if factor == none { factor = 0.7 }
    let addressed = if factor == 1 { at(1) } else { scale(factor * 100%, origin: top + left, reflow: true, at(factor)) }
    let right-hand = window.left + window.width / 2 > page.width / 2
    let room = if right-hand { x - _gutter } else {
      calc.min(_aside.final(), line - x - width - _gutter)
    }
    let facing = block(width: calc.min(room, _aside.final()), align(left, beside))
    let reach = calc.max(measure(addressed).height, measure(facing).height)
    if warned { qm.warn(field, "This address is too tall for the envelope's window. Shorten it so it all shows.") }
    block(width: 100%, height: calc.max(window.height, window.lead + reach), above: 0pt, below: 4 * unit, {
      place(top + left, dx: x, dy: unit, block(width: width, {
        set text(size: 7.5pt, fill: palette.muted)
        _fit(least: 0.8, return-line)
      }))
      place(top + left, dx: x, dy: window.lead, addressed)
      place(top + if right-hand { left } else { right }, dy: window.lead, facing)
    })
  }
}

// Line items

/// One column of `items-table`: its heading, and the function that prints a cell from
/// `(row, index)`. `width` is a fraction of the space left, or a length the column starts at
/// and grows from when a cell or a word of the heading is wider. `auto` grows from nothing.
/// `figure` is a function of the same `(row, index)` that gives the number a cell prints, for a
/// column of numbers with unlike decimal places: they then align on the decimal mark.
#let column(heading, cell, width: auto, align: left, figure: none) = (heading: heading, cell: cell, width: width, align: align, figure: figure)

// The decimal places a number prints with, or the ones in a string `quantity` made in English marks.
#let _places(value) = {
  if value == none { return 0 }
  if type(value) in (int, float) { value = str(calc.round(float(value), digits: 6)) }
  if type(value) != str or "." not in value { 0 } else { value.split(".").last().len() }
}

// A number short of `most` decimal places, moved left by the room of those it lacks.
#let _pointed(body, places, most) = if body == none or places == most { body } else {
  body
  context h(measure(text(number-width: "tabular", (if places == 0 { "." }) + "0" * (most - places))).width)
}

/// The description column: the row's `key`, with its `detail` beneath in small type.
#let description-column(heading: "Description", key: "description", detail: "detail", width: 1fr) = column(
  heading,
  width: width,
  (row, i) => breaking({
    set par(leading: 0.5em)
    text(weight: "medium", qm.ink(row, key))
    if row.at(detail, default: "") != "" {
      linebreak()
      text(size: size.small, fill: palette.muted, qm.ink(row, detail))
    }
  }),
)

/// A column printing the day at `key`.
#let date-column(heading: "Date", key: "date", format: dates.ledger, width: widths.date) = column(
  heading,
  width: width,
  (row, i) => qm.ink(row, key, format),
)

/// A column printing the number at `key` as a quantity. A blank `number?` prints nothing.
#let quantity-column(heading: "Qty", key: "quantity", style: "en", width: widths.quantity) = column(
  heading,
  width: width,
  align: right,
  figure: (row, i) => row.at(key),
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
/// A click on it opens the row's field `opens`.
#let amount-column(amounts, format, heading: "Amount", opens: "rate", width: widths.amount) = column(
  heading,
  width: width,
  align: right,
  (row, i) => claim(row, opens, format(amounts.at(i))),
)

/// The last row of the page's cells, under the totals: how to pay, whom to ask, a line to sign.
/// Two cells sit on the page's grid, the second on the `aside` line; any other count shares the
/// width, unless `columns` says otherwise. Blank cells are left out, each with its column.
#let foot(..cells, columns: auto) = {
  let cells = cells.pos()
  let kept = range(cells.len()).filter(i => not _blank(cells.at(i)))
  let cells = kept.map(i => cells.at(i))
  if cells.len() == 0 { return }
  let columns = if type(columns) == array { kept.map(i => columns.at(i)) } else { columns }
  block(above: 0pt, below: 0pt, context {
    let paired = columns == auto and cells.len() == 2
    grid(
      columns: if paired { (1fr, _aside.get()) } else if columns == auto { (1fr,) * cells.len() } else { columns },
      column-gutter: if paired { 0pt } else { _gutter },
      ..if paired { (pad(right: _gutter, cells.first()), cells.last()) } else { cells },
    )
  })
}

/// A line to sign on under a `heading` such as "Approved by": the signature over its rule beside
/// the day over another, and beneath them the signer's `name` and `title`. It is `none` where
/// `name` and `title` are both blank, so a blank document prints no line. `open: true` prints it
/// even so, for a signer the writer cannot name; pass whether the document has something to
/// sign, such as `d.items.len() > 0`. `labels` replaces the words under a rule nobody has
/// filled, `name` and `date`. It is as wide as its cell.
#let signature(heading, name: none, title: none, date: none, open: false, labels: (:)) = {
  let signer = lines(
    if not _blank(name) { text(weight: "medium", name) },
    if not _blank(title) { text(size: size.small, fill: palette.muted, title) },
  )
  if _blank(signer) and not open { return }
  let labels = (name: "Name", date: "Date") + labels
  let small = text.with(size: size.small, fill: palette.muted)
  block(above: 0pt, below: 0pt, breakable: false, width: 100%, {
    block(above: 0pt, below: 0pt, label(heading))
    set par(leading: 0.5em)
    grid(
      columns: (1fr, widths.date),
      column-gutter: _gutter,
      row-gutter: unit,
      grid.cell(inset: (bottom: unit / 2), stroke: (bottom: rule.signature), block(height: 5.5 * unit)),
      grid.cell(inset: (bottom: unit / 2), stroke: (bottom: rule.signature), align(bottom, date)),
      if _blank(signer) { small(labels.name) } else { breaking(signer) },
      small(labels.date),
    )
  })
}

/// A block for the bottom of the last page, `height` tall from the paper's bottom edge and as
/// wide as the paper, such as a payment slip. Its page prints no footer. End the page with it as
/// `#place(bottom, float: true, clearance: 9mm, kit.slip(..))`.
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

#let _heading(body) = text(size: size.small, weight: "semibold", overhang: false, body)

// The words of a column's heading, each as wide as the column must be to hold it. A no-break space
// keeps two of them one.
#let _heading-words(body) = {
  let plain(body) = {
    if type(body) == str { body } else if type(body) != content { "" } else if body.has("text") { body.text } else if body.has("children") {
      body.children.map(plain).join()
    } else if body.has("child") { plain(body.child) } else if body.has("body") { plain(body.body) } else { " " }
  }
  plain(body).split(regex("[ \\n]+"))
}

/// The line-items table. It repeats its headings on each page it runs to, never splits a row,
/// and keeps `closing` (the totals) and `foot` on one page with the last row. `summary` is a last
/// row under a strong rule, one cell for each column, for a sum under its own column.
#let items-table(rows, ..columns, summary: none, closing: none, foot: none) = {
  let columns = columns.pos()
  let summary = summary
  for (x, column) in columns.enumerate() {
    if column.figure == none { continue }
    let places = rows.enumerate().map(((i, row)) => _places((column.figure)(row, i)))
    let total = if summary != none { summary.at(x, default: none) }
    let most = calc.max(0, ..places, _places(total))
    columns.at(x).cell = (row, i) => _pointed((column.cell)(row, i), places.at(i), most)
    if total != none { summary.at(x) = _pointed(total, _places(total), most) }
  }
  let last = rows.len() - 1
  let headings = table.header(..columns.map(column => table.cell(inset: (left: if column.align == right { unit } else { 0pt }, top: 0pt, bottom: unit), _heading(column.heading))))
  let cells(i) = columns.enumerate().map(((x, column)) => block(breakable: false, {
    (column.cell)(rows.at(i), i)
    if i == last - 1 and x == 0 [#metadata(none) <billing-kit-lead>]
  }))
  let tabular = text.with(number-width: "tabular")
  let widths() = columns.enumerate().map(((x, column)) => if type(column.width) == fraction { column.width } else {
    let cells = range(rows.len()).map(i => measure(tabular((column.cell)(rows.at(i), i))).width)
    if summary != none { cells.push(measure(tabular(text(weight: "semibold", summary.at(x, default: none)))).width) }
    let words = _heading-words(column.heading).map(word => measure(_heading(word)).width)
    calc.max(
      if column.width == auto { 0pt } else { column.width },
      ..cells.map(width => width + 3 * unit),
      ..words.map(width => width + _gutter),
    )
  })
  // The number columns that close the table, the last three of them where there are more.
  let trailing(widths) = {
    let run = ()
    for (column, width) in columns.zip(widths).rev() {
      if column.align != right or type(width) == fraction or run.len() == 3 { break }
      run.push(width)
    }
    run.sum(default: 0pt)
  }
  let leaf(headed: true, summed: false, ..children) = context tabular(table(
    columns: widths(),
    align: (x, y) => columns.at(x).align + if headed and y == 0 { bottom } else { top },
    stroke: (_, y) => {
      let y = if headed { y } else { y + 1 }
      if summed and y == 2 { none } else if y == 0 or (summed and y == 1) { (bottom: rule.strong) } else { (bottom: rule.light) }
    },
    inset: (x: 0pt, y: 1.1 * unit),
    ..children,
  ))
  let sum-row = if summary != none and last >= 0 {
    columns.enumerate().map(((x, _)) => text(weight: "semibold", summary.at(x, default: none)))
  } else { () }
  let summed = sum-row.len() > 0

  context {
    let width = trailing(widths())
    if last >= 0 and width > aside { _aside.update(width) }
  }
  if last > 0 {
    block(above: 0pt, below: 0pt, leaf(headings, ..range(last).map(cells).flatten()))
  }
  layout(region => {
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
      if foot != none { block(width: 100%, above: 4 * unit, below: 0pt, foot) }
    }
    let whole = measure(end, width: region.width).height < region.height
    block(width: 100%, above: 0pt, below: 0pt, breakable: not whole, end)
  })
}

// Totals

/// One line of `totals`. `kind` is `plain`, `sum` (a sum on the way to another, or what is left
/// after one, under a hairline) or `total` (the figure the block comes to, under a strong rule).
#let total-row(name, value, kind: "plain") = (name: name, value: value, kind: kind)

/// Draws `draw(width)`, where `width` is what `totals` and `foot` take: `aside`, or the last three
/// number columns of the table above where they have grown past that. For a part of the plate's own
/// that stands on their line.
#let on-aside(draw) = context draw(_aside.get())

/// The totals block: `total-row`s, top to bottom. A `none` row is left out. At `width: auto`
/// it is `aside` wide, or as wide as the last three number columns of the table above it where
/// they have grown past that.
#let totals(..rows, width: auto) = context {
  set text(number-width: "tabular")
  let cells = rows.pos().filter(row => row != none).map(row => {
    if row.kind == "plain" { return (row.name, row.value) }
    let stroke = if row.kind == "total" { rule.strong } else { rule.light }
    (
      grid.cell(colspan: 2, line(length: 100%, stroke: stroke)),
      text(weight: "semibold", row.name),
      text(weight: "semibold", row.value),
    )
  })
  block(width: if width == auto { _aside.get() } else { width }, grid(
    columns: (1fr, auto),
    column-gutter: _gutter,
    align: (left + bottom, right + bottom),
    row-gutter: 1.25 * unit,
    ..cells.flatten(),
  ))
}

/// The rows of `totals` for what `sums` returned, printing only the rows that say something:
/// a subtotal where a discount or a tax follows it, a balance where something was paid.
/// The figure the document asks for stands under the strong rule: the balance where one is left, else the
/// total. A balance below zero is a credit, and one labelled `none` is left out. Spread it: `kit.totals(..kit.sum-rows(s, money))`.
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
  let open = received and sums.balance != 0
  (
    if sums.discount-rate != 0 or sums.tax-rate != 0 {
      total-row(labels.subtotal, _region(claims.amounts, format(sums.subtotal)))
    },
    if sums.discount-rate != 0 {
      total-row(labels.discount + rate("discount", sums.discount-rate), _region(claims.discount, format(-sums.discount)))
    },
    if sums.tax-rate != 0 {
      total-row(labels.tax + rate("tax", sums.tax-rate), _region(claims.tax, format(sums.tax)))
    },
    total-row(kind: if open { "sum" } else { "total" }, labels.total, _region(claims.amounts, format(sums.total))),
    if sums.paid != 0 {
      total-row(labels.paid, _region(claims.paid, format(-sums.paid)))
    },
    if sums.settlement != 0 {
      total-row(labels.settled, _region(claims.settled, format(-sums.settlement)))
    },
    if received and labels.balance != none {
      total-row(
        kind: if open { "total" } else { "sum" },
        if sums.balance < 0 { labels.credit } else { labels.balance },
        _region(claims.amounts, format(calc.abs(sums.balance))),
      )
    },
  )
}

/// The totals under several tax rates, for what `sums-by-rate` returned: the subtotal and the
/// discount where there is one, a line for each rate with its taxable amount and its tax, then the
/// total and what was paid. `label` prints a group's rate. `none-taxed` stands in the tax column
/// for a group no tax is added to. `headings` words the three columns (`rate`, `base`, `tax`) and,
/// with `sum`, labels the row that adds up several rates. `labels` and `claims` are those of `sum-rows`, and `..rows` are further `total-row`s after them.
#let taxed-totals(sums, format, ..rows, style: "en", label: auto, none-taxed: "–", headings: (:), labels: (:), claims: (:)) = {
  let headings = (rate: "Tax rate", base: "Taxable amount", tax: "Tax", sum: none) + headings
  let label = if label == auto { group => percent(group.rate, style: style) } else { label }
  let opens = (amounts: "items") + claims
  let printed = sum-rows(sums + (tax-rate: 0, settlement: 0), format, style: style, labels: labels, claims: claims).filter(row => row != none)
  let split = printed.position(row => row.kind in ("sum", "total"))
  let taxed(group, value) = if type(group.rate) in (int, float) { _region(opens.amounts, value) } else { none-taxed }
  if split > 0 {
    totals(..printed.slice(0, split))
    v(2 * unit, weak: true)
  }
  if sums.groups.len() > 0 {
    context block(width: _aside.get(), above: 0pt, below: 1.5 * unit, {
      set text(number-width: "tabular")
      // A label too wide for what the headings leave it takes its width from the middle column,
      // whose heading then breaks, as long as the amounts there still fit.
      let widest(..cells) = calc.max(0pt, ..cells.pos().map(cell => measure(cell).width))
      let bases = widest(..(..sums.groups.map(group => group.base), sums.base).map(format))
      let taxes = widest(_heading(headings.tax), ..(..sums.groups.map(group => group.tax), sums.tax).map(format))
      let labels = widest(..sums.groups.map(label))
      let room = _aside.get() - 2 * _gutter - taxes
      let crowded = labels > room - calc.max(bases, widest(_heading(headings.base)))
      grid(
        columns: if crowded and labels + bases <= room { (labels, 1fr, auto) } else { (1fr, auto, auto) },
        column-gutter: _gutter,
        row-gutter: 1.25 * unit,
        align: (x, y) => (if x == 0 { left } else { right }) + bottom,
        _heading(headings.rate), _heading(headings.base), _heading(headings.tax),
        grid.cell(colspan: 3, line(length: 100%, stroke: rule.light)),
        ..sums.groups.map(group => (label(group), _region(opens.amounts, format(group.base)), taxed(group, format(group.tax)))).flatten(),
        ..if sums.groups.len() > 1 {
          (
            grid.cell(colspan: 3, line(length: 100%, stroke: rule.light)),
            if headings.sum != none { text(size: size.small, fill: palette.muted, headings.sum) },
            _region(opens.amounts, format(sums.base)),
            _region(opens.amounts, format(sums.tax)),
          )
        },
      )
    })
  }
  totals(..printed.slice(split), ..rows)
}

/// What follows the last row of a table: a note on the left under `note-title`, the `totals`
/// on the right. Either may be blank.
#let closing(note: none, totals: none, note-title: "Notes") = grid(
  columns: (1fr, auto),
  column-gutter: 4 * unit,
  fact(note-title, note), totals,
)
