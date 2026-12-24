// The recognition kit: one design for documents made one per name on a list.
// A plate sets the page with `sheet`, then draws a page for each row with `each-page` or a
// card with `each-card`, from `issuer`, `fit`, `write-on`, `signature` and `qr`.

#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/cards-kit:0.1.0" as _cards
#import _cards: card-grid, cell-path, each-card, each-page, qr, qr-modules
#import "weave.typ": _around, _circle, _cut-corners, _looped, _picture, _turn, _walk, _weave

// Palette. Each accent is a pair of inks: the first for the ornament and the display lines,
// the second for the one thread that runs through the ornament.

#let inks = (
  indigo: (first: rgb("#2a3170"), second: rgb("#b4553a")),
  forest: (first: rgb("#1d4d3c"), second: rgb("#a8762c")),
  oxblood: (first: rgb("#6e1f30"), second: rgb("#4b6b80")),
  graphite: (first: rgb("#2b2b30"), second: rgb("#8a8780")),
  bronze: (first: rgb("#7b5518"), second: rgb("#24506b")),
)
#let black = rgb("#1b1a20")
#let muted = rgb("#5c5a63")
#let rule = 0.5pt + rgb("#77747e")

// Typefaces and the type scale

// The display face's optical cuts, each from the size down to which its hairlines hold a
// quarter of a point or more in print.
#let cuts = (
  (from: 40pt, font: "Fraunces 144pt"),
  (from: 20pt, font: "Fraunces 72pt"),
  (from: 0pt, font: "Fraunces 9pt"),
)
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

// Refuses a line break after whatever `marks` matches. Hidden text is in neither the PDF's text
// nor Word's, so the words copy out as typed; a box would change their hyphens in Word.
#let _bound(marks, body) = {
  show regex(marks): it => it + hide(text(tracking: 0pt, sym.wj))
  body
}

/// A few words that stay on one line, such as a telephone number or a street address, and copy
/// out as typed.
#let unbroken(body) = _bound("[\\s/?–—-]", body)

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
#let small(body, fill: muted, size: size.small) = text(font: sans, stretch: 125%, size: size, fill: fill, body)

/// What a row prints under `key`, as the cards kit's `cell` does, without the spaces round a name
/// pasted from a spreadsheet, which would push it off its edge.
#let cell(row, key, ..pattern) = {
  let value = if row != none { row.at(key) }
  if _blank(value) { return }
  if type(value) != datetime {
    let typed = qm.str(value)
    if typed != typed.trim() { return qm.region(cell-path(row, key), _cards.curled(typed.trim())) }
  }
  _cards.cell(row, key, ..pattern)
}

/// Display type at `size`, in the cut that is made for it.
#let display(body, size: size.title) = text(
  font: cuts.find(cut => size >= cut.from).font,
  weight: "light",
  size: size,
  body,
)

// The largest size, no larger than `size`, at which `body` fits `width` in one line or, with
// `lines: 2`, in two of about one length. Also the width those lines take.
#let _fitted(body, size, width, lines, word: "\\S+") = {
  let above = size
  for cut in cuts {
    // Measured at one size, since a line's breaks do not change with it.
    let trial = 40pt
    let set-in(body) = text(font: cut.font, weight: "light", size: trial, body)
    let extent = measure(set-in(body)).width
    if lines > 1 {
      let two = measure(set-in({ [A]; linebreak(); [A] })).height + 1pt
      // A measured width hides what runs past it, so the longest word bounds it from below.
      let words = measure({
        show regex(word): it => it + linebreak()
        set-in(body)
      }).width
      let (low, high) = (calc.min(extent, calc.max(extent / 2, words + 0.5pt)), extent)
      for _ in range(9) {
        let middle = (low + high) / 2
        if measure(set-in(body), width: middle).height > two { low = middle } else { high = middle }
      }
      extent = high
    }
    let fits = if extent > 0pt { calc.min(size, above, trial * (width / extent)) } else { size }
    if fits >= cut.from { return (size: fits, extent: extent * (fits / trial)) }
    above = cut.from
  }
}

