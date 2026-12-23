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

#let size = (label: 6.6pt, small: 7.8pt, note: 10pt, body: 11pt, name: 22pt)

// Measures. `pitch` is the distance between baselines at each size. A line of text is as tall
// as its capitals, `cap` of its size, which is what turns a pitch into a `leading`.

#let cap = (serif: 0.67, sans: 0.7)
#let pitch = (small: 10.8pt, note: 12.5pt, body: 15.4pt)
#let leading = (
  small: pitch.small - cap.sans * size.small,
  note: pitch.note - cap.serif * size.note,
  body: pitch.body - cap.serif * size.body,
)
#let gap = 0.6 * pitch.body
#let rule = 0.5pt + hairline
#let margins = (top: 1in, bottom: 1in)

// Paper and the window envelope
//
// Every length is measured from the sheet's top-left corner. `measure` is the text column,
// `aside` the narrow column to its right. `window` is where the address prints so that it
// shows through the envelope: `top` and `height` bound the address itself, `lead` is the band
// above it for a delivery notation, and `sender` the part of that band, at its top, for a
// return-address line.
// `body` is where the letter's text starts, below the first of `folds`. `punch` is the centre
// for a two-hole punch.
//
// us_letter: a No. 10 envelope, 4 1/8 × 9 1/2 in, with the standard window, 1 1/8 × 4 1/2 in,
// 7/8 in from the left edge and 1/2 in from the bottom, around a sheet folded in thirds. The
// sheet has 1 in of play sideways and 11/24 in up and down, so the address keeps 1/8 in clear
// of the window's sides wherever the sheet sits, and of its top and bottom where the sheet
// rests on its fold at the bottom of the envelope: five lines from 2 1/4 in. A notation takes
// the line above them, which shows there too.
// a4: DIN 5008 form B, for DL and C6/5 envelopes with the DIN 680 window, 45 × 90 mm, 20 mm
// from the left edge and 15 mm from the bottom. The address field is 85 × 45 mm, 20 mm from
// the left and 45 mm from the top: 5 mm for the return address, 12.7 mm for notations and
// 27.3 mm for the address, the text set in 5 mm.
#let papers = (
  us_letter: (
    width: 8.5in,
    height: 11in,
    left: 1in,
    measure: 333pt,
    gutter: 27pt,
    aside: 126pt,
    head: 0.625in,
    window: (left: 1in, top: 2.25in, width: 3.25in, height: 0.875in, lead: 12.5pt, sender: 0pt),
    body: 3.75in,
    folds: (11in / 3, 22in / 3),
    punch: none,
    date: "[month repr:long] [day padding:none], [year]",
  ),
  a4: (
    width: 210mm,
    height: 297mm,
    left: 25mm,
    measure: 333pt,
    gutter: 27pt,
    aside: 167mm - 360pt,
    head: 16mm,
    window: (left: 25mm, top: 62.7mm, width: 75mm, height: 27.3mm, lead: 17.7mm, sender: 5mm),
    body: 107.5mm,
    folds: (105mm, 210mm),
    punch: 148.5mm,
    date: "[day padding:none] [month repr:long] [year]",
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
  to_whom_it_may_concern: "To whom it may concern",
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

// Text

#let _faces = state("letter-kit-faces", (text: serif, label: sans))

#let _blank(value) = value == none or value == "" or value == [] or value == ()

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

#let _label-in(font, body, fill: muted) = text(
  font: font,
  size: size.label,
  weight: "medium",
  tracking: 0.11em,
  fill: fill,
  upper(body),
)

#let _small-in(font, body, fill: muted) = {
  set text(font: font, size: size.small, fill: fill)
  set par(leading: leading.small, spacing: leading.small)
  body
}

/// A tracked small-cap label in the label face, the kit's recurring device.
#let label(body, fill: muted) = context _label-in(_faces.get().label, body, fill: fill)

// Small type in the label face: the letterhead's details and the return address.
#let small(body, fill: muted) = context _small-in(_faces.get().label, body, fill: fill)

/// The parts that exist, one to a line. `none` where none does.
#let lines(..parts) = parts.pos().map(_trimmed).filter(part => not _blank(part)).join(linebreak())

