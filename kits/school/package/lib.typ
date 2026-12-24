// The school kit: one design for a teacher's paperwork, the lesson plan and the syllabus.
// A plate sets the page with `sheet`, opens it with `school-line`, `title` and a row or two of
// `facts`, then sets each part as a `section`: its heading in the rail on the left, its text in
// the column beside it. A name that opens with an underscore is the kit's own.

#import "@local/quillmark-helper:0.2.0" as qm

// Palette. `tint` is the accent at 40% on white, `wash` at 12%: ink reads on both at over 7:1,
// and white reads on the accent at 7.9:1.

#let _accent = rgb("#1f5b4e")
#let palette = (
  ink: rgb("#1b2220"),
  accent: _accent,
  tint: color.mix((_accent, 40%), (white, 60%), space: rgb),
  wash: color.mix((_accent, 12%), (white, 88%), space: rgb),
  muted: rgb("#56605c"),
  hairline: rgb("#c9d1ce"),
)

// Typefaces and the type scale

#let font = (serif: "Vollkorn", sans: "Fira Sans")

#let size = (label: 8.5pt, small: 10pt, body: 11pt, reading: 12pt, card: 14pt, title: 28pt)

// The height of Fira Sans's capitals. Typst measures leading from a line's baseline to the
// next line's capitals, so a line `height` apart, baseline to baseline, takes this leading.
#let _cap = 0.689
#let _leading(size, height) = height - _cap * size

// Measures. Every vertical space is a multiple of `unit`. The rail is the left-hand column that
// carries the headings; its text keeps `rail.gap` clear of the column beside it.

#let unit = 4pt
#let rail = (width: 1.4in, gap: 3 * unit, measure: 1.4in - 3 * unit)
#let rule = (strong: 0.75pt + palette.ink, light: 0.5pt + palette.hairline, accent: 0.75pt + palette.accent)
#let _papers = (us_letter: "us-letter", a4: "a4")
#let _margin = 0.75in
#let _body-size = state("school-kit-body-size", size.body)

// Dates

/// The date patterns of a paper size, for `qm.ink(d, "taught_on", kit.dates(d.paper).full)`:
/// `full` (Tue, Mar 9, 2027 · Tue 9 Mar 2027), `day` (Tue, Mar 9 · Tue 9 Mar), `short`
/// (Mar 9, 2027 · 9 Mar 2027) and `month-day` (Mar 9 · 9 Mar). US Letter writes the month
/// first, as American schools do; A4 the day first, as British and European ones do.
#let dates(paper) = if paper == "a4" {
  (
    full: "[weekday repr:short] [day padding:none] [month repr:short] [year]",
    day: "[weekday repr:short] [day padding:none] [month repr:short]",
    short: "[day padding:none] [month repr:short] [year]",
    month-day: "[day padding:none] [month repr:short]",
  )
} else {
  (
    full: "[weekday repr:short], [month repr:short] [day padding:none], [year]",
    day: "[weekday repr:short], [month repr:short] [day padding:none]",
    short: "[month repr:short] [day padding:none], [year]",
    month-day: "[month repr:short] [day padding:none]",
  )
}

/// Two days as a span: `Mar 30 – Jun 1`, or with their years where they differ.
/// `none` while either is blank.
#let span(first, last, paper: "us_letter") = if first != none and last != none {
  let pattern = if first.year() == last.year() { dates(paper).month-day } else { dates(paper).short }
  [#first.display(pattern)~– #last.display(pattern)]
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

// A `lines` field typed with a closing newline ends in a break, which would open a gap.
#let _trimmed(body) = {
  if type(body) != content or not body.has("children") { return body }
  let children = body.children
  while children.len() > 0 and children.last().func() in (linebreak, parbreak, [ ].func()) {
    let _ = children.pop()
  }
  children.join()
}

/// The parts that exist, one to a line. `none` where none does.
#let lines(..parts) = parts.pos().map(_trimmed).filter(part => not _blank(part)).join(linebreak())