/// Display type on one line, at `size` or smaller where it is too long for `width`. With
/// `lines: 2`, text that would fall under the share `fold` of `size` goes on two lines of about
/// one length instead, at that share or smaller. Under the size `least` it warns the schema field
/// `field` with `warning`, and still fits. `align` is `left`, `center` or `right`.
#let fit(
  body,
  size: size.name,
  width: 100%,
  lines: 1,
  fold: 60%,
  align: left,
  least: 18pt,
  field: none,
  warning: "This is too long to print at a readable size. Shorten it.",
) = if not _blank(body) {
  layout(room => {
    set par(leading: 0.36em, justify: false)
    // Two lines break between words, and inside a double-barrelled name only where they would
    // otherwise fall under 0.45 of `size`. A box holds such a name together while it is measured.
    // It takes the apostrophe in it as typed, which is set as a quotation mark here.
    let line = body
    let whole = {
      show regex("\\S+-\\S+"): it => box({
        show "'": "’"
        it
      })
      body
    }
    let width = if type(width) == ratio { width * room.width } else { width }
    let fitted = _fitted(body, size, width, 1)
    if lines > 1 and fitted.size < fold * size {
      let folded = _fitted(whole, fold * size, width, 2)
      if folded.size > fitted.size { (fitted, line) = (folded, _bound("-", body)) }
      if fitted.size < 0.45 * size {
        let split = _fitted(body, fold * size, width, 2, word: "[^\\s-]+-?")
        if split.size > fitted.size { (fitted, line) = (split, body) }
      }
    }
    if field != none and fitted.size < least { qm.warn(field, warning) }
    block(above: 0pt, below: 0pt, width: width, std.align(align, move(
      dx: if align == left { -0.03 * fitted.size } else { 0pt },
      // The point of slack keeps a line that fits exactly from breaking again.
      block(width: calc.min(width, fitted.extent + 1pt) + 1pt, std.align(align, display(line, size: fitted.size))),
    )))
  })
}

/// The document's title in the accent's ink, as its level-1 heading, on one line. `bookmarked`
/// is the heading's own: whether the PDF lists it among its bookmarks. The rest is `fit`'s.
#let title(body, accent: "indigo", align: left, bookmarked: true, ..rest) = if not _blank(body) {
  show heading: it => fit(text(fill: pair(accent).first, it.body), size: size.title, align: align, ..rest)
  heading(level: 1, bookmarked: bookmarked, body)
}

/// The name a page is for, as a heading under the title, so that a PDF of many pages lists each
/// by its name. It is set by `fit`, on two lines where it is long, and takes its arguments.
#let recipient(body, lines: 2, fold: 56%, ..rest) = if not _blank(body) {
  show heading: it => fit(it.body, lines: lines, fold: fold, ..rest)
  heading(level: 2, body)
}

/// The figure a document is worth, such as a voucher's value, as its headline. `body` is content
/// or a string, as `money` returns, and `fit` says the rest.
#let figure-line(body, size: 48pt, accent: "indigo", ..rest) = if not _blank(body) {
  fit(text(fill: pair(accent).first, number-type: "lining", body), size: size, ..rest)
}

