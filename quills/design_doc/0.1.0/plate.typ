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

#let reviewers = d.reviewers.filter(reviewer => reviewer.name != "")
#let approved = reviewers.filter(reviewer => reviewer.state == "approved")
#let risks = (..severities.keys(), "").map(id => d.risks.filter(risk => risk.severity == id)).join()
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
#let deadline = if d.review_by != none and d.status in ("draft", "in_review") [Answer by #qm.ink(d, "review_by", kit.dates.row)]
#let revised = if d.version != "" [Version #qm.ink(d, "version")]
#let changed = if d.updated != none [Updated #qm.ink(d, "updated", kit.dates.short)]

#kit.title-block(
  if d.title != "" { qm.ink(d, "title") } else [Design document],
  kicker: (qm.ink(d, "organization"), if d.title != "" [Design document]).filter(part => part != none).join[ #sym.dot.c ],
  subtitle: qm.ink(d, "subtitle"),
  byline: kit.byline(..d.authors.map(author => (name: qm.ink(author, "name"), detail: (qm.ink(author, "role"), qm.ink(author, "email"))))),
  facts: kit.facts(
    kit.fact[Status][#mark(d, "status", statuses)],
    kit.fact[Review][#kit.lines(tally, deadline)],
    if d.number != "" { kit.fact[Document][#kit.lines(qm.ink(d, "number"), revised)] } else { kit.fact[Version][#qm.ink(d, "version")] },
    kit.fact[Created][#kit.lines(qm.ink(d, "issued", kit.dates.short), changed)],
  ),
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

#kit.data-table(
  reviewers,
  kit.field-column([Reviewer], "name", width: 0.45fr),
  field-column(reviewers, [Role], "role", width: 1fr),
  kit.column([Review], (reviewer, i) => mark(reviewer, "state", review-states)),
  field-column(reviewers, [Date], "reviewed", format: kit.dates.row, align: right),
)

#kit.summary(qm.ink(d, "summary"))

#if d.table_of_contents { kit.contents() }

#if d.context != "" { kit.section([Context], qm.ink(d, "context"), field: "context") }

#let numbered(key, letter) = if d.at(key).len() > 0 {
  set par(justify: false)
  block(breakable: d.at(key).len() > 5, enum(number-align: left + top, numbering: n => text(font: kit.sans, size: kit.size.fact, weight: "semibold", number-type: "lining", fill: accent, letter + str(n)), ..qm.ink(d, key)))
}
#let goals = numbered("goals", "G")
#let non-goals = numbered("non_goals", "N")
#if goals != none and non-goals != none {
  kit.section([Goals and non-goals], none)
  block(sticky: true, below: 1.75 * kit.unit, kit.label[Goals])
  goals
  block(sticky: true, above: 3 * kit.unit, below: 1.75 * kit.unit, kit.label[Non-goals])
  non-goals
} else if goals != none { kit.section([Goals], goals) } else if non-goals != none { kit.section([Non-goals], non-goals) }

#let body = d.at("$body", default: "")
#if body != "" {
  if body.has("children") and body.children.any(child => child.func() == heading and child.body == [Design]) {
    qm.warn("$body", "The page prints the heading \"Design\" itself, so it appears twice. Take it out of the text.")
  }
  kit.section([Design], d)
}

#if alternatives.len() > 0 { kit.section([Alternatives considered], none) }
#for alternative in alternatives {
  kit.section(qm.ink(alternative, "title"), if alternative.at("$body", default: "") != "" { alternative }, under: 2)
  kit.callout(title: [Why not], qm.ink(alternative, "why_not"))
}

#if risks.len() > 0 { kit.section([Risks], none) }
#kit.data-table(
  risks,
  kit.field-column([Risk], "risk", width: 1fr),
  kit.column([Severity], (risk, i) => mark(risk, "severity", severities)),
  kit.field-column([Mitigation], "mitigation", width: 1fr),
)

#if d.rollout.len() > 0 or d.rollback != "" { kit.section([Rollout], none) }
#kit.data-table(
  d.rollout,
  kit.column([], (stage, i) => [#(i + 1)]),
  kit.field-column([Stage], "stage", width: 1fr),
  field-column(d.rollout, [Starts], "starts", format: kit.dates.short),
  field-column(d.rollout, [Done when], "done_when", width: 1fr),
)
#kit.callout(title: [To roll back], tone: "neutral", qm.ink(d, "rollback"))

#if d.open_questions.len() > 0 { kit.section([Open questions], none) }
#kit.data-table(
  d.open_questions,
  kit.field-column([Question], "question", width: 1fr),
  field-column(d.open_questions, [Owner], "owner", width: 0.35fr),
  field-column(d.open_questions, [Due], "due", format: kit.dates.short, align: right),
)
