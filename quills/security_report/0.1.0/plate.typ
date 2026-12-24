#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/report-kit:0.1.0" as kit
#import "cvss.typ"

#let d = qm.data

// Severity has the page's only colours, so the accent is a graphite.
#let accent = rgb("#414b57")
#let severities = (
  unrated: (word: [Not rated], level: none, colour: kit.ink),
  critical: (word: [Critical], level: 4, colour: rgb("#7a1f5c")),
  high: (word: [High], level: 3, colour: kit.tones.bad),
  medium: (word: [Medium], level: 2, colour: kit.tones.warn),
  low: (word: [Low], level: 1, colour: rgb("#2f5f8a")),
  informational: (word: [Info], level: 0, colour: kit.muted),
)
#let finding-states = (
  open: (word: [Open], tone: "accent", solid: true),
  partly_fixed: (word: [Partly fixed], tone: "accent"),
  fixed: (word: [Fixed], tone: "good"),
  risk_accepted: (word: [Accepted], tone: "neutral"),
)
#let statuses = (
  draft: (word: [Draft], tone: "warn"),
  in_review: (word: [In review], tone: "accent"),
  final: (word: [Final], tone: "good"),
)
#let approaches = (black_box: [Black box], grey_box: [Grey box], white_box: [White box])
#let mark(record, key, words) = {
  let entry = words.at(record.at(key), default: none)
  if entry != none { qm.region(record.at("$path", default: "") + key, kit.pill(entry.word, tone: entry.tone, solid: entry.at("solid", default: false))) }
}

#let longest-whole-listing = 28

// The findings, numbered in the order of their cards and then put in order of severity and score.

#let written(card) = card.pairs().any(((key, value)) => (key == "$body" or not key.starts-with("$")) and key != "status" and value not in ("", none, ()))
#let findings = d.at("$cards", default: ()).filter(card => card.at("$kind") == "finding" and written(card)).enumerate(start: 1).map(((i, card)) => (
  ..card,
  id: if card.number != "" { qm.str(card.number) } else { "F-" + if i < 10 { "0" } + str(i) },
  rank: if card.severity == "" { "unrated" } else { card.severity },
)).sorted(key: finding => (severities.keys().position(id => id == finding.rank), -(if finding.cvss_score == none { 0 } else { finding.cvss_score })))
#let number(finding) = qm.region(finding.at("$path") + "number", finding.id)
// A run with no space in it, such as the name of a function, breaks where a line cannot hold it.
#let breaking(body) = {
  show regex("\\S{30,}"): run => run.text.clusters().chunks(3).map(chunk => chunk.join()).join(box())
  body
}
#let title(finding) = if finding.title != "" { breaking(qm.ink(finding, "title")) } else { qm.region(finding.at("$path") + "title")[Untitled finding] }
#let anchor(finding) = label(finding.at("$path"))
#let score(finding) = if finding.cvss_score != none {
  qm.region(finding.at("$path") + "cvss_score", str(calc.round(finding.cvss_score, digits: 1)) + if calc.fract(calc.round(finding.cvss_score, digits: 1)) == 0 { ".0" })
}
#let is-open(finding) = finding.status in ("", "open", "partly_fixed")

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
    if finding.cvss_score == none { qm.warn(path + "cvss_score", "There is a CVSS vector and no score. Copy the score from the calculator that made the vector.") }
  }
  if d.status == "final" and finding.remediation == "" and finding.severity not in ("", "informational") {
    qm.warn(path + "remediation", "The report is final and this finding does not say what to do about it.")
  }
}
#if d.period_start != none and d.period_end != none and d.period_end < d.period_start {
  qm.warn("period_end", "Testing ends before it starts. Check the two dates.")
}