/// A few lines of text of about one length, in as many lines as they take at `width`: a citation
/// or a message, whose last line would otherwise hold a word or two. A line breaks at a hyphen
/// only where that saves a line.
#let balanced(body, width: 100%, align: center) = if not _blank(body) {
  layout(room => {
    let width = if type(width) == ratio { width * room.width } else { width }
    // A measured width hides what runs past it, so the longest word bounds it from below.
    let longest(word) = measure({
      show regex(word): it => it + linebreak()
      body
    }).width
    let (words, whole) = (longest("\\S+"), _bound("-", body))
    let keeps = words < width and measure(whole, width: width).height <= measure(body, width: width).height
    if not keeps { words = longest("[^\\s-]+-?") }
    let body = if keeps { whole } else { body }
    let tall(at) = measure(body, width: at).height
    let (low, high) = (calc.min(width, calc.max(width / 3, words + 0.5pt)), width)
    let most = tall(width) + 0.5pt
    for _ in range(9) {
      let middle = (low + high) / 2
      if tall(middle) > most { low = middle } else { high = middle }
    }
    block(above: 0pt, below: 0pt, width: width, std.align(align, block(width: high, std.align(align, body))))
  })
}

/// A number or a code to copy from the page, letter for letter as it was typed, with a stroke
/// through its zeros.
#let code(body, size: size.small, fill: muted) = text(
  font: sans,
  stretch: 125%,
  size: size,
  weight: "medium",
  tracking: 0.05em,
  slashed-zero: true,
  number-width: "tabular",
  fill: fill,
  body,
)

// Every letter and sign that all the kit's cuts can print. A letter outside it prints too where
// it comes apart into a letter and an accent that are in it.
#let _letters = regex("[\u{0020}-\u{007E}\u{00A0}-\u{0148}\u{014A}-\u{017E}\u{018F}\u{0192}\u{01A0}-\u{01A1}\u{01AF}-\u{01B0}\u{01C4}-\u{01CC}\u{01D9}-\u{01DA}\u{01E6}-\u{01E7}\u{01EA}-\u{01EB}\u{01FA}-\u{021B}\u{022A}-\u{022D}\u{0230}-\u{0233}\u{0237}\u{0259}\u{02B9}-\u{02BC}\u{02C6}-\u{02C7}\u{02D8}-\u{02DD}\u{0300}-\u{0304}\u{0306}-\u{030C}\u{030F}\u{0311}-\u{0312}\u{031B}\u{0323}-\u{0324}\u{0326}-\u{0328}\u{032E}\u{0331}\u{1E24}-\u{1E25}\u{1E62}-\u{1E63}\u{1E6C}-\u{1E6D}\u{1E80}-\u{1E85}\u{1E9E}\u{1EA0}-\u{1EF9}\u{2000}-\u{200D}\u{2010}-\u{2011}\u{2013}-\u{2014}\u{2018}-\u{201A}\u{201C}-\u{201E}\u{2020}-\u{2022}\u{2026}\u{202F}\u{2030}\u{2032}-\u{2033}\u{2039}-\u{203A}\u{2044}\u{2052}\u{2060}\u{20A3}-\u{20A4}\u{20A6}-\u{20A7}\u{20A9}\u{20AB}-\u{20AC}\u{20B1}-\u{20B2}\u{20B9}-\u{20BA}\u{20BC}-\u{20BD}\u{2116}\u{2122}\u{2212}]")

/// The letters of `value`, a `text` field or a string, that the kit's faces cannot print, each
/// once, or an empty string. They cover the Latin alphabets and no other.
#let unprintable(value) = {
  if _blank(value) { return "" }
  let left-over(text) = text.replace(_letters, "").replace(regex("\s"), "")
  let missing = left-over(qm.str(value).normalize(form: "nfc"))
  missing.clusters().filter(letter => left-over(letter.normalize(form: "nfd")) != "").dedup().join(default: "")
}

/// Warns the schema field `field` where the kit's faces cannot print all of `value`.
#let check-letters(value, field) = {
  let missing = unprintable(value)
  if missing != "" and field != none {
    let letters = missing.clusters()
    missing = letters.slice(0, calc.min(6, letters.len())).join() + if letters.len() > 6 { "…" }
    qm.warn(field, "The typefaces have only Latin letters and cannot print “" + missing + "”, which will be boxes on the page. Write it in Latin letters.")
  }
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

