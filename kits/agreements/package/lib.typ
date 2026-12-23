// The agreements kit: a cover page of key terms over numbered standard terms.
// Two voices run through it. The agreement's fixed wording is set in the serif in near-black
// ink; what the parties fill in is set by `value` in the sans, in the blue of a pen. One
// grid holds every page: names in the narrow left column, wording in the wide right one.

// Palette

#let ink = rgb("#1d2026")
#let pen = rgb("#1f3d8a")
#let muted = rgb("#565b66")
#let hairline = rgb("#c9ccd3")

// Typefaces and the type scale

#let serif = "Literata"
#let display = "Literata 36pt"
#let sans = "Schibsted Grotesk"

#let size = (label: 6.8pt, small: 8pt, terms: 9.7pt, body: 9.8pt, section: 18pt, title: 25pt)

// Measures

#let margins = (top: 50pt, bottom: 50pt, x: 58pt)
#let aside = 118pt
#let gutter = 20pt
#let rule = (light: 0.5pt + hairline, write: 0.6pt + rgb("#7c828e"), strong: 1pt + ink)
#let papers = (us_letter: "us-letter", a4: "a4")

/// The pattern a date prints in.
#let date = "[month repr:long] [day padding:none], [year]"

#let _leading = (small: 0.5em, body: 0.56em, terms: 0.64em)

#let _blank(value) = value == none or value == "" or value == [] or value == ()

// A `lines` value written as a YAML block begins with a space and ends in a break.
#let _trimmed(body) = {
  if type(body) != content or not body.has("children") { return body }
  let children = body.children
  let breaks = (linebreak, parbreak, [ ].func())
  while children.len() > 0 and children.last().func() in breaks { let _ = children.pop() }
  while children.len() > 0 and children.first().func() in breaks { let _ = children.remove(0) }
  children.join()
}

#let _heading(level, body, ..style) = {
  show heading: set text(..style)
  show heading: set block(above: 0pt, below: 0pt, sticky: true)
  heading(level: level, body)
}

#let _small(body, fill: muted) = {
  set text(font: sans, size: size.small, fill: fill)
  set par(leading: _leading.small, spacing: _leading.small + 0.2em)
  body
}

/// Sets the page, the text and the document's title. Use it as `#show: kit.sheet.with(..)`.
/// `running-title` and `running-note` print left and right in the header from the second page
/// on. `page-label` words the page number in every footer.
#let sheet(
  paper: "us_letter",
  title: none,
  lang: "en",
  running-title: none,
  running-note: none,
  page-label: (page, pages) => [Page #page of #pages],
  body,
) = {
  set document(title: title)
  set page(
    paper: papers.at(paper, default: papers.us_letter),
    margin: margins,
    header-ascent: 20pt,
    footer-descent: 20pt,
    header: context if here().page() > 1 {
      _small(grid(
        columns: (auto, 1fr),
        column-gutter: 2em,
        align: (left + bottom, right + bottom),
        running-title, running-note,
      ))
    },
    footer: _small(align(right, context counter(page).display(page-label, both: true))),
  )
  set text(font: serif, size: size.body, fill: ink, lang: lang, hyphenate: false, number-type: "lining")
  set par(leading: _leading.body, spacing: _leading.body + 0.5em, justify: false)
  set strong(delta: 200)
  body
}

// The cover page

/// The agreement's title, the document's first heading.
#let title(body) = block(above: 0pt, below: 14pt, {
  set par(leading: 0.3em)
  _heading(1, body, font: display, size: size.title, weight: "medium", tracking: -0.01em)
})

/// What a party filled in, in the parties' voice. A blank value prints a rule to write on.
/// Inline, the rule is `width` wide; with `lines`, the value is a block and its blank is that
/// many rules across the column. `hint` prints under a blank value, and only there.
#let value(body, width: 60pt, lines: none, hint: none) = {
  if not _blank(body) {
    show heading: set text(size: size.body, weight: "bold")
    set table(stroke: rule.light)
    text(font: sans, size: 1.04em, weight: "medium", fill: pen, _trimmed(body))
  } else if lines == none {
    box(width: width, height: 0.7em, stroke: (bottom: rule.write), outset: (bottom: 2pt))
  } else {
    for i in range(lines) {
      block(width: 100%, height: if i == 0 { 11pt } else { 19pt }, above: 0pt, below: 0pt, stroke: (bottom: rule.write))
    }
    if not _blank(hint) { block(above: 4pt, below: 0pt, _small(hint)) }
  }
}

