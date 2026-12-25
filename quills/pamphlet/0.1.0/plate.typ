#import "@local/quillmark-helper:0.2.0" as qm

#let d = qm.data

#let ink = rgb("#1b1a18")
#let accent = rgb("#86281c")
#let paper-white = white
#let slab = "Zilla Slab"
#let serif = "Spectral"
#let cap-of = (slab: 0.65, serif: 0.66)

// Home printers leave up to `unprinted` bare at each sheet edge; the guides sit in the band
// from there to `margin-y`, which no panel's words enter.
#let unprinted = 0.25in
#let margin-y = 0.45in
#let margin-x = 0.375in
#let guide-size = 6.5pt
#let guide-room = 0.12in
#let hair = 0.5pt
#let rule = 2.5pt

#let words = 10pt
#let line = 13pt
#let small = 8.5pt
#let heading-size = 19pt
#let subheading-size = 12pt
#let cover-line-size = 13pt
#let title-range = (26pt, 46pt)
#let gap = 5mm
#let picture-room = 65mm
#let quote-inset = 9pt
#let list-indent = 16pt
// The dark cover's plate stands this far in from the panel's edges, clear of what a printer leaves
// bare and of a fold that wanders.
#let plate-inset = unprinted
// The room under a line set on a box's foot, for its descenders.
#let descent = 0.35em
// Words cut off at a box's foot flow into a second column this far outside it.
#let overflow-gutter = 10mm
// The panel that folds in is narrower than the other two, so it lies flat inside them.
#let tuck = 1.6mm

#let sheets = (us_letter: (11in, 8.5in), a4: (297mm, 210mm))
#let (sheet-width, sheet-height) = sheets.at(if d.paper == "" { "us_letter" } else { d.paper })
#let full = (sheet-width + tuck) / 3
#let flap = full - tuck
// Every panel sets its words to the flap's width, so a panel reads the same wherever it falls.
#let measure-width = flap - 2 * margin-x
#let box-height = sheet-height - 2 * margin-y
#let imposed = d.output != "pages"
#let guided = imposed and d.guides
#let dark = d.cover == "dark"

#let title-words = qm.str(d.title)
#let author-words = qm.str(d.author)

#set document(
  title: if title-words != "" { title-words } else { "Pamphlet" },
  author: if author-words != "" { author-words } else { () },
)
#set text(font: serif, size: words, fill: ink, lang: "en", hyphenate: false, costs: (runt: 400%))
#set par(linebreaks: "optimized", leading: line - cap-of.serif * words, spacing: 1.5 * line - cap-of.serif * words)
#set page(
  width: if imposed { sheet-width } else { full },
  height: sheet-height,
  margin: 0pt,
)
#set image(width: 100%)
#set heading(numbering: none)
#show heading: set block(above: 0pt, below: 0pt, sticky: true)
#show heading: set par(leading: 0.34em)
#show heading: set text(font: slab, weight: "bold")
#show heading.where(level: 2): set text(size: heading-size)
#show strong: set text(weight: 600)
#show link: underline.with(stroke: hair, offset: 1.5pt)
#set list(marker: text(fill: accent, sym.bullet), indent: 0pt, body-indent: 6pt)
#set enum(
  indent: 0pt,
  body-indent: 7pt,
  numbering: n => text(font: slab, weight: "bold", fill: accent, str(n)),
)
#set list(spacing: line - cap-of.serif * words + 3pt)
#set enum(spacing: line - cap-of.serif * words + 3pt)
#set table(
  stroke: (_, y) => (bottom: if y == 0 { 1pt + accent } else { hair + ink.lighten(55%) }),
  inset: (left: 0pt, right: 6pt, y: 4pt),
)
#show table.cell.where(y: 0): set text(font: slab, weight: "bold")
#show table: set par(leading: 0.45em)
#show quote.where(block: true): it => block(
  width: 100%,
  inset: (left: quote-inset),
  stroke: (left: 1.5pt + accent),
  outset: (y: 2.5pt),
  it.body,
)
// Typst's own notes land at the foot of the sheet, not of the panel: each panel prints its own,
// and Typst's take no room.
#show footnote.entry: none
#set footnote.entry(separator: none, clearance: 0pt, gap: 0pt)

// Whether a line of `body` runs past the content box: a paragraph measured in the box's width
// comes back the box's full width only when a line overruns it.
#let overruns(body) = measure(block(body), width: measure-width).width >= measure-width - 0.01pt

