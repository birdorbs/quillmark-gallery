// The billing kit: one design for a business's paperwork, from quote to receipt.
// A plate sets the page with `sheet`, then builds it from the parts below, top to bottom:
// `band` holding `masthead` and `facts`, then `items-table` with its `closing` and `foot`.
// A name that opens with an underscore is the kit's own, and no plate calls it.

#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/money-kit:0.1.0": money, percent, quantity, round-money

// Palette

#let palette = (
  text: rgb("#1c2522"),
  accent: rgb("#2c5845"),
  cream: rgb("#f3efe6"),
  muted: rgb("#5c6460"),
  hairline: rgb("#d6cfc1"),
)

// Typefaces and the type scale

#let font = (serif: "Instrument Serif", sans: "Figtree")

#let size = (label: 7.5pt, small: 8.5pt, body: 9.5pt, lead: 15pt, name: 21pt, word: 28pt, figure: 38pt)

// Measures. Space between parts is a multiple of `unit`.

#let unit = 6pt
#let _gutter = 2 * unit
#let rule = (strong: 0.8pt + palette.text, light: 0.5pt + palette.hairline, signature: 0.5pt + palette.text)
#let _papers = (us_letter: "us-letter", a4: "a4")
#let _margins = (left: 0.8in, right: 0.8in, top: 0.7in, bottom: 0.65in)

// The page's grid. `aside` is the width of the three number columns of a line-items table;
// the totals, the second cell of the foot and the facts of the band all start on its left edge.
#let widths = (date: 0.9in, quantity: 0.7in, rate: 1.1in, amount: 1.3in, fact: 1.2in)
#let aside = widths.quantity + widths.rate + widths.amount
// `party-fixed` is the width `party` has beside a figure, for a row of facts without one.
#let tracks = (
  party: 1fr,
  party-fixed: 100% - aside - widths.fact - _gutter,
  fact: widths.fact - _gutter,
  figure: aside - widths.fact,
)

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

/// A tracked small-cap label, the kit's recurring device.
#let caps(body) = text(
  size: size.label,
  weight: "semibold",
  tracking: 0.12em,
  fill: palette.muted,
  number-width: "proportional",
  overhang: false,
  upper(body),
)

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
  block(above: 0pt, below: unit, caps(name))
  block(above: 0pt, below: 0pt, breaking(body))
}

/// Facts one under another in a single cell of `facts`. The blank ones are left out.
#let stacked(..cells) = {
  let cells = cells.pos().filter(cell => not _blank(cell))
  if cells.len() > 0 { stack(spacing: 2 * unit, ..cells) }
}

// The body at its own size where its cell is wide enough, else scaled down to the cell's width.
#let _fit(body) = layout(cell => {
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
/// fields at `keys` that the record has and that are filled, the address in `tone`.
#let party(record, keys: ("attention", "address", "tax_id"), tone: palette.muted) = {
  set par(leading: 0.55em)
  lines(
    if record.at("name", default: "") != "" { text(weight: "semibold", qm.ink(record, "name")) },
    ..keys
      .filter(key => record.at(key, default: "") != "")
      .map(key => if key == "address" { text(fill: tone, _trimmed(qm.ink(record, key))) } else { qm.ink(record, key) }),
  )
}

/// The first letters of the first two words of a name, for the monogram: `LP` for
/// Birdorbs Design Studio. Particles count as words, so van der Berg gives `VD`.
#let initials(name) = {
  if name == none { return "" }
  let letters = name.split(regex("\s+")).filter(word => word.find(regex("^[\p{L}\p{N}]")) != none).map(word => upper(word.clusters().first()))
  letters.slice(0, calc.min(2, letters.len())).join(default: "")
}

/// The headline figure of a document, such as the amount due: a label over the amount in the
/// serif, scaled down where its cell is narrower, with an optional line of small type beneath.
/// `none` where the figure is blank.
#let headline(name, body, note: none) = if not _blank(body) {
  block(above: 0pt, below: 1.5 * unit, caps(name))
  block(above: 0pt, below: 0pt, _fit(text(font: font.serif, size: size.figure, fill: palette.accent, body)))
  if not _blank(note) { block(above: 2 * unit, below: 0pt, text(size: size.small, fill: palette.muted, note)) }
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
  inset: (x: 1.5 * unit, y: 0.75 * unit),
  align(center, stack(
    spacing: 4pt,
    text(size: size.lead, weight: "bold", tracking: 0.22em, fill: tone, upper(word) + h(-0.22em)),
    ..if detail != none {
      (text(size: size.label, weight: "semibold", tracking: 0.14em, fill: tone, upper(detail) + h(-0.14em)),)
    },
  )),
))

// Page

