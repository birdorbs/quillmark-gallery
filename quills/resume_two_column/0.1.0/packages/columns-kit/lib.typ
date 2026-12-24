// The two-column look: Zilla Slab over Fira Sans, a pine accent, a wide column for what was done
// and a narrow one for what can be looked up, each section hanging from a rule.

#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/resume-kit:0.1.0": contact, papers, term-sections, words as english

#let ink = rgb("#1a1e1d")
#let accent = rgb("#12584f")
#let muted = rgb("#525a58")

#let sans = "Fira Sans"
#let slab = ("Zilla Slab", sans)
#let size = (small: 8.6pt, body: 9.5pt, summary: 10.6pt, title: 10.8pt, heading: 12.5pt, narrow: 9.9pt, label: 14pt, name-least: 26pt, contact-least: 8pt, address-least: 6pt, name: 36pt)

#let leading = 0.56em
// Bullets hang in the margin, so that every line of text starts on one edge.
#let hang = 0.924 * size.body
#let gap = (head: 24pt, section: 18pt, heading: 11pt, entry: 15pt, role: 12pt, part: 6.5pt, item: 6.5pt, term: 7.5pt, narrow: 7.5pt)
#let rule = 1pt + accent
#let margins = (x: 0.7in, top: 0.7in, bottom: 0.65in)
#let side = 142pt
#let gutter = 30pt

// Word starts no bullet left of its column, so the wide column itself reaches out by `hang`.
#let pair(main, narrow, side: side, gutter: gutter, hang: 0pt) = pad(left: -hang, grid(
  columns: (1fr, side),
  column-gutter: gutter,
  align: left + top,
  pad(left: hang, main), narrow,
))

// A run of letters longer than a column may break after every `every` of them.
#let chopping(body, every: 24) = {
  show regex("[[:alnum:]]{" + str(every) + "}"): it => it + box()
  body
}

#let sheet(paper: "us_letter", title: none, author: none, name: none, lang: "en", words: english, body) = {
  set document(title: if title != none { title } else { words.resume }, author: if author == none { () } else { author })
  set page(
    paper: papers.at(paper, default: papers.us_letter),
    margin: (left: margins.x - hang, right: margins.x, top: margins.top, bottom: margins.bottom),
    header-ascent: 16pt,
    header: context if here().page() > 1 {
      set text(size: size.small, fill: muted)
      pad(left: hang, pair(name, [#words.page #counter(page).display(words.page-count, both: true)]))
    },
  )
  set text(font: sans, size: size.body, fill: ink, lang: lang, hyphenate: false)
  // Optimized breaks leave no short word alone on a last line.
  set par(leading: leading, spacing: gap.entry, linebreaks: "optimized")
  set text(costs: (runt: 1000%))
  set strong(delta: 200)
  show raw: set text(font: sans, size: 1.25em)
  pad(left: hang, chopping(body))
}

// An address has no space to break at. It may break after its punctuation, and at a hyphen, which
// an extractor would drop, only in a part longer than `width`. An empty box offers a break and
// hidden text refuses one, and neither is in the text a reader copies.
#let breaking(body, width) = {
  show regex("[^\\s/._@?&=]+[/._@?&=]*"): it => context {
    let whole = measure(it).width <= width
    show "-": hyphen => hyphen + if whole { hide(sym.wj) }
    it + box()
  }
  chopping(body)
}

#let edged = text.with(top-edge: "cap-height", bottom-edge: "baseline")

// Text in the slab with lining figures. A line holding a letter the slab lacks, such as the ễ of
// Nguyễn, is set whole in the sans.
#let unslabbed = "[[\\p{L}\\p{M}]--[A-Za-zªµºÀ-ÖØ-öø-ķĹ-žƒȘ-țẀ-ẅṢṣẼẽỲỳ]]"
#let slabbed(body, ..style) = text(font: slab, number-type: "lining", ..style, {
  show regex(".*" + unslabbed + ".*"): set text(font: sans)
  body
})

// Word spaces wide enough that kerning against V, W or Y does not close them to an extractor.
#let set-name = slabbed.with(size: size.name, weight: "semibold", tracking: -0.01em, spacing: 125%, top-edge: "cap-height", bottom-edge: "baseline")

