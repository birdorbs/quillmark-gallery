// The letter kit: one design for correspondence that fits a window envelope.
// A plate sets the page with `sheet`, then builds the letter top to bottom: `opening` holding
// `letterhead`, `address` and `aside`, then `salutation`, `subject`, and `body` holding the
// text with `sign-off`, `notes` and `postscript` after it.

#import "@local/quillmark-helper:0.2.0" as qm

// Palette

#let ink = rgb("#1f1d1c")
#let accent = rgb("#7b2d35")
#let muted = rgb("#5f5a56")
#let hairline = rgb("#bfb9b2")

// Typefaces and the type scale

#let serif = "Newsreader 16pt"
#let display = "Newsreader 72pt"
#let sans = "Hanken Grotesk"

#let size = (label: 7.5pt, small: 8pt, note: 10pt, body: 11pt, name: 26pt)

// Measures. `pitch` is the distance between baselines at each size. A line of text is as tall
// as its capitals, `cap` of its size, which is what turns a pitch into a `leading`.

#let cap = (serif: 0.67, sans: 0.7)
#let pitch = (small: 10.8pt, note: 12.5pt, body: 14.6pt)
#let leading = (
  small: pitch.small - cap.sans * size.small,
  note: pitch.note - cap.serif * size.note,
  body: pitch.body - cap.serif * size.body,
)
// `gap` is what separates two paragraphs beyond the space between lines.
#let gap = 0.5 * pitch.body
#let _between = leading.body + gap
#let rule = 0.5pt + hairline

// Paper and the window envelope
//
// Every length is measured from the sheet's top-left corner. `measure` is the text column,
// `aside` the narrow column to its right. `window` is where the address prints so that it
// shows through the envelope: `top` and `height` bound the address itself, `lead` is the band
// above it for a delivery notation, and `sender` the part of that band, at its top, for a
// return-address line. `body` is where the letter's text starts, clear of the window.
// `folds` are the fold marks and `punch` the centre for a two-hole punch.
//
// us_letter: a No. 10 envelope, 4 1/8 × 9 1/2 in, its window 1 1/8 × 4 1/2 in, 7/8 in from the
// left edge and 1/2 in from the bottom, around a sheet folded in thirds with the address
// facing out. The sheet has 1 in of play sideways and 11/24 in up and down, so the address
// keeps 1/8 in clear of the window's sides wherever the sheet sits, and shows whole where the
// sheet rests on its fold: five lines from 2 1/4 in. A notation takes the line above them.
// a4: the address field of DIN 5008 form B, 85 × 45 mm, 20 mm from the left and 45 mm from
// the top: 5 mm for the return address, 12.7 mm for notations and 27.3 mm for the address,
// the text set in 5 mm.
#let papers = (
  us_letter: (
    width: 8.5in,
    height: 11in,
    left: 1in,
    measure: 354pt,
    gutter: 24pt,
    aside: 112pt,
    top: 1in,
    bottom: 0.7in,
    head: 0.625in,
    window: (left: 1in, top: 2.25in, width: 3.25in, height: 0.875in, lead: 12.5pt, sender: 0pt),
    body: 3.375in,
    folds: (11in / 3, 22in / 3),
    punch: none,
    date: "[month repr:long] [day padding:none], [year]",
    mark: ":",
  ),
  a4: (
    width: 210mm,
    height: 297mm,
    left: 25mm,
    measure: 354pt,
    gutter: 24pt,
    aside: 170mm - 378pt,
    top: 1in,
    bottom: 18mm,
    head: 16mm,
    window: (left: 25mm, top: 62.7mm, width: 75mm, height: 27.3mm, lead: 17.7mm, sender: 5mm),
    body: 98.5mm,
    folds: (105mm, 210mm),
    punch: 148.5mm,
    date: "[day padding:none] [month repr:long] [year]",
    mark: ",",
  ),
)

/// The measures of a paper, by the `paper` enum's id. An unknown id reads as US Letter.
#let geometry(paper) = papers.at(paper, default: papers.us_letter)

