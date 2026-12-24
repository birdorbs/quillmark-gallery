#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/report-kit:0.1.0" as kit

#let d = qm.data

#let accent = rgb("#0d6170")
#let statuses = (
  draft: (word: "Draft", tone: "warn"),
  in_review: (word: "In review", tone: "accent"),
  accepted: (word: "Accepted", tone: "good"),
  rejected: (word: "Rejected", tone: "bad"),
  superseded: (word: "Superseded", tone: "neutral"),
)
#let review-states = (
  approved: (word: "Approved", tone: "good"),
  changes_requested: (word: "Changes requested", tone: "warn"),
  pending: (word: "Pending", tone: "neutral"),
)
#let severities = (
  high: (word: "High", tone: "bad"),
  medium: (word: "Medium", tone: "warn"),
  low: (word: "Low", tone: "neutral"),
)
#let mark(record, key, words) = {
  let entry = words.at(record.at(key), default: none)
  if entry != none { qm.region(record.at("$path", default: "") + key, kit.pill(entry.word, tone: entry.tone)) }
}

// A column no row fills in is left out.
#let field-column(rows, heading, key, ..options) = if rows.any(row => row.at(key) not in ("", none)) { kit.field-column(heading, key, ..options) }

#let unnamed(words) = text(fill: kit.muted, words)

// A row that says anything is a review, so that the count never leaves an answer out.
#let reviewers = d.reviewers.filter(reviewer => reviewer.name != "" or reviewer.role != "" or reviewer.note != "" or reviewer.state != "pending")
#for reviewer in reviewers {
  if reviewer.name == "" { qm.warn(reviewer.at("$path") + "name", "This review has no name on it. Say who gives it, so that readers know whom to ask.") }
}
#let approved = reviewers.filter(reviewer => reviewer.state == "approved")

// The rows whose main text is filled in. One that holds only other facts warns.
#let stated(key, main) = d.at(key).filter(row => row.at(main) != "")
#let unstated(key, main, warning) = for row in d.at(key) {
  if row.at(main) == "" and row.pairs().any(((key, value)) => not key.starts-with("$") and value not in ("", none)) { qm.warn(row.at("$path") + main, warning) }
}
#unstated("risks", "risk", "This row does not say what could go wrong, so it is not printed.")
#unstated("rollout", "stage", "This row does not say what goes live, so it is not printed.")
#unstated("open_questions", "question", "This row holds no question, so it is not printed.")
#let risks = (..severities.keys(), "").map(id => stated("risks", "risk").filter(risk => risk.severity == id)).join()
#let stages = stated("rollout", "stage")
#let questions = stated("open_questions", "question")
#let alternatives = d.at("$cards", default: ()).filter(card => card.at("$kind") == "alternative" and (card.title, card.why_not, card.at("$body", default: "")).any(part => part != ""))