// An address breaks as the Chicago Manual has it (14.18): after `//`, `:` or `@`, and before every
// other mark, so that no line ends in a dot or slash that reads as punctuation, nor in a hyphen
// that reads as a word broken at its end. Each atom, a run with no mark but the one that opens it
// (and the `//`, `:` or `@` that closes it), is set in a box, so the line breaks between atoms
// and not inside one. A hyphen stays bare between the atoms, since Word turns a hyphen inside a
// box into U+2011, which copies out as another character; `hide(sym.wj)` after it refuses the
// break after the hyphen, and reaches neither the PDF's text nor Word's. An atom wider than
// `width` breaks between its characters; with no `width`, one wider than the narrowest column
// a kit address sits in is left bare, for `_breaking` to break. Boxes add no character, so the
// address copies out as typed.
#let _atom = regex("[./_?#%~&=,;]*[^-./_?#%~&=,;:@\s]+(?:://|:|@)?(?:[./_?#%~&=,;:@]+$)?")
#let _atoms(address, width: none) = {
  let parts = ()
  let at = 0
  for found in address.matches(_atom) {
    if found.start > at { parts.push(address.slice(at, found.start)); parts.push(hide(sym.wj)) }
    parts.push(context {
      let wide = measure(found.text).width
      if width == none and wide > 22 * unit { found.text + box() } else if width != none and wide > width {
        found.text.clusters().join(box()) + box()
      } else { box(found.text) }
    })
    at = found.end
  }
  if at < address.len() { parts.push(address.slice(at)) }
  parts.join()
}

// Lets a run of characters too long for its line break. A run with `@` or `://` in it, one that
// opens `www.`, or one with a lower-case dotted host followed by a slash or by nothing but
// punctuation (`learn.university.birdorbs.example/hort120`, `school.birdorbs.example.`) is an address, and
// is set as `_atoms` has it even where it fits, so that it never breaks after a mark. Anything
// else, such as a standard's code, breaks after its punctuation: first after a dot, slash, colon,
// `@` or the like (`CCSS.` `ELA-LITERACY.` `WHST.` `6-8.1.B`), so a hyphened part such as a grade
// band `6-8` stays whole; only a part still wider than the line also breaks after its hyphens,
// and only a piece wider than that between its characters. The breaks are empty boxes, which
// leave no character behind, so the run copies out as typed and a click on it still reaches its
// field. A run that fits its line is left whole.
#let _parts = regex("[^/.,:;@_]*[/.,:;@_]+|[^/.,:;@_]+")
#let _pieces = regex("[^/.,:;@_-]*[/.,:;@_-]+|[^/.,:;@_-]+")
#let _address-like = regex("@|://|^www\.|[a-z0-9-]\.[a-z]{2,}(?:/|\W*$)")
#let _breaking(body) = layout(cell => {
  show regex("\S{12,}"): run => context {
    if run.has("text") and run.text.contains(_address-like) { return _atoms(run.text, width: cell.width) }
    if measure(run).width <= cell.width { return run }
    show _parts: part => context {
      if measure(part).width <= cell.width { return part + box() }
      show _pieces: piece => context {
        if measure(piece).width <= cell.width { return piece + box() }
        show regex(".\p{M}*"): character => character + box()
        piece
      }
      part
    }
    run
  }
  body
})

// Vollkorn draws ? and ! with a wide left side; a typesetter closes the gap.
#let _closed(body) = {
  show regex("[?!]"): mark => h(-0.08em) + mark
  body
}

