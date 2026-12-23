// The parts of the report kit. `lib.typ` names the ones a plate may use; the rest serve them.
// The document's title is the level-1 heading, and sections start at level 2.

#import "@local/quillmark-helper:0.2.0" as qm

// Palette. `accent` is the default a quill replaces through `sheet(accent: ..)`.

#let ink = rgb("#16191d")
#let accent = rgb("#1d4f91")
#let muted = rgb("#59616d")
#let hairline = rgb("#d3d7de")
#let wash = rgb("#f4f5f7")
#let tones = (neutral: muted, good: rgb("#1a7447"), warn: rgb("#96580a"), bad: rgb("#b3261e"))

// Typefaces and the type scale

#let serif = "Source Serif 4"
#let sans = ("Public Sans", serif)
#let mono = ("JetBrains Mono", serif)

#let size = (
  label: 7pt,
  running: 7.5pt,
  small: 8.5pt,
  table: 8.5pt,
  fact: 9pt,
  body: 11pt,
  subsection: 12.5pt,
  section: 16pt,
  title: 26pt,
  covers: (34pt, 28pt, 23pt),
)

// Measures. Space between parts is a multiple of `unit`; the text block is `text-width` wide on
// every paper, about 72 characters of the body face.

#let unit = 6pt
#let text-width = 5.2in
#let rule = (strong: 0.8pt + ink, medium: 0.5pt + ink, light: 0.5pt + hairline)
#let papers = (us_letter: (name: "us-letter", width: 8.5in), a4: (name: "a4", width: 210mm))
#let margins = (top: 1.2in, bottom: 1.25in)

// Theme

#let theme = state("report-kit-theme", (accent: accent))

// A tone is a colour, `accent` (the quill's own) or a key of `tones`.
#let tone-colour(tone) = if type(tone) == color { tone } else if tone == "accent" { theme.get().accent } else { tones.at(tone, default: tones.neutral) }

// Nothing to print: an empty value, or one that holds only spaces and the marks `qm.region`
// leaves around nothing.
#let blank(body) = {
  if body in (none, "", []) { return true }
  if type(body) != content { return false }
  if body.func() in (metadata, [ ].func()) { return true }
  body.has("children") and body.children.all(blank)
}

// Text

/// A tracked small-cap label, the kit's recurring device.
#let label(body, fill: muted) = text(
  font: sans,
  size: size.label,
  weight: "semibold",
  tracking: 0.09em,
  fill: fill,
  number-type: "lining",
  number-width: "proportional",
  upper(body),
)

// A `lines` field typed with a closing newline ends in a break, which would open a gap
// before whatever follows it.
#let trimmed(body) = {
  if type(body) != content or not body.has("children") { return body }
  let children = body.children
  while children.len() > 0 and children.last().func() in (linebreak, parbreak, [ ].func()) {
    let _ = children.pop()
  }
  children.join()
}

/// The parts that exist, one to a line. `none` where none does.
#let lines(..parts) = parts.pos().map(trimmed).filter(part => not blank(part)).join(linebreak())

/// A status word on a tinted field. `tone` is `neutral`, `accent`, `good`, `warn`, `bad` or a
/// colour. A blank word prints nothing.
#let pill(word, tone: "neutral") = if not blank(word) { context {
  let colour = tone-colour(tone)
  box(
    fill: colour.lighten(90%),
    radius: 2pt,
    inset: (x: 4.5pt),
    outset: (y: 2.5pt),
    text(
      font: sans,
      size: size.label,
      weight: "semibold",
      tracking: 0.08em,
      fill: colour,
      number-type: "lining",
      upper(word),
    ),
  )
} }

/// A label over its value, the cell `facts` is made of. `none` where the value is blank.
#let fact(name, body) = if not blank(body) {
  block(above: 0pt, below: unit, label(name))
  block(above: 0pt, below: 0pt, body)
}

