// The agreements kit: a cover page of key terms over numbered standard terms.
// Two voices run through it. The agreement's fixed wording is set in the serif in near-black
// ink; what the parties fill in is set by `value` in the sans, in the blue of a pen. One
// grid holds every page: names in the narrow left column, wording in the wide right one.

// Palette

#let ink = rgb("#1d2026")
#let pen = rgb("#0a1a6b")
#let muted = rgb("#565b66")
#let hairline = rgb("#c9ccd3")

// Typefaces and the type scale

#let serif = "Literata"
#let display = "Literata 36pt"
#let sans = "Schibsted Grotesk"

#let size = (label: 6.8pt, small: 8pt, terms: 9.7pt, body: 9.8pt, parties: 12.5pt, section: 18pt, title: 29pt)

// Measures

#let margins = (top: 46pt, bottom: 44pt, x: 54pt)
#let aside = 124pt
#let gutter = 20pt
#let rule = (light: 0.5pt + hairline, write: 0.6pt + rgb("#7c828e"), strong: 0.9pt + ink)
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

// The name of a term that began on an earlier page, repeated at the top of the left column on
// each page the term continues onto.
#let _continued-name = context {
  let page = here().page()
  let on = locate-page => query(<agreements-term>).filter(mark => locate-page(mark.location().page()))
  let open = on(at => at < page).filter(mark => query(
    selector(<agreements-term-end>).after(mark.location()),
  ).first().location().page() >= page)
  if open.len() > 0 {
    place(top + left, dx: margins.x, dy: margins.top + 8pt, block(width: aside, {
      set par(leading: _leading.body)
      text(size: size.body, weight: "semibold", fill: muted, open.last().value)
    }))
  }
}

/// Sets the page, the text and the document's title and author. Use it as
/// `#show: kit.sheet.with(..)`. `author` is a `str`, or an array of one for each party.
/// `running-title` and `running-note` print left and right in the header from the second page
/// on. `page-label` words the page number in every footer.
#let sheet(
  paper: "us_letter",
  title: none,
  author: none,
  lang: "en",
  running-title: none,
  running-note: none,
  page-label: (page, pages) => [Page #page of #pages],
  body,
) = {
  set document(title: title, author: if type(author) == array { author.filter(name => not _blank(name)) } else if _blank(author) { () } else { author })
  set page(
    paper: papers.at(paper, default: papers.us_letter),
    margin: margins,
    header-ascent: 18pt,
    footer-descent: 16pt,
    header: context if here().page() > 1 {
      let part = query(<agreements-part>).filter(mark => mark.location().page() <= here().page())
      let running-title = if part.len() == 0 { running-title } else { running-title + [ · ] + part.last().value }
      _small(grid(
        columns: (auto, 1fr),
        column-gutter: 2em,
        align: (left + bottom, right + bottom),
        // Word sets the column a little narrower; the space keeps the title on one line there.
        running-title + h(24pt), running-note,
      ))
    },
    background: _continued-name,
    footer: _small(align(right, context counter(page).display(page-label, both: true))),
  )
  set text(font: serif, size: size.body, fill: ink, lang: lang, hyphenate: false, number-type: "lining")
  set par(leading: _leading.body, spacing: _leading.body + 0.5em, justify: false)
  set strong(delta: 200)
  body
}

// The cover page

// A run of letters, digits and marks that no space breaks, such as a web address, set to fit
// `width`: whole where it fits, a little smaller where that is enough, and otherwise broken
// after its marks, or anywhere when it has none. A break is an empty box,
// which adds no character, so the text copied out of the PDF is the text typed. The parts stay
// outside it: Word receives the hyphens of a boxed text as another character.
#let _fitted(width, body) = {
  show regex("[\p{Latin}\p{Greek}\p{Cyrillic}\p{N}\p{P}\p{S}]{16,}"): it => context {
    let fits(part) = measure(text(part)).width <= width
    let scale = width / measure(it).width
    let split(marks) = it.text.matches(regex("(?:\\w+://)?[^" + marks + "]*[" + marks + "]+|[^" + marks + "]+$")).map(found => found.text)
    if scale >= 1 { it } else if scale >= 0.86 { text(size: 0.995em * scale, it) } else {
      let parts = ("@", "@/", "@/?&=#", "@/?&=#._-").map(split).find(parts => parts.all(fits))
      if parts == none { parts = it.text.clusters() }
      parts.join(box())
    }
  }
  body
}

