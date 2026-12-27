#import "@local/quillmark-helper:0.2.0" as qm

#let d = qm.data

// Photocopier black: one ink, no greys, since a copier breaks a grey into dots.
#let ink = black
// Typst files Archivo Black under the family Archivo, at weight black.
#let display = (font: "Archivo", weight: "black", ligatures: true)
#let typewriter = "Courier Prime"
#let cap-of = (display: 0.688, typewriter: 0.5796)

// Home printers leave up to `unprinted` bare at each sheet edge; the guides sit in the band
// from there to `band`, which no page's words enter.
#let unprinted = 0.25in
#let band = 0.4in
#let guide-size = 6.5pt
// A guide line's baseline, in from the sheet edge so its descenders stop 1 mm short of `band`.
#let guide-baseline = band - 1mm - 0.34 * guide-size
#let guide-cap = cap-of.typewriter * guide-size
#let hair = 0.5pt
#let stamp-size = 8pt
// The label in an empty cover's corner, and the gap left in the cut line for "cut".
#let label-inset = 1.5mm
#let label-room = 9mm
// The room under a line set on a box's foot, for its descenders.
#let descent = 0.35em
// Words cut off at a box's foot flow into a second column this far outside it.
#let overflow-gutter = 10mm

#let sheets = (us_letter: (11in, 8.5in), a4: (297mm, 210mm))

// Margins are named from each page's own reading position: the spine is the edge it is bound or
// folded on, the fore-edge the one opposite. Every page of a format has the same content box.
#let formats = (
  mini: (
    across: 4,
    holds: 6,
    margin: (head: 6mm, foot: 0.3in, spine: 6mm, fore: 0.4in),
    words: 8.5pt,
    line: 11.5pt,
    heading: 13pt,
    title: (16pt, 28pt),
    stamp: 5mm,
    gap: 3.5mm,
    picture-room: 30mm,
  ),
  booklet: (
    across: 2,
    holds: 38,
    margin: (head: 0.5in, foot: 0.5in, spine: 0.5in, fore: 0.4in),
    words: 10pt,
    line: 14pt,
    heading: 18pt,
    title: (28pt, 44pt),
    stamp: 6mm,
    gap: 4.5mm,
    picture-room: 60mm,
  ),
)

#let format = if d.format == "" { "mini" } else { d.format }
#let f = formats.at(format)
#let (sheet-width, sheet-height) = sheets.at(if d.paper == "" { "us_letter" } else { d.paper })
#let page-width = sheet-width / f.across
#let page-height = if format == "mini" { sheet-height / 2 } else { sheet-height }
#let box-width = page-width - f.margin.spine - f.margin.fore
#let box-height = page-height - f.margin.head - f.margin.foot
#let stamp-band = f.stamp + 2mm
#let imposed = d.output != "pages"
#let guided = imposed and d.guides

#let title-words = qm.str(d.title)
#let author-words = qm.str(d.author)

#set document(
  title: if title-words != "" { title-words } else { "Zine" },
  author: if author-words != "" { author-words } else { () },
)
// A typewriter sets every letter in its own cell, so Courier Prime's fi and fl are not joined.
#set text(font: typewriter, size: f.words, fill: ink, lang: "en", hyphenate: false, ligatures: false, costs: (runt: 1000%))
#set par(linebreaks: "optimized", leading: f.line - cap-of.typewriter * f.words, spacing: 2 * f.line - cap-of.typewriter * f.words)
#set page(
  width: if imposed { sheet-width } else { page-width },
  height: if imposed { sheet-height } else { page-height },
  margin: 0pt,
)
#set image(width: 100%)
#set heading(numbering: none)
#show heading: set block(above: 0pt, below: 0pt)
#show heading: set par(leading: 0.39em)
#show heading: set text(..display)
#show heading.where(level: 2): set text(size: f.heading)
#show strong: set text(weight: "bold")
#set table(stroke: hair + ink)
// Typst's own notes land at the foot of the sheet, not of the zine page: each inside page prints
// its own, and Typst's take no room.
#show footnote.entry: none
#set footnote.entry(separator: none, clearance: 0pt, gap: 0pt)

// Whether a line of `body` runs past the content box: a paragraph measured in the box's width
// comes back the box's full width only when a line overruns it.
#let overruns(body) = measure(block(body), width: box-width).width >= box-width - 0.01pt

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
  let fits(part) = measure(text(part)).width <= box-width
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