#show: kit.sheet.with(
  paper: d.paper,
  title: if d.title != "" { qm.str(d.title) } else { "Design document" },
  author: d.authors.map(author => qm.str(author.name)).filter(name => name != ""),
  accent: accent,
  math-font: "STIX Two Math",
  running-title: qm.ink(d, "title"),
  running-note: [Design document],
  marking: (qm.ink(d, "marking"), qm.ink(d, "number"), if d.version != "" [Version #qm.ink(d, "version")]).filter(part => part != none).join[ #sym.dot.c ],
)

#let tally = if reviewers.len() > 0 { qm.region("reviewers")[#approved.len() of #reviewers.len() approved] }
// An author with no name goes by the role, or else by the address.
#let authors = d.authors.map(author => {
  let given = ("name", "role", "email").filter(key => author.at(key) != "").map(key => qm.ink(author, key))
  if given.len() > 0 { (name: given.first(), detail: given.slice(1)) }
}).filter(author => author != none)
#for author in d.authors {
  if author.name == "" and author.role + author.email != "" {
    qm.warn(author.at("$path") + "name", "This author has no name, so the role or the address stands in its place.")
  }
}
// More authors than this are named in a line under the title and listed at the end, so that the
// summary stays on the first page.
#let most-authors = 3
// A day in its short form takes its year where one like it falls outside the year of issue.
#let year-where-needed(..days) = if days.pos().any(day => day != none and (d.issued == none or day.year() != d.issued.year())) { kit.dates.short } else { kit.dates.row }
#let deadline = if d.review_by != none and d.status in ("draft", "in_review") [Answer by #qm.ink(d, "review_by", year-where-needed(d.review_by))]
#let revised = if d.version != "" [Version #qm.ink(d, "version")]
#let changed = if d.updated != none [Updated #qm.ink(d, "updated", kit.dates.short)]
#let facts = (
  kit.fact[Status][#mark(d, "status", statuses)],
  kit.fact[Review][#kit.lines(tally, deadline)],
  if d.number != "" { kit.fact[Document][#kit.lines(qm.ink(d, "number"), revised)] } else { kit.fact[Version][#qm.ink(d, "version")] },
  kit.fact[Created][#kit.lines(qm.ink(d, "issued", kit.dates.short), changed)],
).filter(fact => fact != none)

#kit.title-block(
  if d.title != "" { qm.ink(d, "title") } else [Design document],
  kicker: (qm.ink(d, "organization"), if d.title != "" [Design document]).filter(part => part != none).join[ #sym.dot.c ],
  subtitle: qm.ink(d, "subtitle"),
  byline: if authors.len() > most-authors { kit.byline((name: authors.map(author => author.name).join[, ])) } else { kit.byline(..authors) },
  // Four facts stand in one row only while the document number is short.
  facts: kit.facts(columns: if facts.len() > 3 and qm.str(d.number).clusters().len() > 20 { (1fr, 1fr) } else { auto }, ..facts),
)

#if d.status == "accepted" and approved.len() < reviewers.len() {
  qm.warn("status", "The document is accepted, but not every reviewer has approved it. Update their reviews, or set the status back to in review.")
}
#if d.superseded_by != "" and d.status != "superseded" {
  qm.warn("superseded_by", "This names a replacement, but the status is not superseded, so it is not printed.")
}
#if d.status == "superseded" {
  if d.superseded_by == "" { qm.warn("superseded_by", "Name the document that replaced this one, so that a reader can find it.") }
  kit.callout(title: [Superseded], tone: "warn")[
    Do not build from this document. It was replaced by #if d.superseded_by != "" { qm.ink(d, "superseded_by") } else [a later one].
  ]
}

#if d.updated != none and d.issued != none and d.updated < d.issued {
  qm.warn("updated", "This is before the day the document was created. Check both dates.")
}

#kit.summary(qm.ink(d, "summary"))

#kit.kept(kit.data-table(
  reviewers,
  kit.column([Reviewer], width: 0.6fr, (reviewer, i) => if reviewer.name != "" { qm.ink(reviewer, "name") } else if reviewer.role != "" { qm.ink(reviewer, "role") } else { unnamed[Not named] }),
  if reviewers.any(reviewer => reviewer.role != "" or reviewer.note != "") {
    kit.column([Role], width: 1fr, (reviewer, i) => kit.lines(
      if reviewer.name != "" { qm.ink(reviewer, "role") },
      if reviewer.note != "" { unnamed(qm.ink(reviewer, "note")) },
    ))
  },
  kit.column([Review], (reviewer, i) => mark(reviewer, "state", review-states)),
  field-column(reviewers, [Date], "reviewed", format: year-where-needed(..reviewers.map(reviewer => reviewer.reviewed))),
))

#if d.table_of_contents { kit.contents() }

#if d.context != "" { kit.section([Context], qm.ink(d, "context"), field: "context") }