/// The agreement's title, the document's first heading. `parties`, an array of what the parties
/// are called, prints beneath in their voice, blank ones left out.
#let title(body, parties: ()) = {
  let named = parties.filter(name => not _blank(name))
  block(above: 0pt, below: if named.len() > 0 { 15pt } else { 20pt }, {
    set par(leading: 0.3em)
    _heading(1, body, font: display, size: size.title, weight: "medium", tracking: -0.012em)
  })
  if named.len() > 0 {
    block(above: 0pt, below: 16pt, layout(region => _fitted(region.width, text(font: sans, size: size.parties, weight: "medium", fill: pen, named.join(text(fill: muted)[ · ])))))
  }
}

/// The title of a part of the cover page, a level-1 heading over the `key-terms` that follow
/// it. `note`, a sentence about the part, prints beneath in small type.
#let section(body, note: none) = {
  block(above: 28pt, below: if _blank(note) { 12pt } else { 5pt }, sticky: true, _heading(1, body, font: display, size: size.section, weight: "medium"))
  if not _blank(note) { block(above: 0pt, below: 12pt, sticky: true, _small(note)) }
}

// Whether what is being set belongs to a choice the parties did not take.
#let _declined = state("agreements-declined", false)

/// What a party filled in, in the parties' voice. A blank value prints a rule to write on.
/// Inline, the rule is `width` wide, with `unit`, the word that measures it, after it; with
/// `lines`, the value is a block and its blank is that many rules across the column. `hint`
/// prints under a blank block value. In a choice the parties did not take, a blank value has no
/// rule: it prints its hint, or a dash. `over`, for a blank with `lines`, lays something on each
/// rule, such as a PDF form field: a function of the rule's index and the width and height of the
/// room above it.
#let value(body, width: 60pt, unit: none, lines: none, hint: none, over: none) = {
  if not _blank(body) {
    show heading: set text(size: size.body, weight: "bold")
    set table(stroke: rule.light)
    show raw: set text(font: sans, size: 1.25em)
    let filled = text(font: sans, size: 1.04em, weight: "medium", fill: pen, _trimmed(body))
    if lines == none { filled } else { layout(region => _fitted(region.width, filled)) }
  } else { context if _declined.get() {
    if _blank(hint) [—] else { hint }
  } else if lines == none {
    box(width: width, height: 0.7em, stroke: (bottom: rule.write), outset: (bottom: 2pt))
    if unit != none [ #unit]
  } else {
    for i in range(lines) {
      block(width: 100%, height: if i == 0 { 11pt } else { 19pt }, above: 0pt, below: 0pt, stroke: (bottom: rule.write), if over != none {
        place(bottom + left, layout(region => over(i, region.width, 15pt)))
      })
    }
    if not _blank(hint) { block(above: 4pt, below: 0pt, _small(hint)) }
  } }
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

/// Every choice a term offers, chosen or not. Once one is checked, the others print muted and
/// closed: nothing in them is left to write on.
#let options(..choices) = {
  let choices = choices.pos()
  let decided = choices.any(choice => choice.checked)
  grid(
    columns: (8.4pt, 1fr),
    column-gutter: 8pt,
    row-gutter: 7pt,
    ..choices.map(choice => {
      let declined = decided and not choice.checked
      let body = text(fill: if declined { muted } else { ink }, choice.body)
      (
        _checkbox(choice.checked),
        grid.cell(inset: (top: 0.7pt), if declined { _declined.update(true) + body + _declined.update(false) } else { body }),
      )
    }).flatten(),
  )
}