// The inside pages, in reading order. A card that holds nothing prints as an empty page.
#let written = d.at("$cards", default: ()).filter(card => card.at("$kind") == "page")
#let holds(card) = card.at("$title") != "" or card.by != "" or card.picture != none or card.at("$body", default: "") != ""
#let inside = written.slice(0, calc.min(written.len(), f.holds))
#let total = if format == "mini" { 8 } else { calc.max(4, calc.ceil((inside.len() + 2) / 4) * 4) }
#if written.len() > f.holds {
  qm.warn(
    written.at(f.holds).at("$path") + "$body",
    if format == "mini" {
      "A mini zine holds six inside pages, so this page and those after it do not print. Choose the booklet format for more, or join pages together."
    } else {
      "A booklet holds 38 inside pages, so this page and those after it do not print."
    },
  )
}
#let page-level = if title-words != "" { 2 } else { 1 }

#let artifact(body) = pdf.artifact(kind: "other", body)
#let guide-text(body) = text(size: guide-size, top-edge: "cap-height", bottom-edge: "baseline", body)

// The folio stamp: the page number reversed out of a black disc, or a ring on a page left empty.
#let stamp(number, empty: false) = artifact(circle(
  radius: f.stamp / 2,
  inset: 0pt,
  fill: if empty { none } else { ink },
  stroke: if empty { hair + ink } else { none },
  align(center + horizon, text(
    ..display,
    size: stamp-size,
    fill: if empty { ink } else { white },
    top-edge: "cap-height",
    bottom-edge: "baseline",
    str(number),
  )),
))

// A picture scaled whole into `width` × `height`, centred across.
#let picture(dict, key, width, height) = {
  let natural = measure(qm.image(dict, key, width: auto, height: auto))
  if natural.width == 0pt or height <= 0pt { return none }
  let scale = calc.min(width / natural.width, height / natural.height)
  block(width: width, align(center, qm.image(dict, key, width: natural.width * scale)))
}

#let stacked(..parts) = {
  let present = parts.pos().filter(part => part != none)
  stack(dir: ttb, spacing: f.gap, ..present)
}

#let fits(body, height) = measure(block(width: box-width, body)).height <= height + 0.1pt

// A box that holds what fits and cuts off the rest by whole lines: what overruns flows into a
// second column, outside the box. It opens a gap above, for the ascenders and accents that rise
// over the first line's cap height, and far enough below for the descenders of a line set on its
// foot. Call it in a context.
#let framed(height, body) = block(
  width: box-width,
  height: height,
  clip: true,
  outset: (top: f.gap, bottom: descent),
  if fits(body, height) { body } else {
    block(width: 2 * box-width + overflow-gutter, height: height, columns(2, gutter: overflow-gutter, body))
  },
)

// Front cover: the issue, the title fitted to the measure, the cover line, the picture in the
// room left over, and the author at the foot.
#let cover() = context {
  let issue = if d.number != "" { text(..display, qm.ink(d, "number")) }
  let line = if d.cover_line != "" { emph(qm.ink(d, "cover_line")) }
  let maker = if d.author != "" { text(..display, qm.ink(d, "author")) }
  let foot = if maker != none { measure(block(width: box-width, maker)).height + f.gap } else { 0pt }
  let has-picture = d.cover_image != none
  let title-at(size, split: false) = if d.title != "" {
    heading(level: 1, text(size: size, hyphenate: split, qm.ink(d, "title")))
  }
  // The cover line stands further off the title than the issue does, clear of its descenders.
  let words-at(size, split: false) = stacked(issue, title-at(size, split: split), if line != none {
    if d.title != "" { pad(top: 0.45 * f.gap, line) } else { line }
  })
  let lines(count, size) = measure(block(width: box-width, heading(level: 1, text(size: size, (([H],) * count).join(linebreak()))))).height
  let room-at(size, split: false) = (
    box-height - foot - f.gap - measure(block(width: box-width, words-at(size, split: split))).height
  )
  let widest(size) = calc.max(0pt, ..title-words.split(" ").map(word => measure(text(..display, size: size, word)).width))
  let sets(size, count) = (
    widest(size) <= box-width
      and measure(block(width: box-width, title-at(size))).height <= lines(count, size) + 0.01pt
  )
  let roomy(size) = not has-picture or room-at(size) >= f.picture-room
  let (least, most) = f.title
  let sizes = range(int(most.pt()), int(least.pt()) - 1, step: -1).map(size => size * 1pt)
  // The largest size that sets the title in three lines and leaves the picture its room; else
  // in four lines with that room; else in four. Past that, the least size, breaking a word
  // where it hyphenates.
  let chosen = sizes.find(size => sets(size, 3) and roomy(size))
  if chosen == none { chosen = sizes.find(size => sets(size, 4) and roomy(size)) }
  if chosen == none { chosen = sizes.find(size => sets(size, 4)) }
  let split = chosen == none
  if split and d.title != "" {
    qm.warn("title", "This title does not fit the cover in four lines without breaking a word. Shorten it, or split its longest word.")
  }
  let size = if split { least } else { chosen }
  let room = room-at(size, split: split)
  if room < 0pt {
    let field = ("cover_line", "author", "number").find(key => d.at(key) != "")
    qm.warn(if field != none { field } else { "title" }, "The front cover is too full to hold its issue, title, cover line and author, and the last of them are cut off. Shorten one of them.")
  }
  let words = words-at(size, split: split)
  block(width: box-width, height: box-height, {
    place(framed(box-height - foot, words))
    if has-picture and room > 0pt {
      let shown = picture(d, "cover_image", box-width, room)
      let from = if (issue, d.title, line).all(part => part in (none, "")) { 0pt } else { box-height - foot - room }
      place(dy: from + (room - measure(shown).height) / 2, shown)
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
      text(size: guide-size, link("https://" + licence.address, licence.address))
    }
  })
}

