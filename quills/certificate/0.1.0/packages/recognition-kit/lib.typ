// The recognition kit: one design for documents made one per name on a list.
// A plate sets the page with `sheet`, then draws a page for each row with `each-page` or a
// card with `each-card`, from `issuer`, `fit`, `write-on`, `signature` and `qr`.

#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/cards-kit:0.1.0" as _cards
#import _cards: card-grid, cell, cell-path, each-card, each-page, qr, qr-modules
#import "weave.typ": _around, _circle, _clearing, _picture, _quarter, _turn, _weave

// Palette. Each accent is a pair of inks: the first for the ornament and the display lines,
// the second for the one thread that runs through the ornament.

#let inks = (
  indigo: (first: rgb("#2a3170"), second: rgb("#b4553a")),
  forest: (first: rgb("#1d4d3c"), second: rgb("#a8762c")),
  oxblood: (first: rgb("#6e1f30"), second: rgb("#4b6b80")),
  graphite: (first: rgb("#2b2b30"), second: rgb("#8a8780")),
)
#let black = rgb("#1b1a20")
#let muted = rgb("#5c5a63")
#let rule = 0.5pt + rgb("#77747e")

// Typefaces and the type scale

#let display = "Fraunces 144pt"
#let serif = "Fraunces 9pt"
#let sans = "Archivo"

#let size = (label: 6.5pt, small: 8pt, body: 11.5pt, lead: 25pt, title: 30pt, name: 60pt)

// Paper

#let papers = (
  us_letter: (.._cards.papers.us_letter, date: "[month repr:long] [day padding:none], [year]"),
  a4: (.._cards.papers.a4, date: "[day padding:none] [month repr:long] [year]"),
)

#let _paper(id) = papers.at(id, default: papers.us_letter)

/// The two inks of an accent, `first` and `second`. An unknown accent reads as indigo.
#let pair(accent) = inks.at(accent, default: inks.indigo)

/// The pattern a date prints in on this paper: `March 12, 2026` on US Letter, `12 March 2026` on A4.
#let date-pattern(paper) = _paper(paper).date

// Text

#let _blank(value) = value == none or value == "" or value == [] or value == ()

/// A tracked small-cap label.
#let label(body, fill: muted) = text(
  font: sans,
  stretch: 125%,
  size: size.label,
  weight: "medium",
  tracking: 0.12em,
  fill: fill,
  upper(body),
)

/// Small type in the label face.
#let small(body, fill: muted) = text(font: sans, stretch: 125%, size: size.small, fill: fill, body)

/// One line of display type, at `size` where it fits `width` and smaller where it does not.
/// Below `least` it warns the schema field `field` with `warning`, and still fits.
#let fit(
  body,
  size: size.name,
  width: 100%,
  least: 18pt,
  field: none,
  warning: "This is too long to print at a readable size on one line. Shorten it.",
) = if not _blank(body) {
  layout(room => {
    let width = if type(width) == ratio { width * room.width } else { width }
    let set-in(size) = text(font: display, weight: "light", size: size, body)
    let natural = measure(set-in(size)).width
    let fitted = if natural > width { size * (width / natural) } else { size }
    if field != none and fitted < least { qm.warn(field, warning) }
    block(above: 0pt, below: 0pt, width: width, move(dx: -0.03 * fitted, set-in(fitted)))
  })
}

/// The document's title in the accent's ink, as its level-1 heading, on one line.
#let title(body, accent: "indigo") = if not _blank(body) {
  show heading: it => fit(text(fill: pair(accent).first, it.body), size: size.title)
  heading(level: 1, body)
}

/// A picture held inside `width` by `height`, its proportions kept. `draw` is a function of
/// named size arguments that returns the picture.
#let bounded(draw, width: 180pt, height: 40pt) = context {
  let tall = draw(height: height)
  if _blank(tall) { return }
  if measure(tall).width <= width { tall } else { draw(width: width) }
}

// The woven border and seal

#let _pt(length) = length / 1pt

#let _band = 8pt
#let _corner = 30pt

// The border's measures. The ring's radius is moved from the one asked for by a point or so,
// to where the ring holds a whole number of waves, a multiple of four, and the way round the
// page a whole number of the same waves. The threads then cross at the same places each time
// the line passes over itself.
#let _border-plan(width, height, corner: _corner, seal: none, wave: 25) = {
  let (w, h, c) = (_pt(width), _pt(height), _pt(corner))
  if seal == none {
    let around = 2 * (w + h) - 8 * c + _turn * c
    return (seal: none, waves: 4 * int(calc.round(around / wave / 4)))
  }
  let ring = 4 * int(calc.max(1, calc.round(_turn * _pt(seal) / wave / 4)))
  let fixed = 2 * (w + h) - 6 * c + 3 * _quarter * c
  let own = _turn - 2
  let waves = int(calc.round((fixed + own * _pt(seal)) / (_turn * _pt(seal)) * ring))
  (seal: fixed / (_turn * waves / ring - own), waves: waves)
}