/// One row of `key-terms`: the term's name, the sentence that explains it, and what the
/// parties agreed. `anchor` is a label the standard terms link back to. A `whole` row does not
/// split across pages unless what it holds is taller than a third of a page.
#let term(name, note: none, anchor: none, whole: false, body) = (name: name, note: note, anchor: anchor, whole: whole, body: body)

#let _term-rows(terms) = grid(
  columns: (aside, 1fr),
  column-gutter: gutter,
  inset: (y: 8pt),
  stroke: (x, y) => (top: if y == 0 { rule.strong } else { rule.light }, bottom: rule.light),
  ..terms.map(term => (
    {
      let name = _heading(2, term.name, size: size.body, weight: "semibold")
      let label = {
        if term.anchor != none [#name#term.anchor] else { name }
        if not _blank(term.note) { block(above: 5pt, below: 0pt, _small(term.note)) }
      }
      if term.whole { grid.cell(breakable: false, label) } else { label }
    },
    {
      let body = [#metadata(term.name)<agreements-term>#term.body#metadata(none)<agreements-term-end>]
      if term.whole { grid.cell(breakable: false, body) } else { body }
    },
  )).flatten(),
)

/// The cover page's terms, one row each between hairlines. A term that runs onto another page
/// repeats its name there.
#let key-terms(..terms) = {
  let terms = terms.pos()
  if terms.any(term => term.whole) {
    context {
      let width = page.width - 2 * margins.x - aside - gutter
      _term-rows(terms.map(term => term + (whole: term.whole and measure(block(width: width, term.body)).height < page.height / 3)))
    }
  } else { _term-rows(terms) }
}

// The signature table

/// One row of `signatures`: its label, the sentence that explains it, and one value for each
/// party. `height` is the room to write in, which a row with nothing left to write gives up.
/// `open` says whether the row is still to be written on, where its values cannot: a form field
/// is content, and yet a blank.
#let signature-row(label, note: none, height: 20pt, open: auto, ..values) = (
  open: open,
  label: label,
  note: note,
  height: height,
  values: values.pos(),
)

/// The signature table, one column for each of `parties`, kept whole on one page with `lead`,
/// the sentence the parties sign under.
#let signatures(parties, lead: none, ..rows) = block(breakable: false, width: 100%, above: 12pt, below: 0pt, {
  if not _blank(lead) { block(above: 0pt, below: 9pt, inset: (left: aside + gutter), lead) }
  let gap = 14pt
  // The space between two parties' rules is an empty column, which keeps the rules apart in
  // Word, where a table has no gutter.
  let spaced(cells) = cells.intersperse([]).flatten()
  table(
    columns: (aside + gutter, ..spaced(parties.map(_ => 1fr)).map(width => if width == [] { gap } else { width })),
    align: left + bottom,
    inset: (x: 0pt, y: 3.5pt),
    stroke: none,
    table.header(
      [],
      ..spaced(parties.map(party => text(font: sans, size: size.label, weight: "bold", tracking: 0.09em, fill: ink, party))),
    ),
    ..rows.pos().map(row => {
      let values = range(parties.len()).map(i => row.values.at(i, default: none))
      let left = values.map(value => if row.open == auto { _blank(value) } else { row.open })
      let height = if left.any(open => open) { row.height } else { calc.min(row.height, 20pt) }
      (
        pad(right: gap, {
          row.label
          if not _blank(row.note) { block(above: 4pt, below: 0pt, _small(row.note)) }
        }),
        ..spaced(values.zip(left).map(((filled, open)) => table.cell(stroke: (bottom: if open { rule.write } else { rule.light }), {
          let room = box(width: 0pt, height: height)
          if _blank(filled) { room } else { layout(region => room + _fitted(region.width, value(filled))) }
        }))),
      )
    }).flatten(),
  )
})

/// The licence line of someone else's wording, in small type.
#let attribution(body) = block(above: 11pt, below: 0pt, inset: (left: aside + gutter), _small(body))

// The standard terms