// Content with its middle on the point it is placed at.
#let _centred(body) = context {
  let extent = measure(body)
  place(top + left, dx: -extent.width / 2, dy: -extent.height / 2, body)
}

#let _band = 8pt
#let _corner = 30pt

// The white between two passes of the line, and between the loop and the sides it lies in.
#let _parting = 3.2

// From the middle of the ring to the middle of the side and of the foot.
#let _ring-inset(seal, band) = seal + 2 * band + _parting * 1pt

/// The woven border of a page or a card, `width` by `height` to the middle of its band, which
/// reaches `band` to either side. `seal` is the radius of the loop the line makes in its lower
/// right corner, or `none` for a plain corner. `body`, a function of the radius that is clear,
/// is set in the middle of the loop. An ornament: a screen reader passes over all but `body`.
#let border(width, height, accent: "indigo", seal: none, body: none, band: _band, corner: _corner, wave: 25) = {
  let (w, h, c, b) = (_pt(width), _pt(height), _pt(corner), _pt(band))
  let inset = if seal != none { _ring-inset(seal, band) }
  let route = if seal == none { _around(w, h, c) } else { _looped(w, h, c, _pt(seal), _pt(inset)) }
  let waves = int(calc.round(route.length / wave))
  let tones = pair(accent)
  // The outline of the cord: the outermost of its six threads.
  let edge(at, side) = b * calc.max(..range(6).map(k => side * calc.sin(_turn * (waves * at / route.length + k / 6))))
  let under = if seal != none { (route.over, route.below, edge, 3.3 * b) }
  let drawing = (
    _weave(route, waves, 6, b, 0.35, tones.first, under: under)
      + _weave(route, waves, 2, 0.42 * b, 0.5, tones.second, under: under)
  )
  box(width: width, height: height, {
    let bleed = b + 1
    place(top + left, dx: -bleed * 1pt, dy: -bleed * 1pt, _picture(w, h, bleed, drawing))
    if seal != none and body != none {
      place(top + left, dx: width - inset, dy: height - inset, _centred(body(seal - band)))
    }
  })
}

/// A round ornament of woven threads. `open` is the share of its radius left clear in the
/// middle, where `body`, a function of the radius that is clear, is set. `petals` is how many
/// lobes its edge has. It names no authority: it is the kit's decoration and not the seal of
/// any body.
#let rosette(diameter, accent: "indigo", open: 0.36, petals: 12, body: none) = {
  let radius = _pt(diameter) / 2
  let tones = pair(accent)
  let ring(from, to, waves, threads, stroke, color) = _weave(
    _circle((from + to) / 2 * radius, radius, radius),
    waves,
    threads,
    (to - from) / 2 * radius,
    stroke,
    color,
    detail: 8,
  )
  let wall = 1 - 0.4 / radius
  let depth = wall - open
  box(width: diameter, height: diameter, {
    place(top + left, _picture(
      2 * radius,
      2 * radius,
      0,
      // The rings meet and do not overlap, so that the second ink runs over white.
      ring(open + 0.48 * depth, wall, petals, 6, 0.35, tones.first)
        + ring(open, open + 0.32 * depth, petals, 4, 0.35, tones.first)
        + ring(open + 0.33 * depth, open + 0.47 * depth, petals, 2, 0.5, tones.second),
    ))
    if body != none { place(top + left, dx: diameter / 2, dy: diameter / 2, _centred(body(open * diameter / 2))) }
  })
}

#let _medal-open = 0.52