/// A strip of labelled facts between two hairlines. Without `columns`, the cells that exist
/// stand in one row from edge to edge, each as wide as it needs, and wrap onto further rows when
/// they do not fit. With `columns`, they fill that grid and a `none` cell leaves its place empty.
/// `ruled: false` drops the lines. With no cell it prints nothing.
#let facts(..cells, columns: auto, ruled: true) = {
  let cells = if columns == auto { cells.pos().filter(cell => cell != none) } else { cells.pos() }
  if cells.all(cell => cell == none) { return }
  let gutter = 4 * unit
  set text(font: sans, size: size.fact, number-type: "lining")
  set par(justify: false, leading: 0.5em)
  block(
    width: 100%,
    above: 3 * unit,
    below: 3 * unit,
    stroke: if ruled { (top: rule.light, bottom: rule.light) },
    inset: if ruled { (y: 1.5 * unit) } else { 0pt },
    if columns != auto {
      grid(columns: columns, column-gutter: gutter, row-gutter: 2 * unit, ..cells)
    } else {
      layout(space => {
        let rows = ((),)
        let used = 0pt
        for cell in cells {
          let width = calc.min(measure(cell).width, space.width)
          if rows.last().len() > 0 and used + gutter + width > space.width {
            rows.push(())
            used = 0pt
          }
          used += width + if rows.last().len() > 0 { gutter }
          rows.last().push((width, cell))
        }
        let single = rows.len() == 1
        stack(spacing: 2 * unit, ..rows.map(row => grid(
          columns: row.map(cell => cell.first()),
          column-gutter: if single { 1fr } else { gutter },
          ..row.map(cell => cell.last()),
        )))
      })
    },
  )
}

/// The people behind a document, one to a line: each `(name: .., detail: ..)`, the detail
/// (a role, a team, an address) beside the name in small type. `none` where there is nobody.
#let byline(..people) = {
  let people = people.pos().filter(person => person != none and not blank(person.name))
  if people.len() == 0 { return }
  set text(font: sans, size: size.fact, number-type: "lining")
  set par(justify: false, leading: 0.5em)
  grid(
    columns: (auto, 1fr),
    column-gutter: 2.5 * unit,
    row-gutter: 1.25 * unit,
    ..people.map(person => (
      text(weight: "semibold", person.name),
      pad(top: (size.fact - size.small) * 0.75, text(size: size.small, fill: muted, person.at("detail", default: none))),
    )).flatten(),
  )
}

/// A passage set apart by a rule in its tone down the left: a note, a decision, a risk. A blank
/// body prints nothing.
#let callout(body, title: none, tone: "accent") = if not blank(body) { context {
  let colour = tone-colour(tone)
  block(
    width: 100%,
    above: 2.5 * unit,
    below: 2.5 * unit,
    stroke: (left: 2pt + colour),
    inset: (left: 2 * unit, y: 0.5 * unit),
    {
      if not blank(title) { block(above: 0pt, below: 1.25 * unit, sticky: true, label(fill: colour, title)) }
      body
    },
  )
} }

// Page

// A section number without the title's level: `2`, `2.1`; in an appendix `A`, `A.1`.
#let section-numbering(pattern) = (..numbers) => {
  let levels = numbers.pos().slice(1)
  if levels.len() in (1, 2, 3) { numbering(pattern, ..levels) }
}

// A captioned table of up to `whole-rows` rows stays on one page; a longer one breaks between
// rows and repeats its headings.
#let whole-rows = 12
#let row-count(body) = {
  if type(body) != content or body.func() != table { return 0 }
  let cells = body.children.map(child => if child.has("children") { child.children.len() } else { 1 }).sum(default: 0)
  let columns = if type(body.columns) == array { body.columns.len() } else if type(body.columns) == int { body.columns } else { 1 }
  calc.ceil(cells / calc.max(1, columns))
}

#let running(body) = {
  set par(justify: false, leading: 0.45em)
  text(font: sans, size: size.running, fill: muted, number-type: "lining", body)
}

// Two runs of small type at the two edges of a line. Each keeps one line while both fit; the
// longer one wraps when they do not. The shorter one's column is `slack` wider than its text,
// since Word measures the same words a little wider.
#let spread(left-part, right-part, valign) = layout(space => {
  let gutter = 4 * unit
  let (a, b) = (measure(running(left-part)).width, measure(running(right-part)).width)
  let half = (space.width - gutter) / 2
  let slack = 3 * unit
  let columns = if a + b + gutter + slack <= space.width or b + slack <= half { (1fr, b + slack) } else if a + slack <= half { (a + slack, 1fr) } else { (1fr, 1fr) }
  grid(
    columns: columns,
    column-gutter: gutter,
    align: (left + valign, right + valign),
    running(left-part), running(right-part),
  )
})