// Reading is strict: whatever the reader does not know stops the render, since a mark that
// prints as text, or a paragraph that moves, changes a contract nobody will proofread.

#let _refuse(problem, source) = {
  let shown = source.trim().clusters()
  panic("standard-terms: " + problem + ": " + shown.slice(0, calc.min(90, shown.len())).join())
}

#let _marks = regex("\*\*|\*|<span[^>]*>|</span>|!?\[[^\[\]]+\]\([^()\s]+\)|\\\\.")

// What is left between two marks, once it holds no markup of its own.
#let _plain(source, whole) = {
  let unread = (
    (regex("<[A-Za-z/!?]"), "an HTML tag it does not read"),
    (regex("&(#\w+|\w+);"), "an HTML entity, which would print as typed"),
    (regex("!\[|\]\(|\]\[|\[\^"), "an image, or a link it does not read"),
    (regex("`|~~|\\\\"), "a Markdown mark it does not read"),
    (regex("(^|\W)_{1,2}[^\s_]([^_]*[^\s_])?_{1,2}(\W|$)"), "emphasis in underscores; it reads *asterisks*"),
  )
  for (pattern, problem) in unread {
    if source.contains(pattern) { _refuse(problem, source.slice(source.match(pattern).start)) }
  }
  source
}

// The key a linked term goes by in `anchors`: as written, or without its possessive.
#let _anchor-key(term, anchors) = {
  let base = term.replace(regex("['’]s?$"), "")
  if term in anchors or base not in anchors { term } else { base }
}

// The inline markup of a term, at any depth: `**` for a defined term, `*` for emphasis, a
// `.._link` span for a term the cover page defines, and links.
#let _inline(source, anchors) = {
  let open = ((mark: none, start: 0, body: ()),)
  let close(open, wrap) = {
    let inner = open.pop()
    open.last().body.push(wrap(inner.body.join()))
    open
  }
  let at = 0
  for found in source.matches(_marks) {
    open.last().body.push(_plain(source.slice(at, found.start), source))
    at = found.end
    let mark = found.text
    let top = open.last().mark
    if mark == "**" or mark == "*" {
      if top == mark {
        open = close(open, if mark == "**" { strong } else { emph })
      } else if open.any(part => part.mark == mark) {
        _refuse("marks that cross, " + mark + " and " + top, source.slice(open.last().start))
      } else {
        open.push((mark: mark, start: found.start, body: ()))
      }
    } else if mark.starts-with("<span") {
      if not mark.contains(regex("^<span class=\"[a-z]+_link\">$")) { _refuse("a span it does not read", source.slice(found.start)) }
      open.push((mark: "<span>", start: found.end, body: ()))
    } else if mark == "</span>" {
      if top != "<span>" { _refuse("a </span> that closes nothing", source.slice(0, found.end)) }
      let target = anchors.at(_anchor-key(source.slice(open.last().start, found.start), anchors), default: none)
      open = close(open, body => {
        let marked = text(fill: pen, body)
        if target == none { marked } else { link(target, marked) }
      })
    } else if mark.starts-with("!") {
      _refuse("an image", mark)
    } else if mark.starts-with("[") {
      let (label, url) = mark.match(regex("^\[(.+)\]\((.+)\)$")).captures
      if not url.contains(regex("^(https?://|mailto:)")) { _refuse("a link that leads nowhere outside its file", mark) }
      open.last().body.push(link(url, _inline(label, anchors)))
    } else {
      if not mark.contains(regex("^\\\\[!-/:-@\[-`{-~]$")) { _refuse("a stray backslash", source.slice(found.start)) }
      open.last().body.push(mark.slice(1))
    }
  }
  if open.len() > 1 { _refuse(open.last().mark + " that is never closed", source.slice(open.last().start)) }
  open.last().body.push(_plain(source.slice(at), source))
  open.last().body.join()
}