// The size at which the name stays on one line of `width`, down to `name-least`.
#let name-size(name, width) = {
  let natural = measure(set-name(size: size.name, name)).width
  size.name * if natural > 0pt { calc.clamp(0.99 * width / natural, size.name-least / size.name, 1) } else { 1 }
}

#let nameplate(basics, summary: none) = {
  if basics.name != "" {
    layout(area => {
      let name = qm.ink(basics, "name")
      let at = set-name.with(
        size: name-size(name, area.width),
        ..if qm.str(basics.name).contains(regex(unslabbed)) { (font: sans) },
      )
      let whole = qm.str(basics.name).matches(regex("[^ -]+-*")).all(part => measure(at(part.text)).width <= area.width)
      show heading: it => block(above: 0pt, below: 0pt, {
        set par(leading: 0.34em, linebreaks: "simple")
        at(if whole { it.body } else { chopping(it.body, every: 12) })
      })
      heading(level: 1, name)
    })
  }
  if basics.label != "" {
    block(above: 13pt, below: 0pt, slabbed(size: size.label, weight: "medium", fill: accent, top-edge: "cap-height", bottom-edge: "baseline", qm.ink(basics, "label")))
  }
  if summary not in (none, "") { block(above: 14pt, below: 0pt, text(size: size.summary, summary)) }
}

#let contact-widths(basics) = contact(basics).map(item => measure(text(size: size.small, item)).width)

// The column the contact items need in a head `width` wide, and their scale. They keep to `side`
// where 8 pt type fits there. Past that the column grows leftward into the room beside the name,
// by a gutter at least, first beside the name at its full size, then beside the longest word of
// the name at its least, or over half the head where that word leaves too little.
#let reach(basics, width, side: side, gutter: gutter) = {
  let least(floor) = floor / size.small
  let words = qm.str(basics.name).split(" ")
  let beside(name) = calc.max(side, width - gutter - if name > 0.58 * width { 0.5 * width } else { calc.max(0.4 * width, name) })
  let room = beside(calc.max(..words.map(word => measure(set-name(size: size.name-least, word)).width)))
  let longest = calc.max(0pt, ..contact-widths(basics).filter(item => item * least(size.address-least) <= room)) / 0.995
  if longest <= side { return (width: side, scale: 1) }
  if longest * least(size.contact-least) <= side { return (width: side, scale: side / longest) }
  let free = calc.max(0pt, width - gutter - measure(set-name(qm.str(basics.name))).width)
  let column = calc.min(calc.max(side + gutter, longest * least(size.contact-least), calc.min(longest, free)), room)
  (width: column, scale: calc.clamp(column / calc.max(longest, 1pt), least(size.contact-least), 1))
}

// The contact items, one to a line. One still too wide shrinks by itself before it may break.
#let reached(basics, scale) = layout(area => {
  set par(leading: 3.4pt)
  for (item, natural) in contact(basics).zip(contact-widths(basics)) {
    let alone = calc.min(scale, 0.995 * area.width / natural)
    let breaks = alone * size.small < size.address-least
    set text(size: size.small * if breaks { scale } else { alone })
    block(above: gap.item, below: gap.item, if breaks { breaking(item, area.width) } else { item })
  }
})

#let header(basics, summary: none, side: side, gutter: gutter) = {
  let named = basics.name != ""
  if not named and basics.label == "" and summary in (none, "") and contact(basics).len() == 0 { return }
  block(above: 0pt, below: gap.head, layout(area => {
    let contacts = reach(basics, area.width, side: side, gutter: gutter)
    // The first contact item stands on the name's baseline.
    let drop = if named {
      let at = name-size(qm.ink(basics, "name"), area.width - contacts.width - gutter)
      measure(set-name(size: at)[N]).height - measure(edged(size: size.small)[N]).height
    } else { 0pt }
    pair(
      nameplate(basics, summary: summary),
      pad(top: drop, reached(basics, contacts.scale)),
      side: contacts.width,
      gutter: gutter,
    )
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
    slabbed(size: if narrow { size.narrow } else { size.heading }, weight: "semibold", fill: accent, it.body),
  )
  heading(level: 2, title)
}

// The parts on as few lines as hold them whole, a mark between those that share a line. A web
// address stays on one line while it can be set at 6 pt or larger.
#let packed(parts, address: none) = layout(area => {
  let parts = if address == none { parts } else {
    let natural = measure(address).width
    (..parts, if natural <= area.width { address } else {
      text(size: calc.max(size.address-least, size.body * 0.995 * area.width / natural), address)
    })
  }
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

#let named(title, narrow: false) = slabbed(
  size: if narrow { size.body } else { size.title },
  weight: if narrow { "semibold" } else { "medium" },
  fill: ink,
  title,
)