/// A `lines` value as one line, its lines joined by `separator`.
#let inline(body, separator: [ · ]) = {
  let body = _trimmed(body)
  if type(body) != content or not body.has("children") { return body }
  body.children.map(child => if child.func() in (linebreak, parbreak) { separator } else { child }).join()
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
/// page, where a page number joins it when the letter has more than one page. `fold-marks`
/// draws the paper's fold and punch marks at the left edge of the first page. `text-font` and
/// `label-font` replace the kit's faces.
#let sheet(
  paper: "us_letter",
  title: none,
  author: none,
  lang: "en",
  running: none,
  page-label: (page, pages) => [Page #page of #pages],
  footer: none,
  fold-marks: false,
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
    margin: (left: g.left, right: g.width - g.left - g.measure, top: margins.top, bottom: margins.bottom),
    header-ascent: 0.3in,
    footer-descent: 0.3in,
    header: context if here().page() > 1 {
      box(width: across, {
        grid(
          columns: (1fr, auto),
          column-gutter: 2em,
          align: (left + bottom, right + bottom),
          small(running), numbered,
        )
        v(-5pt)
        line(length: 100%, stroke: rule)
      })
    },
    footer: context if here().page() == 1 {
      let pages = counter(page).final().first()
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
  _faces.update((text: text-font, label: label-font))
  set text(font: text-font, size: size.body, fill: ink, lang: lang, number-width: "proportional", hyphenate: false)
  set par(leading: leading.body, spacing: leading.body + gap, justify: false)
  set strong(delta: 200)
  show heading: set text(size: size.body, weight: "semibold")
  show heading: set block(above: leading.body + 1.6 * gap, below: leading.body + gap, sticky: true)
  show quote.where(block: true): it => pad(left: 1.5em, right: 1.5em, emph(it.body))
  set list(marker: text(fill: muted)[–], indent: 0pt, body-indent: 0.7em, spacing: leading.body + 0.3 * gap)
  set enum(indent: 0pt, body-indent: 0.7em, spacing: leading.body + 0.3 * gap)
  set table(stroke: (_, y) => (bottom: rule), inset: (left: 0pt, right: 1.2em, y: 0.5em))
  body
}

// The first page

/// The sender's identity across the head of the first page: `name` as a wordmark over an
/// optional `tagline`, with `details` in the narrow column, an array of groups set apart.
/// `mark` is a logo, as the function `bounded` takes: it replaces the wordmark, and the name
/// then opens the details.
#let letterhead(name: none, tagline: none, mark: none, details: ()) = {
  let logo = if mark != none { bounded(mark) }
  let wordmark = if not _blank(name) {
    show "&": text.with(style: "italic", fill: accent)
    set par(leading: 0.34em)
    block(above: 0pt, below: 0pt, text(font: display, size: size.name, weight: "medium", name))
  }
  let strapline = if not _blank(tagline) {
    set par(leading: 0.55em)
    block(above: 9pt, below: 0pt, label(fill: accent, tagline))
  }
  let details = (if type(details) == array { details } else { (details,) }).map(_trimmed).filter(group => not _blank(group))
  context {
    let marked = mark != none and measure(logo).height > 0pt
    let groups = if marked {
      (lines(text(fill: ink, weight: "medium", name), tagline), ..details)
    } else { details }.filter(group => not _blank(group))
    grid(
      columns: (papers.us_letter.measure, 1fr),
      column-gutter: papers.us_letter.gutter,
      align: left + top,
      if marked { logo } else { wordmark + strapline },
      {
        show regex("[@/]\\b"): it => it + sym.zws
        groups.enumerate().map(((i, group)) => block(above: if i > 0 { leading.small + 4pt } else { 0pt }, below: 0pt, small(group))).join()
      },
    )
  }
}

/// The recipient's address, its parts one to a line, set to show through the paper's envelope
/// window. `notation` (a delivery or privacy line) prints above it, and `return-address`, its
/// lines run together, in small type at the window's top edge on a paper whose window has room. Where the address is
/// taller than the window, the schema field `field` is warned with `warning`, a function of
/// the number of lines that fit.
#let address(
  ..parts,
  paper: "us_letter",
  notation: none,
  return-address: none,
  field: none,
  warning: fit => "This address is too tall for the envelope's window. Shorten it to " + str(fit) + " lines.",
) = context {
  let window = geometry(paper).window
  let noted(body) = {
    set text(size: size.note)
    set par(leading: leading.note, spacing: leading.note)
    body
  }
  let within = lines(..parts)
  if field != none and within != none and measure(noted(block(width: window.width, within))).height > window.height {
    qm.warn(field, warning(calc.floor((window.height + leading.note) / pitch.note)))
  }
  block(width: window.width, height: window.lead, above: 0pt, below: 0pt, {
    if window.sender > 0pt and not _blank(return-address) {
      block(width: 100%, above: 0pt, below: 0pt, stroke: (bottom: rule), inset: (bottom: 3pt), {
        set text(font: _faces.get().label, size: 6pt, fill: muted)
        set par(leading: 3pt)
        inline(return-address)
      })
    }
    if not _blank(notation) { place(bottom + left, dy: -leading.note, label(fill: ink, notation)) }
  })
  noted(block(width: window.width, above: 0pt, below: 0pt, within))
}

// The body at the text's size where its column is wide enough, else in smaller type that fits.
#let _fitted(body) = layout(column => {
  let natural = measure(body).width
  if natural <= column.width { body } else {
    text(size: calc.max(0.6, column.width / natural) * 1em, body)
  }
})

/// One labelled line of `aside`: a reference, a file number. `none` where the value is blank.
/// A value wider than the column prints smaller.
#let reference(name, body) = if not _blank(body) {
  block(above: 0pt, below: 0pt, {
    block(above: 0pt, below: 4.5pt, label(name))
    block(above: 0pt, below: 0pt, _fitted(body))
  })
}