/// The pattern a date prints in on this paper: `March 12, 2026` on US Letter, `12 March 2026` on A4.
#let date-pattern(paper) = geometry(paper).date

// Vocabulary: what each salutation and closing id prints.

#let salutations = (
  dear: "Dear",
  dear_sir_or_madam: "Dear Sir or Madam",
  to_whom_it_may_concern: "To Whom It May Concern",
)

#let closings = (
  sincerely: "Sincerely",
  yours_sincerely: "Yours sincerely",
  yours_faithfully: "Yours faithfully",
  yours_truly: "Yours truly",
  respectfully: "Respectfully",
  kind_regards: "Kind regards",
  best_regards: "Best regards",
  with_thanks: "With thanks",
)

// Content

#let _sequence = [#[a]#[b]].func()
#let _styled = [#set text(red); a].func()
#let _space = [ ].func()
#let _void = (_space, parbreak, linebreak, metadata)

// The pieces of `body` in order, sequences opened however deep they nest. An array is its
// members as paragraphs. Set rules stay on each piece they covered, and a labelled sequence
// stays whole, since a show rule may be waiting for it.
#let _flat(body) = {
  if type(body) == array { return body.map(_flat).filter(part => part != ()).intersperse(([#parbreak()],)).join(default: ()) }
  if body == none or body == "" { return () }
  if type(body) != content { return ([#body],) }
  if body.func() == _styled {
    return _flat(body.child).map(part => if part.func() in _void { part } else { _styled(part, body.styles) })
  }
  if body.func() != _sequence or body.has("label") { return (body,) }
  body.children.map(_flat).join(default: ())
}

// Whether a value prints nothing: unanswered, empty, or content holding neither.
#let _blank(value) = _flat(value).all(part => part.func() in _void)

// A `lines` field typed with a closing newline ends in a break, which would open a gap
// before whatever follows it.
#let _trimmed(body) = {
  if type(body) != content or not body.has("children") { return body }
  let children = body.children
  while children.len() > 0 and children.last().func() in (linebreak, parbreak, _space) {
    let _ = children.pop()
  }
  children.join()
}

// What `sheet` was given, for the components inside it.
#let _sheet = state("letter-kit-sheet", (paper: "us_letter", text: serif, label: sans))
#let _geometry() = geometry(_sheet.get().paper)

// More tracking than this copies out of some readers as a space between two letters.
#let _label-in(font, body, fill: muted) = text(
  font: font,
  size: size.label,
  weight: "medium",
  tracking: 0.09em,
  fill: fill,
  upper(body),
)

#let _small-in(font, body, fill: muted) = {
  set text(font: font, size: size.small, fill: fill)
  set par(leading: leading.small, spacing: leading.small)
  body
}

/// A tracked small-cap label in the label face, the kit's recurring device.
#let label(body, fill: muted) = context _label-in(_sheet.get().label, body, fill: fill)

// Small type in the label face: the letterhead's details and the return address.
#let small(body, fill: muted) = context _small-in(_sheet.get().label, body, fill: fill)

/// The parts that exist, one to a line. `none` where none does.
#let lines(..parts) = parts.pos().map(_trimmed).filter(part => not _blank(part)).join(linebreak())

/// A `lines` value as one line, its lines joined by `separator`.
#let inline(body, separator: [ · ]) = {
  let body = _trimmed(body)
  if type(body) != content or not body.has("children") { return body }
  body.children.map(child => if child.func() in (linebreak, parbreak) { separator } else { child }).join()
}

/// `body` for a column `width` wide, such as an email address. A word or a telephone number that
/// fits the column stays whole. A wider word breaks after its `@`, slashes and hyphens, a part of
/// it that is still too wide after its full stops, and what is wider yet anywhere.
#let held(body, width) = if not _blank(body) {
  let broken(word, marks) = if measure(word).width <= width { word } else if marks == () {
    word.clusters().map(letter => letter + box()).join()
  } else {
    let part = regex("[^" + marks.first() + "]*[" + marks.first() + "]*")
    word.matches(part).map(found => broken(found.text, marks.slice(1)) + box()).join()
  }
  show regex("\\S+"): word => context if measure(word).width <= width { word } else { broken(word.text, ("@/-", ".")) }
  show regex("[+(]?\\d[\\d() .-]{5,}\\d"): number => context {
    let fits = measure(number).width <= width
    show regex("[ -]"): mark => mark + if fits { hide(sym.wj) }
    number
  }
  body
}

/// A picture held inside a box of `width` by `height`, its proportions kept. `draw` is a
/// function of named size arguments that returns the picture: it is drawn at `height`, or at
/// `width` where that height would make it wider.
#let bounded(draw, width: 180pt, height: 44pt) = context {
  let tall = draw(height: height)
  if _blank(tall) { return }
  if measure(tall).width <= width { tall } else { draw(width: width) }
}