/// Sets the page, the body's typography and the document's title. Use it as
/// `#show: kit.sheet.with(..)`. `accent` is the quill's colour. `numbered` numbers the sections.
/// `running-title` and `running-note` print left and right in the header from the second page
/// on; `marking` prints in every footer, across from the page number, which `folio` words from
/// the page and the page count (`none` prints no number) when there is more than one page. `margin` overrides any side of the
/// page's margins. `math-font` names a math face the quill carries, in place of the engine's own.
#let sheet(
  paper: "us_letter",
  title: none,
  author: (),
  lang: "en",
  accent: accent,
  numbered: true,
  running-title: none,
  running-note: none,
  marking: none,
  folio: (page, total) => [Page #page of #total],
  math-font: none,
  margin: (:),
  body,
) = {
  let paper = papers.at(paper, default: papers.us_letter)
  let side = (paper.width - text-width) / 2
  set document(title: title, author: author)
  theme.update((accent: accent))
  set page(
    paper: paper.name,
    margin: (left: side, right: side, ..margins) + margin,
    header-ascent: 4 * unit,
    footer-descent: 5 * unit,
    header: context {
      let covered = query(<report-kit-cover>).any(mark => mark.location().page() == here().page())
      if here().page() > 1 and not covered {
        spread(running-title, running-note, bottom)
        v(-unit / 2)
        line(length: 100%, stroke: rule.light)
      }
    },
    footer: context {
      let covered = query(<report-kit-cover>).any(mark => mark.location().page() == here().page())
      if not covered {
        spread(marking, if folio != none and counter(page).final().first() > 1 { folio(counter(page).display("1"), counter(page).final().first()) }, top)
      }
    },
  )

  set text(font: serif, size: size.body, fill: ink, lang: lang, number-type: "old-style")
  set par(justify: true, leading: 0.68em, spacing: 1.05em, linebreaks: "optimized")
  set strong(delta: 200)

  // Headings

  set heading(numbering: if numbered { section-numbering("1.1") })
  show heading: set text(font: sans, weight: "semibold", number-type: "lining", hyphenate: false)
  show heading: set par(justify: false, leading: 0.45em)
  show heading: it => {
    if it.level == 1 { return it }
    let spec = if it.level == 2 {
      (size: size.section, above: 5 * unit, below: 2.25 * unit)
    } else if it.level == 3 {
      (size: size.subsection, above: 4 * unit, below: 1.75 * unit)
    } else {
      (size: size.body, above: 3 * unit, below: 1.5 * unit)
    }
    let number = if it.numbering != none and it.level <= 4 { counter(heading).display(it.numbering) }
    block(above: spec.above, below: spec.below, sticky: true, text(size: spec.size, {
      if number != none { text(fill: accent, number) + h(0.6em) }
      it.body
    }))
  }
  show heading.where(level: 1): set text(size: size.title, tracking: -0.012em)
  show heading.where(level: 1): set block(above: 0pt, below: 0pt)

  // Running text

  show link: set text(fill: accent)
  show ref: set text(fill: accent)
  show cite: set text(fill: accent)
  set list(marker: (text(fill: muted)[–], text(fill: muted)[·]), indent: 0pt, body-indent: 0.75em)
  set enum(indent: 0pt, body-indent: 0.75em, numbering: n => text(font: sans, size: size.fact, number-type: "lining", fill: muted, numbering("1.", n)))
  set terms(hanging-indent: 1.5em)
  show quote.where(block: true): it => block(
    width: 100%,
    above: 2.5 * unit,
    below: 2.5 * unit,
    inset: (left: 2 * unit),
    stroke: (left: 1pt + hairline),
    {
      it.body
      if it.attribution != none {
        block(above: 1.25 * unit, text(font: sans, size: size.small, style: "normal", fill: muted)[— #it.attribution])
      }
    },
  )
  set line(stroke: rule.light)
  set footnote.entry(separator: line(length: 3 * unit * 2, stroke: rule.light), gap: 0.6em, indent: 0pt)
  show footnote.entry: set text(size: size.small)
  show footnote.entry: set par(leading: 0.55em)

  // Code

  set raw(theme: "code.tmTheme")
  show raw: set text(font: mono, size: 8.5pt, number-type: "lining", features: (calt: 0))
  show raw.where(block: true): it => block(
    width: 100%,
    fill: wash,
    radius: 2pt,
    inset: (x: 1.5 * unit, y: 1.5 * unit),
    above: 2.5 * unit,
    below: 2.5 * unit,
    {
      set par(justify: false, leading: 0.62em)
      it
    },
  )

  // Tables and figures

  set table(
    stroke: (_, y) => (top: if y == 0 { rule.strong } else if y == 1 { rule.medium } else { rule.light }, bottom: rule.light),
    inset: (x, _) => (left: if x == 0 { 0pt } else { unit }, right: unit, y: 0.9 * unit),
  )
  show table: set text(font: sans, size: size.table, number-type: "lining")
  show table.cell: it => {
    set text(number-width: "tabular") if it.y > 0 and it.align != auto and it.align.x == right
    it
  }
  show table: set par(justify: false, leading: 0.5em)
  show table.cell.where(y: 0): set text(weight: "semibold")
  show figure: set align(left)
  show figure: set block(above: 3.5 * unit, below: 3.5 * unit)
  set figure(gap: 1.5 * unit)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: raw): set figure.caption(position: top)
  show figure.where(kind: raw): set block(breakable: true)
  show figure.where(kind: table): it => {
    set block(breakable: row-count(it.body) > whole-rows)
    it
  }
  show figure.caption: it => {
    set text(font: sans, size: size.small, number-type: "lining")
    set par(justify: false, leading: 0.5em)
    set align(left)
    block(sticky: it.position == top, {
      text(weight: "semibold", it.supplement + [ ] + context it.counter.display(it.numbering))
      h(0.75em)
      it.body
    })
  }
  set math.equation(numbering: "(1)")
  show math.equation: set text(font: if math-font != none { math-font } else { "Noto Sans Math" }, number-type: "lining")

  // References and contents

  set bibliography(title: none)
  show bibliography: set text(size: 9.5pt)
  show bibliography: set par(justify: false, leading: 0.58em, spacing: 0.9em)
  show outline.entry: it => {
    let top = it.level == 2
    set text(font: sans, size: if top { size.fact } else { size.small }, fill: ink, number-type: "lining", weight: if top { "semibold" } else { "regular" })
    show link: set text(fill: ink)
    block(above: if top { 2 * unit } else { 1.1 * unit }, below: 0pt, link(it.element.location(), it.indented(
      if it.prefix() != none { text(fill: accent, it.prefix()) },
      it.body() + box(width: 1fr, inset: (x: unit), if not top { repeat(gap: 3pt, text(fill: hairline)[.]) }) + text(weight: "regular", fill: muted, number-width: "tabular", it.page()),
    )))
  }

  body
}

// Openings

// The head shared by `title-block` and `cover`: a label, the title as the level-1 heading, a
// subtitle.
#let masthead(title, kicker, subtitle, title-size, fallback: none) = {
  let title-size = if title-size == none { fallback } else { title-size }
  if not blank(kicker) {
    block(above: 0pt, below: 2 * unit, context label(fill: theme.get().accent, kicker))
  }
  if not blank(title) {
    show heading.where(level: 1): set text(size: title-size)
    heading(level: 1, numbering: none, title)
  }
  if not blank(subtitle) {
    set par(justify: false, leading: 0.5em)
    block(above: 2 * unit, below: 0pt, text(size: title-size * 0.52, style: "italic", fill: muted, subtitle))
  }
}