/// The woven border of a page or a card, `width` by `height` to the middle of its band, which
/// reaches `band` to either side. `seal` is the radius of the ring the line closes in at the
/// lower right, or `none` for a plain corner. An ornament: a screen reader passes over it.
#let border(width, height, accent: "indigo", seal: none, band: _band, corner: _corner, wave: 25) = {
  let plan = _border-plan(width, height, corner: corner, seal: seal, wave: wave)
  let route = _around(_pt(width), _pt(height), _pt(corner), plan.seal)
  let tones = pair(accent)
  let bleed = _pt(band) + 1
  let threads(span) = (
    _weave(route, plan.waves, 6, _pt(band), 0.35, tones.first, span: span)
      + _weave(route, plan.waves, 2, 0.42 * _pt(band), 0.5, tones.second, span: span)
  )
  // Where the line turns into the ring it lies over itself, so that the two passes never mix
  // into one dark patch: down the right side and round to where the ring leaves the foot it is
  // on top, and its two ends tuck in beneath, stopping where only slivers would show.
  let drawing = if plan.seal == none { threads(auto) } else {
    let steps = 4 * plan.waves
    let clear = 2 * _pt(band) + 2.5
    let reach = calc.acos(calc.max(0, 1 - (clear + 2) / plan.seal)) / 1rad
    let tuck = 0.38
    let ring = route.length - _turn * plan.seal
    let step(at) = int(calc.round(at / route.length * steps))
    let over = (step(ring - plan.seal * calc.sin(reach)), step(ring + plan.seal * (_quarter + reach)))
    threads((step(plan.seal * tuck), over.first()))
    threads((over.last(), step(route.length - plan.seal * tuck)))
    _clearing(route, steps, clear, over)
    threads(over)
  }
  box(width: width, height: height, place(top + left, dx: -bleed * 1pt, dy: -bleed * 1pt, _picture(
    _pt(width),
    _pt(height),
    bleed,
    drawing,
  )))
}

/// A round ornament of woven threads, open at its centre. It names no authority: it is the
/// kit's decoration and not the seal of any body.
#let rosette(diameter, accent: "indigo") = {
  let radius = _pt(diameter) / 2
  let tones = pair(accent)
  let middle = radius * 0.55
  box(width: diameter, height: diameter, _picture(
    2 * radius,
    2 * radius,
    0,
    _weave(_circle(middle, radius, radius), 3, 28, radius - middle - 0.5, 0.3, tones.first, detail: 16)
      + _weave(_circle(radius * 0.23, radius, radius), 5, 6, radius * 0.1, 0.4, tones.second, detail: 16),
  ))
}

// Page

#let _frame = state("recognition-kit-frame", none)

/// Sets the page, the text and the document's title. Use it as `#show: kit.sheet.with(..)`.
/// `accent` is a key of `inks`. `frame` draws the woven border on every page: `"seal"` with
/// the ring at its lower right, `"plain"` without, `none` for no border. `margin` holds `x`,
/// `top` and `bottom`.
#let sheet(
  paper: "us_letter",
  landscape: false,
  title: none,
  author: none,
  lang: "en",
  accent: "indigo",
  frame: none,
  margin: (x: 84pt, top: 82pt, bottom: 70pt),
  body,
) = {
  let (width, height) = _paper(paper)
  if landscape { (width, height) = (height, width) }
  let inset = 34pt
  let seal = if frame == "seal" { 62pt }
  let across = (width - 2 * inset, height - 2 * inset)
  set document(title: title, author: if _blank(author) { () } else { author })
  set page(
    width: width,
    height: height,
    margin: margin,
    background: if frame != none {
      place(top + left, dx: inset, dy: inset, border(..across, accent: accent, seal: seal))
    },
  )
  if seal != none {
    let radius = _border-plan(..across, seal: seal).seal * 1pt
    _frame.update((
      right: margin.x - inset - radius,
      foot: margin.bottom - inset - radius,
      room: radius - _band,
    ))
  }
  set text(font: serif, weight: "light", size: size.body, fill: black, lang: lang, number-width: "proportional", hyphenate: false)
  set strong(delta: 300)
  set par(leading: 0.62em, spacing: 0.9em, justify: false)
  show heading: set block(above: 0pt, below: 0pt)
  // Neither face has the ʻokina, which is drawn as a left single quotation mark.
  show "ʻ": "‘"
  body
}

/// Places `body`, a function of the radius that is clear, in the middle of the page's seal.
/// It goes straight inside what `each-page` draws, whose block ends at the page's margins.
#let in-seal(body) = context {
  let seal = _frame.get()
  let drawn = body(seal.room)
  let extent = measure(drawn)
  place(bottom + right, dx: seal.right + extent.width / 2, dy: seal.foot + extent.height / 2, drawn)
}