#let filled(key) = if d.at(key).len() > 0 { qm.ink(d, key).filter(row => row not in (none, [], "")) } else { () }
#let marked = (G: filled("goals"), N: filled("non_goals"))
#let numbered(letter) = if marked.at(letter).len() > 0 {
  set par(justify: false)
  block(breakable: marked.at(letter).len() > 5, enum(number-align: left + top, numbering: n => text(font: kit.sans, size: kit.size.fact, weight: "semibold", number-type: "lining", fill: accent, letter + str(n)), ..marked.at(letter).enumerate().map(((i, goal)) => [#metadata(none)#label(letter + str(i + 1))#goal])))
}
#let goals = numbered("G")
#let non-goals = numbered("N")
#if goals != none and non-goals != none {
  kit.section([Goals and non-goals], none)
  block(sticky: true, below: 1.75 * kit.unit, kit.label[Goals])
  goals
  block(sticky: true, above: 3 * kit.unit, below: 1.75 * kit.unit, kit.label[Non-goals])
  non-goals
} else if goals != none { kit.section([Goals], goals) } else if non-goals != none { kit.section([Non-goals], non-goals) }

// "G4" or "N1" in the text from here on links to the goal it names. Code is left alone.
#show regex("\\b[GN][1-9][0-9]?\\b"): it => context {
  let (letter, n) = (it.text.first(), int(it.text.slice(1)))
  if n <= marked.at(letter).len() and "jetbrains mono" not in (text.font,).flatten() { link(label(it.text), text(number-type: "lining", it)) } else { it }
}
#show raw.where(block: true, lang: "mermaid"): it => {
  qm.warn("$body", "Mermaid is not drawn, so its source prints instead. Draw the diagram in text between backtick fences, or put an image file in its place.")
  it
}

// The headings the page prints itself, and where the text under one in the body belongs.
#let taken = (
  "design": none,
  "summary": "the summary field",
  "context": "the context field",
  "background": "the context field",
  "goals": "the goals field",
  "non-goals": "the non_goals field",
  "goals and non-goals": "the goals and non_goals fields",
  "alternatives": "a card for each alternative",
  "alternatives considered": "a card for each alternative",
  "risks": "the risks field",
  "rollout": "the rollout field",
  "rollout plan": "the rollout field",
  "rollback": "the rollback field",
  "open questions": "the open_questions field",
)
#let body = d.at("$body", default: "")
#if body != "" {
  let headings = if body.has("children") { body.children.filter(child => child.func() == heading) } else { () }
  let top = calc.min(9, ..headings.map(child => child.depth))
  for child in headings.filter(child => child.depth == top) {
    let words = qm.str(child.body).trim()
    let home = taken.at(lower(words), default: "")
    if home == none { qm.warn("$body", "The page prints the heading \"Design\" itself, so it appears twice. Take it out of the text.") } else if home != "" {
      qm.warn("$body", "The design holds the heading \"" + words + "\", which the page prints as a section of its own. Move the text under it to " + home + ".")
    }
  }
  kit.section([Design], d)
}

#if alternatives.len() > 0 { kit.section([Alternatives considered], none) }
#for alternative in alternatives {
  let path = alternative.at("$path")
  if alternative.title == "" { qm.warn(path + "title", "This alternative has no title. Name it in a few words.") }
  kit.section(if alternative.title != "" { qm.ink(alternative, "title") } else { qm.region(path + "title")[Untitled alternative] }, if alternative.at("$body", default: "") != "" { alternative }, under: 2)
  if alternative.why_not == "" { qm.warn(path + "why_not", "Say why this was not chosen. It is what readers look for later.") }
  kit.callout(title: [Why not], qm.ink(alternative, "why_not"))
}

#if risks.len() > 0 { kit.section([Risks], none) }
#kit.kept(kit.data-table(
  risks,
  kit.field-column([Risk], "risk", width: 1fr),
  if risks.any(risk => risk.severity != "") { kit.column([Severity], (risk, i) => mark(risk, "severity", severities)) },
  field-column(risks, [Mitigation], "mitigation", width: 1fr),
))

#if stages.len() > 0 or d.rollback != "" { kit.section([Rollout], none) }
#kit.kept({
  kit.data-table(
    stages,
    kit.column([], (stage, i) => [#(i + 1)]),
    kit.field-column([Stage], "stage", width: 1fr),
    field-column(stages, [Starts], "starts", format: kit.dates.short),
    field-column(stages, [Done when], "done_when", width: 1fr),
  )
  kit.callout(title: [To roll back], tone: "neutral", qm.ink(d, "rollback"))
})

#if questions.len() > 0 { kit.section([Open questions], none) }
#kit.kept(kit.data-table(
  questions,
  kit.field-column([Question], "question", width: 1fr),
  kit.column([Owner], width: 0.45fr, (question, i) => if question.owner != "" { qm.ink(question, "owner") } else { unnamed[Unassigned] }),
  field-column(questions, [Due], "due", format: kit.dates.short),
))

#if authors.len() > most-authors { kit.kept(kit.labelled([Authors], kit.byline(..authors))) }