// Greek in capitals drops its accents but keeps its diaeresis and its iota subscript, as ICU's
// Greek upper-casing and a browser's `text-transform: uppercase` do. An accent on a vowel before
// ι or υ, where the pair would otherwise read as one sound (αι, ει, οι, υι, αυ, ευ, ου), becomes
// a diaeresis on the ι or υ (`Μάιος` prints `ΜΑΪΟΣ`), and the disjunctive `ή` ("or"), a word on
// its own, keeps its accent (`Ή`), unlike the article `Η`. The match takes a whole stretch of
// Greek words, since tracking stops at each end of a match.
#let _greek-run = regex("\p{Greek}[\p{Greek}\p{M}]*(?:\s+\p{Greek}[\p{Greek}\p{M}]*)*")
#let _greek-accent = regex("[\x{300}-\x{36F}--[\x{308}\x{345}]]")
#let _greek-pair = regex("([αεηιουωΑΕΗΙΟΥΩ])(\p{M}+)([ιυΙΥ])(\p{M}*)")
#let _greek-strip = regex("\\b([ηΗ])[\x{313}\x{314}]?[\x{300}\x{301}]\\b|[\x{300}-\x{36F}--[\x{308}\x{345}]]")
#let _greek-caps(run) = {
  let pairs = run.text.normalize(form: "nfd").replace(_greek-pair, pair => {
    let (vowel, marks, second, after) = pair.captures
    if marks.contains(_greek-accent) and not after.contains("\u{308}") { vowel + marks + second + "\u{308}" + after } else { pair.text }
  })
  pairs.replace(_greek-strip, mark => if mark.captures.first() != none { mark.captures.first() + "\u{301}" } else { "" }).normalize(form: "nfc")
}
// Upper case, with Greek as Greek capitals have it.
#let _upper(body) = {
  show _greek-run: _greek-caps
  upper(body)
}

/// Tracked capitals, the kit's label.
#let caps(body, fill: palette.muted) = text(
  size: size.label, weight: "medium", tracking: 0.08em, fill: fill, number-width: "proportional", _upper(body),
)

// The characters of content, for cutting it short: its words and the spaces between them.
#let _plain(body) = {
  if body == none { return "" }
  if type(body) == str { return body }
  if type(body) != content { return str(body) }
  let kind = body.func()
  if body.has("text") { return body.text }
  if kind in ([ ].func(), linebreak, parbreak) { return " " }
  if kind == smartquote { return if body.double { "\"" } else { "'" } }
  if body.has("children") { return body.children.map(_plain).join(default: "") }
  if body.has("body") { return _plain(body.body) }
  if body.has("child") { return _plain(body.child) }
  ""
}

// A running head in `caps` on one line `width` wide, never smaller than the label beside it.
// Where it is too wide, its later parts go first, then the first is cut at its last word break
// that fits and an ellipsis added; a single word too long for the line is cut between letters.
#let _running(running, width) = {
  let parts = if type(running) == array { running.filter(part => not _blank(part)) } else { (running,) }
  if parts.len() == 0 or _blank(parts.first()) { return }
  let fits(body) = measure(caps(body)).width <= width
  for n in range(parts.len(), 0, step: -1) {
    let head = parts.slice(0, n).join([ · ])
    if fits(head) { return caps(head) }
  }
  let cut(pieces, joiner) = {
    for n in range(pieces.len() - 1, 0, step: -1) {
      let shortened = pieces.slice(0, n).join(joiner).trim(regex("[\s,.;:·–—-]+"), at: end) + "…"
      if fits(shortened) { return shortened }
    }
  }
  let words = _plain(parts.first()).trim().split(regex("\s+"))
  let shortened = cut(words, " ")
  if shortened == none { shortened = cut(words.first().clusters(), "") }
  if shortened == none { shortened = "…" }
  caps(shortened)
}

// A typed address, broken as `_atoms` has it, its click kept on the field it came from.
#let _address(record, key) = qm.region(record.at("$path") + key, _atoms(qm.str(record.at(key)).trim()))

/// The address at `key` of `record` as a live `mailto:` link. `none` where it is blank.
#let email(record, key) = {
  let address = record.at(key, default: "")
  if not _blank(address) { link("mailto:" + qm.str(address).trim(), _address(record, key)) }
}

/// The web address at `key` of `record` as a live link, `https://` added where none is typed.
/// `none` where it is blank.
#let website(record, key) = {
  let address = record.at(key, default: "")
  if _blank(address) { return }
  let target = qm.str(address).trim()
  if target.find(regex("^[a-zA-Z][a-zA-Z0-9+.-]*://")) == none { target = "https://" + target }
  link(target, _address(record, key))
}

// Page

