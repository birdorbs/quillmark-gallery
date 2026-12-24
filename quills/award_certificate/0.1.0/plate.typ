#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/recognition-kit:0.1.0" as kit

#let d = qm.data
#let size = (giver: 21pt, award: 38pt, result: 34pt, name: 66pt, citation: 14pt, phrase: 13pt, small: 10pt, position: 9pt, year: 23pt)
#let medal = 60pt
#let margin = (x: 96pt, top: 167pt, bottom: 60pt)
#let width = (
  page: kit.papers.at(d.paper, default: kit.papers.us_letter).height - 2 * margin.x,
  giver: 480pt,
  citation: 560pt,
  chain: 116pt,
  signature: 190pt,
)
#let gutter = (signature: 44pt, narrow: 24pt)
// The space over each part, and the most that a page with height to spare adds to it.
#let space = (award: 13pt, result: 11pt, phrase: 13pt, name: 9pt, citation: 15pt, given: 10pt, sign: 32pt)
#let ease-limit = 21pt
#let empty = sym.space.nobreak

#let name-of(field) = if field != "" { qm.str(field) }

#show: kit.sheet.with(
  paper: d.paper,
  landscape: true,
  frame: "medal",
  ring: medal,
  accent: d.accent,
  title: (name-of(d.title), name-of(d.from.name)).filter(part => part != none).join(", ", default: "Award"),
  author: name-of(d.from.name),
  margin: margin,
)

// A rule to write on. A rule with nothing over it loses its height in Word.
#let blank-rule(caption, across, height) = kit.write-on(empty, caption: caption, width: across, height: height, align: center)

#let head = block(width: 100%, align(center, if d.from.name == "" and d.from.logo == none {
  blank-rule([Given by], 60%, 24pt)
} else {
  kit.issuer(
    name: qm.ink(d, "from.name"),
    mark: (..size) => qm.image(d.from, "logo", decorative: true, ..size),
    width: width.giver,
    align: center,
    fitted: d.from.logo == none,
  )
}))

// What the winner took, between two runs of the border's chain. The runs keep their length, and
// a long result takes a smaller size.
#let result-line(row, result) = {
  let gap = 20pt
  layout(room => {
    let most = room.width - 2 * (width.chain + gap)
    let words = kit.fit(result, size: size.result, width: most, align: center, field: kit.cell-path(row, "result"))
    let across = calc.min(most, measure(kit.display(result, size: size.result)).width + 2pt)
    let run = kit.chain(width.chain, accent: d.accent, band: 6pt)
    grid(
      columns: (width.chain, gap, across, gap, width.chain),
      align: center + horizon,
      run, [], words, [], run,
    )
  })
}

#let citation-of(row) = {
  let own = kit.cell(row, "citation")
  if own != none { own } else if d.citation != "" { qm.ink(d, "citation") }
}

// Three signers leave no room beside them for a date.
#let date-in-body = d.awarded == none and d.signatories.len() == 3

#let award(row, ease) = {
  let name = kit.cell(row, "name")
  let result = kit.cell(row, "result")
  let citation = citation-of(row)
  let given = (qm.ink(d, "location"), qm.ink(d, "awarded", kit.date-pattern(d.paper))).filter(part => part != none)
  let next(above, body) = if body != none { block(above: above, below: 0pt, width: 100%, align(center, body)) }

  next(0pt, if d.title != "" {
    kit.title(qm.ink(d, "title"), accent: d.accent, align: center, size: size.award, lines: 2, fold: 80%, bookmarked: name == none)
  } else { blank-rule([Award], 60%, 30pt) })
  next(space.result + 0.6 * ease, if result != none { result-line(row, result) })
  next(space.phrase + ease, if d.before_name != "" { text(size: size.phrase, style: "italic", qm.ink(d, "before_name")) })
  next(space.name + 0.75 * ease, if name != none {
    kit.recipient(name, size: size.name, align: center, field: kit.cell-path(row, "name"))
  } else { blank-rule([Name], 80%, 52pt) })
  next(space.citation + ease, if citation != none {
    kit.balanced(text(size: size.citation, citation), width: width.citation)
  } else if name == none {
    // Word draws one border for two like rules that touch, so the first is a row of a table.
    grid(columns: 80%, rows: 20pt, stroke: (bottom: kit.rule), empty)
    blank-rule([For], 80%, 26pt)
  })
  next(if citation != none { space.given + 0.75 * ease } else { space.citation + ease }, if given.len() > 0 { kit.small(size: size.small, given.join[ · ]) })
  if date-in-body { next(space.given, blank-rule([Date], width.signature, 22pt)) }
}

// A set of awards is laid out for its fullest page: the longest name and the longest citation.
#let fullest = {
  let longest(key) = {
    let rows = d.recipients.filter(row => row.at(key) != "").sorted(key: row => qm.str(row.at(key)).len())
    if rows.len() > 0 { rows.last() }
  }
  (longest("name"), longest("citation"), longest("result")).filter(row => row != none).dedup()
}

// `air` is the height a page has over. Some of it opens each space, up to a limit, and the rest
// goes above and below. The award's name stands at one height through a set, so the space above
// is the least that any page of it needs.
#let composed(row) = air => {
  let tall(row) = measure(award(row, 0pt), width: width.page).height
  let opened(air) = calc.min(air / 5, ease-limit)
  let above(air) = 0.5 * (air - 4 * opened(air))
  let own = tall(row)
  let least = calc.min(above(air), ..fullest.map(other => above(calc.max(0pt, air + own - tall(other)))))
  v(least)
  award(row, opened(air))
}

#let foot = {
  let signers = if d.signatories.len() == 0 { (none,) } else { d.signatories }
  let entries = signers.map(signer => {
    let (name, title) = (kit.cell(signer, "name"), kit.cell(signer, "title"))
    let entry = kit.signature(image: if signer != none { (..size) => qm.image(signer, "image", alt: "Signature", ..size) })
    entry.name = {
      if name != none { kit.balanced(name) } else { kit.label[Signature] }
      if title != none { block(above: 5pt, below: 0pt, width: 100%, kit.balanced(kit.small(size: size.position, title))) }
    }
    entry
  })
  if d.awarded == none and not date-in-body { entries.push((caption: [Date])) }
  let across = entries.len()
  align(center, block(
    width: if across < 3 { across * width.signature + (across - 1) * gutter.signature } else { 100% },
    kit.sign-row(align: center, gutter: if across < 3 { gutter.signature } else { gutter.narrow }, ..entries),
  ))
}

#for (field, value) in (
  ("title", d.title),
  ("citation", d.citation),
  ("location", d.location),
  ("before_name", d.before_name),
  ("from.name", d.from.name),
) { kit.check-letters(value, field) }
#for signer in d.signatories {
  for key in ("name", "title") { kit.check-letters(signer.at(key), kit.cell-path(signer, key)) }
}
#for row in d.recipients {
  for key in ("name", "result", "citation") { kit.check-letters(row.at(key), kit.cell-path(row, key)) }
  if row.name == "" {
    qm.warn(kit.cell-path(row, "name"), "This row has no name, so its award could be anyone's. Write the name or remove the row.")
  }
}

#kit.each-page(d.recipients, row => {
  kit.parts(
    gap: space.award,
    clear: space.sign,
    head: head,
    foot: foot,
    field: if row != none and row.citation != "" { kit.cell-path(row, "citation") } else { "citation" },
    composed(row),
  )
  kit.in-seal(_ => if d.awarded != none {
    qm.region("awarded", kit.display(size: size.year, d.awarded.display("[year]")))
  })
})