/// The head of a first page: `kicker` (a label: the organisation, the kind of document), the
/// title as the level-1 heading, a subtitle, the `byline`, and a strip of `facts`.
#let title-block(title, kicker: none, subtitle: none, byline: none, facts: none) = {
  masthead(title, kicker, subtitle, size.title)
  if byline != none { block(above: 3 * unit, below: 0pt, byline) }
  if facts != none { facts } else { v(4 * unit) }
}

/// A cover page: the same parts as `title-block`, set large on a page of their own, with the
/// byline and the facts at its foot. A long title is set smaller. The page carries no header or
/// footer.
#let cover(title, kicker: none, subtitle: none, byline: none, facts: none) = {
  [#metadata(none) <report-kit-cover>]
  v(1fr)
  context line(length: 6 * unit, stroke: 2pt + theme.get().accent)
  v(3 * unit)
  context {
    let fits(title-size) = measure(width: text-width, text(font: sans, weight: "semibold", size: title-size, title)).height <= 3.6 * title-size
    masthead(title, kicker, subtitle, size.covers.find(fits), fallback: size.covers.last())
  }
  v(4fr)
  if byline != none { block(above: 0pt, below: 0pt, byline) }
  if facts != none { facts }
  pagebreak(weak: true)
}

// Parts of a report