// A clause's name, set apart from its text: a `header_..` span, or leading bold that ends in a
// full stop or a colon or stands alone.
#let _named(source) = {
  let spanned = source.match(regex("^<span class=\"header_\d\">(.*?)</span>([.:]?)\s*"))
  let bold = source.match(regex("^\*\*([^*]+?)\*\*([.:]?)\s*"))
  let found = if spanned != none { spanned } else { bold }
  if found == none { return (none, source) }
  let name = found.captures.join()
  if spanned == none and found.end < source.len() and not name.contains(regex("[.:]$")) { return (none, source) }
  (name, source.slice(found.end))
}

#let _next(number) = if number.contains(regex("\d")) { str(int(number) + 1) } else { str.from-unicode(number.to-unicode() + 1) }

// The blocks of the source in order: `level` is a clause's depth, from 0, or for a paragraph
// the depth of the clause it stands in, none outside the clauses.
#let _read(source) = {
  let title = none
  let blocks = ()
  let numbers = ()
  let running = false
  for line in source.split(regex("\r?\n")) {
    if line.trim() == "" {
      running = false
      continue
    }
    let words = line.trim()
    let indent = line.len() - line.trim(at: start).len()
    if line.slice(0, indent).contains("\t") { _refuse("a tab; indent with spaces", line) }
    let heading = line.match(regex("^#\s+(.*?)\s*$"))
    let item = words.match(regex("^(\d+|[a-z])\.(?:\s+(.*))?$"))
    if heading != none {
      if title != none or blocks.len() > 0 { _refuse("a heading after the first line", line) }
      title = _plain(heading.captures.first(), line)
      running = false
    } else if words.contains(regex("^(#|>|[-+*]\s|\||```|[-=_*\s]{3,}$|(\d+|[A-Za-z]|[ivxlc]+)\)\s|([A-Z]|[ivxlc]{2,})\.\s)")) {
      _refuse("a line it does not read; it knows a # title, clauses numbered 1. or a., and paragraphs", line)
    } else if item != none {
      let (number, text) = item.captures
      let level = calc.quo(indent, 4)
      if calc.rem(indent, 4) != 0 or level > numbers.len() { _refuse("a clause indented by " + str(indent) + " spaces; each level is four", line) }
      let expected = if level < numbers.len() { (_next(numbers.at(level)),) } else { ("1", "a") }
      if number not in expected { _refuse("a clause numbered " + number + " where " + expected.join(" or ") + " comes next", line) }
      numbers = numbers.slice(0, level) + (number,)
      let printed = if number.contains(regex("\d")) and numbers.all(n => n.contains(regex("\d"))) and level > 0 { numbers.join(".") } else { number + "." }
      blocks.push((kind: "clause", level: level, number: printed, text: if text == none { "" } else { text }))
      running = true
    } else if running {
      let last = blocks.pop()
      last.text = (last.text + " " + words).trim()
      blocks.push(last)
    } else {
      let level = calc.min(calc.quo(indent + 1, 4), numbers.len())
      if indent > 0 and level == 0 { _refuse("a paragraph indented by " + str(indent) + " spaces, inside no clause", line) }
      if level == 0 { numbers = if blocks.any(block => block.kind == "clause") { numbers.slice(0, calc.min(1, numbers.len())) } else { () } }
      blocks.push((kind: "paragraph", level: if level == 0 { none } else { level - 1 }, text: words))
      running = true
    }
  }
  let last = blocks.position(block => block.kind == "clause")
  if last == none { _refuse("no numbered clause", source) }
  let after = blocks.rev().position(block => block.level != none)
  let end = blocks.len() - after
  (title: title, blocks: blocks.slice(0, end), closing: blocks.slice(end).map(block => block.text))
}

// Stops where `anchors` and the linked terms of the source do not answer to each other.
#let _check-anchors(source, anchors) = {
  let linked = source.matches(regex("<span class=\"[a-z]+_link\">(.*?)</span>")).map(found => _anchor-key(found.captures.first(), anchors)).dedup()
  let unanswered = linked.filter(term => term not in anchors)
  let unused = anchors.keys().filter(term => term not in linked)
  if unanswered.len() > 0 { panic("standard-terms: `anchors` leaves out terms the source links to the cover page; map each to its label, or to none: " + unanswered.join(", ")) }
  if unused.len() > 0 { panic("standard-terms: `anchors` names terms the source never links: " + unused.join(", ")) }
}