/// Sets the page, the text and the document's title. Use it as `#show: kit.sheet.with(..)`.
/// `sender` and `running-title` print in the footer of every page, and in a header from the
/// second page on. `page-label` words the page count, which prints once there is a second page: in the
/// footer, or in the header of a page whose `slip` leaves it no footer.
/// `footer: false` prints no footer. `margin` overrides any side of the kit's margins.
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
  let slipped() = query(<billing-kit-slip>).any(mark => mark.location().page() == here().page())
  let count() = page-label(counter(page).display("1"), [#counter(page).final().first()])
  set document(title: title, author: if author == none or author == "" { () } else { author })
  set page(
    paper: _papers.at(paper, default: _papers.us_letter),
    margin: _margins + margin,
    header-ascent: 2 * unit,
    footer-descent: 3 * unit,
    header: context if here().page() > 1 {
      set text(size: size.small, fill: palette.muted)
      grid(
        columns: (1fr, auto),
        column-gutter: 4 * unit,
        align: (left + bottom, right + bottom),
        _fit(text(font: font.serif, size: size.lead, fill: palette.text, sender)),
        if slipped() [#running-title · #count()] else { running-title },
      )
      v(-unit / 2)
      line(length: 100%, stroke: rule.light)
    },
    footer: context {
      if not footer or slipped() { return }
      set text(size: size.label, fill: palette.muted)
      grid(
        columns: (1fr, auto, 1fr),
        column-gutter: 2 * unit,
        align: (left, center, right),
        _fit(sender),
        if counter(page).final().first() > 1 { count() },
        align(right, _fit(running-title)),
      )
    },
  )
  set text(font: font.sans, size: size.body, fill: palette.text, lang: lang, number-type: "lining")
  set par(leading: 0.6em, spacing: 0.9em)
  set strong(delta: 200)
  show heading: set text(size: size.body, weight: "semibold")
  show heading: set block(above: 2 * unit, below: unit)
  body
}

#let _band(body, depth: auto, below: 3 * unit) = context block(
  width: 100%,
  height: if depth == auto { auto } else { depth - page.margin.top },
  fill: palette.cream,
  outset: (left: page.margin.left, right: page.margin.right, top: page.margin.top),
  inset: (bottom: if depth == auto { 2.5 * unit } else { 0pt }),
  above: 0pt,
  below: below,
  body,
)

/// The cream field that opens the first page, bleeding to the top and side edges.
#let band(body) = _band(body)

// The sender's name at the head of the page. A word wider than its cell brings the whole name down
// to a size that holds it, no smaller than `size.body`, and breaks where even that is too wide.
#let _named(name) = layout(cell => {
  let name = text(font: font.serif, size: size.name, name)
  let widest(body) = measure({
    show " ": linebreak()
    body
  }).width
  // Also over a size the plate set inside the name.
  let forced(size, body) = {
    show text: set text(size: size)
    body
  }
  breaking(if widest(name) <= cell.width { name } else {
    let share = cell.width / widest(forced(size.name, name))
    forced(calc.max(size.body, calc.floor(size.name.pt() * share * 2) / 2 * 1pt), name)
  })
})