/// Sets the page, the text and the PDF's title. Use it as `#show: kit.sheet.with(..)`.
/// `body-size` is the reading size, `size.body` (11 pt on 15 pt lines) for a page a teacher
/// keeps, or `size.reading` (12 pt on 16 pt) for one handed to students. `running` prints from
/// the second page in a header beside the page count, which `page-label` words: content, or an
/// array of parts that print joined by middle dots. It stays one line at the label's size: too
/// long, its later parts are left out first, then the first is shortened at a word break and an
/// ellipsis added.
#let sheet(
  paper: "us_letter",
  title: none,
  author: none,
  lang: "en",
  body-size: size.body,
  running: none,
  page-label: (n, total) => [Page #n of #total],
  body,
) = {
  let leading = _leading(body-size, body-size + unit)
  set document(title: title, author: if author == none or author == "" { () } else { author })
  set page(
    paper: _papers.at(paper, default: _papers.us_letter),
    margin: _margin,
    header-ascent: 4 * unit,
    header: context if here().page() > 1 {
      let pages = counter(page).final().first()
      grid(
        columns: (1fr, auto),
        column-gutter: 6 * unit,
        align: (left + bottom, right + bottom),
        layout(cell => _running(running, cell.width)),
        caps(page-label(counter(page).display("1"), [#pages])),
      )
      v(-unit, weak: false)
      line(length: 100%, stroke: rule.light)
    },
  )
  set text(font: font.sans, size: body-size, fill: palette.ink, lang: lang, number-type: "lining")
  set par(leading: leading, spacing: leading + unit)
  set strong(delta: 0)
  show strong: set text(weight: "semibold")
  show link: underline.with(stroke: 0.5pt + palette.accent, offset: 2pt)
  // An address in running text breaks as one in a fact does, its atoms as wide as the column.
  let column = (if paper == "a4" { 210mm } else { 8.5in }) - 2 * _margin - rail.width
  show regex("\S{12,}"): run => if run.has("text") and run.text.contains(_address-like) {
    _atoms(run.text, width: column)
  } else { run }
  set list(marker: text(fill: palette.accent, [•]), indent: 0pt, body-indent: 2 * unit, spacing: leading + unit / 2)
  set enum(indent: 0pt, body-indent: 2 * unit, spacing: leading + unit / 2)
  set footnote.entry(indent: 0pt)
  show footnote.entry: it => { show super: mark => mark + h(0.3em); it }
  show heading: set text(hyphenate: false)
  show heading.where(level: 2): it => block(above: 5 * unit, below: 0pt, width: rail.measure, text(
    size: body-size,
    weight: "semibold",
    fill: palette.accent,
    it.body,
  ))
  show heading.where(level: 3): it => block(above: 5 * unit, below: 3 * unit, sticky: true, text(
    font: font.serif,
    size: size.card,
    weight: "semibold",
    top-edge: "cap-height",
    _closed(it.body),
  ))
  _body-size.update(body-size)
  body
}

/// The one sentence of a page that leads it, such as a lesson's question, in the serif on the
/// rail heading's baseline. `none` where it is blank.
#let lead(body) = if not _blank(body) {
  set par(leading: 0.55em)
  context text(font: font.serif, size: size.card, weight: "semibold", top-edge: _cap * text.size, _closed(body))
}

/// The parts that exist, joined by middle dots on one line. `none` where none does.
#let joined(..parts) = parts.pos().filter(part => not _blank(part)).join([ · ])

/// The school's line over the title, its parts joined by middle dots. `none` where all are blank.
#let school-line(..parts) = {
  let line = joined(..parts)
  if line != none { block(above: 0pt, below: 4 * unit, text(size: size.small, fill: palette.muted, line)) }
}

/// The page's title: its one level-1 heading, in the serif. `code`, such as a course's, prints
/// on a line of its own over it, smaller and in the accent.
#let title(body, code: none) = {
  show heading: it => block(above: 0pt, below: 5 * unit, {
    set par(leading: 0.4em)
    text(font: font.serif, size: size.title, weight: "semibold", top-edge: "cap-height", _breaking(_closed(it.body)))
  })
  if code != none {
    block(above: 0pt, below: 2.5 * unit, text(font: font.serif, size: size.card, weight: "semibold", fill: palette.accent, top-edge: "cap-height", code))
  }
  heading(level: 1, body)
}