// Four squares, filled to the severity, beside its word.
#let squares(level) = box(text(font: kit.mono, size: 0.95em, tracking: 0.12em, "■" * level + "□" * (4 - level)))
#let severity(finding, word: true) = {
  let entry = severities.at(finding.rank)
  qm.region(finding.at("$path") + "severity", text(fill: entry.colour, weight: "semibold")[#entry.word#if entry.level != none [~#squares(entry.level)]])
}

#show: kit.sheet.with(
  paper: d.paper,
  title: if d.title != "" { "Security report: " + qm.str(d.title) } else { "Security report" },
  author: d.authors.map(author => qm.str(author.name)).filter(name => name != ""),
  accent: accent,
  running-title: qm.ink(d, "title"),
  running-note: [Security report],
  marking: (qm.ink(d, "marking"), qm.ink(d, "number"), if d.version != "" [Version #qm.ink(d, "version")]).filter(part => part != none).join[ #sym.dot.c ],
)

// A listing of ordinary length, such as a request and its answer, keeps to one page.
#show raw.where(block: true): it => if it.lines.len() <= longest-whole-listing { block(width: 100%, breakable: false, it) } else { it }

#let tested = if d.period_start != none or d.period_end != none { kit.date-span(d, "period_start", "period_end") }
#let facts = (
  kit.fact[Prepared for][#qm.ink(d, "prepared_for")],
  kit.fact[Tested][#tested],
  kit.fact[Approach][#if d.approach in approaches { qm.region("approach", approaches.at(d.approach)) }],
  kit.fact[Issued][#kit.lines(qm.ink(d, "issued", kit.dates.long), mark(d, "status", statuses))],
  kit.fact(if d.number != "" [Report] else [Version])[#kit.lines(qm.ink(d, "number"), if d.version != "" [Version #qm.ink(d, "version")])],
).filter(fact => fact != none)
#let opening = if d.cover_page { kit.cover } else { kit.title-block }
#opening(
  if d.title != "" { qm.ink(d, "title") } else [Security report],
  kicker: (qm.ink(d, "organization"), if d.title != "" [Security report]).filter(part => part != none).join[ #sym.dot.c ],
  subtitle: qm.ink(d, "subtitle"),
  byline: kit.byline(..d.authors.map(author => (name: qm.ink(author, "name"), detail: (qm.ink(author, "role"), qm.ink(author, "email"))))),
  facts: kit.facts(columns: if facts.len() > 3 { (1.2fr, 1.42fr, 0.6fr) } else { auto }, ..facts),
)

// The count by severity. A severity with nothing in it still shows, since that is an answer too.

#let count(rank) = findings.filter(finding => finding.rank == rank)
#if findings.len() > 0 {
  let shown = severities.pairs().filter(((rank, entry)) => rank != "unrated" or count(rank).len() > 0)
  let settled = findings.any(finding => not is-open(finding))
  set text(font: kit.sans, size: kit.size.small, number-type: "lining")
  set par(justify: false, leading: 0.5em)
  block(breakable: false, above: 3 * kit.unit, below: 4 * kit.unit, grid(
    columns: (1fr,) * shown.len(),
    column-gutter: 2 * kit.unit,
    row-gutter: kit.unit,
    ..shown.map(((rank, entry)) => block(
      width: 100%,
      stroke: (top: 2pt + if count(rank).len() > 0 { entry.colour } else { kit.hairline }),
      inset: (top: 1.5 * kit.unit),
      {
        let found = count(rank)
        let some = found.len() > 0
        block(above: 0pt, below: kit.unit, text(size: kit.size.title, weight: "semibold", fill: if some { entry.colour } else { kit.muted }, [#found.len()]))
        text(weight: if some { "semibold" } else { "regular" }, fill: if some { entry.colour } else { kit.muted }, entry.word)
        if entry.level != none { linebreak() + text(fill: if some { entry.colour } else { kit.muted }, squares(entry.level)) }
        if some and settled { linebreak() + text(fill: kit.muted)[#found.filter(is-open).len() open] }
      },
    )),
  ))
}

#if d.summary != "" {
  kit.summary({
    set heading(numbering: none, outlined: false)
    kit.sections(qm.ink(d, "summary"), under: 2, field: "summary")
  })
}

#kit.labelled([Findings], kit.data-table(
  findings,
  kit.column([No.], (finding, i) => link(anchor(finding), number(finding))),
  kit.column([Finding], width: 1fr, (finding, i) => title(finding)),
  kit.column([Severity], (finding, i) => severity(finding)),
  if findings.any(finding => finding.cvss_score != none) { kit.column([CVSS], align: right, (finding, i) => score(finding)) },
  kit.column([Status], (finding, i) => mark(finding, "status", finding-states)),
))

#if d.scope.len() > 0 or d.out_of_scope.len() > 0 { kit.section([Scope], none) }
#kit.data-table(
  d.scope.filter(row => row.target != "" or row.detail != ""),
  kit.field-column([Tested], "target", width: 1fr),
  if d.scope.any(row => row.detail != "") { kit.field-column([What it is], "detail", width: 1fr) },
)
#if d.out_of_scope.len() > 0 {
  kit.kept(kit.section([Not tested], list(..qm.ink(d, "out_of_scope").filter(row => row != none)), under: 2))
}

#if d.methodology != "" { kit.section([Method], qm.ink(d, "methodology"), field: "methodology") }

// What is known of a finding, a label and its value to a line.
#let particulars(..rows) = {
  set text(font: kit.sans, size: kit.size.fact, number-type: "lining")
  set par(justify: false, leading: 0.5em)
  grid(
    columns: (11 * kit.unit, 1fr),
    row-gutter: 1.25 * kit.unit,
    ..rows.pos().filter(((word, value)) => value not in (none, [])).map(((word, value)) => (pad(top: 1.3pt, kit.label(word)), value)).flatten(),
  )
}
// One to a line, the rest of a long one set in so that the next is seen to be another.
#let apart(lines) = {
  set par(hanging-indent: 1em)
  for line in lines.filter(line => line != none) { block(above: 0.5em, below: 0pt, line) }
}
// A long vector breaks between two metrics.
#let vector(finding) = if finding.cvss_vector != "" {
  qm.region(finding.at("$path") + "cvss_vector", text(font: kit.mono, size: kit.size.small, qm.str(finding.cvss_vector).trim().split("/").join("/" + box())))
}

#if findings.len() > 0 { kit.section([Findings], none) }
#for finding in findings {
  let path = finding.at("$path")
  let entry = severities.at(finding.rank)
  let weakness = if finding.cwe != "" {
    let named = qm.str(finding.cwe).match(regex("(?i)^\\s*CWE-(\\d+)"))
    if named != none { link("https://cwe.mitre.org/data/definitions/" + named.captures.first() + ".html", qm.ink(finding, "cwe")) } else { qm.ink(finding, "cwe") }
  }
  let lead = text(fill: accent, number(finding)) + h(0.6em)
  show heading.where(level: 3): it => context block(
    width: 100%,
    above: 5.5 * kit.unit,
    below: 2 * kit.unit,
    sticky: true,
    stroke: (top: 2pt + entry.colour),
    inset: (top: 2 * kit.unit),
    block(inset: (left: measure(lead).width), h(-measure(lead).width) + it.body),
  )
  kit.section(
    [#lead#title(finding)#metadata(none)#anchor(finding)],
    if finding.at("$body", default: "") != "" { finding },
    under: 2,
    numbered: false,
    facts: particulars(
      ([Severity], severity(finding)),
      ([Status], {
        sym.zws // Gives a pill standing alone the height of a line of text.
        mark(finding, "status", finding-states)
        if finding.retested_on != none [ checked #qm.ink(finding, "retested_on", kit.dates.long)]
      }),
      ([CVSS], (if finding.cvss_score != none { strong(score(finding)) }, vector(finding)).filter(part => part != none).join(h(0.75em))),
      ([Weakness], weakness),
      ([Affected], if finding.affected.len() > 0 { apart(qm.ink(finding, "affected")) }),
    ),
  )
  if finding.evidence != "" { kit.section([Evidence], qm.ink(finding, "evidence"), under: 3, numbered: false, field: path + "evidence") }
  if finding.remediation != "" { kit.callout(title: [Remediation], kit.sections(qm.ink(finding, "remediation"), under: 3, field: path + "remediation")) }
  if finding.references.len() > 0 {
    kit.section([References], under: 3, numbered: false, text(size: kit.size.fact, list(..qm.ink(finding, "references").filter(row => row != none))))
  }
}

#if d.strengths.len() > 0 { kit.section([What held up], list(..qm.ink(d, "strengths").filter(row => row != none))) }