// Page

/// Sets the page, the text and the document's title. Use it as `#show: kit.sheet.with(..)`.
/// From the second page on, a header prints `running` with the page number, which
/// `page-label` words from the page and the count. `footer` prints at the foot of the first
/// page, where a page number joins it when the letter has more than one page. `continued`
/// prints centered under the text at the foot of every page that another follows. `fold-marks`
/// draws the paper's fold and punch marks at the left edge of the first page. `banner` prints
/// over `running` across the whole head of those later pages, in place of the hairline under
/// it. `text-font` and `label-font` replace the kit's faces.
#let sheet(
  paper: "us_letter",
  title: none,
  author: none,
  lang: "en",
  running: none,
  page-label: (page, pages) => [Page #page of #pages],
  footer: none,
  continued: none,
  fold-marks: false,
  banner: none,
  text-font: serif,
  label-font: sans,
  body,
) = {
  let g = geometry(paper)
  let across = g.measure + g.gutter + g.aside
  let small = _small-in.with(label-font)
  let numbered = context small(counter(page).display(page-label, both: true))
  set document(title: title, author: if _blank(author) { () } else { author })
  set page(
    width: g.width,
    height: g.height,
    margin: (left: g.left, right: g.width - g.left - g.measure, top: g.top, bottom: g.bottom),
    header-ascent: 0.3in,
    footer-descent: 13pt,
    header: context if here().page() > 1 {
      box(width: across, {
        if not _blank(banner) { block(above: 0pt, below: 8pt, banner) }
        grid(
          columns: (1fr, auto),
          column-gutter: 2em,
          align: (left + bottom, right + bottom),
          small(running), numbered,
        )
        if _blank(banner) {
          v(-5pt)
          line(length: 100%, stroke: rule)
        }
      })
    },
    footer: context {
      let pages = counter(page).final().first()
      if not _blank(continued) and here().page() < pages { place(top + center, continued) }
      if here().page() > 1 { return }
      if not _blank(footer) or pages > 1 {
        box(width: across, grid(
          columns: (1fr, auto),
          column-gutter: 2em,
          align: (left + bottom, right + bottom),
          small(footer),
          if pages > 1 { numbered },
        ))
      }
    },
    background: context if fold-marks and here().page() == 1 {
      for y in g.folds {
        place(top + left, dx: 5mm, dy: y, line(length: 3mm, stroke: 0.4pt + muted))
      }
      if g.punch != none {
        place(top + left, dx: 5mm, dy: g.punch, line(length: 5mm, stroke: 0.4pt + muted))
      }
    },
  )
  _sheet.update((paper: paper, text: text-font, label: label-font))
  set text(font: text-font, size: size.body, fill: ink, lang: lang, number-width: "proportional", hyphenate: false)
  set par(leading: leading.body, spacing: _between, justify: false)
  set strong(delta: 200)
  show heading: set text(size: size.body, weight: "semibold")
  show heading: set block(above: leading.body + 1.6 * gap, below: _between, sticky: true)
  show quote.where(block: true): it => block(above: _between, below: _between, inset: (x: 1.5em), emph(it.body))
  set list(marker: text(fill: muted)[–], indent: 0pt, body-indent: 0.7em, spacing: leading.body + 0.3 * gap)
  set enum(number-align: left + top, indent: 0pt, body-indent: 0.7em, spacing: leading.body + 0.3 * gap)
  set table(stroke: (_, y) => (bottom: rule), inset: (x: 0pt, y: 0.5em))
  // The space between columns is inside every cell but the last, so the rules end with the text.
  show table: it => {
    let sides = it.align
    let rightmost = if type(sides) == array { sides.last() } else if type(sides) == function { sides(it.columns.len() - 1, 1) } else { sides }
    layout(area => {
      let apart = 1.2em.to-absolute()
      let room = calc.max(0pt, area.width - measure(it).width - (it.columns.len() - 1) * apart)
      show table.cell: cell => if cell.x + cell.colspan < it.columns.len() { pad(right: apart, cell) } else if rightmost in (right, end) { pad(left: room, cell) } else { pad(right: room, cell) }
      it
    })
  }
  show table.cell.where(y: 0): set text(weight: "semibold")
  body
}