// Back cover: the words from the top; the date, the contact and the licence at the foot.
#let back-cover() = context {
  let words = if d.back_cover != "" { qm.ink(d, "back_cover") }
  let facts = (
    qm.ink(d, "issued", "[month repr:long] [year]"),
    if d.contact != "" { qm.ink(d, "contact") },
    licence-line(),
  ).filter(part => part != none)
  // Half a line between the facts, so that a contact or licence that wraps still reads apart.
  let foot = if facts.len() > 0 { stack(dir: ttb, spacing: 1.5 * f.line - cap-of.typewriter * f.words, ..facts.map(fact => block(width: box-width, fact))) }
  let foot-height = if foot != none { measure(block(width: box-width, foot)).height + f.gap } else { 0pt }
  if words != none and not fits(words, box-height - foot-height) {
    qm.warn("back_cover", "The back cover's words run into the date, contact and licence at its foot, and the last of them are cut off. Shorten them.")
  }
  block(width: box-width, height: box-height, {
    place(framed(box-height - foot-height, words))
    if foot != none { place(bottom + left, foot) }
  })
}

// The footnotes in a page's words, read from the words themselves, so that each page numbers its
// own from 1 in whatever order the sheet lays the pages out.
#let notes-in(part) = {
  if type(part) == array { part.map(notes-in).flatten() }
  else if type(part) != content { () }
  else if part.func() == footnote { (part,) }
  else { notes-in(part.fields().values()) }
}

// An inside page: its heading and credit, then the picture, then the words, set from the top.
#let inside-page(card) = context {
  let path = card.at("$path")
  let body = card.at("$body", default: "")
  let height = box-height - stamp-band
  let head = if card.at("$title") != "" or card.by != "" {
    stack(
      dir: ttb,
      spacing: f.line - cap-of.typewriter * f.words,
      ..(
        if card.at("$title") != "" { heading(level: page-level, qm.ink(card, "$title")) },
        if card.by != "" { emph(qm.ink(card, "by")) },
      ).filter(part => part != none),
    )
  }
  let words = if body != "" {
    let notes = notes-in(body)
    set heading(offset: page-level)
    show heading: set text(size: f.words)
    show heading: set block(above: 2 * f.line - cap-of.typewriter * f.words, below: f.line - cap-of.display * f.words)
    // A second mark for the same note holds only its label.
    show footnote: it => super(str(1 + notes.position(one => it.body in (one.body, one.at("label", default: none)))))
    qm.region(path + "$body", body)
    for (i, one) in notes.enumerate() { par[#super(str(i + 1)) #one.body] }
  }
  let head-room = if head != none { measure(block(width: box-width, head)).height + f.gap } else { 0pt }
  let room = height - head-room
  // The picture takes what the words leave, but never less than a third of the page.
  let shown = if card.picture != none {
    let spare = if words != none { room - f.gap - measure(block(width: box-width, words)).height } else { room }
    picture(card, "picture", box-width, calc.max(room / 3, spare))
  }
  let words-from = head-room + if shown != none { measure(shown).height + f.gap } else { 0pt }
  if words != none and not fits(words, height - words-from) {
    qm.warn(path + "$body", "This page's words run past its foot, and the last of them are cut off. Shorten them or move some to another page.")
  }
  // Each part is placed on its own, at the depth the parts above it leave, so that Word keeps
  // each where the page has it.
  block(width: box-width, height: height, {
    if head != none { place(head) }
    if shown != none { place(dy: head-room, shown) }
    if words != none { place(dy: words-from, framed(height - words-from, words)) }
  })
}

// One zine page at its own size, its content box set in from the spine and fore-edge.
#let zine-page(number) = {
  let recto = calc.odd(number)
  let card = if number > 1 and number < total and number - 2 < inside.len() { inside.at(number - 2) }
  let empty = (
    if number == 1 { d.title == "" and d.number == "" and d.cover_line == "" and d.cover_image == none and d.author == "" }
    else if number == total { d.back_cover == "" and d.issued == none and d.contact == "" and d.licence == "" }
    else { card == none or not holds(card) }
  )
  let corner = bottom + if recto { right } else { left }
  box(width: page-width, height: page-height, place(
    top + left,
    dx: if recto { f.margin.spine } else { f.margin.fore },
    dy: f.margin.head,
    box(width: box-width, height: box-height, {
      if empty and guided {
        // An inside page's box to draw in stops above its stamp's band.
        let drawn = if number in (1, total) { box-height } else { box-height - stamp-band }
        place(artifact(rect(width: 100%, height: drawn, stroke: (paint: ink, thickness: 0.3pt, dash: "dotted"))))
      }
      if empty and guided and number in (1, total) {
        place(corner, dx: if recto { -label-inset } else { label-inset }, dy: -label-inset, artifact(guide-text(if number == 1 [front cover] else [back cover])))
      }
      if number == 1 { place(cover()) }
      else if number == total { place(back-cover()) }
      else {
        if not empty { place(inside-page(card)) }
        place(corner, stamp(number, empty: empty))
      }
    }),
  ))
}

