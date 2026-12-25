#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/report-kit:0.1.0" as kit
#import "cvss.typ"

#let d = qm.data

#let severities = (
  unrated: (word: [Not rated], tone: "bad"),
  critical: (word: [Critical], tone: "bad"),
  high: (word: [High], tone: "bad"),
  medium: (word: [Medium], tone: "warn"),
  low: (word: [Low], tone: "neutral"),
  informational: (word: [Informational], tone: "neutral"),
)
#let finding-states = (open: [Open], partly_fixed: [Partly fixed], fixed: [Fixed], risk_accepted: [Accepted])
#let statuses = (draft: "Draft", in_review: "In review", final: "Final")
#let approaches = (black_box: [Black box], grey_box: [Grey box], white_box: [White box])
#let mark(record, key, words) = {
  let entry = words.at(record.at(key), default: none)
  if entry != none { qm.region(record.at("$path", default: "") + key, entry) }
}

// A cover holds every tester.
#let testers = kit.credits(d.authors, most: if d.cover_page { d.authors.len() } else { 3 }, title: [Testers], word: "tester")

#let longest-whole-list = 10

// The findings, numbered in the order of their cards and then put in order of severity and score.

#let written(card) = card.pairs().any(((key, value)) => (key == "$body" or not key.starts-with("$")) and key != "status" and value not in ("", none, ()))
// What the vector scores, for a sound one of version 3, and the score that prints: the one typed, else that.
#let vector-text(card) = qm.str(card.cvss_vector).trim()
#let computed(card) = if vector-text(card) != "" and cvss.fault(vector-text(card)) == none { cvss.scores(vector-text(card)) }
#let one-decimal(score) = {
  let text = str(calc.round(score, digits: 1))
  if "." in text { text } else { text + ".0" }
}
#let findings = d.at("$cards", default: ()).filter(card => card.at("$kind") == "finding" and written(card)).enumerate(start: 1).map(((i, card)) => (
  ..card,
  id: if card.number != "" { qm.str(card.number) } else { "F-" + if i < 10 { "0" } + str(i) },
  rank: if card.severity == "" { "unrated" } else { card.severity },
  status: if card.status == "" { "open" } else { card.status },
  scores: computed(card),
)).map(finding => (
  ..finding,
  score: if finding.cvss_score != none { finding.cvss_score } else if finding.scores != none { finding.scores.overall },
)).sorted(key: finding => (severities.keys().position(id => id == finding.rank), -(if finding.score == none { 0 } else { finding.score })))
#let number(finding) = qm.region(finding.at("$path") + "number", finding.id)
#let title(finding) = if finding.title != "" { kit.breaking(qm.ink(finding, "title")) } else { qm.region(finding.at("$path") + "title")[Untitled finding] }
#let anchor(finding) = label(finding.at("$path"))
#let score(finding) = if finding.score != none {
  qm.region(finding.at("$path") + if finding.cvss_score != none { "cvss_score" } else { "cvss_vector" }, one-decimal(finding.score))
}

#for finding in findings {
  let path = finding.at("$path")
  if finding.title == "" { qm.warn(path + "title", "This finding has no title. Say in a few words what is wrong.") }
  if finding.severity == "" { qm.warn(path + "severity", "This finding has no severity, so it is listed first as not rated.") }
  if finding.number != "" and findings.filter(other => other.id == finding.id).len() > 1 {
    qm.warn(path + "number", "Another finding has the number " + finding.id + " too. Give one of them another.")
  }
  if finding.cvss_vector != "" {
    let fault = cvss.fault(qm.str(finding.cvss_vector).trim())
    if fault != none { qm.warn(path + "cvss_vector", fault) }
    if fault == none and finding.score == none { qm.warn(path + "cvss_score", "There is a CVSS 4.0 vector and no score, which the page does not work out for that version. Copy the score from the calculator that made the vector.") }
  }
  if finding.cvss_score != none and calc.abs(finding.cvss_score - calc.round(finding.cvss_score, digits: 1)) > 1e-9 {
    qm.warn(path + "cvss_score", "A CVSS score has one decimal, so " + str(finding.cvss_score) + " prints as " + one-decimal(finding.cvss_score) + ".")
  } else if finding.cvss_score != none and finding.scores != none and finding.scores.values().all(score => score == none or calc.abs(score - finding.cvss_score) > 0.01) {
    qm.warn(path + "cvss_score", "The score typed is " + one-decimal(finding.cvss_score) + ", and the vector scores " + one-decimal(finding.scores.overall) + ". Leave the score blank to print that one, or correct the vector.")
  }
  if finding.status == "fixed" and finding.retested_on == none {
    qm.warn(path + "retested_on", "This finding is marked as fixed, with no day on which the fix was checked. Give the day, or leave the finding open.")
  }
  if finding.retested_on != none and d.period_start != none and finding.retested_on < d.period_start {
    qm.warn(path + "retested_on", "The fix was checked before the testing began. Check the two dates.")
  }
  if finding.retested_on != none and d.issued != none and finding.retested_on > d.issued {
    qm.warn(path + "retested_on", "The fix was checked after the day the report is issued. Check the two dates.")
  }
  if d.status == "final" and finding.remediation == "" and finding.severity not in ("", "informational") {
    qm.warn(path + "remediation", "The report is final and this finding does not say what to do about it.")
  }
}
#if d.period_start != none and d.period_end != none and d.period_end < d.period_start {
  qm.warn("period_end", "Testing ends before it starts. Check the two dates.")
}
#if d.period_end != none and d.issued != none and d.issued < d.period_end {
  qm.warn("issued", "The report is issued before its testing ends. Check the two dates.")
}