/// The narrow column beside the address: the date, then `reference`s. Blank parts are left out.
#let aside(..parts) = {
  set text(size: size.note)
  set par(leading: leading.note, spacing: leading.note)
  stack(spacing: 11pt, ..parts.pos().filter(part => not _blank(part)))
}

/// The head of the first page: `letterhead` at the top, `address` in the envelope window and
/// `aside` level with it in the narrow column. The text starts below the first fold. A
/// letterhead too tall for its place moves the rest down, and an address or aside that runs
/// past the fold moves the text down.
#let opening(paper: "us_letter", letterhead: none, address: none, aside: none) = layout(page => {
  let g = geometry(paper)
  let window = g.window
  let across = g.measure + g.gutter + g.aside
  let head = block(width: across, letterhead)
  let beside = block(width: g.aside, aside)
  let over = calc.max(0pt, g.head + measure(head).height + gap - (window.top - window.lead))
  let foot = calc.max(
    window.top - window.lead + measure(address).height,
    window.top + measure(beside).height,
  ) + over + 2 * gap
  block(width: 100%, height: calc.max(g.body + over, foot) - margins.top, above: 0pt, below: 0pt, breakable: false, {
    place(top + left, dy: g.head - margins.top, head)
    place(top + left, dx: window.left - g.left, dy: window.top - window.lead - margins.top + over, address)
    place(top + left, dx: g.measure + g.gutter, dy: window.top - margins.top + over, beside)
  })
})

// The letter

/// The greeting: `Dear Ms. Marchetti,`. `id` is a key of `words`, and `name` follows the word
/// for `dear`, which prints nothing without one. `mark` is the punctuation that ends it.
#let salutation(id, name: none, words: salutations, mark: ",") = {
  let word = words.at(id, default: none)
  if word == none or (id == "dear" and _blank(name)) { return }
  block(above: 0pt, below: leading.body + gap, {
    word
    if id == "dear" [ #name]
    mark
  })
}

/// The subject line, a level-1 heading in the text's size.
#let subject(body) = if not _blank(body) {
  block(above: 0pt, below: leading.body + gap, heading(level: 1, body))
}

/// The closing, the space for a signature and the signer, kept on one page. `closing` is a
/// key of `words`, and `mark` the punctuation after it. `signature` is a picture of the
/// signature, as the function `bounded` takes, printed in the signing space.
#let sign-off(closing: "sincerely", name: none, title: none, signature: none, words: closings, mark: ",") = {
  let word = words.at(closing, default: none)
  let space = 3 * pitch.body
  let signed = if signature != none { bounded(signature, width: 200pt, height: space - 12pt) }
  if word == none and _blank(name) and signature == none { return }
  block(breakable: false, above: leading.body + gap, below: 0pt, {
    if word != none { block(above: 0pt, below: 0pt, word + mark) }
    if not _blank(name) or signature != none {
      block(above: 0pt, below: leading.body, height: space - leading.body, align(left + bottom, signed))
    }
    if not _blank(name) { block(above: 0pt, below: 0pt, name) }
    if not _blank(title) { block(above: leading.note + 1pt, below: 0pt, text(size: size.note, fill: muted, title)) }
  })
}

/// One row of `notes`: a label and what it lists, such as enclosures or copies. `none` where
/// the list is empty.
#let note(name, items) = if not _blank(items) { (name: name, items: items) }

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

// The last paragraph of a text, apart from what comes before it.
#let _last-paragraph(body) = {
  if type(body) != content or not body.has("children") { return (none, body) }
  let children = body.children
  while children.len() > 0 and children.last().func() in (parbreak, [ ].func()) {
    let _ = children.pop()
  }
  let cut = children.len()
  while cut > 0 and children.at(cut - 1).func() != parbreak { cut -= 1 }
  (children.slice(0, cut).join(), children.slice(cut).join())
}

/// The letter's text, then the parts that end it: `sign-off`, `notes`, `postscript`. The first
/// part never opens a page: where it would, the text's last paragraph moves over with it. The
/// parts after it stay with it while they are short, and with each other where they are not.
#let body(text, ..ending) = {
  let parts = ending.pos().filter(part => not _blank(part))
  if _blank(text) or parts.len() == 0 { return text + parts.join() }
  let (before, last) = _last-paragraph(text)
  let spacing = leading.body + gap
  before
  block(height: 0pt, above: spacing, below: 0pt)[#metadata(none)<letter-kit-ending>]
  block(above: 0pt, below: 0pt, layout(column => context {
    let mark = query(selector(<letter-kit-ending>).before(here())).last().location().position()
    let room = page.height - margins.bottom - mark.y
    let height(body) = measure(width: column.width, body).height
    let after = parts.slice(1).join()
    let kept = if after == none or height(after) > 8 * pitch.body { parts.first() } else { parts.join() }
    let paragraph = height(last)
    if paragraph <= room and room < paragraph + spacing + height(kept) {
      block(breakable: false, above: 0pt, last + kept)
    } else {
      last
      kept
    }
    if kept == parts.first() and after != none {
      {
        set block(sticky: true)
        parts.slice(1, -1).join()
      }
      parts.last()
    }
  }))
}