// Sections whose rows say who gave or printed a thing beside when, and no role.
#let dated-sections = ("certificates", "awards", "publications")

#let head(e, narrow) = {
  // Optimized breaks would leave a title's first word alone to lengthen its last line.
  set par(linebreaks: "simple") if narrow
  let role = (
    if e.role != none { text(weight: if narrow { "regular" } else { "semibold" }, e.role) },
    e.detail,
  ).filter(part => part != none)
  let role = if role.len() > 0 { role.join(if narrow { linebreak() } else { [, ] }) }
  let grey = text.with(fill: muted)
  let note = if e.note != none { grey(if e.section == "publications" { emph(e.note) } else { e.note }) }
  let dated = e.section in dated-sections
  let where = if e.place != none and not e.continues { grey(e.place) } 
  let title = (
    if e.title != none { named(e.title, narrow: narrow) },
    if not dated { note },
  ).filter(part => part != none)
  if not e.continues and title.len() > 0 { block(title.join(if narrow { linebreak() } else [, ])) }
  let parts = (role, if dated { note }, e.dates, where).filter(part => part != none)
  let site = if where == none and e.site != none { grey(e.site) }
  if parts.len() > 0 or site != none {
    block(if narrow and not dated { (..parts, site).filter(part => part != none).join(linebreak()) } else { packed(parts, address: site) })
  }
}

#let entry-list(entries, narrow: false, words: english) = {
  let body(e) = (
    e.summary,
    if e.points.len() > 0 { pad(left: -hang, list(marker: text(fill: accent)[•], indent: 0pt, body-indent: 0.6em, spacing: gap.item, ..e.points)) },
    if e.tail != none { text(fill: muted, e.tail) },
  ).filter(part => part != none)

  for (i, e) in entries.enumerate() {
    let above = if i == 0 { if narrow { gap.narrow } else { gap.heading } } else if e.continues { gap.role } else { gap.entry }
    let headed = (e.title, e.note, e.place, e.site, e.role, e.detail, e.dates).any(part => part != none)
    let parts = body(e)
    if headed { block(
      above: above,
      below: gap.part,
      width: 100%,
      breakable: false,
      sticky: parts.len() > 0,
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

// The label runs in before its keywords: alone on its line, "Languages" extracts as a heading.
#let term-list(terms) = {
  let bare = terms.all(term => term.detail == none)
  for (i, term) in terms.enumerate() {
    let label = (
      if term.label != none { if bare { term.label } else { text(weight: "semibold", term.label) } },
      if term.qualifier != none { text(fill: muted, term.qualifier) },
    ).filter(part => part != none)
    let label = if label.len() > 0 { label.join(", ") }
    block(
      above: if i == 0 { gap.narrow } else if bare { gap.item } else { gap.term },
      below: gap.part,
      breakable: false,
      sticky: i + 1 < terms.len() and (bare or i in (0, terms.len() - 2)),
      {
        label
        if label != none and term.detail != none { text(weight: "semibold")[: ] }
        term.detail
      },
    )
  }
}

// Sections in the narrow column: what a reader looks up. The rest is what a reader reads.
#let side-sections = ("education", "skills", "certificates", "awards", "languages", "interests")

// Without work, a degree and what was earned are the main matter, and stand in the wide column.
#let split(sections) = {
  let narrow = if "work" in sections { side-sections } else { term-sections }
  (sections.filter(id => id not in narrow), sections.filter(id => id in narrow))
}