// A run that no space breaks and that is wider than the content box, such as an email, a web
// address or a long compound word, breaks rather than running off the page: an address at its
// marks, a word where it hyphenates, and failing both, anywhere. A break is an empty box, which
// adds no character, so the text copied out of the PDF is the text typed.
//
// An address breaks as Chicago (14.18) has it, after `@` and `//` and before every other mark,
// so a line never ends in a dot or hyphen that a reader copying it by hand takes for a full stop
// or a hyphenation: "alder.street.birdwatchers" / ".collective@post.example". Each part is set
// in boxes, so the line breaks only where the plate chose, but for its hyphens: Word turns a
// hyphen inside a box into a non-breaking hyphen (U+2011), which copies out as another
// character, so a hyphen stays outside, between boxes, and the line can still break after it
// as Typst breaks after any hyphen. A word that is no address breaks after its own hyphens and
// marks, as a compound word does.
//
// Straight quotes stay out of a run: Typst curls only the ones no rule has matched.
#let address-marks = "@/?&=#%~._-"
#show regex("[\\p{Latin}\\p{Greek}\\p{Cyrillic}\\p{N}\\p{P}\\p{S}--['\"]]{8,}"): it => context {
  let fits(part) = measure(text(part)).width <= measure-width
  if fits(it.text) { return it }
  let address = it.text.trim(regex("\\p{P}+"), at: end).contains(regex("[@/:.?&=#_]"))
  let chars = it.text.clusters()
  let worded(from) = chars.slice(from).join().contains(regex("\\w"))
  // The parts of the run broken at `marks`: for an address before a mark (after `@`, and after
  // the second slash of `//`), never inside a run of marks, nor so that a part holds no letter or
  // digit, such as a full stop that ends the sentence; for a word, after a run of marks.
  let split(marks) = {
    let parts = ("",)
    for (i, c) in chars.enumerate() {
      let prev = if i > 0 { chars.at(i - 1) } else { "" }
      let next = chars.at(i + 1, default: "")
      let here = parts.last().contains(regex("\\w"))
      let before = (
        address and here and c in marks and c != "@" and prev not in address-marks
          and not (c == "/" and next == "/") and worded(i)
      )
      if before { parts.push("") }
      parts.at(-1) += c
      let after = if address {
        c in marks and (c == "@" or (c == "/" and prev == "/")) and worded(i + 1)
      } else {
        c in marks and next not in address-marks and next != "" and here
      }
      if after { parts.push("") }
    }
    parts.filter(part => part != "")
  }
  let by-marks(sets) = sets.map(split).find(parts => parts.all(fits))
  let parts = if address { by-marks(("@", "@/", "@/?&=#%~", address-marks)) }
  let boxed(part) = part.split("-").map(piece => if piece == "" { [] } else { box(piece) }).join("-")
  if parts != none { return parts.map(boxed).join() }
  if not address and not overruns(text(hyphenate: true, it.text)) { return text(hyphenate: true, it.text) }
  parts = if not address { by-marks((address-marks,)) }
  (if parts != none { parts } else { chars }).join(box())
}

// The panels a writer fills, in reading order: the one that folds in, then the inside.
#let written = d.at("$cards", default: ()).filter(card => card.at("$kind") == "panel")
#let inside = written.slice(0, calc.min(written.len(), 4))
#if written.len() > 4 {
  qm.warn(
    written.at(4).at("$path") + "$body",
    "A pamphlet has four panels between its covers, so this panel and those after it do not print. Move its words to another panel.",
  )
}
#let holds(card) = card.heading != "" or card.picture != none or card.at("$body", default: "") != ""
#let panel-level = if title-words != "" { 2 } else { 1 }

#let artifact(body) = pdf.artifact(kind: "other", body)
#let guide-text(body) = text(font: slab, weight: 600, size: guide-size, top-edge: "cap-height", bottom-edge: "baseline", body)

// A picture scaled whole into `width` × `height`.
#let picture(dict, key, width, height) = {
  let natural = measure(qm.image(dict, key, width: auto, height: auto))
  if natural.width == 0pt or height <= 0pt { return none }
  let scale = calc.min(width / natural.width, height / natural.height)
  block(width: width, align(center, qm.image(dict, key, width: natural.width * scale)))
}

#let stacked(..parts) = stack(dir: ttb, spacing: gap, ..parts.pos().filter(part => part != none))

#let height-of(body) = measure(block(width: measure-width, body)).height
#let fits(body, height) = height-of(body) <= height + 0.1pt

// A box that holds what fits and cuts off the rest by whole lines: what overruns flows into a
// second column, outside the box. It opens a gap above, for the ascenders and accents that rise
// over the first line's cap height, and below for the descenders of a line set on its foot. Call it
// in a context.
#let framed(height, body) = block(
  width: measure-width,
  height: height,
  clip: true,
  outset: (top: gap, bottom: descent, left: 2pt),
  if fits(body, height) { body } else {
    block(width: 2 * measure-width + overflow-gutter, height: height, columns(2, gutter: overflow-gutter, body))
  },
)