/// A page in three parts: `head` at its top, `foot` at its bottom, and `body` a `gap` under the
/// head. `clear` is the least space over the foot, which leaves room to sign above its rules. A
/// body too tall for the space between is scaled down to it, and warns the schema field `field`
/// with `warning`.
#let parts(
  head: none,
  foot: none,
  gap: 34pt,
  clear: 20pt,
  field: none,
  warning: "There is too much text for the page, so it prints smaller. Shorten it.",
  body,
) = layout(area => {
  let tall(part) = measure(part, width: area.width).height
  let room = area.height - tall(head) - gap - clear - tall(foot)
  let height = tall(body)
  block(above: 0pt, below: gap, head)
  if height <= room { body } else {
    if field != none { qm.warn(field, warning) }
    let share = room / height
    scale(share * 100%, origin: top + left, reflow: true, block(width: area.width / share, body))
  }
  place(top + left, dy: area.height - tall(foot), block(width: area.width, foot))
})

// Parts of a page

#let _under(line) = {
  let (name, caption, note) = ("name", "caption", "note").map(key => line.at(key, default: none))
  if not _blank(name) {
    block(above: 0pt, below: 0pt, text(size: 10pt, name))
  } else if not _blank(caption) {
    block(above: 0pt, below: 0pt, label(caption))
  }
  if not _blank(note) { block(above: 5pt, below: 0pt, small(note)) }
}

/// A value over a rule, or the rule alone to write on by hand, with `caption` as a label under
/// it. `height` is the room above the rule, and `drop` how far the value stands off it.
#let write-on(value, caption: none, width: 100%, height: 40pt, drop: 5pt) = {
  block(width: width, height: height, above: 0pt, below: 0pt, stroke: (bottom: rule), inset: (bottom: drop), align(
    bottom + left,
    value,
  ))
  if not _blank(caption) { block(above: 7pt, below: 0pt, label(caption)) }
}

/// One entry of `sign-row`: a signature. `image` is a picture as the function `bounded`
/// takes; without one there is room to sign by hand. Without a name, `caption` says what the
/// rule is for.
#let signature(name: none, title: none, image: none, caption: [Signature]) = (
  value: if image != none { bounded(image, width: 120pt, height: 36pt) },
  name: name,
  caption: caption,
  note: title,
)

/// Rules side by side to sign and date on. Each entry is a `signature` or a dictionary of its
/// own: `value` over the rule, and under it `name` in the text face, or else `caption` as a
/// label, then `note` in small type. `under` is the least room below the rules, so that a row
/// of one line stands level with a row of two. The room to sign above them is the page's:
/// `parts` keeps it clear.
#let sign-row(..entries, columns: auto, gutter: 20pt, under: 31pt) = {
  let entries = entries.pos()
  let tracks = if columns == auto { (1fr,) * entries.len() } else { columns }
  // The space between two rules is a column of its own, which Word keeps as one.
  let spaced(cells) = cells.intersperse([])
  block(above: 0pt, below: 0pt, breakable: false, grid(
    columns: (..tracks.intersperse(gutter), 0pt),
    align: (_, y) => left + if y == 0 { bottom } else { top },
    ..spaced(entries.map(entry => grid.cell(
      stroke: (bottom: rule),
      inset: (bottom: 5pt),
      entry.at("value", default: none),
    ))),
    [],
    ..spaced(entries.map(entry => grid.cell(inset: (top: 7pt), _under(entry)))),
    block(height: under),
  ))
}

/// The issuing organisation: `mark`, a picture as the function `bounded` takes, or the `name`
/// in display type. A mark that is not a wordmark, less than two and a half times as wide as
/// it is tall, stands beside the name. With neither, a rule to write on over `caption`.
#let issuer(name: none, mark: none, caption: [Issued by], width: 300pt, height: 40pt) = context {
  let picture = if mark != none { bounded(mark, width: width, height: height) }
  let extent = measure(picture)
  let words = if not _blank(name) {
    set par(leading: 0.42em)
    text(font: display, weight: "light", size: 21pt, name)
  }
  if extent.height == 0pt {
    if words != none { block(above: 0pt, below: 0pt, width: width, words) } else {
      write-on(none, caption: caption, width: 0.6 * width, height: 24pt)
    }
  } else if words == none or extent.width > 2.5 * extent.height {
    picture
  } else {
    grid(columns: (auto, auto), column-gutter: 12pt, align: horizon, picture, words)
  }
}

// Verification

// A number as it goes into a web address: every byte but a letter, a digit or `-._~` escaped.
#let _escaped(text) = array(bytes(text)).map(byte => {
  let plain = byte < 128 and str.from-unicode(byte).match(regex("[A-Za-z0-9._~-]")) != none
  if plain { str.from-unicode(byte) } else { "%" + if byte < 16 { "0" } + upper(str(byte, base: 16)) }
}).join()

/// What a verification address prints as and links to for one row: `(words, link)`. Every
/// `{number}` in `address` becomes the row's `number`. `none` where there is no address, or
/// where it asks for a number the row has not got.
#let verification(address, number: none) = {
  if _blank(address) { return }
  let address = qm.str(address).trim()
  if address.contains("{number}") {
    if _blank(number) { return }
    address = address.replace("{number}", _escaped(qm.str(number).trim()))
  }
  let bare = address.replace(regex("^[a-zA-Z][a-zA-Z0-9+.-]*://"), "")
  (words: bare, link: if bare == address { "https://" + address } else { address })
}