/// The head of the first page: a mark and the sender on the left, the document's word and
/// number on the right, the sender's `details` beneath on the left margin.
/// The monogram is drawn from `initials`. `mark` replaces it with a logo: a function that
/// takes `image`'s size arguments, such as `qm.image.with(d.from, "logo", decorative: true)`.
/// The logo is held inside 30 pt by 120 pt, and one wider than two and a half times its
/// height is a wordmark, which says the name, so the name is not printed beside it.
/// The word stands on the name's baseline.
/// A page with no word for its kind passes `none` for `word`, and has no heading.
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
      align(center + horizon, text(font: font.serif, size: size.lead, fill: palette.cream, baseline: -0.5pt, initials)),
    )
  }
  let title = if word == none [] else {
    show heading: set text(
      font: font.serif,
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
  let capital = measure(text(font: font.serif, size: size.name, top-edge: "cap-height", bottom-edge: "baseline")[H]).height
  let name = if not wordmark and not _blank(name) { _named(name) }
  let number = text(weight: "medium", tracking: 0.04em, number)
  grid(
    columns: (auto, 1fr, calc.max(measure(title).width, measure(number).width) + unit),
    column-gutter: (if badge != none and name != none { 2 * unit } else { 0pt }, 3 * unit),
    row-gutter: 2.25 * unit,
    align: (left + horizon, left + horizon, right + top),
    if badge != none { block(height: seat, align(horizon, badge)) },
    {
      set par(leading: 0.5em)
      name
    },
    block(height: seat, inset: (bottom: (seat - capital) / 2), align(bottom, title)),
    ..if not _blank(details) or not _blank(number) {
      (
        grid.cell(colspan: 2, align: left + top, text(size: size.small, fill: palette.muted, if not _blank(details) { breaking(details) })),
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
  block(above: 3 * unit, below: 0pt, grid(columns: widths, column-gutter: _gutter, ..cells))
}

/// The head of a page that travels in a window envelope: the band, cut off level with the
/// window, holding `head` (a `masthead`); under it the address where the window shows it, with
/// `return-line` in small type above it, and `beside` (a `facts` or a `stacked`) from the grid's
/// `aside` line. `window` overrides any measure of the window of DIN 5008 form B, each taken
/// from the paper's edges, so they hold under any `margin`. An address too tall for the window
/// is set smaller; one that is still too tall at seven tenths of its size prints whole, past
/// the window, and warns at `field`. `placed-band: true` prints the same page and sets the band
/// behind the head as a shape of its own, which Word keeps in its place.
#let window-head(head, address, return-line: none, beside: none, window: (:), field: "bill_to.address", placed-band: false) = {
  let window = _din-window + window
  if placed-band {
    context {
      place(top + left, dx: -page.margin.left, dy: -page.margin.top, pdf.artifact(rect(width: page.width, height: window.top, fill: palette.cream)))
      block(width: 100%, height: window.top - page.margin.top, above: 0pt, below: 0pt, head)
    }
  } else { _band(head, depth: window.top, below: 0pt) }
  context {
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
      let line = page.width - page.margin.left - page.margin.right
      calc.min(_aside.final(), line - x - width - _gutter)
    }
    let facing = block(width: room, align(left, beside))
    let reach = calc.max(measure(addressed).height, measure(facing).height)
    if warned { qm.warn(field, "This address is too tall for the envelope's window. Shorten it so it all shows.") }
    block(width: 100%, height: calc.max(window.height, window.lead + reach), above: 0pt, below: 4 * unit, {
      place(top + left, dx: x, dy: unit, block(width: width, {
        set text(size: size.label, fill: palette.muted)
        _fit(return-line)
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

/// The foot of the last page: labelled cells under a strong rule, as the table's headings stand over one. Blank cells are left
/// out, each with its column, and with no cell there is no foot. Two cells sit on the page's grid, the second on
/// the `aside` line; any other count shares the width, unless `columns` says otherwise.
/// `ruled: false` leaves the rule out, for a page that ends in lines to write on.
#let foot(..cells, columns: auto, ruled: true) = {
  let cells = cells.pos()
  let kept = range(cells.len()).filter(i => not _blank(cells.at(i)))
  let cells = kept.map(i => cells.at(i))
  if cells.len() == 0 { return }
  let columns = if type(columns) == array { kept.map(i => columns.at(i)) } else { columns }
  if ruled { line(length: 100%, stroke: rule.strong) }
  block(above: 2 * unit, below: 0pt, context {
    let paired = columns == auto and cells.len() == 2
    grid(
      columns: if paired { (1fr, _aside.get()) } else if columns == auto { (1fr,) * cells.len() } else { columns },
      column-gutter: if paired { 0pt } else { _gutter },
      ..if paired { (pad(right: _gutter, cells.first()), cells.last()) } else { cells },
    )
  })
}

/// A line to sign on under a label such as "Approved by": the signature over its rule beside
/// the day over another, and beneath them the signer's `name` and `title`. It is `none` where
/// `name` and `title` are both blank, so a blank document prints no line. `open: true` prints it
/// even so, for a signer the writer cannot name; pass whether the document has something to
/// sign, such as `d.items.len() > 0`. `labels` replaces the words under a rule nobody has
/// filled, `name` and `date`. It is as wide as its cell.
#let signature(label, name: none, title: none, date: none, open: false, labels: (:)) = {
  let signer = lines(
    if not _blank(name) { text(weight: "medium", name) },
    if not _blank(title) { text(size: size.small, fill: palette.muted, title) },
  )
  if _blank(signer) and not open { return }
  let labels = (name: "Name", date: "Date") + labels
  let small = text.with(size: size.small, fill: palette.muted)
  block(above: 0pt, below: 0pt, breakable: false, width: 100%, {
    block(above: 0pt, below: 0pt, caps(label))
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

// The words of a column's heading, each as wide as the column must be to hold it.
#let _heading-words(body) = {
  let plain(body) = {
    if type(body) == str { body } else if type(body) != content { "" } else if body.has("text") { body.text } else if body.has("children") {
      body.children.map(plain).join()
    } else if body.has("child") { plain(body.child) } else if body.has("body") { plain(body.body) } else { " " }
  }
  plain(body).split()
}

#let _few = 6

/// The line-items table. It repeats its headings on each page it runs to, never splits a row,
/// and keeps `closing` (the totals) on one page with the last row. `summary` is a last row
/// under a strong rule, one cell for each column, for a sum under its own column. `foot` and
/// `slip` are pinned to the bottom of the last page.
/// A table of `_few` rows or fewer, on a page without a slip, sets them wider apart; `airy` says
/// so either way.
#let items-table(rows, ..columns, summary: none, closing: none, foot: none, slip: none, airy: auto) = {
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
  let airy = if airy == auto { rows.len() <= _few and slip == none } else { airy }
  let last = rows.len() - 1
  let headings = table.header(..columns.map(column => table.cell(inset: (left: if column.align == right { unit } else { 0pt }, top: 0pt, bottom: 1.25 * unit), caps(column.heading))))
  let cells(i) = columns.enumerate().map(((x, column)) => block(breakable: false, {
    (column.cell)(rows.at(i), i)
    if i == last - 1 and x == 0 [#metadata(none) <billing-kit-lead>]
  }))
  let tabular = text.with(number-width: "tabular")
  let widths() = columns.enumerate().map(((x, column)) => if type(column.width) == fraction { column.width } else {
    let cells = range(rows.len()).map(i => measure(tabular((column.cell)(rows.at(i), i))).width)
    if summary != none { cells.push(measure(tabular(text(weight: "semibold", summary.at(x, default: none)))).width) }
    let words = _heading-words(column.heading).map(word => measure(caps(word)).width)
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
    align: (x, _) => columns.at(x).align,
    stroke: (_, y) => {
      let y = if headed { y } else { y + 1 }
      if summed and y == 2 { none } else if y == 0 or (summed and y == 1) { (bottom: rule.strong) } else { (bottom: rule.light) }
    },
    inset: (x: 0pt, y: if airy { 1.75 * unit } else { 1.25 * unit }),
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
    let pinned = if foot != none or slip != none {
      block(width: 100%, above: 0pt, below: 0pt, inset: (top: 2 * unit), breakable: false, {
        if foot != none { block(above: 0pt, below: 0pt, foot) }
        slip
      })
    }
    let reserve = if pinned == none { 0pt } else { measure(pinned, width: region.width).height }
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
      if closing != none { block(width: 100%, above: if airy { 3 * unit } else { 2 * unit }, below: 0pt, closing) }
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
/// discount), `sum` (a sum on the way to another, under a hairline), `total` (the figure the block
/// comes to, in the serif under a strong rule) or `due` (what is left after it, under a hairline).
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
    if row.kind == "total" {
      (
        grid.cell(colspan: 2, inset: (top: unit / 2), line(length: 100%, stroke: rule.strong)),
        grid.cell(inset: (bottom: unit / 2), text(font: font.serif, size: size.lead, row.name)),
        grid.cell(inset: (bottom: unit / 2), text(font: font.serif, size: size.lead, row.value)),
      )
    } else if row.kind in ("sum", "due") {
      (
        grid.cell(colspan: 2, line(length: 100%, stroke: rule.light)),
        text(weight: "semibold", row.name),
        text(weight: "semibold", fill: if row.kind == "due" { palette.accent } else { palette.text }, row.value),
      )
    } else if row.kind == "credit" {
      (text(fill: palette.accent, row.name), text(fill: palette.accent, row.value))
    } else {
      (text(fill: palette.muted, row.name), row.value)
    }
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
/// The figure the document asks for stands in the serif: the balance where one is left, else the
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
      total-row(kind: "credit", labels.discount + rate("discount", sums.discount-rate), _region(claims.discount, format(-sums.discount)))
    },
    if sums.tax-rate != 0 {
      total-row(labels.tax + rate("tax", sums.tax-rate), _region(claims.tax, format(sums.tax)))
    },
    total-row(kind: if open { "sum" } else { "total" }, labels.total, _region(claims.amounts, format(sums.total))),
    if sums.paid != 0 {
      total-row(kind: "credit", labels.paid, _region(claims.paid, format(-sums.paid)))
    },
    if sums.settlement != 0 {
      total-row(kind: "credit", labels.settled, _region(claims.settled, format(-sums.settlement)))
    },
    if received and labels.balance != none {
      total-row(
        kind: if open { "total" } else { "due" },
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
      grid(
        columns: (1fr, auto, auto),
        column-gutter: _gutter,
        row-gutter: 1.25 * unit,
        align: (x, y) => (if x == 0 { left } else { right }) + bottom,
        caps(headings.rate), caps(headings.base), caps(headings.tax),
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
/// on the right. Either may be blank. `room` is another `totals` whose height the block keeps
/// free, never printed: the tallest it could become, so that a change of status moves no page
/// break.
#let closing(note: none, totals: none, note-title: "Notes", room: none) = context grid(
  columns: (1fr, auto),
  column-gutter: 4 * unit,
  fact(note-title, note),
  if room == none { totals } else {
    block(height: calc.max(measure(room).height, measure(totals).height), breakable: false, totals)
  },
)
