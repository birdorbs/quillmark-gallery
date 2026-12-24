// The two-column look: Zilla Slab over Fira Sans, a pine accent, a wide column for what was done
// and a narrow one for what can be looked up, each section hanging from a rule.

#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/resume-kit:0.1.0": contact, papers, term-sections, words as english

#let ink = rgb("#1a1e1d")
#let accent = rgb("#12584f")
#let muted = rgb("#525a58")

#let sans = "Fira Sans"
#let slab = ("Zilla Slab", sans)
#let size = (small: 8.6pt, body: 9.5pt, summary: 10.6pt, title: 10.8pt, heading: 12.5pt, narrow: 9.9pt, label: 14pt, name-least: 26pt, contact-least: 7.4pt, name: 33pt)

#let leading = 0.56em
#let gap = (head: 22pt, section: 18pt, heading: 9pt, entry: 13pt, role: 11pt, part: 6.2pt, item: 6.2pt, term: 7.5pt, narrow: 7.5pt)
#let rule = 1pt + accent
#let margins = (x: 0.7in, top: 0.7in, bottom: 0.65in)
#let side = 142pt
#let gutter = 30pt

#let pair(main, narrow, side: side, gutter: gutter) = grid(
  columns: (1fr, side),
  column-gutter: gutter,
  align: left + top,
  main, narrow,
)

// A run of letters longer than a column may break after every `every` of them.
#let chopping(body, every: 24) = {
  show regex("[[:alnum:]]{" + str(every) + "}"): it => it + box()
  body
}

#let sheet(paper: "us_letter", title: none, author: none, name: none, lang: "en", words: english, body) = {
  set document(title: if title != none { title } else { words.resume }, author: if author == none { () } else { author })
  set page(
    paper: papers.at(paper, default: papers.us_letter),
    margin: margins,
    header-ascent: 16pt,
    header: context if here().page() > 1 {
      set text(size: size.small, fill: muted)
      pair(name, [#words.page #counter(page).display(words.page-count, both: true)])
    },
  )
  set text(font: sans, size: size.body, fill: ink, lang: lang, hyphenate: false)
  set par(leading: leading, spacing: gap.entry)
  set strong(delta: 200)
  show raw: set text(font: sans, size: 1.25em)
  chopping(body)
}

// An address has no space to break at. It may break after its punctuation and never at a hyphen,
// which an extractor would drop. Boxes leave nothing in the text a reader copies.
#let breaking(body) = {
  show regex("[^\\s/._@?&=]+[/._@?&=]*"): it => box(it)
  chopping(body)
}

#let edged = text.with(top-edge: "cap-height", bottom-edge: "baseline")

#let set-name = edged.with(font: slab, weight: "semibold", tracking: -0.01em)

// The size at which the name stays on one line of `width`, down to `name-least`.
#let name-size(name, width) = {
  let natural = measure(set-name(size: size.name, name)).width
  size.name * if natural > 0pt { calc.clamp(0.99 * width / natural, size.name-least / size.name, 1) } else { 1 }
}

#let nameplate(basics, summary: none) = {
  if basics.name != "" {
    layout(area => {
      let name = qm.ink(basics, "name")
      let at = set-name.with(size: name-size(name, area.width))
      let whole = qm.str(basics.name).split(" ").all(word => measure(at(word)).width <= area.width)
      show heading: it => block(above: 0pt, below: 0pt, {
        set par(leading: 0.34em)
        at(if whole { it.body } else { chopping(it.body, every: 12) })
      })
      heading(level: 1, name)
    })
  }
  if basics.label != "" {
    block(above: 13pt, below: 0pt, edged(font: slab, size: size.label, weight: "medium", fill: accent, qm.ink(basics, "label")))
  }
  if summary not in (none, "") { block(above: 14pt, below: 0pt, text(size: size.summary, summary)) }
}

// The contact items, one to a line, all a little smaller where that keeps the longest whole.
#let reached(basics) = layout(area => {
  set par(leading: 3.4pt)
  let wide(item) = measure(text(size: size.small, item)).width
  let items = contact(basics)
  let least = size.contact-least / size.small
  let longest = calc.max(0pt, ..items.map(wide).filter(width => width * least <= area.width))
  let scale = if longest > area.width { 0.995 * area.width / longest } else { 1 }
  set text(size: size.small * scale)
  for item in items {
    block(above: gap.item, below: gap.item, if wide(item) * scale > area.width { breaking(item) } else { item })
  }
})