#let at-cell(column, row, turned, body) = place(
  top + left,
  dx: column * page-width,
  dy: row * page-height,
  if turned { rotate(180deg, body) } else { body },
)

#let tick(x, y, dx: 0pt, dy: 0pt) = place(top + left, dx: x, dy: y, line(end: (dx, dy), stroke: hair + ink))

#let fold-ticks-across(x) = {
  tick(x, unprinted, dy: band - unprinted)
  tick(x, sheet-height - band, dy: band - unprinted)
}

// The mini's guides: a tick on each crease at the sheet's edge, the cut through the middle two
// panels, and how to print, along the edge beside page 6.
#let mini-guides() = artifact(qm.region("guides", {
  for column in (1, 2, 3) { fold-ticks-across(column * page-width) }
  tick(unprinted, page-height, dx: band - unprinted)
  tick(sheet-width - band, page-height, dx: band - unprinted)
  let label = guide-text[cut]
  for (from, to) in ((page-width, 2 * page-width - label-room / 2), (2 * page-width + label-room / 2, 3 * page-width)) {
    place(top + left, dx: from, dy: page-height, line(length: to - from, stroke: (paint: ink, thickness: hair, dash: (3pt, 2pt))))
  }
  place(top + left, dx: 2 * page-width - label-room / 2, dy: page-height - guide-size / 2, box(width: label-room, height: guide-size, align(center + horizon, label)))
  context {
    let how = guide-text[Print at 100% (actual size). Fold on ticks, cut on dashes.]
    let middle = page-height + f.margin.head + (box-height - stamp-band) / 2
    place(top + left, dx: guide-baseline - guide-cap, dy: middle + measure(how).width / 2, rotate(-90deg, origin: top + left, how))
  }
}))

#let booklet-guides(outer-back) = artifact(qm.region("guides", {
  fold-ticks-across(page-width)
  if outer-back {
    place(top + left, dx: 0pt, dy: guide-baseline - guide-cap, box(width: page-width, align(center, guide-text[Print at 100%, two-sided, flip on short edge. Fold and staple.])))
  }
}))

#if imposed and format == "mini" {
  // Page n's column, row and turn: the top row holds 5, 4, 3, 2 upside down, the bottom 6, 7, 8, 1.
  let cells = (
    (3, 1, false),
    (3, 0, true),
    (2, 0, true),
    (1, 0, true),
    (0, 0, true),
    (0, 1, false),
    (1, 1, false),
    (2, 1, false),
  )
  if guided { mini-guides() }
  for number in range(1, 9) {
    let (column, row, turned) = cells.at(number - 1)
    at-cell(column, row, turned, zine-page(number))
  }
} else if imposed {
  for k in range(calc.div-euclid(total, 4)) {
    if k > 0 { pagebreak() }
    if guided { booklet-guides(false) }
    at-cell(1, 0, false, zine-page(1 + 2 * k))
    at-cell(0, 0, false, zine-page(total - 2 * k))
    pagebreak()
    if guided { booklet-guides(k == 0) }
    at-cell(0, 0, false, zine-page(2 + 2 * k))
    at-cell(1, 0, false, zine-page(total - 1 - 2 * k))
  }
} else {
  for number in range(1, total + 1) {
    if number > 1 { pagebreak() }
    zine-page(number)
  }
}