// Facts

/// A label over its value. `none` where the value is blank, so no label prints over nothing.
#let fact(name, body) = if not _blank(body) {
  block(above: 0pt, below: 0pt, breakable: false, {
    block(above: 0pt, below: 2 * unit, caps(name))
    set text(size: size.small)
    set par(leading: _leading(size.small, size.small + 3pt))
    _breaking(body)
  })
}

/// Facts one under another in a single cell. The blank ones are left out.
#let stacked(..cells) = {
  let cells = cells.pos().filter(cell => not _blank(cell))
  if cells.len() > 0 { stack(spacing: 3 * unit, ..cells) }
}

/// A row of facts on `columns`. A blank cell keeps its place, so rows set on the same columns
/// stay aligned; a row with every cell blank prints nothing.
#let facts(..cells, columns: auto) = {
  let cells = cells.pos()
  if cells.all(_blank) { return }
  let columns = if columns == auto { (1fr,) * cells.len() } else { columns }
  block(above: 0pt, below: 4 * unit, grid(
    columns: columns,
    column-gutter: 3 * unit,
    ..cells.map(cell => if _blank(cell) { [] } else { cell }),
  ))
}

// The rail

// Whether a body is short enough to keep whole on one page: under `keep` high.
#let _short(body, keep) = measure(width: page.width - 2 * _margin - rail.width, body).height < keep

/// A row of the rail: `side` in the rail, `body` in the column beside it. A row less than
/// `keep` high (by default about eight lines) never breaks across pages; a longer one breaks
/// between lines, its first lines staying with `side`. `sticky: true` keeps the row on the
/// page of the one after it, for a heading with nothing beside it. `foot`, such as a total
/// under a strong rule, is set under the row across the rail and the column, and never opens a
/// page alone: a short row keeps it whole; a long one sets it at the end of its column, after
/// the body's last block, so a body that ends in a sticky block (`block(sticky: true, ..)`)
/// carries that block's lines over with it.
#let rail-row(side, body, above: 3 * unit, sticky: false, keep: 30 * unit, foot: none) = context {
  let short = _short(body, keep)
  let row(body) = grid(columns: (rail.width, 1fr), block(width: rail.measure, side), body)
  block(above: above, below: 0pt, sticky: sticky, breakable: not short, if foot == none {
    row(body)
  } else if short {
    row(body)
    foot
  } else {
    row({
      body
      pad(left: -rail.width, foot)
    })
  })
}

/// A section: its level-2 heading in the rail, its body beside it, kept whole or broken as
/// `rail-row` keeps a row. `none` where the body is blank, so an unfilled part leaves no heading.
#let section(name, body) = if not _blank(body) { rail-row(heading(level: 2, name), body, above: 5 * unit) }

/// A section heading alone on its row, for a section whose body is a run of `rail-row`s.
#let section-head(name) = rail-row(heading(level: 2, name), none, above: 5 * unit, sticky: true)

// The depths of the headings in a body, so its shallowest can nest one level under its part.
#let _depths(body) = {
  if type(body) != content { return () }
  let fields = body.fields()
  if body.func() == heading { return (fields.at("depth", default: fields.at("level", default: 1)),) }
  if body.has("children") { return body.children.map(_depths).flatten() }
  if body.has("child") { return _depths(body.child) }
  if body.has("body") { return _depths(body.body) }
  ()
}

/// A writer's Markdown body, set under a heading of level `under`: the body's shallowest
/// heading, whether typed `#` or `##`, nests one level below it in the outline and the rest
/// follow, so no level is skipped. They print as a semibold line at the body's size, a
/// paragraph's space below it and more above, kept with what follows. A table prints as
/// `rows-table` does, its header in `caps`.
#let written(body, under: 2) = {
  let depths = _depths(body)
  let top = if depths.len() > 0 { calc.min(..depths) } else { 1 }
  set heading(offset: under + 1 - top)
  show heading: it => context block(
    above: par.spacing + unit,
    below: par.spacing,
    sticky: true,
    text(weight: "semibold", hyphenate: false, it.body),
  )
  set table(
    stroke: (_, y) => (bottom: if y == 0 { rule.strong } else { rule.light }),
    inset: (left: 0pt, right: 3 * unit, y: 1.5 * unit),
  )
  show table: set text(size: size.small, number-width: "tabular")
  show table: set par(leading: _leading(size.small, size.small + 3pt))
  show table.cell.where(y: 0): it => caps(it)
  body
}

