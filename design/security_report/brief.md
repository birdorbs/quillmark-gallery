# Security report

## The document's job

The report of a penetration test or a security assessment has two readers who want different things from the same pages. Whoever pays asks how bad it is and what to do first, and reads one page. Whoever fixes it opens the report at one finding, over and over, and needs to know where it is, how to see it happen, what to change and whether it has been checked. The writer is a tester with a pile of notes, or an agent turning a scanner's output into findings.

## Convention

No standard governs the paper. The parts are those that published testing guides agree on: who tested what, when and with what access; what was left out; the method; a summary for a reader who is not an engineer; the findings, each with a severity, a CVSS vector and score, a CWE number, the affected systems, a description, evidence, remediation and references. No firm's template was used.

## Findings are cards

A finding is a part someone writes, with a body, a picture or a listing in it, and in a long report it runs over pages. AUTHORING.md names it as the case for a card. The example document holds one card of each kind, so the example is written as a test of one interface that found one thing, which is an honest report. `retest` and `maximal` show the count and the order at work.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `title`, `subtitle`, `organization`, `prepared_for`, `issued`, `number`, `version`, `status`, `marking`, `cover_page`, `paper` | the kit's | |
| `authors` | the kit's rows, titled Testers | The same key as in the other reports, under the word this one uses |
| `period_start`, `period_end` | dates | The days of testing, on the status report's keys |
| `approach` | enum `black_box`, `grey_box`, `white_box` | What the testers were given decides what silence means |
| `scope`, `out_of_scope` | rows of `target`, `detail`; a list | What was not tested is as much a part of the scope as what was |
| `methodology`, `summary` | richtext blocks | |
| `strengths` | list | What was tried and did not work |
| `finding.$body` | Markdown | What is wrong and what it allows |
| `finding.severity` | enum, no default | A judgement. A blank one prints as "Not rated", comes first and warns, since a guess would be worse |
| `finding.status` | enum `open`, `partly_fixed`, `fixed`, `risk_accepted`, default `open` | With `retested_on`, one quill serves the first report and the retest |
| `finding.number` | text | See below |
| `finding.cvss_score`, `cvss_vector` | `number?`, text | See below |
| `finding.cwe`, `affected`, `evidence`, `remediation`, `references` | | `evidence` and `remediation` are fields and not headings in the body, so that a model cannot leave one out unnoticed |

Left out: likelihood and impact beside the severity, which the CVSS vector already carries; an appendix card, since a listing belongs with its finding; the tools used, which go in the method.

## Numbers that stay

Findings print in order of severity, then score, then the order of the cards. Their numbers do not follow that order: they count the cards as written, F-01, F-02, so a severity that changes during review moves a finding on the page and leaves its number alone. Taking a card out or moving one would shift the rest, so a report that will be issued again types the numbers in `number`, as `retest` does. The plate warns when two findings have one number.

## The CVSS score is typed

The score is not computed. FIRST's specification at first.org could not be reached from where this was built, and a score that is wrong by a tenth is worse than one copied from FIRST's calculator. The description says that the page prints it as typed.

What the page checks is the form of the vector, in `cvss.typ`: that it names version 3.0, 3.1 or 4.0, that every metric is one of that version's with a value it allows, that none stands twice, and that no base metric is missing. The version 4.0 table follows `metrics.js` of FIRST's own calculator (FIRSTdotorg/cvss-v4-calculator); the version 3 table was compared with the metric table of Red Hat's `cvss` library. Neither file is carried. The example's 7.1 agrees with that library's published test vectors. `node design/security_report/verify.mjs` checks the form over valid and broken vectors.

It also warns of a vector with no score. It does not compare severity with score: the severity is a judgement of the harm here, and the two may differ.

## Design

Colour belongs to severity. The rest of the page is ink and one graphite, so the first thing seen on any page is how bad it is. The recurring device is the row of four squares, filled to the severity: four for critical, none for information. It stands with its word in the counts, in the list and at the head of each finding, so a black and white print loses nothing.

- The first page holds five counts under five bars, then the summary, then the list, whose numbers are links. A severity with nothing in it still shows its 0, since that is an answer.
- Once a finding is no longer open, each count says how many still are. An accepted risk is not counted as open.
- A finding opens with a heavy rule in its severity's colour and a short table of facts with their labels on the left, so the same fact is in the same place on every finding.
- The remediation is set apart by a rule, for the reader who comes only for that.
- A request and its answer keep to one page up to 28 lines. Longer listings break. Lines past 84 characters wrap under themselves with a warning, which is the kit's.

The blank is a **document**: the words "Security report" and today's date.

## Fixtures

`minimal` (one low finding, two dates), `a4` (the example), `retest` (a cover, six findings in every status and severity, typed numbers, a 4.0 vector, a finding with no body), `maximal` (five testers, 22 systems, ten findings, twelve affected addresses, long tokens, a 46-line log, a finding with no title or severity and with a broken vector and a number already taken).

`maximal` prints its warnings on every run of the gate: they are what it shows.

## Fields no click reaches

`cover_page` and `paper` switch the layout and print nothing.

## What Word cannot hold

Seen in the Word file of `retest`, opened in LibreOffice.

- On a cover, the names and facts at the foot move up under the title, since Word has no flexible space (`docx::spacing_dropped`).
- The second line of a long finding title starts at the margin, not under the first word.
- A long vector breaks between two characters and not between two metrics, and starts on the line below its score.
- The tint behind a status has square corners and is a little wider, so the list of findings can stand a little past the right margin.