/// A term that holds more than one value: pairs of a label and its value, one under another.
#let entries(..pairs) = grid(
  columns: (auto, 1fr),
  column-gutter: 8pt,
  row-gutter: 8pt,
  ..pairs.pos().flatten(),
)

// A checkbox drawn to the height of the capitals beside it. The mark is text laid over the
// box, so the choice survives in Word and in the PDF's text.
#let _checkbox(checked) = {
  let side = 8.4pt
  if checked {
    place(box(width: side, height: side, align(center + horizon, text(
      font: sans,
      size: 11pt,
      weight: "bold",
      fill: pen,
      top-edge: "bounds",
      bottom-edge: "bounds",
      sym.times,
    ))))
  }
  box(width: side, height: side, stroke: 0.8pt + if checked { pen } else { ink.lighten(35%) })
}

/// One choice of `options`: a drawn checkbox beside its wording.
#let option(checked, body) = (checked: checked, body: body)

/// Every choice a term offers, chosen or not. Once one is checked, the others print muted.
#let options(..choices) = {
  let choices = choices.pos()
  let decided = choices.any(choice => choice.checked)
  grid(
    columns: (8.4pt, 1fr),
    column-gutter: 8pt,
    row-gutter: 7pt,
    ..choices.map(choice => (
      _checkbox(choice.checked),
      grid.cell(inset: (top: 0.7pt), text(fill: if decided and not choice.checked { muted } else { ink }, choice.body)),
    )).flatten(),
  )
}

/// One row of `key-terms`: the term's name, the sentence that explains it, and what the
/// parties agreed. `anchor` is a label the standard terms link back to.
#let term(name, note: none, anchor: none, body) = (name: name, note: note, anchor: anchor, body: body)

/// The cover page's terms, one row each between hairlines.
#let key-terms(..terms) = grid(
  columns: (aside, 1fr),
  column-gutter: gutter,
  inset: (y: 8.5pt),
  stroke: (y: rule.light),
  ..terms.pos().map(term => (
    {
      let name = _heading(2, term.name, size: size.body, weight: "semibold")
      if term.anchor != none [#name#term.anchor] else { name }
      if not _blank(term.note) { block(above: 5pt, below: 0pt, _small(term.note)) }
    },
    term.body,
  )).flatten(),
)

// The signature table

// A long email or web address with places to break: after its marks, or anywhere when it is
// longer than the column.
#let _breakable(it) = it.text.clusters().map(c => c + if c in "@./" or it.text.len() > 36 { sym.zws }).join()

/// One row of `signatures`: its label, the sentence that explains it, and one value for each
/// party. `height` is the room to write in.
#let signature-row(label, note: none, height: 20pt, ..values) = (
  label: label,
  note: note,
  height: height,
  values: values.pos(),
)

/// The signature table, one column for each of `parties`, kept whole on one page with `lead`,
/// the sentence the parties sign under.
#let signatures(parties, lead: none, ..rows) = block(breakable: false, width: 100%, above: 13pt, below: 0pt, {
  if not _blank(lead) { block(above: 0pt, below: 9pt, inset: (left: aside + gutter), lead) }
  let cell(row, body) = table.cell(stroke: (bottom: rule.write), {
    box(width: 0pt, height: row.height)
    body
  })
  table(
    columns: (aside + gutter - 14pt, ..parties.map(_ => 1fr)),
    column-gutter: 14pt,
    align: left + bottom,
    inset: (x: 0pt, y: 3.5pt),
    stroke: none,
    table.header(
      [],
      ..parties.map(party => text(font: sans, size: size.label, weight: "bold", tracking: 0.09em, fill: ink, party)),
    ),
    ..rows.pos().map(row => (
      {
        row.label
        if not _blank(row.note) { block(above: 4pt, below: 0pt, _small(row.note)) }
      },
      ..range(parties.len()).map(i => cell(row, {
        let filled = row.values.at(i, default: none)
        if not _blank(filled) {
          show regex("\S{25,}"): _breakable
          value(filled)
        }
      })),
    )).flatten(),
  )
})

/// The licence line of someone else's wording, in small type.
#let attribution(body) = block(above: 14pt, below: 0pt, inset: (left: aside + gutter), _small(body))