// Parts

/// What students will be able to do: `stem` once in italic, then `items` numbered under it,
/// each completing its sentence. `none` with no item.
#let outcomes(stem, items) = {
  let items = items.filter(item => not _blank(item))
  if items.len() == 0 { return }
  block(above: 0pt, below: 2 * unit, emph(stem))
  enum(
    numbering: n => text(weight: "semibold", fill: palette.accent, number-width: "tabular", str(n)),
    ..items,
  )
}

/// A table on the content column: rows of cells, never split across pages. `header` (column
/// names, printed as `caps`) repeats on each page; `foot` is a last row under a strong rule.
/// Rows are divided by hairlines. `align` is one alignment for each column. `fill` is a function
/// of a row's index in `rows` giving its background, such as `palette.wash`, or `none`. A column
/// keeps `3 * unit` clear on its right inside its width, so a first column `rail.width` wide puts
/// the second on the rail's edge.
#let rows-table(rows, columns: auto, header: none, foot: none, align: auto, size: size.small, fill: none) = {
  if rows.len() == 0 { return }
  let count = rows.first().len()
  let columns = if columns == auto { (auto,) * (count - 1) + (1fr,) } else { columns }
  let headed = header != none
  let first = if headed { 1 } else { 0 }
  let last = first + rows.len() - 1
  set text(size: size, number-width: "tabular")
  set par(leading: _leading(size, size + 3pt))
  let whole(cell) = block(breakable: false, _breaking(cell))
  table(
    columns: columns,
    align: if align == auto { left } else { (x, _) => align.at(x) },
    inset: (x, y) => (
      left: 0pt,
      right: if x < count - 1 { 3 * unit } else { 0pt },
      top: if y == 0 { 0pt } else { 1.5 * unit },
      bottom: if y == last and foot == none { 0pt } else { 1.5 * unit },
    ),
    fill: if fill == none { none } else { (_, y) => if y >= first and y <= last { fill(y - first) } },
    stroke: (_, y) => {
      if headed and y == 0 { (bottom: rule.strong) } else if y >= first and y < last { (bottom: rule.light) } else if (
        y == last and foot != none
      ) { (bottom: rule.strong) }
    },
    ..if headed { (table.header(..header.map(caps)),) },
    ..rows.map(row => row.map(whole)).flatten(),
    ..if foot != none { foot.map(cell => text(weight: "semibold", whole(cell))) },
  )
}