/// `body` across the text column and the narrow column together, for a table or a heading
/// that needs the whole width.
#let across(body) = context {
  let g = _geometry()
  block(width: g.measure + g.gutter + g.aside, above: _between, below: _between, body)
}

// The first page

/// The sender's identity across the head of the page: `name` as a wordmark over an optional
/// `tagline`, with `details` in the narrow column, an array of groups set apart. `mark` is a
/// logo, as the function `bounded` takes: it replaces the wordmark, and the name then opens
/// the details.
#let letterhead(name: none, tagline: none, mark: none, details: ()) = {
  let logo = if mark != none { bounded(mark) }
  let wordmark = if not _blank(name) {
    show "&": text.with(style: "italic", fill: accent)
    set par(leading: 0.34em)
    block(above: 0pt, below: 0pt, text(font: display, size: size.name, weight: "medium", name))
  }
  let strapline = if not _blank(tagline) {
    set par(leading: 0.55em)
    block(above: 10.5pt, below: 0pt, label(fill: accent, tagline))
  }
  let details = (if type(details) == array { details } else { (details,) }).map(_trimmed)
  context {
    let g = _geometry()
    let marked = mark != none and measure(logo).height > 0pt
    let plate = if marked { logo } else { wordmark + strapline }
    let groups = if marked {
      (lines(text(fill: ink, weight: "medium", name), tagline), ..details)
    } else { details }.filter(group => not _blank(group))
    [#metadata(measure(width: g.measure, plate).height)<letter-kit-nameplate>]
    block(width: g.measure + g.gutter + g.aside, above: 0pt, below: 0pt, grid(
      columns: (g.measure, 1fr),
      column-gutter: g.gutter,
      align: left + top,
      plate,
      groups.enumerate().map(((i, group)) => block(
        above: if i > 0 { leading.small + 4pt } else { 0pt },
        below: 0pt,
        held(small(group), g.aside),
      )).join(),
    ))
  }
}

// The body at the text's size where its column is wide enough, else in smaller type that fits,
// down to `least` of its size.
#let _fitted(body, least: 0.6) = layout(column => {
  let natural = measure(body).width
  if natural <= column.width { body } else {
    text(size: calc.max(least, 0.995 * column.width / natural) * 1em, body)
  }
})