/// Standard terms, laid out from the text their publisher keeps them in: Markdown with a `#`
/// title, numbered clauses that open with their name in bold, `**defined terms**`, and
/// `<span class="coverpage_link">` around a term the cover page defines. Every paragraph prints
/// where the source has it; those after the last clause are set by `closing`. `anchors` maps
/// each cover-page term to the label its row carries, or to `none` where the cover page has no
/// such row. `part` names the terms in the header from their first page on. A clause of ordinary length is kept on one page. Markup it cannot read is an error.
#let standard-terms(source, anchors: (:), closing: attribution, part: none) = context {
  let read = _read(source)
  _check-anchors(source, anchors)
  if not _blank(part) [#metadata(part)<agreements-part>]
  if read.title != none {
    block(above: 30pt, below: 18pt, _heading(1, read.title, font: display, size: size.section, weight: "medium"))
  }
  set text(size: size.terms)
  set par(leading: _leading.terms, spacing: _leading.terms + 0.4em)
  show regex("\bSections? \d+(\.\d+)*(\([a-z]\))*"): it => it.text.replace(" ", "\u{a0}")

  // One hang for each level, so every number in the terms fits and every text at that level
  // shares an edge.
  let hang(level) = {
    let numbers = read.blocks.filter(block => block.kind == "clause" and block.level == level)
    let widest = calc.max(0pt, ..numbers.map(block => measure(block.number).width))
    calc.max(if level == 1 { 24pt } else { 16pt }, widest + 7pt)
  }
  let hangs = range(1, calc.max(1, ..read.blocks.map(block => if block.level == none { 0 } else { block.level + 1 }))).map(hang)
  let edge(level) = hangs.slice(0, level).sum(default: 0pt)

  let part(item, first: false, leads: false) = {
    let above = if first { 0pt } else if item.kind == "paragraph" { 1.15em } else { 0.95em }
    if item.kind == "paragraph" or item.level == 0 {
      let level = if item.level == none { 0 } else { item.level }
      return block(above: above, below: 0pt, inset: (left: edge(level)), _inline(item.text, anchors))
    }
    let (name, text) = _named(item.text)
    block(above: above, below: 0pt, sticky: leads, inset: (left: edge(item.level - 1)), grid(
      columns: (hangs.at(item.level - 1), 1fr),
      item.number,
      { if name != none { strong(_inline(name, anchors)) + [ ] }; _inline(text, anchors) },
    ))
  }

  let groups = ()
  for item in read.blocks {
    if item.level == none or item.level == 0 and item.kind == "clause" { groups.push((item,)) } else { groups.last().push(item) }
  }
  grid(
    columns: (aside, 1fr),
    column-gutter: gutter,
    row-gutter: 15pt,
    ..groups.map(group => {
      let head = group.first()
      let label = []
      if head.kind == "clause" {
        let (name, text) = _named(head.text)
        head.text = text
        label = if name == none { std.text(weight: "semibold", head.number) } else {
          _heading(2, grid(columns: (17pt, 1fr), [#head.number#" "], _inline(name, anchors)), size: size.terms, weight: "semibold")
        }
      }
      let items = if head.text == "" { group.slice(1) } else { (head,) + group.slice(1) }
      let whole = items.all(item => item.kind == "paragraph" or item.level == 0) and items.map(item => item.text.len()).sum(default: 0) < 1000
      let body = items.enumerate().map(((i, item)) => {
        let next = items.at(i + 1, default: none)
        let leads = next != none and item.level != none and next.level != none and next.level > item.level and (_named(item.text).last() == "" or item.text.ends-with(":"))
        part(item, first: i == 0, leads: leads)
      }).join()
      (label, grid.cell(breakable: not whole, body))
    }).flatten(),
  )
  for line in read.closing { closing(_inline(line, anchors)) }
}
