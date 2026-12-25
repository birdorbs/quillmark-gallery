// The school kit: one design for a teacher's paperwork, the lesson plan and the syllabus.
// A plate sets the page with `sheet`, opens it with `title` and `facts`, then sets each part as a
// `section`: its heading over its text, both the full width of the page. A name that opens with
// an underscore is the kit's own.

#import "@local/quillmark-helper:0.2.0" as qm

#let palette = (ink: black, muted: rgb("#555555"), hairline: rgb("#b8b8b8"))

// Typefaces and the type scale

#let font = (serif: "Vollkorn", sans: "Fira Sans")

#let size = (small: 9.5pt, body: 10.5pt, heading: 12pt, title: 19pt)

// The height of Fira Sans's capitals. Typst measures leading from a line's baseline to the
// next line's capitals, so a line `height` apart, baseline to baseline, takes this leading.
#let _cap = 0.689
#let _leading(size, height) = height - _cap * size

// Measures. Every vertical space is a multiple of `unit`. `rail` is the first column of a run of
// `rail-row`s, such as the times of a lesson; its text keeps `rail.gap` clear of the second.

#let unit = 4pt
#let rail = (width: 1.2in, gap: 3 * unit, measure: 1.2in - 3 * unit)
#let rule = (strong: 0.75pt + palette.ink, light: 0.5pt + palette.hairline)
#let _papers = (us_letter: "us-letter", a4: "a4")
#let _margin = (x: 1in, top: 0.85in, bottom: 0.75in)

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

/// Small grey type, for a running head and the words beside a name.
#let label(body) = text(size: size.small, fill: palette.muted, number-width: "proportional", body)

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

// A running head as `label` sets it, one line `width` wide.
// Where it is too wide, its later parts go first, then the first is cut at its last word break
// that fits and an ellipsis added; a single word too long for the line is cut between letters.
#let _running(running, width) = {
  let parts = if type(running) == array { running.filter(part => not _blank(part)) } else { (running,) }
  if parts.len() == 0 or _blank(parts.first()) { return }
  let fits(body) = measure(label(body)).width <= width
  for n in range(parts.len(), 0, step: -1) {
    let head = parts.slice(0, n).join([ · ])
    if fits(head) { return label(head) }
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
  label(shortened)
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
/// `running` prints from the second page in a header beside the page count, which `page-label` words: content, or an
/// array of parts that print joined by middle dots. It stays one line at the label's size: too
/// long, its later parts are left out first, then the first is shortened at a word break and an
/// ellipsis added.
#let sheet(
  paper: "us_letter",
  title: none,
  author: none,
  lang: "en",
  running: none,
  page-label: (n, total) => [Page #n of #total],
  body,
) = {
  let leading = _leading(size.body, size.body + unit)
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
        label(page-label(counter(page).display("1"), [#pages])),
      )
      v(-unit, weak: false)
      line(length: 100%, stroke: rule.light)
    },
  )
  set text(font: font.sans, size: size.body, fill: palette.ink, lang: lang, number-type: "lining")
  set par(leading: leading, spacing: leading + unit)
  set strong(delta: 0)
  show strong: set text(weight: "semibold")
  show link: underline.with(stroke: 0.4pt + palette.muted, offset: 2pt)
  // An address in running text breaks as one in a fact does, its atoms as wide as the column.
  let column = (if paper == "a4" { 210mm } else { 8.5in }) - 2 * _margin.x
  show regex("\S{12,}"): run => if run.has("text") and run.text.contains(_address-like) {
    _atoms(run.text, width: column)
  } else { run }
  set list(marker: [•], indent: 0pt, body-indent: 2 * unit, spacing: leading + unit / 2)
  set enum(indent: 0pt, body-indent: 2 * unit, spacing: leading + unit / 2)
  set footnote.entry(indent: 0pt)
  show footnote.entry: it => { show super: mark => mark + h(0.3em); it }
  show heading: set text(hyphenate: false)
  show heading.where(level: 2): it => block(above: 0pt, below: 2.25 * unit, sticky: true, text(size: size.heading, weight: "semibold", it.body))
  show heading.where(level: 3): it => block(above: 4 * unit, below: 1.75 * unit, sticky: true, text(size: size.body, weight: "semibold", it.body))
  body
}

/// The parts that exist, joined by middle dots on one line. `none` where none does.
#let joined(..parts) = parts.pos().filter(part => not _blank(part)).join([ · ])

/// The page's title: its one level-1 heading, in the serif, with a line under it that says what
/// the paper is and whose, its `parts` joined by middle dots. `logo` is the school's, a function
/// of named size arguments that returns the picture: it stands small at the right, held inside
/// 96 by 38 pt, and reaches a little over and under the title so that it moves nothing on the page.
#let title(body, logo: none, ..parts) = {
  show heading: it => block(above: 0pt, below: 2 * unit, {
    set par(leading: 0.4em)
    text(font: font.serif, size: size.title, weight: "semibold", _breaking(_closed(it.body)))
  })
  let head = {
    heading(level: 1, body)
    let line = joined(..parts)
    if line != none { block(above: 0pt, below: 0pt, line) }
  }
  if logo == none { head } else {
    let (width, height) = (24 * unit, 9.5 * unit)
    context {
      let tall = logo(height: height)
      let mark = if measure(tall).width <= width { tall } else { logo(width: width) }
      let over = calc.max(0pt, calc.min(1.5 * unit, (measure(mark).height - measure(width: page.width - 2 * _margin.x, head).height) / 2))
      block(above: 0pt, below: 0pt, grid(columns: (1fr, auto), column-gutter: 6 * unit, align: (left + horizon, right + horizon), head, pad(y: -over, mark)))
    }
  }
}