/// A border with cut corners, `width` by `height` to the middle of its band, whose line runs in
/// under a medallion at the middle of its head. The medallion, a `rosette` of the radius
/// `medal`, stands as far above the line as below it. `body`, a function of the radius that is
/// clear, is set in it, and `open` and `petals` are the rosette's.
#let medal-border(width, height, medal: 58pt, accent: "indigo", open: _medal-open, petals: 24, body: none, band: 6pt, corner: 42pt) = {
  let (w, h, b) = (_pt(width), _pt(height), _pt(band))
  let route = _cut-corners(w, h, _pt(corner))
  // One and a half links from the medallion's middle to its edge, so that the line goes in
  // under it where it is widest.
  let beads = int(calc.round(route.length / _pt(medal) * 1.5))
  let tones = pair(accent)
  // The band swells and closes, so that it reads as a chain of links and not as a cord.
  let swell(share) = b * (0.71 - 0.29 * calc.cos(_turn * beads * share))
  let bleed = b + 1
  box(width: width, height: height, {
    place(top + left, dx: -bleed * 1pt, dy: -bleed * 1pt, _picture(w, h, bleed, {
      _weave(route, 2 * beads, 4, swell, 0.35, tones.first)
      _weave(route, beads, 2, share => 0.45 * swell(share), 0.5, tones.second, detail: 8)
    }))
    place(top + center, dy: 0.5pt - medal, pdf.artifact(circle(radius: medal - 0.5pt, fill: white, stroke: none)))
    place(top + center, dy: -medal, rosette(2 * medal, accent: accent, open: open, petals: petals, body: body))
  })
}

/// A straight run of that border's chain, `length` long, drawn to a point at both ends, to stand
/// beside a word. `band` is its reach to either side of its middle.
#let chain(length, accent: "indigo", band: 5pt) = {
  let (l, b) = (_pt(length), _pt(band))
  let beads = calc.max(1, int(calc.round(l / 36)))
  let tones = pair(accent)
  let swell(share) = b * calc.min(1, 3 * beads * calc.min(share, 1 - share)) * (0.71 - 0.29 * calc.cos(_turn * beads * share))
  let route = _walk(0, b, 0, (length: l))
  box(width: length, height: 2 * band, place(top + left, dx: -1pt, dy: -1pt, _picture(l, 2 * b, 1, {
    _weave(route, 2 * beads, 4, swell, 0.35, tones.first)
    _weave(route, beads, 2, share => 0.45 * swell(share), 0.5, tones.second, detail: 8)
  })))
}

// Page

#let _frame = state("recognition-kit-frame", none)

// The page's border: its distance from the edge of the paper, on every side but the head of one
// with a medallion, which stands higher.
#let _inset = 34pt

/// Sets the page, the text and the document's title. Use it as `#show: kit.sheet.with(..)`.
/// `accent` is a key of `inks`. `frame` is drawn on every page: `"seal"` is the woven border
/// with the loop at its lower right, `"plain"` the same without, `"medal"` the border with cut
/// corners and a medallion at its head, and `none` no border. A frame of the plate's own is a
/// function of the paper's width and height, drawn from the paper's corner. `ring` is the
/// radius of the loop or of the medallion. `margin` holds `x`, `top` and `bottom`.
#let sheet(
  paper: "us_letter",
  landscape: false,
  title: none,
  author: none,
  lang: "en",
  accent: "indigo",
  frame: none,
  ring: 58pt,
  margin: (x: 84pt, top: 82pt, bottom: 70pt),
  body,
) = {
  let (width, height) = _paper(paper)
  if landscape { (width, height) = (height, width) }
  let across = width - 2 * _inset
  let head = if frame == "medal" { _inset - _band + ring } else { _inset }
  let drawn = if type(frame) == function { frame(width, height) } else if frame == "medal" {
    place(top + left, dx: _inset, dy: head, medal-border(across, height - head - _inset, medal: ring, accent: accent))
  } else if frame != none {
    place(top + left, dx: _inset, dy: _inset, border(
      across,
      height - 2 * _inset,
      accent: accent,
      seal: if frame == "seal" { ring },
    ))
  }
  set document(title: title, author: if _blank(author) { () } else { author })
  set page(width: width, height: height, margin: margin, background: drawn)
  // Where the ring lies, from the corner of the page inside its margins, for `in-seal`.
  _frame.update(if frame == "seal" {
    let inset = _inset + _ring-inset(ring, _band)
    (x: width - inset - margin.x, y: height - inset - margin.top, room: ring - _band)
  } else if frame == "medal" {
    (x: width / 2 - margin.x, y: head - margin.top, room: _medal-open * ring)
  })
  set text(
    font: serif,
    weight: "light",
    size: size.body,
    fill: black,
    lang: lang,
    number-width: "proportional",
    hyphenate: false,
    fallback: false,
  )
  set strong(delta: 300)
  set par(leading: 0.62em, spacing: 0.9em, justify: false)
  show heading: set block(above: 0pt, below: 0pt)
  // Neither face has the ʻokina, which is drawn as a left single quotation mark.
  show "ʻ": "‘"
  body
}