/// The recipient's address, its parts one to a line, set to show through the paper's envelope
/// window. `notation` (a delivery or privacy line) prints above it, and `return-address`, its
/// lines run together, in small type at the foot of its own band on a paper whose window has
/// room. Where the address is taller than the window, the schema field `field` is warned with
/// `warning`, a function of the number of lines that fit.
#let address(
  ..parts,
  notation: none,
  return-address: none,
  field: none,
  warning: fit => "This is too tall for a window envelope, which shows " + str(fit) + " lines from the name down. If you post the letter in one, leave a line out or put two on one.",
) = context {
  let window = _geometry().window
  let noted(body) = {
    set text(size: size.note)
    set par(leading: leading.note, spacing: leading.note)
    body
  }
  let within = held(lines(..parts), window.width)
  if field != none and within != none and measure(noted(block(width: window.width, within))).height > window.height {
    qm.warn(field, warning(calc.floor((window.height + leading.note) / pitch.note)))
  }
  block(width: window.width, height: window.lead, above: 0pt, below: 0pt, {
    if window.sender > 0pt and not _blank(return-address) {
      block(width: 100%, height: window.sender, above: 0pt, below: 0pt, stroke: (bottom: rule), inset: (bottom: 3pt), {
        set text(font: _sheet.get().label, size: 6pt, fill: muted)
        set par(leading: 3pt)
        align(bottom, _fitted(inline(return-address), least: 0.8))
      })
    }
    if not _blank(notation) { place(bottom + left, dy: -leading.note - 1.5pt, label(fill: ink, notation)) }
  })
  noted(block(width: window.width, above: 0pt, below: 0pt, within))
}

/// One labelled line of `aside`: a reference, a file number. `none` where the value is blank.
#let reference(name, body) = if not _blank(body) { (name: name, body: body) }

/// The narrow column beside the address: the date, then `reference`s, on the lines of the
/// address. Each reference stands beside its label, one line of the address left empty over
/// the first. Where a value is too wide for that, every label stands over its value and a
/// value wider than the column prints smaller. Blank parts are left out.
#let aside(..parts) = {
  let parts = parts.pos().filter(part => part != none and (type(part) == dictionary or not _blank(part)))
  if parts.len() == 0 { return }
  let references = parts.filter(part => type(part) == dictionary)
  let others = parts.filter(part => type(part) != dictionary)
  let line = block.with(height: cap.serif * size.note, above: 0pt, below: 0pt)
  set text(size: size.note)
  set par(leading: leading.note, spacing: leading.note)
  layout(column => {
    let names = calc.max(0pt, ..references.map(part => measure(label(part.name)).width)) + 7pt
    let beside = references.all(part => names + measure(part.body).width <= column.width)
    stack(
      spacing: leading.note,
      ..others,
      ..if references.len() == 0 { () } else if beside {
        (
          if others.len() > 0 { leading.note + pitch.note },
          ..references.map(part => line({
            label(part.name)
            h(names - measure(label(part.name)).width)
            part.body
          })),
        ).filter(part => part != none)
      } else {
        references.map(part => (line(align(bottom, label(part.name))), line(_fitted(part.body)))).flatten()
      },
    )
  })
}

/// The head of the first page: `letterhead` at the top, `address` in the envelope window and
/// `aside` level with it in the narrow column, with the text starting under them. With neither
/// an address nor an aside, the text starts under the letterhead.
///
/// Nothing overlaps: tall details in the narrow column move the aside down and leave the
/// address in the window, and an address or an aside that runs long moves the text down. A
/// letterhead so tall on the left that the address leaves the window warns the schema field
/// `field` with `warning`. `nameplate` is the left part of a letterhead of your own, given again
/// so that its height alone counts where its right part is the taller.
#let opening(
  letterhead: none,
  nameplate: none,
  address: none,
  aside: none,
  field: none,
  warning: "This letterhead is so tall that it pushes the address out of the envelope's window. Shorten it.",
) = layout(page => {
  let g = _geometry()
  let window = g.window
  let head = block(width: g.measure + g.gutter + g.aside, letterhead)
  let beside = block(width: g.aside, aside)
  let tall = measure(head).height
  let started(foot, ..parts) = block(
    width: 100%,
    height: foot - _between - g.top,
    above: 0pt,
    below: _between,
    breakable: false,
    place(top + left, dy: g.head - g.top, head) + parts.pos().join(),
  )
  if _blank(address) and _blank(aside) { return started(calc.max(g.head + tall + 5 * gap, g.top + _between)) }
  let nameplates = query(<letter-kit-nameplate>)
  let nameplate = if nameplate != none { measure(width: g.measure, nameplate).height } else if nameplates.len() > 0 { nameplates.first().value } else { tall }
  let band = window.top - window.lead
  let over = calc.max(0pt, g.head + nameplate + gap - band)
  let dropped = pitch.note * calc.ceil(calc.max(0pt, g.head + tall + 2 * gap - window.top) / pitch.note)
  let reach = measure(address).height
  if field != none and over > 0pt and band + over + reach > window.top + window.height { qm.warn(field, warning) }
  started(
    calc.max(g.body, band + over + reach + 2 * gap, window.top + dropped + measure(beside).height + 2 * gap),
    place(top + left, dx: window.left - g.left, dy: band + over - g.top, address),
    place(top + left, dx: g.measure + g.gutter, dy: window.top + dropped - g.top, beside),
  )
})

