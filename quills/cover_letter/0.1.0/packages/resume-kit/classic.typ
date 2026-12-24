// The classic one-column look: EB Garamond, a brick accent, small-cap headings over a hairline.

#import "@local/quillmark-helper:0.2.0" as qm
#import "data.typ": contact, joined, papers, words as english

#let ink = rgb("#161616")
#let accent = rgb("#7a2e22")
#let muted = rgb("#555555")
#let hairline = rgb("#9a9a9a")

#let serif = "EB Garamond"
#let size = (small: 9.5pt, body: 10.5pt, heading: 12.5pt, label: 13.5pt, name-least: 26pt, name: 32pt)

#let leading = 0.56em
#let gap = (section: 19pt, heading: 10pt, entry: 14pt, role: 12pt, part: 7.5pt, item: 7.5pt)
// Bullets hang in the margin, so that every line of text starts on one edge.
#let hang = 0.948 * size.body
#let rule = 0.5pt + hairline
#let margins = (x: 0.8in, top: 0.7in, bottom: 0.65in)

#let sheet(paper: "us_letter", title: none, author: none, name: none, lang: "en", words: english, body) = {
  set document(title: if title != none { title } else { words.resume }, author: if author == none { () } else { author })
  set page(
    paper: papers.at(paper, default: papers.us_letter),
    margin: (left: margins.x - hang, right: margins.x, top: margins.top, bottom: margins.bottom),
    footer-descent: 0.25in,
    footer: context {
      if counter(page).final().first() > 1 {
        set text(size: size.small, fill: muted, style: "italic")
        pad(left: hang, grid(
          columns: (1fr, auto),
          name,
          [#words.page #counter(page).display(words.page-count, both: true)],
        ))
      }
    },
  )
  set text(font: serif, size: size.body, fill: ink, lang: lang)
  set par(leading: leading, spacing: gap.entry)
  set strong(delta: 200)
  show raw: set text(font: serif, size: 1.25em)
  pad(left: hang, body)
}

#let dot = text(fill: accent, size: 0.8em, "•")

// An address has no space to break at. It breaks after its punctuation, or in a long run of letters,
// at an empty box, which adds no character to the text a reader copies.
#let breaking(body) = {
  show regex("[/._@?&=-]|[[:alnum:]]{32}"): it => it + box()
  body
}

#let header(basics, separator: dot) = {
  set par(leading: leading)
  let named = basics.name != "" or basics.label != ""
  if named {
    let set-name = text.with(weight: "regular", top-edge: "cap-height", bottom-edge: "baseline")
    show heading: set block(above: 0pt, below: 0pt)
    let label = text(size: size.label, style: "italic", fill: muted, qm.ink(basics, "label"))
    layout(area => {
      let name = qm.ink(basics, "name")
      // A name too long for one line shrinks to the least size, then wraps.
      let wide(at) = measure(set-name(size: at, name)).width
      let at = size.name * calc.clamp(0.99 * (area.width / calc.max(1pt, wide(size.name))), size.name-least / size.name, 1)
      show heading: set text(size: at, weight: "regular", top-edge: "cap-height", bottom-edge: "baseline")
      let beside = name != none and wide(at) + measure(label).width + 24pt < area.width
      let name = if name != none { heading(level: 1, name) }
      if beside {
        grid(
          columns: (auto, 1fr),
          align: (left + bottom, right + bottom),
          name, label,
        )
      } else {
        name
        if basics.label != "" { block(above: 12pt, below: 0pt, label) }
      }
    })
  }
  let items = contact(basics)
  if items.len() > 0 {
    set text(size: size.small)
    let between = [#h(0.6em)#separator#h(0.6em)]
    block(above: if named { 12pt } else { 0pt }, below: 0pt, layout(area => {
      let lines = ((),)
      for item in items.map(item => if measure(item).width > area.width { breaking(item) } else { item }) {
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
}

#let summary(body) = if body != none and body != "" { block(above: 14pt, below: 0pt, body) }

#let section(title) = {
  show heading: it => block(
    above: gap.section,
    below: gap.heading,
    sticky: true,
    width: 100%,
    inset: (bottom: 3.5pt),
    stroke: (bottom: rule),
    text(size: size.heading, weight: "regular", fill: accent, tracking: 0.06em, smallcaps(it.body)),
  )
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
  let role = joined((if e.role != none { emph(e.role) }, e.detail))
  let dates = e.dates
  if e.continues { return head-line(role, dates) }
  let note = if e.section == "publications" and e.note != none { emph(e.note) } else { e.note }
  let where = if e.place != none { e.place } else { e.site }
  let where = if where != none { text(style: "italic", where) }
  let (first, ..rest) = (joined((if e.title != none { strong(e.title) }, note)), role).filter(line => line != none) + (none,)
  let second = rest.first(default: none)
  head-line(first, dates)
  if second != none { head-line(second, where) } else if where != none { block(where) }
}

#let entry-list(entries, words: english) = {
  let body(e) = (
    e.summary,
    if e.points.len() > 0 { pad(left: -hang, list(marker: [•], indent: 0pt, body-indent: 0.6em, spacing: gap.item, ..e.points)) },
    if e.tail != none { text(style: "italic", fill: muted, e.tail) },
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
