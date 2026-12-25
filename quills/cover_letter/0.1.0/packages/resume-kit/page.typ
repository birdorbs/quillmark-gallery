// The page: IBM Plex Sans from one left edge, with navy for the name and the headings.

#import "@local/quillmark-helper:0.2.0" as qm
#import "data.typ": contact, joined, papers, words as english

#let ink = rgb("#1a1a1a")
#let accent = rgb("#1f3a5f")
#let muted = rgb("#555555")
#let hairline = rgb("#9a9a9a")

#let face = "IBM Plex Sans"
#let size = (small: 8.8pt, body: 9.5pt, heading: 11.5pt, name: 23pt)

#let leading = 0.62em
#let gap = (section: 20pt, heading: 9.5pt, entry: 14pt, role: 11pt, part: 7pt, item: 6.75pt)
#let margins = (x: 0.75in, top: 0.65in, bottom: 0.65in)

#let sheet(paper: "us_letter", title: none, author: none, name: none, lang: "en", words: english, body) = {
  set document(title: if title != none { title } else { words.resume }, author: if author == none { () } else { author })
  set page(
    paper: papers.at(paper, default: papers.us_letter),
    margin: (x: margins.x, top: margins.top, bottom: margins.bottom),
    footer-descent: 0.25in,
    footer: context {
      if counter(page).final().first() > 1 {
        set text(size: size.small, fill: muted)
        grid(
          columns: (1fr, auto),
          name,
          [#words.page #counter(page).display(words.page-count, both: true)],
        )
      }
    },
  )
  set text(font: face, size: size.body, fill: ink, lang: lang)
  set par(leading: leading, spacing: gap.entry)
  show raw: set text(font: face, size: 1.25em)
  body
}

// An address has no space to break at. It breaks after its punctuation, or in a long run of letters,
// at an empty box, which adds no character to the text a reader copies.
#let breaking(body) = {
  show regex("[/._@?&=-]|[[:alnum:]]{32}"): it => it + box()
  body
}

// The head of the page: the name, then the contact `items` on as few lines as hold them,
// no item split. `label` is the headline, between the two.
#let header(basics, items: auto, label: true) = {
  set par(leading: 0.5em)
  let headline = if label { qm.ink(basics, "label") }
  if basics.name != "" {
    show heading: set block(above: 0pt, below: 0pt)
    show heading: set text(size: size.name, weight: "bold", fill: accent, top-edge: "cap-height", bottom-edge: "baseline")
    heading(level: 1, qm.ink(basics, "name"))
  }
  if headline != none { block(above: 11pt, below: 0pt, text(size: size.heading, headline)) }
  let items = if items == auto { contact(basics) } else { items }
  if items.len() == 0 { return }
  set text(size: size.small)
  set par(leading: 0.55em)
  let between = [#h(0.45em)·#h(0.45em)]
  block(above: if headline != none { 9pt } else { 11pt }, below: 0pt, width: 100%, layout(area => {
    let items = items.map(item => if measure(item).width > area.width { breaking(item) } else { item })
    let lines = ((),)
    for item in items {
      let longer = lines.last() + (item,)
      if lines.last().len() > 0 and measure(longer.join(between)).width > area.width {
        lines.push((item,))
      } else {
        lines.last() = longer
      }
    }
    lines.map(line => line.join(between)).join(linebreak())
  }))
}

#let summary(body) = if body != none and body != "" { block(above: 15pt, below: 0pt, body) }

#let section(title) = {
  show heading: set block(above: gap.section, below: gap.heading, sticky: true)
  show heading: set text(size: size.heading, weight: "bold", fill: accent)
  heading(level: 2, title)
}

// Room beyond the text's own width, without which Word's rounding can wrap a date.
#let slack = 2pt

// One line of an entry's head: what it says at the left, when or where at the right. The right
// takes the width it needs up to half the line, and wraps there.
#let head-line(left, right) = if right == none { block(left) } else {
  layout(area => {
    let (whole, half) = (measure(right).width, area.width / 2)
    grid(
      columns: (1fr, if whole > half { half } else { whole + slack }),
      column-gutter: 1.5em,
      align: (std.left + top, std.right + top),
      left, if whole > half { breaking(right) } else { right },
    )
  })
}

#let head(e) = {
  let role = joined((e.role, e.detail))
  let dates = if e.dates != none { text(fill: muted, e.dates) }
  if e.continues { return head-line(role, dates) }
  let note = if e.section == "publications" and e.note != none { emph(e.note) } else { e.note }
  let where = if e.place != none { e.place } else { e.site }
  let where = if where != none { text(fill: muted, where) }
  let (first, ..rest) = (joined((if e.title != none { strong(e.title) }, note)), role).filter(line => line != none) + (none,)
  let second = rest.first(default: none)
  head-line(first, dates)
  if second != none { head-line(second, where) } else if where != none { block(where) }
}

#let entry-list(entries, words: english) = {
  let body(e) = (
    e.summary,
    if e.points.len() > 0 { list(marker: [•], indent: 0pt, body-indent: 0.6em, spacing: gap.item, ..e.points) },
    if e.tail != none { text(fill: muted, e.tail) },
  ).filter(part => part != none)
  let one-line(e) = (e.role, e.detail, e.place, e.site).all(part => part == none) and body(e).len() == 0
  let between = if entries.all(one-line) { gap.item } else { gap.entry }

  for (i, e) in entries.enumerate() {
    let above = if i == 0 { gap.heading } else if e.continues { gap.role } else { between }
    let headed = (e.title, e.note, e.place, e.site, e.role, e.detail, e.dates).any(part => part != none)
    if headed { block(
      above: above,
      below: gap.part,
      width: 100%,
      breakable: false,
      sticky: body(e).len() > 0,
      {
        set block(above: leading, below: leading)
        context {
          let before = query(selector(<resume-kit-head>).before(here()))
          if e.continues and before.len() > 0 and before.last().location().page() < here().page() {
            block((words.continued)(strong(e.title)))
          }
        }
        [#metadata(none)<resume-kit-head>]
        head(e)
      },
    ) }
    for (j, part) in body(e).enumerate() {
      block(above: if j == 0 and not headed { above } else { gap.part }, below: gap.part, part)
    }
  }
}

#let term-list(terms) = {
  let named(term) = {
    term.label
    if term.label != none and term.qualifier != none [ (#term.qualifier)] else { term.qualifier }
  }
  if terms.len() == 0 { return }
  set block(above: gap.item, below: gap.item)
  block(above: gap.heading, below: gap.part, if terms.all(term => term.detail == none) {
    terms.map(named).join(", ")
  } else {
    for term in terms {
      block(par(hanging-indent: 1.2em, {
        strong(named(term))
        if named(term) != none and term.detail != none { strong[:] + [ ] }
        term.detail
      }))
    }
  })
}
