// The classic one-column look: EB Garamond, a brick accent, small-cap headings over a hairline.

#import "data.typ": contact, words as english

#let ink = rgb("#161616")
#let accent = rgb("#7a2e22")
#let muted = rgb("#555555")
#let hairline = rgb("#9a9a9a")

#let serif = "EB Garamond"
#let size = (small: 9.5pt, body: 11pt, heading: 12pt, label: 12.5pt, name: 26pt)

#let leading = 0.5em
#let gap = (section: 13pt, heading: 7pt, entry: 10pt, role: 8pt, part: 5.5pt, item: 0.58em)
#let rule = 0.5pt + hairline
#let papers = (us_letter: "us-letter", a4: "a4")
#let margins = (x: 0.65in, top: 0.6in, bottom: 0.65in)

#let sheet(paper: "us_letter", title: none, author: none, name: none, lang: "en", words: english, body) = {
  set document(title: if title != none { title } else { words.resume }, author: if author == none { () } else { author })
  set page(
    paper: papers.at(paper, default: papers.us_letter),
    margin: margins,
    footer-descent: 0.25in,
    footer: context {
      if counter(page).final().first() > 1 {
        set text(size: size.small, fill: muted, style: "italic")
        grid(
          columns: (1fr, auto),
          name,
          [#words.page #counter(page).display(words.page-count, both: true)],
        )
      }
    },
  )
  set text(font: serif, size: size.body, fill: ink, lang: lang)
  set par(leading: leading, spacing: gap.entry)
  set strong(delta: 200)
  show raw: set text(font: serif, size: 1.25em)
  body
}

#let diamond = text(fill: accent, size: 0.6em, "◆")

#let header(basics, separator: diamond) = {
  import "@local/quillmark-helper:0.2.0" as qm
  let items = contact(basics).map(box)
  let named = basics.name != "" or basics.label != ""
  if named {
    show heading: set text(size: size.name, weight: "regular", top-edge: "cap-height", bottom-edge: "baseline")
    show heading: set block(above: 0pt, below: 0pt)
    let name = if basics.name != "" { heading(level: 1, qm.ink(basics, "name")) }
    let label = text(size: size.label, style: "italic", fill: muted, qm.ink(basics, "label"))
    layout(area => if name != none and measure(name).width + measure(label).width + 24pt < area.width {
      grid(
        columns: (auto, 1fr),
        align: (left + bottom, right + bottom),
        name, label,
      )
    } else {
      name
      if basics.label != "" { block(above: 8pt, below: 0pt, label) }
    })
  }
  if items.len() > 0 {
    set text(size: size.small)
    let between = [#h(0.6em)#separator#h(0.6em)]
    block(above: if named { 10pt } else { 0pt }, below: 0pt, layout(area => {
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
}

#let summary(body) = if body != none and body != "" { block(above: 11pt, below: 0pt, body) }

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

#let entry(entry) = {
  let e = entry
  let title = if e.title != none { strong(e.title) }
  let role = if e.role != none { emph(e.role) }
  let first = if e.continues { () } else {
    (title, e.note, if e.role == none { e.place }).filter(part => part != none)
  }
  let second = (role, e.detail).filter(part => part != none)
  let beside-role = second.len() > 0 and (e.grouped or e.place != none or first.len() == 0)
  let lines = ()
  if first.len() > 0 {
    lines.push((first.join(", "), if second.len() > 0 and e.place != none { e.place } else if not beside-role { e.dates }))
  } else if second.len() == 0 and e.dates != none {
    lines.push((none, e.dates))
  }
  if second.len() > 0 {
    lines.push((second.join(", "), if beside-role { e.dates }))
  }
  let body = (
    e.summary,
    if e.points.len() > 0 { list(marker: [•], indent: 0pt, body-indent: 0.6em, spacing: gap.item, ..e.points) },
    if e.tail != none { text(style: "italic", fill: muted, e.tail) },
  ).filter(part => part != none)

  if lines.len() > 0 {
    block(
      above: if e.continues { gap.role } else { gap.entry },
      below: gap.part,
      breakable: false,
      sticky: body.len() > 0,
      grid(
        columns: (1fr, auto),
        column-gutter: 1.5em,
        row-gutter: leading,
        align: (left + top, right + top),
        ..lines.map(((left, right)) => if right == none { (grid.cell(colspan: 2, left),) } else { (left, right) }).flatten(),
      ),
    )
  }
  for part in body {
    block(above: gap.part, below: gap.part, part)
  }
}

#let term-list(terms) = {
  let named(term) = {
    term.label
    if term.label != none and term.qualifier != none [ (#term.qualifier)] else { term.qualifier }
  }
  let terms = terms.filter(term => term.label != none or term.qualifier != none or term.detail != none)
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