// The standard terms

#let _attribute(tag, name) = {
  let found = tag.match(regex(name + "=\"([^\"]*)\""))
  if found != none { found.captures.first() }
}

#let _tokens = regex("\*\*(.+?)\*\*|<span([^>]*)>(.*?)</span>|\[([^\]]+)\]\(([^)\s]+)\)")

// The inline markup of a term: bold for a defined term, a `.._link` span for a term the cover
// page defines, and links.
#let _inline(source, anchors) = {
  let at = 0
  for found in source.matches(_tokens) {
    source.slice(at, found.start)
    let (bold, tag, spanned, label, url) = found.captures
    if bold != none {
      strong(bold)
    } else if spanned != none {
      if (_attribute(tag, "class")) == none or not _attribute(tag, "class").ends-with("_link") { spanned } else {
        let marked = text(fill: pen, spanned)
        if spanned in anchors { link(anchors.at(spanned), marked) } else { marked }
      }
    } else {
      link(url, label)
    }
    at = found.end
  }
  source.slice(at)
}

// A clause's name, set apart from its text: leading bold or a `header_..` span, with the
// punctuation after it.
#let _named(source) = {
  let found = source.match(regex("^(?:\*\*(.+?)\*\*|<span class=\"header_\d\"[^>]*>(.*?)</span>)([.:]?)\s*"))
  if found == none { return (none, source) }
  let (bold, spanned, mark) = found.captures
  ((if bold != none { bold } else { spanned }) + mark, source.slice(found.end))
}

#let _read(source) = {
  let title = none
  let clauses = ()
  let closing = ()
  let counts = ()
  for line in source.split("\n") {
    if line.trim() == "" { continue }
    let heading = line.match(regex("^#+\s+(.*)$"))
    let item = line.match(regex("^(\s*)(\d+|[a-z])\.\s+(.*)$"))
    if heading != none {
      title = heading.captures.first()
    } else if item != none {
      let (indent, number, text) = item.captures
      let level = calc.quo(indent.len(), 4)
      counts = counts.slice(0, calc.min(level, counts.len()))
      counts.push(number)
      let (name, text) = _named(text)
      clauses.push((level: level, number: if number.match(regex("\d")) != none { counts.join(".") } else { number }, name: name, text: text))
    } else {
      closing.push(line)
    }
  }
  (title: title, clauses: clauses, closing: closing)
}

/// Standard terms, laid out from the text their publisher keeps them in: Markdown with a `#`
/// title, numbered clauses that open with their name in bold, `**defined terms**`, and
/// `<span class="coverpage_link">` around a term the cover page defines. Paragraphs outside
/// the clauses follow them as an attribution. `anchors` maps a cover-page term to the label
/// its row carries. A clause of ordinary length is kept on one page.
#let standard-terms(source, anchors: (:)) = {
  let read = _read(source)
  if read.title != none {
    block(above: 0pt, below: 14pt, _heading(1, read.title, font: display, size: size.section, weight: "medium"))
  }
  set text(size: size.terms)
  set par(leading: _leading.terms, spacing: _leading.terms + 0.4em)
  let clause((i, item)) = {
    let body = _inline(item.text, anchors)
    if item.level == 0 { return block(above: 0pt, below: 0pt, body) }
    let hang = if item.level == 1 { 24pt } else { 16pt }
    block(above: if i > 0 { 0.95em } else { 0pt }, below: 0pt, inset: (left: 24pt * (item.level - 1)), grid(
      columns: (hang, 1fr),
      [#item.number#if item.level > 1 [.]],
      { if item.name != none [#strong(item.name) ]; body },
    ))
  }
  let groups = ()
  for item in read.clauses {
    if item.level == 0 { groups.push((item,)) } else { groups.last().push(item) }
  }
  grid(
    columns: (aside, 1fr),
    column-gutter: gutter,
    row-gutter: 15pt,
    ..groups.map(group => {
      let head = group.first()
      let whole = group.len() == 1 and head.text.len() < 1000
      (
        _heading(2, grid(columns: (17pt, 1fr), [#head.number.#" "], head.name), size: size.terms, weight: "semibold"),
        grid.cell(breakable: not whole, group.filter(item => item.level > 0 or item.text != "").enumerate().map(clause).join()),
      )
    }).flatten(),
  )
  for line in read.closing { attribution(_inline(line, anchors)) }
}