// Front cover: a rule, the title fitted to the measure, the cover line, the picture in the room
// left over, and the author at the foot.
#let cover() = context {
  let pigment = if dark { paper-white } else { ink }
  set text(fill: pigment)
  let line-of = if d.cover_line != "" { text(size: cover-line-size, style: "italic", qm.ink(d, "cover_line")) }
  let maker = if d.author != "" { text(font: slab, weight: 600, size: 11pt, qm.ink(d, "author")) }
  let foot = if maker != none { height-of(maker) + gap } else { 0pt }
  let has-picture = d.cover_image != none
  let bar = artifact(rect(width: measure-width, height: rule, fill: if dark { paper-white } else { accent }))
  let title-at(size, split: false) = if d.title != "" {
    heading(level: 1, text(size: size, hyphenate: split, qm.ink(d, "title")))
  }
  let words-at(size, split: false) = stacked(bar, title-at(size, split: split), line-of)
  let room-at(size, split: false) = box-height - foot - gap - height-of(words-at(size, split: split))
  let title-height(count, size) = height-of(heading(level: 1, text(size: size, (([H],) * count).join(linebreak()))))
  let widest(size) = calc.max(
    0pt,
    ..title-words.split(" ").map(word => measure(text(font: slab, weight: "bold", size: size, word)).width),
  )
  let sets(size, count) = (
    widest(size) <= measure-width and height-of(title-at(size)) <= title-height(count, size) + 0.01pt
  )
  let roomy(size) = not has-picture or room-at(size) >= picture-room
  let (least, most) = title-range
  let sizes = range(int(most.pt()), int(least.pt()) - 1, step: -1).map(size => size * 1pt)
  // The largest size that sets the title in three lines and leaves the picture its room; else in
  // four. Past that, the least size, breaking a word where it hyphenates.
  let chosen = sizes.find(size => sets(size, 3) and roomy(size))
  if chosen == none { chosen = sizes.find(size => sets(size, 4)) }
  let split = chosen == none
  if split and d.title != "" {
    qm.warn("title", "This title does not fit the cover in four lines without breaking a word. Shorten it, or split its longest word.")
  }
  let size = if split { least } else { chosen }
  let room = room-at(size, split: split)
  block(width: measure-width, height: box-height, {
    place(framed(box-height - foot, words-at(size, split: split)))
    if has-picture and room > 0pt {
      let shown = picture(d, "cover_image", measure-width, room)
      place(dy: box-height - foot - room + (room - measure(shown).height) / 2, shown)
    }
    if maker != none { place(bottom + left, maker) }
  })
}

#let licences = (
  copy_freely: (words: [Copy this and pass it on.], address: none),
  cc_by_4_0: (words: [CC BY 4.0], address: "creativecommons.org/licenses/by/4.0"),
  cc_by_sa_4_0: (words: [CC BY-SA 4.0], address: "creativecommons.org/licenses/by-sa/4.0"),
  cc_by_nc_4_0: (words: [CC BY-NC 4.0], address: "creativecommons.org/licenses/by-nc/4.0"),
  cc0_1_0: (words: [CC0 1.0. No rights reserved.], address: "creativecommons.org/publicdomain/zero/1.0"),
)

#let licence-line() = {
  if d.licence == "" { return none }
  if d.licence == "all_rights_reserved" {
    let owner = (if d.issued != none { str(d.issued.year()) }, author-words).filter(part => part not in (none, "")).join(" ")
    return qm.region("licence", if owner != none [© #owner. All rights reserved.] else [All rights reserved.])
  }
  let licence = licences.at(d.licence)
  qm.region("licence", {
    licence.words
    if licence.address != none {
      linebreak()
      text(size: small, link("https://" + licence.address, licence.address))
    }
  })
}

// Back cover: the words from the top; the date, the contact and the licence at the foot.
#let back-cover() = context {
  let blurb = if d.back_cover != "" { qm.ink(d, "back_cover") }
  let facts = (
    if d.contact != "" { strong(qm.ink(d, "contact")) },
    qm.ink(d, "issued", "[month repr:long] [year]"),
    licence-line(),
  ).filter(part => part != none)
  let foot = if facts.len() > 0 {
    set text(size: 9.5pt)
    stack(
      dir: ttb,
      spacing: line - cap-of.serif * words + 2pt,
      artifact(rect(width: measure-width, height: 0.75pt, fill: accent)),
      v(1pt),
      ..facts.map(fact => block(width: measure-width, fact)),
    )
  }
  let foot-height = if foot != none { height-of(foot) + gap } else { 0pt }
  if blurb != none and not fits(blurb, box-height - foot-height) {
    qm.warn("back_cover", "The back cover's words run into the contact, date and licence at its foot, and the last of them are cut off. Shorten them.")
  }
  block(width: measure-width, height: box-height, {
    if blurb != none { place(framed(box-height - foot-height, blurb)) }
    if foot != none { place(bottom + left, foot) }
  })
}