/// Places `body`, a function of the radius that is clear, in the middle of the page's loop or
/// medallion. It goes straight inside what `each-page` draws, whose block fills the margins.
#let in-seal(body) = context {
  let seal = _frame.get()
  if seal != none { place(top + left, dx: seal.x, dy: seal.y, _centred(body(seal.room))) }
}

/// A page in three parts: `head` at its top, `foot` at its bottom, and `body` a `gap` under the
/// head. `clear` is the least space over the foot, which leaves room to sign above its rules. A
/// body too tall for the space between is scaled down to it, and warns the schema field `field`
/// with `warning`. A `body` that is a function takes the height left over, `0pt` or more, and
/// spends it between its lines.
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
  let flexible = type(body) == function
  let height = tall(if flexible { body(0pt) } else { body })
  let body = if flexible { body(calc.max(0pt, room - height)) } else { body }
  block(above: 0pt, below: gap, head)
  if height <= room { body } else {
    if field != none { qm.warn(field, warning) }
    let share = room / height
    scale(share * 100%, origin: top + left, reflow: true, block(width: area.width / share, body))
  }
  place(top + left, dy: area.height - tall(foot), block(width: area.width, foot))
})

// Parts of a page

/// A value over a rule, or the rule alone to write on by hand, with `caption` as a label under
/// it. `height` is the room above the rule, `drop` how far the value stands off it, and `align`
/// where the value and the caption stand along it.
#let write-on(value, caption: none, width: 100%, height: 40pt, drop: 5pt, align: left) = {
  block(width: width, height: height, above: 0pt, below: 0pt, stroke: (bottom: rule), inset: (bottom: drop), std.align(
    bottom + align,
    value,
  ))
  if not _blank(caption) { block(width: width, above: 7pt, below: 0pt, std.align(align, label(caption))) }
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
/// label, then `note` in small type. `under` is the least room below the rules, so that a row of
/// one line stands level with a row of two. The room to sign above them is the page's: `parts`
/// keeps it clear.
#let sign-row(..entries, columns: auto, gutter: 20pt, under: 31pt, align: left) = {
  let entries = entries.pos()
  let tracks = if columns == auto { (1fr,) * entries.len() } else { columns }
  let part(entry, key) = {
    let value = entry.at(key, default: none)
    if not _blank(value) { value }
  }
  // The space between two rules is a column of its own, which Word keeps as one.
  let spaced(cells) = cells.intersperse([])
  block(above: 0pt, below: 0pt, breakable: false, grid(
    columns: (..tracks.intersperse(gutter), 0pt),
    align: (_, y) => align + if y == 0 { bottom } else { top },
    ..spaced(entries.map(entry => grid.cell(stroke: (bottom: rule), inset: (bottom: 5pt), part(entry, "value")))),
    [],
    ..spaced(entries.map(entry => grid.cell(inset: (top: 7pt), {
      let (name, caption, note) = ("name", "caption", "note").map(key => part(entry, key))
      let lines(body) = balanced(body, align: align)
      if name != none { lines(text(size: 10pt, name)) } else if caption != none { std.align(align, label(caption)) }
      if note != none { block(above: 6pt, below: 0pt, width: 100%, lines(small(note))) }
    }))),
    block(height: under),
  ))
}