// Facts

/// The facts of a page's head, between two rules, in one or two columns. A column is an array of
/// `(name, value)` pairs; a pair whose value is blank is left out, and so is a column with none.
/// A long name takes two lines. `widths` gives the two their shares of the page.
#let facts(..columns, widths: (1fr, 1fr)) = {
  let columns = columns.pos().map(pairs => pairs.filter(((_, value)) => not _blank(value))).filter(pairs => pairs.len() > 0)
  if columns.len() == 0 { return }
  set text(size: size.small)
  set par(leading: _leading(size.small, size.small + 3.5pt))
  context block(above: 3.5 * unit, below: 0pt, width: 100%, inset: (y: 2.5 * unit), stroke: (y: rule.light), grid(
    columns: widths.slice(0, columns.len()),
    column-gutter: 4 * unit,
    ..columns.map(pairs => grid(
      columns: (calc.min(18 * unit, calc.max(..pairs.map(((name, _)) => measure(text(size: size.small, weight: "semibold", name)).width)) + 0.5pt), 1fr),
      column-gutter: 2.5 * unit,
      row-gutter: 1.75 * unit,
      ..pairs.map(((name, value)) => (text(weight: "semibold", name), _breaking(value))).flatten(),
    )),
  ))
}

// Sections

// Whether a body is short enough to keep whole on one page: under `keep` high.
#let _short(body, keep) = measure(width: page.width - 2 * _margin.x, body).height < keep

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

/// A section: its level-2 heading over its body, whole on one page where the body is short, else
/// the heading kept with its first lines. `none` where the body is blank, so an unfilled part
/// leaves no heading.
#let section(name, body, keep: 30 * unit) = if not _blank(body) {
  context block(above: 5.25 * unit, below: 0pt, width: 100%, breakable: not _short(body, keep), {
    heading(level: 2, name)
    body
  })
}

/// A section heading alone, for a section whose body breaks across pages on its own terms.
#let section-head(name) = block(above: 5.25 * unit, below: 0pt, sticky: true, heading(level: 2, name))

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
/// `rows-table` does, its header in semibold.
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
  show table.cell.where(y: 0): set text(weight: "semibold")
  body
}

// Parts

/// What students will be able to do: `stem` once, then `items` numbered under it,
/// each completing its sentence. `none` with no item.
#let outcomes(stem, items) = {
  let items = items.filter(item => not _blank(item))
  if items.len() == 0 { return }
  block(above: 0pt, below: 2 * unit, stem)
  enum(
    numbering: n => text(number-width: "tabular", str(n) + "."),
    ..items,
  )
}

/// A table on the content column: rows of cells, never split across pages. `header` (column
/// names, in semibold) repeats on each page; `foot` is a last row under a strong rule.
/// Rows are divided by hairlines. `align` is one alignment for each column. A column
/// keeps `3 * unit` clear on its right inside its width, so a first column `rail.width` wide puts
/// the second on the rail's edge.
#let rows-table(rows, columns: auto, header: none, foot: none, align: auto, size: size.small) = {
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
    stroke: (_, y) => {
      if headed and y == 0 { (bottom: rule.strong) } else if y >= first and y < last { (bottom: rule.light) } else if (
        y == last and foot != none
      ) { (bottom: rule.strong) }
    },
    ..if headed { (table.header(..header.map(name => text(weight: "semibold", name))),) },
    ..rows.map(row => row.map(whole)).flatten(),
    ..if foot != none { foot.map(cell => text(weight: "semibold", whole(cell))) },
  )
}
