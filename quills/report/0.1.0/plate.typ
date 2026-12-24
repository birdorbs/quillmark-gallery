#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/report-kit:0.1.0" as kit

#let d = qm.data

#let statuses = (draft: "Draft", in_review: "In review", final: "Final")
#let citation-styles = (numeric: "ieee", author_date: "chicago-author-date")

#let appendices = d.at("$cards", default: ()).filter(card => card.at("$kind") == "appendix")

#show: kit.sheet.with(
  paper: d.paper,
  title: if d.title != "" { qm.str(d.title) } else { "Report" },
  author: d.authors.map(author => qm.str(author.name)).filter(name => name != ""),
  numbered: d.numbered_sections,
  math-font: "STIX Two Math",
  running-title: qm.ink(d, "title"),
  running-note: qm.ink(d, "organization"),
  marking: (qm.ink(d, "marking"), qm.ink(d, "number"), if d.version != "" [Version #qm.ink(d, "version")]).filter(part => part != none).join[ #sym.dot.c ],
)

#let people = d.authors.filter(author => author.name != "").map(author => (
  name: qm.ink(author, "name"),
  detail: (qm.ink(author, "role"), qm.ink(author, "email")),
))

#let facts = kit.facts(
  kit.fact[Date][#qm.ink(d, "issued", kit.dates.long)],
  kit.fact[Prepared for][#qm.ink(d, "prepared_for")],
  kit.fact[Version][#qm.ink(d, "version")],
  kit.fact[Status][#qm.region("status", statuses.at(d.status, default: none))],
)

#let opening = if d.cover_page { kit.cover } else { kit.title-block }
#opening(
  if d.title != "" { qm.ink(d, "title") } else [Report],
  organization: qm.ink(d, "organization"),
  mark: qm.image.with(d, "logo"),
  kind: qm.ink(d, "number"),
  subtitle: qm.ink(d, "subtitle"),
  byline: kit.byline(..people),
  facts: facts,
)

#kit.summary(qm.ink(d, "summary"))

#if d.table_of_contents {
  kit.contents()
  if d.cover_page { pagebreak(weak: true) }
}

#kit.sections(d)

#if d.references != none {
  context if query(cite).len() == 0 {
    qm.warn("references", "Nothing cites these references, so none is printed. Cite one in the text as [@key], with the key of its entry.")
  }
  kit.kept(above: 4 * kit.unit, {
    context if query(cite).len() > 0 { kit.plain-heading[References] }
    qm.region("references", bibliography(d.references, style: citation-styles.at(d.citation_style, default: "ieee")))
  })
}

#let opens-with-heading(text) = {
  let children = if text.has("children") { text.children } else { (text,) }
  let first = children.find(child => child.func() not in (parbreak, [ ].func()))
  first != none and first.func() == heading
}

#kit.appendices(numbered: d.numbered_sections, for appendix in appendices {
  let text = appendix.at("$body", default: "")
  if text != "" {
    if not opens-with-heading(text) {
      qm.warn(appendix.at("$path") + "$body", "Start the appendix with its title as a heading, such as \"# Data\". Without one it gets no letter and runs on from the part before it.")
    }
    if d.cover_page { pagebreak(weak: true) }
    kit.sections(appendix)
  }
})