#let severity(finding) = {
  let entry = severities.at(finding.rank)
  qm.region(finding.at("$path") + "severity", kit.status(entry.word, tone: entry.tone))
}

#let dotted(..parts) = parts.pos().filter(part => part != none).join[ #sym.dot.c ]

// The finding that runs on from the page before, named at the head of each page it runs on to.
#let running-on = context {
  let page = here().page()
  let opened = query(<finding-start>).filter(mark => mark.location().page() < page)
  if opened.len() > 0 {
    let (path, id) = opened.last().value
    let closed = query(<finding-end>).find(mark => mark.value == path)
    // The mark of one that filled the page before stands at the very top of this one.
    if closed != none and (closed.location().page() > page or closed.location().page() == page and closed.location().position().y > kit.margins.top + 1pt) [#id, continued #sym.dot.c ]
  }
}

#show: kit.sheet.with(
  paper: d.paper,
  title: if d.title != "" { "Security report: " + qm.str(d.title) } else { "Security report" },
  author: d.authors.map(author => qm.str(author.name)).filter(name => name != ""),
  face: "sans",
  running-title: qm.ink(d, "title"),
  running-note: [#running-on#[Security report]],
  marking: dotted(
    qm.ink(d, "marking"),
    qm.ink(d, "number"),
    if d.version != "" [Version #qm.ink(d, "version")],
  ),
)
#show par: kit.breaking

#let tested = if d.period_start != none or d.period_end != none { kit.date-span(d, "period_start", "period_end") }
#let facts = (
  kit.fact[Prepared for][#qm.ink(d, "prepared_for")],
  kit.fact[Tested][#tested],
  kit.fact[Approach][#if d.approach in approaches { qm.region("approach", approaches.at(d.approach)) }],
  kit.fact[Date][#qm.ink(d, "issued", kit.dates.long)],
  kit.fact[Version][#qm.ink(d, "version")],
  kit.fact[Status][#mark(d, "status", statuses)],
)
#let opening = if d.cover_page { kit.cover } else { kit.title-block }
#opening(
  if d.title != "" { qm.ink(d, "title") } else [Security report],
  organization: qm.ink(d, "organization"),
  mark: qm.image.with(d, "logo"),
  kind: (if d.title != "" [Security report], qm.ink(d, "number")).filter(part => part != none).join[ ],
  subtitle: qm.ink(d, "subtitle"),
  byline: testers.opening,
  facts: kit.facts(..facts),
)

// A report of tests that found nothing says so, once it holds something to report on.
#let reported = findings.len() > 0 or d.summary != "" or d.period_start != none or d.period_end != none or d.scope.any(row => row.target != "")

#if d.summary != "" {
  kit.summary({
    set heading(numbering: none, outlined: false)
    kit.sections(qm.ink(d, "summary"), under: 2, field: "summary")
  })
}

// The count by severity and by state. A severity with nothing in it still shows, since that is an
// answer too, and a state only where some finding is in it.
#if findings.len() > 0 {
  let ranks = severities.keys().filter(rank => rank != "unrated" or findings.any(finding => finding.rank == rank))
  let states = finding-states.keys().filter(state => findings.any(finding => finding.status == state))
  let settled = states != ("open",)
  let count(rank, state) = findings.filter(finding => (rank == none or finding.rank == rank) and (state == none or finding.status == state)).len()
  kit.labelled([Findings by severity], kit.kept(kit.data-table(
    ranks,
    kit.column([Severity], width: 1fr, (rank, i) => severities.at(rank).word),
    kit.column([Findings], align: right, (rank, i) => [#count(rank, none)]),
    ..if settled { states.map(state => kit.column(finding-states.at(state), align: right, (rank, i) => [#count(rank, state)])) },
    foot: ([Total], [#findings.len()], ..if settled { states.map(state => [#count(none, state)]) }),
  )))
}

#if reported and findings.len() == 0 { kit.labelled([List of findings])[No findings.] }
#kit.labelled([List of findings], kit.data-table(
  findings,
  kit.column([No.], (finding, i) => link(anchor(finding), number(finding))),
  kit.column([Finding], width: 1fr, breaks: true, (finding, i) => title(finding)),
  kit.column([Severity], (finding, i) => severity(finding)),
  if findings.any(finding => finding.score != none) { kit.column([CVSS], align: right, (finding, i) => score(finding)) },
  kit.column([Status], (finding, i) => mark(finding, "status", finding-states)),
  kit.column([Page], align: right, (finding, i) => context link(anchor(finding), str(counter(page).at(anchor(finding)).first()))),
))

// An address, a command or a path, whose quotes stay straight.
#let verbatim(body) = {
  set smartquote(enabled: false)
  body
}
// The rows of a list that hold something.
#let filled(record, key) = if record.at(key).len() > 0 { qm.ink(record, key).filter(row => not (row in (none, [], ""))) } else { () }
#let scope = d.scope.filter(row => row.target != "" or row.detail != "")
#let untested = filled(d, "out_of_scope")
#let strengths = filled(d, "strengths")

#if scope.len() > 0 or untested.len() > 0 { kit.section([Scope], none) }
#kit.kept(kit.data-table(
  scope,
  kit.column([Tested], width: 1fr, breaks: true, (row, i) => qm.region(row.at("$path") + "target", verbatim(qm.ink(row, "target")))),
  if scope.any(row => row.detail != "") { kit.field-column([What it is], "detail", width: 1fr, breaks: true) },
))
#if untested.len() > 0 { kit.kept(kit.section([Not tested], list(..untested), under: 2)) }

#if d.methodology != "" { kit.section([Method], qm.ink(d, "methodology"), field: "methodology") }

// One to a line, the rest of a long one set in so that the next is seen to be another.
#let apart(finding) = {
  for (i, line) in qm.ink(finding, "affected").enumerate() {
    if line not in (none, [], "") { block(above: 0.95em, below: 0pt, par(hanging-indent: 1.5em, qm.region(finding.at("$path") + "affected." + str(i), kit.breaking(verbatim(line))))) }
  }
}
// A long vector breaks between two metrics.
#let vector(finding) = if finding.cvss_vector != "" {
  qm.region(finding.at("$path") + "cvss_vector", text(font: kit.mono, size: 8.5pt, vector-text(finding).split("/").join("/" + box())))
}

#if findings.len() > 0 { kit.section([Findings], none) }
#for (i, finding) in findings.enumerate() {
  let path = finding.at("$path")
  let weakness = if finding.cwe != "" {
    let (prefix, number) = qm.str(finding.cwe).match(regex("(?i)^\\s*(CWE-)?(\\d+)?")).captures
    if number != none { link("https://cwe.mitre.org/data/definitions/" + number + ".html")[#if prefix == none [CWE-]#qm.ink(finding, "cwe")] } else { qm.ink(finding, "cwe") }
  }
  let references = filled(finding, "references")
  let affected = kit.fact([Affected], if finding.affected.any(line => line != "") { apart(finding) })
  let is-long = finding.affected.len() > longest-whole-list
  let lead = number(finding) + h(0.6em)
  set heading(numbering: none)
  show heading.where(level: 3): it => context block(
    width: 100%,
    above: if i == 0 { 2 * kit.unit } else { 4.5 * kit.unit },
    below: 1.5 * kit.unit,
    sticky: true,
    inset: (left: measure(text(size: kit.size.subsection, lead)).width),
    h(-measure(text(size: kit.size.subsection, lead)).width) + text(size: kit.size.subsection, it.body),
  )
  kit.section(
    [#lead#title(finding)#metadata(none)#anchor(finding)#metadata((path: path, id: finding.id))<finding-start>],
    none,
    under: 2,
    facts: kit.facts(
      columns: 1,
      kit.fact([Severity], severity(finding)),
      kit.fact([Status], {
        mark(finding, "status", finding-states)
        if finding.retested_on != none [, checked #qm.ink(finding, "retested_on", kit.dates.long)]
      }),
      kit.fact([CVSS], (if finding.score != none { score(finding) }, vector(finding)).filter(part => part != none).join(h(0.75em))),
      kit.fact([Weakness], weakness),
      if not is-long { affected },
    ),
  )
  // The facts above keep together, and a long list may break.
  if is-long { kit.facts(columns: 1, affected) }
  if finding.at("$body", default: "") != "" { kit.sections(finding, under: 3) }
  if finding.evidence != "" { kit.section([Evidence], qm.ink(finding, "evidence"), under: 3, field: path + "evidence") }
  if finding.remediation != "" { kit.section([Remediation], qm.ink(finding, "remediation"), under: 3, field: path + "remediation") }
  if references.len() > 0 { kit.section([References], under: 3, list(..references)) }
  [#metadata(path)<finding-end>]
}

#if strengths.len() > 0 { kit.section([What held up], list(..strengths)) }

#testers.closing