// The letter

#let _word(words, id) = if type(id) == str { words.at(id, default: none) }

/// The greeting: `Dear Ms. Marchetti:`. `id` is a key of `words`, and `name` follows the word
/// for `dear`, which prints nothing without one. `mark` is the punctuation that ends it, by
/// default the paper's: a colon on US Letter, a comma on A4.
#let salutation(id, name: none, words: salutations, mark: auto) = {
  let word = _word(words, id)
  if word == none or (id == "dear" and _blank(name)) { return }
  block(above: _between, below: _between, {
    word
    if id == "dear" [ #name]
    if mark == auto { context _geometry().mark } else { mark }
  })
}

/// The subject line, a level-1 heading in the text's size.
#let subject(body) = if not _blank(body) {
  block(above: _between, below: _between, heading(level: 1, body))
}

/// The closing one empty line below the text, the space for a signature and the signer, kept on one page. `closing` is a
/// key of `words`, and `mark` the punctuation after it. `signature` is a picture of the
/// signature, as the function `bounded` takes, printed in the signing space.
#let sign-off(closing: "sincerely", name: none, title: none, signature: none, words: closings, mark: ",") = {
  let word = _word(words, closing)
  let space = 3 * pitch.body
  let signed = if signature != none { bounded(signature, width: 200pt, height: space - 15pt) }
  if word == none and _blank(name) and _blank(title) and signature == none { return }
  block(breakable: false, above: _between, below: 0pt, inset: (top: gap), {
    if word != none { block(above: 0pt, below: 0pt, word + mark) }
    if not _blank(name) or not _blank(title) or signature != none {
      block(above: 0pt, below: leading.body, height: space - leading.body, align(left + bottom, signed))
    }
    if not _blank(name) { block(above: 0pt, below: 0pt, name) }
    if not _blank(title) { block(above: leading.note + 1pt, below: 0pt, text(size: size.note, fill: muted, title)) }
  })
}

/// A block for the reader to sign and return: `statement`, then a rule to sign over with
/// `name` under it and a rule for the day, captioned `date`. `title` heads it as a label.
/// Without a name it prints nothing.
#let acceptance(statement, name: none, title: [Acceptance], date: [Date]) = if not _blank(name) {
  let line(caption) = block(above: 0pt, below: 0pt, width: 100%, stroke: (top: 0.5pt + ink), inset: (top: 5pt), {
    set text(size: size.note)
    caption
  })
  block(breakable: false, above: 2 * pitch.body, below: 0pt, {
    if not _blank(title) { block(above: 0pt, below: leading.body + 2pt, label(fill: accent, title)) }
    if not _blank(statement) { block(above: 0pt, below: 0pt, statement) }
    v(2.6 * pitch.body)
    grid(columns: (1fr, 0.42fr), column-gutter: 24pt, line(name), line(text(fill: muted, date)))
  })
}

/// One row of `notes`: a label and the array it heads, such as enclosures or copies. Blank
/// items are left out, and `none` is returned where nothing is left. `name` is content, or a
/// function of the number of items.
#let note(name, items) = {
  let items = (if type(items) == array { items } else { (items,) }).filter(item => not _blank(item))
  if items.len() > 0 { (name: if type(name) == function { name(items.len()) } else { name }, items: items) }
}