/// A Markdown body whose highest heading, `#` or `##` as the writer chose, becomes a section:
/// level 2, one under the title.
#let sections(body) = {
  if type(body) != content { return body }
  let children = if body.has("children") { body.children } else { (body,) }
  let depth-of(child) = if child.has("depth") { child.depth } else { child.level }
  let depths = children.filter(child => child.func() == heading).map(depth-of)
  set heading(offset: 2 - calc.min(2, ..depths))
  // The engine gives a `{.unnumbered}` heading a fixed level, which no offset moves.
  children.map(child => if child.func() == heading and not child.has("depth") {
    let moved = heading(depth: child.level, numbering: none, child.body)
    if child.has("label") [#moved#child.label] else { moved }
  } else { child }).join()
}

// A heading set as a label, for a part that is not a numbered section.
#let part-heading(title) = {
  show heading: it => block(above: 0pt, below: 1.75 * unit, sticky: true, label(it.body))
  heading(level: 2, numbering: none, outlined: false, title)
}

/// The summary that opens a report, under its own label and closed by a hairline.
#let summary(body, title: [Summary]) = if not blank(body) { block(
  width: 100%,
  above: 0pt,
  below: 4 * unit,
  stroke: (bottom: rule.light),
  inset: (bottom: 3 * unit),
  {
    part-heading(title)
    body
  },
) }

/// The table of contents: the sections after it, to `depth` levels below the title.
#let contents(title: [Contents], depth: 2) = context block(
  width: 100%,
  above: 0pt,
  below: 4 * unit,
  stroke: (bottom: rule.light),
  inset: (bottom: 3 * unit),
  {
    part-heading(title)
    outline(
      title: none,
      target: selector(heading).after(here()),
      depth: depth + 1,
      indent: n => if n > 1 { (n - 1) * 1.5em } else { 0em },
    )
  },
)

/// An unnumbered section heading that still appears in the contents, such as References.
#let plain-heading(title) = heading(level: 2, numbering: none, title)

/// Everything in `body` is appendix matter: its level-2 headings are lettered A, B, C under
/// `word`, and the headings beneath them are numbered A.1 where `numbered`. A blank body prints
/// nothing.
#let appendices(body, numbered: true, word: [Appendix]) = if not blank(body) {
  counter(heading).update((..numbers) => (numbers.pos().first(),))
  set heading(numbering: section-numbering("A.1"), supplement: word)
  show heading.where(level: 2): it => block(above: 5 * unit, below: 2.25 * unit, sticky: true, {
    block(above: 0pt, below: 1.25 * unit, sticky: true, label[#word #counter(heading).display(it.numbering)])
    text(size: size.section, it.body)
  })
  show heading: it => if it.level > 2 and not numbered {
    block(above: if it.level == 3 { 4 * unit } else { 3 * unit }, below: 1.75 * unit, sticky: true, text(size: if it.level == 3 { size.subsection } else { size.body }, it.body))
  } else { it }
  body
}

// Tables from fields

/// One column of `data-table`: its heading, and the function that prints a cell from
/// `(row, index)`. `width` is any table column width; `align` is `left`, `right` or `center`.
#let column(heading, cell, width: auto, align: left) = (heading: heading, cell: cell, width: width, align: align)

/// A column printing the field at `key` with `qm.ink`, so a click on a cell opens it.
#let field-column(heading, key, width: auto, align: left, format: none) = column(
  heading,
  width: width,
  align: align,
  (row, i) => if format == none { qm.ink(row, key) } else { qm.ink(row, key, format) },
)

/// A table of rows from a field, in the style of the body's own tables. It repeats its headings
/// on every page and never splits a row. `foot` is a last row of cells under a rule, such as a
/// total. With no rows it draws nothing.
#let data-table(rows, ..columns, foot: none) = {
  let columns = columns.pos().filter(column => column != none)
  if rows.len() == 0 or columns.len() == 0 { return }
  let last = columns.len() - 1
  table(
    columns: columns.map(column => column.width),
    align: (x, _) => columns.at(x).align + top,
    inset: (x, _) => (left: if x == 0 { 0pt } else { unit }, right: if x == last { 0pt } else { unit }, y: 0.9 * unit),
    table.header(..columns.map(column => column.heading)),
    ..rows.enumerate().map(((i, row)) => columns.map(column => block(breakable: false, (column.cell)(row, i)))).flatten(),
    ..if foot != none {
      (table.hline(stroke: rule.medium), ..foot.map(cell => table.cell(stroke: (bottom: rule.strong), text(weight: "semibold", cell))))
    },
  )
}
