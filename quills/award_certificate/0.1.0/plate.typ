#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/recognition-kit:0.1.0" as kit

#let d = qm.data
#let (medal, text-width, sign-width, sign-gutter) = (66pt, 560pt, 190pt, 44pt)
#let size = (award: 38pt, name: 66pt, result: 19pt, citation: 14pt, phrase: 13pt, year: 26pt)
#let side = 96pt
#let page-width = kit.papers.at(d.paper, default: kit.papers.us_letter).height - 2 * side
#let name-of(field) = if field != "" { qm.str(field) }

#show: kit.sheet.with(
  paper: d.paper,
  landscape: true,
  frame: "medal",
  ring: medal,
  accent: d.accent,
  title: (name-of(d.title), name-of(d.from.name)).filter(part => part != none).join(", ", default: "Award"),
  author: name-of(d.from.name),
  margin: (x: side, top: 172pt, bottom: 68pt),
)

#let head = block(width: 100%, kit.issuer(
  name: qm.ink(d, "from.name"),
  mark: (..size) => qm.image(d.from, "logo", decorative: true, ..size),
  caption: [Given by],
  width: page-width,
  align: center,
))

// `air` is the height the page has over. Some of it opens each space, up to a limit, and the
// rest goes above and below, so that the lines stay one group in the middle of the page.
#let award(row) = air => {
  let ease = calc.min(air / 5, 15pt)
  let name = kit.cell(row, "name")
  let result = kit.cell(row, "result")
  let own = kit.cell(row, "citation")
  let citation = if own != none { own } else if d.citation != "" { qm.ink(d, "citation") }
  let given = (
    qm.ink(d, "place"),
    qm.ink(d, "awarded", kit.date-pattern(d.paper)),
  ).filter(part => part != none)
  let next(above, body) = if body != none { block(above: above, below: 0pt, width: 100%, align(center, body)) }

  v(0.5 * (air - 4 * ease))
  next(0pt, if d.title != "" {
    kit.title(qm.ink(d, "title"), accent: d.accent, align: center, size: size.award, bookmarked: name == none)
  } else {
    kit.write-on(none, caption: [Award], width: 60%, height: 30pt, align: center)
  })
  next(12pt + 0.5 * ease, if result != none {
    text(size: size.result, style: "italic", fill: kit.pair(d.accent).first, result)
  })
  next(15pt + ease, if d.before_name != "" { text(size: size.phrase, style: "italic", qm.ink(d, "before_name")) })
  next(13pt + ease, if name != none {
    kit.recipient(name, size: size.name, align: center, field: kit.cell-path(row, "name"))
  } else {
    align(center, kit.write-on(none, width: 80%, height: 52pt))
  })
  next(22pt + ease, if citation != none { kit.balanced(text(size: size.citation, citation), width: text-width) })
  next(if citation != none { 15pt + 0.5 * ease } else { 25pt + ease }, if d.awarded != none { kit.small(given.join[ · ]) })
}

#let foot = {
  let signers = if d.signatories.len() == 0 { (none,) } else { d.signatories }
  let entries = signers.map(signer => kit.signature(
    name: kit.balanced(kit.cell(signer, "name")),
    title: kit.balanced(kit.cell(signer, "title")),
    image: if signer != none { (..size) => qm.image(signer, "image", alt: "Signature", ..size) },
  ))
  if d.awarded == none { entries.push((caption: [Date], note: qm.ink(d, "place"))) }
  let across = entries.len()
  align(center, block(
    width: if across < 3 { across * sign-width + (across - 1) * sign-gutter } else { 100% },
    kit.sign-row(align: center, gutter: if across < 3 { sign-gutter } else { 24pt }, ..entries),
  ))
}

#for (field, value) in (
  ("title", d.title),
  ("citation", d.citation),
  ("place", d.place),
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
    gap: 17pt,
    clear: 34pt,
    head: head,
    foot: foot,
    field: if row != none and row.citation != "" { kit.cell-path(row, "citation") } else { "citation" },
    award(row),
  )
  kit.in-seal(_ => if d.awarded != none {
    qm.region("awarded", kit.display(size: size.year, d.awarded.display("[year]")))
  })
})