/// The lines under the signature: each `note`'s label beside its items, one to a line.
#let notes(..rows) = {
  let rows = rows.pos().filter(row => row != none)
  if rows.len() == 0 { return }
  set text(size: size.note)
  set par(leading: leading.note, spacing: leading.note)
  block(breakable: false, above: 2 * pitch.body, below: 0pt, grid(
    columns: (auto, 1fr),
    column-gutter: 1.2em,
    row-gutter: leading.note,
    align: left + top,
    ..rows.enumerate().map(((r, row)) => row.items.enumerate().map(((i, item)) => {
      let apart = if r > 0 and i == 0 { 5pt } else { 0pt }
      (
        grid.cell(inset: (top: apart + cap.serif * size.note - cap.sans * size.label), if i == 0 { label(row.name) }),
        grid.cell(inset: (top: apart), item),
      )
    })).flatten(),
  ))
}

/// A postscript under its `mark`, kept on one page.
#let postscript(body, mark: "P.S.") = if not _blank(body) {
  block(breakable: false, above: 1.5 * pitch.body, below: 0pt, grid(
    columns: (auto, 1fr),
    column-gutter: 0.6em,
    emph(mark),
    body,
  ))
}

// The ledger

/// One row of `ledger`: a label beside its value. `none` where the value is blank. `breakable`
/// lets the row run on over a page break, for a value that can be taller than a page. `ruled: false`
/// leaves out the hairline over the row, which joins it to the one before. `size` is the size of the
/// value's type, where it is not the text's, and sets the label on its baseline.
#let entry(name, value, breakable: false, ruled: true, size: size.body) = if not _blank(value) {
  (name: name, value: value, breakable: breakable, ruled: ruled, size: size)
}

/// Facts as ruled rows: each `entry`'s label in a column `names` wide, its value beside it on
/// the same baseline, hairlines between and around but over an `entry` that is not `ruled`. A row stays whole across a page break unless its
/// `entry` is `breakable`.
/// With no rows it prints nothing.
#let ledger(..rows, names: 72pt) = {
  let rows = rows.pos().filter(row => row != none)
  if rows.len() == 0 { return }
  let inset(row) = 6.5pt * (row.size / size.body)
  block(width: 100%, above: _between, below: _between, grid(
    columns: (names, 1fr),
    align: left + top,
    stroke: (_, y) => (
      top: if y == 0 or (y < rows.len() and rows.at(y).ruled) { rule },
      bottom: if y == rows.len() - 1 { rule },
    ),
    ..rows.map(row => (
      grid.cell(
        breakable: row.breakable,
        inset: (top: inset(row) + cap.serif * row.size - cap.sans * size.label, bottom: inset(row), right: 8pt),
        label(row.name),
      ),
      grid.cell(breakable: row.breakable, inset: (y: inset(row)), row.value),
    )).flatten(),
  ))
}

// The end of a letter
//
// The last lines of the text travel with the sign-off. A short last paragraph does so by being
// sticky. A longer one breaks in two: an empty float at the foot of its page takes the room
// that would let its last lines stay, so Typst breaks it there and the page is otherwise left
// to flow by itself.

#let _items = (list.item, enum.item, terms.item)
#let _blocks = (table, figure, quote, block, grid, stack, list, enum, terms, pad, align)

// `text` as its parts in order: `heading`, `prose`, `list` or `block`, each with its content.
#let _parts(text) = {
  let parts = ()
  let open = false
  for piece in _flat(text) {
    let bare = if piece.func() == _styled { piece.child } else { piece }
    let func = bare.func()
    let last = if parts.len() > 0 { parts.last().kind }
    if func in _void {
      if func == parbreak and last == "prose" { open = false }
      if parts.len() > 0 { parts.last().body += piece } else { parts.push((kind: "void", body: piece)) }
      continue
    }
    let kind = if func == heading { "heading" } else if func in _items { "list" } else if (
      func in _blocks and not (func == quote and not bare.block)
    ) { "block" } else { "prose" }
    if kind == last and (kind == "list" or (kind == "prose" and open)) {
      parts.last().body += piece
    } else {
      parts.push((kind: kind, body: piece))
    }
    open = kind == "prose"
  }
  parts
}