/// The issuing organisation: `mark`, a picture as the function `bounded` takes, or the `name`
/// in display type. A mark that is not a wordmark, less than two and a half times as wide as
/// it is tall, stands beside the name. With neither, a rule to write on over `caption`. `align`
/// is where it stands across what holds it. With `fitted`, a long name prints smaller to stay on
/// one line, or with `lines: 2` on two of about one length.
#let issuer(name: none, mark: none, caption: [Issued by], width: 300pt, height: 40pt, align: left, fitted: false, lines: 1) = std.align(align, context {
  let picture = if mark != none { bounded(mark, width: width, height: height) }
  let extent = measure(picture)
  let words = if _blank(name) { none } else if fitted {
    fit(name, size: 21pt, lines: lines, fold: 90%, width: width - if extent.width > 0pt { extent.width + 12pt } else { 0pt }, align: align)
  } else {
    set par(leading: 0.42em)
    display(name, size: 21pt)
  }
  if extent.height == 0pt {
    if words != none { block(above: 0pt, below: 0pt, width: width, words) } else {
      write-on(none, caption: caption, width: 0.6 * width, height: 24pt, align: align)
    }
  } else if words == none or extent.width > 2.5 * extent.height {
    picture
  } else {
    grid(columns: (auto, auto), column-gutter: 12pt, align: horizon, picture, std.align(left, words))
  }
})

// Verification

// A number as it goes into a web address: every byte but a letter, a digit or `-._~` escaped.
#let _escaped(text) = array(bytes(text)).map(byte => {
  let plain = byte < 128 and str.from-unicode(byte).match(regex("[A-Za-z0-9._~-]")) != none
  if plain { str.from-unicode(byte) } else { "%" + if byte < 16 { "0" } + upper(str(byte, base: 16)) }
}).join()

/// What a verification address prints as and links to for one row: `(words, link)`. Every
/// `{number}` in `address` becomes the row's `number`, or every `{code}` where `key` is
/// `"code"`. `none` where there is no address, or where it asks for a number the row has not got.
#let verification(address, number: none, key: "number") = {
  if _blank(address) { return }
  let address = qm.str(address).trim()
  let slot = "{" + key + "}"
  if address.contains(slot) {
    if _blank(number) { return }
    address = address.replace(slot, _escaped(qm.str(number).trim()))
  }
  let bare = address.replace(regex("^[a-zA-Z][a-zA-Z0-9+.-]*://"), "")
  (words: bare, link: if bare == address { "https://" + address } else { address })
}

/// Warns the schema field `field` where `address` holds a brace that `verification` leaves on
/// the page, such as the `{code}` of an address that takes a `{number}`.
#let check-address(address, field, key: "number") = {
  let slot = "{" + key + "}"
  if not _blank(address) and qm.str(address).replace(slot, "").contains(regex("[{}]")) {
    qm.warn(field, "Only " + slot + " is filled in, so the braces in this address print as they are and it leads nowhere. Write " + slot + " where the " + key + " belongs.")
  }
}

/// The address `check`, as `verification` returns it, in small type and as a link. It breaks
/// after a slash or between the parts of a query and never at a hyphen, which a reader could
/// not tell from one of the address's own. `lead` stands before it. Where it would take more
/// than `lines` lines it prints smaller, down to 6 pt.
#let address(check, lead: none, lines: 3) = if check != none {
  // An empty box offers a break and adds no character to what a reader copies.
  show regex("[/?&=]"): it => it + box()
  let words = [#lead #link(check.link, _bound("-", check.words))]
  layout(room => {
    let fits(size) = measure(small(words, size: size), width: room.width).height <= lines * 1.35 * size
    let fitted = (size.small, 7pt).find(fits)
    small(words, size: if fitted == none { 6pt } else { fitted })
  })
}
