#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/report-kit:0.1.0" as kit

#let d = qm.data

#let long-date = "[month repr:long] [day padding:none], [year]"
#let statuses = (
  draft: (word: "Draft", tone: "warn"),
  in_review: (word: "In review", tone: "accent"),
  final: (word: "Final", tone: "good"),
)
#let citation-styles = (numeric: "ieee", author_date: "chicago-author-date")

#let body = d.at("$body", default: "")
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
  detail: (qm.ink(author, "affiliation"), qm.ink(author, "email")).filter(part => part != none).join[ #sym.dot.c ],
))

#let filed = if d.number != "" { qm.ink(d, "number") }
#let revised = if d.version != "" [Version #qm.ink(d, "version")]
#let status = statuses.at(d.status, default: none)
#let facts = kit.facts(
  kit.fact[Issued][#qm.ink(d, "issued", long-date)],
  kit.fact[Prepared for][#qm.ink(d, "prepared_for")],
  kit.fact[Report][#kit.lines(filed, revised)],
  kit.fact[Status][#qm.region("status", if status != none { kit.pill(status.word, tone: status.tone) })],
)

#let opening = if d.cover_page { kit.cover } else { kit.title-block }
#opening(
  if d.title != "" { qm.ink(d, "title") } else [Report],
  kicker: qm.ink(d, "organization"),
  subtitle: qm.ink(d, "subtitle"),
  byline: kit.byline(..people),
  facts: facts,
)

#kit.summary(qm.ink(d, "summary"))

#if d.table_of_contents {
  kit.contents()
  if d.cover_page { pagebreak(weak: true) }
}

#kit.sections(body)

#if d.references != none {
  kit.plain-heading[References]
  qm.region("references", bibliography(d.references, style: citation-styles.at(d.citation_style, default: "ieee")))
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
    kit.sections(text)
  }
})