// The footnotes in a panel's words, read from the words themselves, so that each panel numbers its
// own from 1.
#let notes-in(part) = {
  if type(part) == array { part.map(notes-in).flatten() }
  else if type(part) != content { () }
  else if part.func() == footnote { (part,) }
  else { notes-in(part.fields().values()) }
}

// A panel between the covers: its heading, then the picture, then the words, set from the top.
#let inside-panel(card) = context {
  let path = card.at("$path")
  let body = card.at("$body", default: "")
  let head = if card.heading != "" { heading(level: panel-level, qm.ink(card, "heading")) }
  let copy = if body != "" {
    let notes = notes-in(body)
    set heading(offset: panel-level)
    show heading: set text(size: subheading-size, fill: accent)
    show heading: set block(above: 1.35 * line - cap-of.slab * subheading-size + 3pt, below: line - cap-of.serif * words + 0.5pt)
    // A second mark for the same note holds only its label.
    show footnote: it => super(str(1 + notes.position(one => it.body in (one.body, one.at("label", default: none)))))
    qm.region(path + "$body", body)
    for (i, one) in notes.enumerate() { par(text(size: small)[#super(str(i + 1)) #one.body]) }
  }
  let head-room = if head != none { height-of(head) + gap } else { 0pt }
  let room = box-height - head-room
  // The picture takes what the words leave, but never less than a quarter of the panel.
  let shown = if card.picture != none {
    let spare = if copy != none { room - gap - height-of(copy) } else { room }
    picture(card, "picture", measure-width, calc.max(room / 4, spare))
  }
  let copy-from = head-room + if shown != none { measure(shown).height + gap } else { 0pt }
  if copy != none and not fits(copy, box-height - copy-from) {
    qm.warn(path + "$body", "This panel's words run past its foot, and the last of them are cut off. Shorten them or move some to another panel.")
  }
  block(width: measure-width, height: box-height, {
    if head != none { place(head) }
    if shown != none { place(dy: head-room, shown) }
    if copy != none { place(dy: copy-from, framed(box-height - copy-from, copy)) }
  })
}

// The six panels in reading order: the front cover, the one that folds in, the inside from left to
// right, and the back cover.
#let names = ("front cover", "folds in", "inside left", "inside middle", "inside right", "back cover")
#let panel(number, width) = {
  let card = if number > 1 and number < 6 { inside.at(number - 2, default: none) }
  let empty = (
    if number == 1 { d.title == "" and d.cover_line == "" and d.cover_image == none and d.author == "" }
    else if number == 6 { d.back_cover == "" and d.issued == none and d.contact == "" and d.licence == "" }
    else { card == none or not holds(card) }
  )
  box(width: width, height: sheet-height, {
    if number == 1 and dark {
      place(artifact(pad(plate-inset, rect(width: width - 2 * plate-inset, height: sheet-height - 2 * plate-inset, fill: ink))))
    }
    place(top + left, dx: (width - measure-width) / 2, dy: margin-y, box(width: measure-width, height: box-height, {
      if empty and guided and not (number == 1 and dark) {
        place(artifact(rect(width: 100%, height: 100%, stroke: (paint: ink, thickness: 0.3pt, dash: "dotted"))))
        place(bottom + right, dx: -2mm, dy: -2mm, artifact(guide-text(names.at(number - 1))))
      }
      if not empty {
        place(if number == 1 { cover() } else if number == 6 { back-cover() } else { inside-panel(card) })
      }
    }))
  })
}

#let guides(folds, note: none) = artifact(qm.region("guides", {
  for x in folds {
    for y in (unprinted, sheet-height - unprinted - guide-room) {
      place(top + left, dx: x, dy: y, std.line(end: (0pt, guide-room), stroke: hair + ink))
    }
  }
  if note != none {
    place(bottom + left, dx: (flap - measure-width) / 2, dy: -unprinted, guide-text(note))
  }
}))

// Each side of the sheet as (panel, width), left to right. Turned over on its short edge, the panel
// that folds in backs the inside right, and the front cover backs the inside left.
#let outside = ((2, flap), (6, full), (1, full))
#let inner = ((3, full), (4, full), (5, flap))

#let lay(side, order) = {
  for number in order {
    let at = side.position(((n, _)) => n == number)
    let x = side.slice(0, at).map(((_, width)) => width).sum(default: 0pt)
    place(top + left, dx: x, panel(number, side.at(at).last()))
  }
}

#if imposed {
  if guided { guides((flap, flap + full), note: [Print at 100%, two-sided, flip on short edge. Fold this panel in first.]) }
  lay(outside, (1, 2, 6))
  pagebreak()
  if guided { guides((full, 2 * full)) }
  lay(inner, (3, 4, 5))
} else {
  for number in range(1, 7) {
    if number > 1 { pagebreak() }
    panel(number, full)
  }
}