/// A bar of segments laid end to end across the line, in proportion to their `amount`, for
/// what a whole divides into: a period's phases, a grade's components. Segments alternate the
/// accent and its tint with a white gap between, so a black-and-white print still shows each.
/// A segment's `label` prints inside it only where it fits with room to spare; give an array
/// of labels, longest first, and the first that fits prints. `mark` is a tick at that amount.
/// Where the segments fall short of it, the rest is an open outlined segment, drawn at the
/// first segment with no amount (a part whose length is not known, such as an untimed phase),
/// else at the end. Where they pass it, they run on past the tick hatched. The bar repeats
/// what the page says in words, so it is an artifact to a screen reader. `none` where the
/// segments add to nothing. `scale` gives the words under a boundary from the amount it stands
/// at, such as a clock time, or `none`: each centres on its boundary, the ends and the mark are
/// set first, and one that would touch another is left out.
#let bar(segments, mark: none, height: 5 * unit, scale: none) = {
  let total = segments.filter(segment => segment.amount != none).map(segment => segment.amount).sum(default: 0)
  let whole = calc.max(total, if mark == none { 0 } else { mark })
  if total <= 0 { return }
  let open = whole - total
  let pieces = ()
  for segment in segments {
    if segment.amount == none {
      if open > 0 { pieces.push((amount: open, open: true)) }
      open = 0
    } else if segment.amount > 0 {
      pieces.push((amount: segment.amount, open: false, label: segment.at("label", default: none)))
    }
  }
  if open > 0 { pieces.push((amount: open, open: true)) }
  let gap = 1pt
  let reach = unit
  let stroke = 0.75pt
  let under = if scale == none { 0pt } else { 3 * unit }
  pdf.artifact(block(above: 0pt, below: 0pt, height: height + 2 * reach + under, layout(region => {
    let at(amount) = region.width * amount / whole
    let bell = if mark != none and mark > 0 { at(mark) }
    let past = if bell != none and total > mark { bell } else { region.width }
    let x = 0pt
    let filled = 0
    for (i, piece) in pieces.enumerate() {
      let width = at(piece.amount)
      let drawn = calc.max(width - if i < pieces.len() - 1 { gap } else { 0pt }, 0.5pt)
      if piece.open {
        place(top + left, dx: x + stroke / 2, dy: reach + stroke / 2, rect(
          width: drawn - stroke,
          height: height - stroke,
          stroke: stroke + palette.accent,
        ))
      } else {
        let (fill, fore) = if calc.even(filled) { (palette.accent, white) } else { (palette.tint, palette.ink) }
        filled += 1
        let solid = calc.min(drawn, calc.max(past - x, 0pt))
        if solid > 0pt { place(top + left, dx: x, dy: reach, rect(width: solid, height: height, fill: fill, stroke: none)) }
        if solid < drawn - 0.1pt {
          let hatch = tiling(size: (3pt, 3pt), place(line(start: (0pt, 3pt), end: (3pt, 0pt), stroke: 0.6pt + palette.accent)))
          place(top + left, dx: x + solid + stroke / 2, dy: reach + stroke / 2, rect(
            width: drawn - solid - stroke,
            height: height - stroke,
            fill: hatch,
            stroke: stroke + palette.accent,
          ))
        }
        let labels = if piece.label == none { () } else if type(piece.label) == array { piece.label } else { (piece.label,) }
        let set-label(label, fill) = text(
          size: size.label, weight: "medium", tracking: 0.08em, fill: fill, number-width: "tabular", _upper(label),
        )
        let label = labels.map(label => set-label(label, fore)).find(label => measure(label).width + 6pt <= solid)
        let hatched = drawn - solid
        // Each label sits in a block, never a box: Word gets text in a box as one unbreakable
        // run, its spaces turned into U+00A0 and its hyphens into U+2011.
        if label != none {
          place(top + left, dx: x, dy: reach, block(width: solid, height: height, align(center + horizon, label)))
        } else if hatched > 0.1pt {
          // A segment that runs past the tick, too short before it for its label, labels its
          // hatched part, in the accent on a white ground.
          let chip = labels.map(label => {
            let body = set-label(label, palette.accent)
            block(width: measure(body).width + 6pt, fill: white, inset: (x: 3pt), outset: (y: 1pt), body)
          }).find(chip => measure(chip).width + 6pt <= hatched)
          if chip != none {
            place(top + left, dx: x + solid, dy: reach, block(width: hatched, height: height, align(center + horizon, chip)))
          }
        }
      }
      x += width
    }
    if bell != none {
      place(top + left, dx: bell - 0.5pt, rect(width: 1pt, height: height + 2 * reach, fill: palette.ink, stroke: none))
    }
    if scale != none {
      let boundaries = (0,)
      for piece in pieces { boundaries.push(boundaries.last() + piece.amount) }
      let fixed = (0, whole) + if bell != none { (mark,) } else { () }
      let shown = ()
      for amount in (fixed + boundaries).dedup() {
        let words = scale(amount)
        if words == none { continue }
        let body = text(size: size.label, fill: palette.muted, number-width: "tabular", words)
        let width = measure(body).width
        let left = calc.max(0pt, calc.min(at(amount) - width / 2, region.width - width))
        if shown.any(other => left < other.right + unit and other.left < left + width + unit) { continue }
        shown.push((left: left, right: left + width))
        place(std.top + std.left, dx: left, dy: height + 2 * reach + unit / 2, block(width: width, body))
      }
    }
  })))
}