#let header(basics, summary: none, side: side, gutter: gutter) = {
  let named = basics.name != ""
  if not named and basics.label == "" and summary in (none, "") and contact(basics).len() == 0 { return }
  block(above: 0pt, below: gap.head, layout(area => {
    // The first contact item stands on the name's baseline.
    let drop = if named {
      let at = name-size(qm.ink(basics, "name"), area.width - side - gutter)
      measure(set-name(size: at)[N]).height - measure(edged(size: size.small)[N]).height
    } else { 0pt }
    pair(nameplate(basics, summary: summary), pad(top: drop, reached(basics)), side: side, gutter: gutter)
  }))
}

#let section(title, narrow: false) = {
  show heading: it => block(
    above: gap.section,
    below: if narrow { gap.narrow } else { gap.heading },
    sticky: true,
    width: 100%,
    stroke: (top: rule),
    inset: (top: 7pt),
    text(font: slab, size: if narrow { size.narrow } else { size.heading }, weight: "semibold", fill: accent, it.body),
  )
  heading(level: 2, title)
}

// The parts on as few lines as hold them whole, a mark between those that share a line.
#let packed(parts) = layout(area => {
  let between = text(fill: muted)[#h(0.55em)·#h(0.55em)]
  let lines = ((),)
  for part in parts {
    let longer = lines.last() + (part,)
    if lines.last().len() > 0 and measure(longer.join(between)).width > area.width {
      lines.push((part,))
    } else {
      lines.last() = longer
    }
  }
  lines.map(line => line.join(between)).join(linebreak())
})

#let named(title, narrow: false) = text(font: slab, size: if narrow { size.body } else { size.title }, weight: "semibold", fill: ink, title)

#let head(e, narrow) = {
  let role = (
    if e.role != none { text(weight: if narrow { "regular" } else { "semibold" }, e.role) },
    e.detail,
  ).filter(part => part != none)
  let role = if role.len() > 0 { role.join(if narrow { linebreak() } else { [, ] }) }
  let where = if e.place != none and not e.continues { e.place } else { e.site }
  let facts = (e.dates, where).filter(part => part != none).map(text.with(fill: muted))
  let title = (
    if e.title != none { named(e.title, narrow: narrow) },
    if e.note != none { text(fill: muted, if e.section == "publications" { emph(e.note) } else { e.note }) },
  ).filter(part => part != none)
  if not e.continues and title.len() > 0 { block(title.join(if narrow { linebreak() } else [, ])) }
  let parts = (role, ..facts).filter(part => part != none)
  if parts.len() > 0 { block(if narrow { parts.join(linebreak()) } else { packed(parts) }) }
}

#let entry-list(entries, narrow: false, words: english) = {
  let body(e) = (
    e.summary,
    if e.points.len() > 0 { list(marker: text(fill: accent)[•], indent: 0pt, body-indent: 0.6em, spacing: gap.item, ..e.points) },
    if e.tail != none { text(size: size.small, fill: muted, e.tail) },
  ).filter(part => part != none)

  for (i, e) in entries.enumerate() {
    let above = if i == 0 { if narrow { gap.narrow } else { gap.heading } } else if e.continues { gap.role } else { gap.entry }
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
          let before = query(selector(<resume-kit-role>).before(here())).filter(mark => mark.value == e.section)
          if e.continues and before.len() > 0 and before.last().location().page() < here().page() {
            block(text(fill: muted, (words.continued)(named(e.title, narrow: narrow))))
          }
        }
        [#metadata(e.section)<resume-kit-role>]
        head(e, narrow)
      },
    ) }
    let parts = body(e)
    for (j, part) in parts.enumerate() {
      block(
        above: if j == 0 and not headed { above } else { gap.part },
        below: gap.part,
        sticky: narrow and j + 1 < parts.len(),
        breakable: not narrow,
        part,
      )
    }
  }
}

#let term-list(terms) = {
  let bare = terms.all(term => term.detail == none)
  for (i, term) in terms.enumerate() {
    let label = (
      if term.label != none { if bare { term.label } else { text(weight: "semibold", term.label) } },
      if term.qualifier != none { text(fill: muted, term.qualifier) },
    ).filter(part => part != none)
    block(
      above: if i == 0 { gap.narrow } else if bare { gap.item } else { gap.term },
      below: gap.part,
      breakable: false,
      sticky: i + 1 < terms.len() and (bare or i in (0, terms.len() - 2)),
      (if label.len() > 0 { label.join(", ") }, term.detail).filter(part => part != none).join(linebreak()),
    )
  }
}

// Sections in the narrow column: what a reader looks up. The rest is what a reader reads.
#let side-sections = ("education", "skills", "certificates", "awards", "languages", "interests")

#let split(sections) = {
  let (main, side) = (sections.filter(id => id not in side-sections), sections.filter(id => id in side-sections))
  if main.len() == 0 {
    (main, side) = (side.filter(id => id not in term-sections), side.filter(id => id in term-sections))
  }
  (main, side)
}