// The parts of the text from `start`, broken to suit the sign-off, then `after`, the ending.
#let _ended(parts, start, lead, after, height) = {
  let g = _geometry()
  let last = parts.len() - 1
  let joined(from, to) = parts.slice(from, to).map(part => part.body).join()
  let whole(part) = {
    let most = if part.kind == "block" { 8 } else { 3 }
    height(part.body) < (most + 0.3) * pitch.body
  }
  let kept(body) = block(sticky: true, breakable: false, above: _between, below: _between, body)
  let rest = after.slice(1)
  let together = rest.len() == 0 or height(rest.join()) <= 9 * pitch.body
  let signed = block(breakable: false, above: _between, below: 0pt, if together { after.join() } else { after.first() })

  // `split` is the part that breaks to follow the sign-off, where one is long enough to.
  let split = if not whole(parts.at(last)) { last } else if lead < last and not whole(parts.at(lead)) { lead }
  if split == none {
    joined(start, lead)
    for part in parts.slice(lead) { kept(part.body) }
  } else {
    let through = height(joined(start, split + 1))
    let follows = parts.slice(split + 1).map(part => kept(part.body)).join() + signed
    let tail = if height(parts.at(split).body) < 4.3 * pitch.body { 2 } else { 3 }
    let above = if start < split and parts.at(start).kind == "heading" { leading.body + 1.6 * gap } else { _between }
    let y = here().position().y
    let room = g.height - g.bottom - y - above
    let full = g.height - g.bottom - g.top
    let needs = height(follows) + _between
    let stays = through - (tail - 0.4) * pitch.body
    let over = calc.rem(calc.max(0pt, through - room) / 1pt, full / 1pt) * 1pt
    let spare = if through <= room and through + needs <= room {
      0pt
    } else if through > room and over + needs > full {
      full - over + tail * pitch.body
    } else {
      room - stays
    }
    if spare > 0pt and room - spare > pitch.body {
      place(bottom, float: true, clearance: 0pt, block(width: 100%, height: spare))
    }
    joined(start, split + 1)
    for part in parts.slice(split + 1) { kept(part.body) }
  }
  signed
  if not together { rest.join() }
}

/// The letter's text, then the parts that end it: `sign-off`, then `acceptance`, `notes`,
/// `postscript`. `text` is content or an array of paragraphs, its blank members left out.
/// Without text the first part, the sign-off, is left out too, and the rest print if they hold
/// anything.
///
/// The sign-off never opens a page alone: a last paragraph of up to three lines moves over
/// with it whole, bringing the end of the paragraph before if it is a single line, and a longer
/// one breaks so that its last two or three lines do. A heading goes with its paragraph, and a
/// short closing list or table with the line that leads into it. The other ending parts stay
/// with the sign-off while they are short together. Use it at the top level of the plate, not
/// inside a block.
#let body(text, ..ending) = {
  let ending = ending.pos()
  if _blank(text) { return ending.slice(calc.min(1, ending.len())).join() }
  let parts = _parts(text)
  let after = ending.filter(part => not _blank(part))
  if after.len() == 0 { return parts.map(part => part.body).join() }

  let last = parts.len() - 1
  let joined(from, to) = parts.slice(from, to).map(part => part.body).join()
  let height(body) = measure(width: _geometry().measure, body).height

  // `lead` is the part that has to come along with the last: the paragraph that leads into a
  // list or a table, or the one before a last paragraph of a single line.
  let started = calc.max(0, last - 1)
  while started > 0 and parts.at(started - 1).kind == "heading" { started -= 1 }
  joined(0, started)
  context {
    let final = parts.at(last)
    let before = if last > 0 { parts.at(last - 1).kind }
    let led = if final.kind == "prose" {
      before in ("prose", "list") and height(final.body) < 1.3 * pitch.body
    } else { before == "prose" }
    let lead = if led { last - 1 } else { last }
    let start = lead
    while start > started and parts.at(start - 1).kind == "heading" { start -= 1 }
    joined(started, start)
    context _ended(parts, start, lead, after, height)
  }
}
