# Security report

## The document's job

The report of a penetration test or a security assessment has two readers who want different things from the same pages. Whoever pays asks how bad it is and what to do first, and reads one page. Whoever fixes it opens the report at one finding, over and over, and needs to know where it is, how to see it happen, what to change and whether it has been checked. The writer is a tester with a pile of notes, or an agent turning a scanner's output into findings.

## Convention

No standard governs the paper. The parts are those that published testing guides agree on: who tested what, when and with what access; what was left out; the method; a summary for a reader who is not an engineer; the findings, each with a severity, a CVSS vector and score, a CWE number, the affected systems, a description, evidence, remediation and references. No firm's template was used.

## Findings are cards

A finding is a part someone writes, with a body, a picture or a listing in it, and in a long report it runs over pages. AUTHORING.md names it as the case for a card. The example document holds one card of each kind, so the example is written as a test of one interface that found one thing, which is an honest report on two pages. `showcase.md` is the report a client would receive: six findings in every severity and three states, on five pages, with the counts, the summary and the whole list on the first. Its finding titles are short enough to take one line each in the list. `retest` and `maximal` show the order at work.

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
| `finding.cvss_score`, `cvss_vector` | `number?`, text | The score only where the vector does not determine it. See below |
| `finding.cwe`, `affected`, `evidence`, `remediation`, `references` | | `evidence` and `remediation` are fields and not headings in the body, so that a model cannot leave one out unnoticed |

Left out: likelihood and impact beside the severity, which the CVSS vector already carries; an appendix card, since a listing belongs with its finding; the tools used, which go in the method.

## Numbers that stay

Findings print in order of severity, then score, then the order of the cards. Their numbers do not follow that order: they count the cards as written, F-01, F-02, so a severity that changes during review moves a finding on the page and leaves its number alone. Taking a card out or moving one would shift the rest, so a report that will be issued again types the numbers in `number`, as `retest` does. The plate warns when two findings have one number.

## The CVSS score is computed

A version 3.0 or 3.1 vector determines its score, so the page works it out and `cvss_score` stays blank. `cvss.typ` holds the equations and weights of FIRST's specifications of the two versions: the base score, and the temporal and environmental ones. What prints is the last of the three that the vector has metrics for. A score typed all the same prints as typed, and one that is none of the vector's own three warns and names the right one. A score is one decimal, so 7.25 warns too.

Version 4.0 has no equation; its scores come from a table of 270 rows with rules for moving between them. The page does not carry it: the score is typed, the description says so, and a 4.0 vector with no score warns.

The form of every vector is checked: that it names version 3.0, 3.1 or 4.0, that every metric is one of that version's with a value it allows, that none stands twice, that no base metric is missing, and in 4.0 that the metrics keep their fixed order. No score is computed from a vector that fails.

`node design/security_report/verify.mjs` proves both through the plate. It renders reports of vectors with no score typed, reads the scores back from the Word file and compares them with the published test vectors of Red Hat's `cvss` library, fetched at tag v3.6 and checked by SHA-256. With `--all`: 2,592 of 2,592 base vectors in version 3.0, 2,592 of 2,592 in 3.1, and 1,000 of 1,000 in each with temporal and environmental metrics. The library is LGPL-3.0-or-later, so its files are read there and not carried. FIRST's own site could not be reached from where this was built, so the equations were checked against that library's results and not against the text of the specification. The version 4.0 table of metrics follows `metrics.js` of FIRST's calculator (FIRSTdotorg/cvss-v4-calculator, BSD-2-Clause).

**Severity is not computed.** It is the tester's judgement of the harm here, while the score describes the flaw anywhere, and the two may rightly differ. A severity far from the score, such as Low beside 9.8, is worth a sentence in the finding saying why, since a client will ask. The page does not warn of it, because a warning would push testers to copy the score's own bands.

## Design

Strong colour belongs to severity. Beside it only the pills for a fixed finding and for the report's own status carry a tint, and the rest of the page is ink and one graphite, so the first thing seen on any page is how bad it is. The recurring device is the row of four squares, filled to the severity: four for critical, none for information. It stands with its word in the counts, in the list and at the head of each finding, so a black and white print loses nothing.

- The first page holds five counts under five bars, the counts at 34 pt and the largest thing on it beside the title, then the summary, then the findings at a glance, whose numbers are links. A severity with nothing in it still shows its 0, since that is an answer, in a paler grey over four empty squares, so that only what was found carries weight.
- Once a finding is no longer open, each count says how many stand in each state, in the words of the pills: "3 open, 1 partly fixed, 5 accepted". An accepted risk is never taken for a fixed one.
- A report that says something and holds no finding prints the five zeros and "No findings", so a clean result is told from an unfinished report.
- On paper a finding is found by the page number in the list, since they stand by severity and not by number. A page that a finding runs on to names it in the header, "F-07, continued".
- More than three testers are named on a line under the title and listed with their roles and addresses at the end, so that the findings start on the first page. A cover has room for all of them. A tester with no name goes by the role, with a warning.
- An affected address and a tested system keep their straight quotes, since a reader may paste them.
- With several affected addresses, the rest of a long one is set in and the space between two is wider than within one.
- A finding opens with a heavy rule in its severity's colour and a short table of facts with their labels on the left, so the same fact is in the same place on every finding.
- The links to a weakness and to further reading are underlined, since the graphite of the accent is too near the ink to say link by itself.
- The remediation is set apart by a rule, for the reader who comes only for that.
- Up to ten affected addresses keep to one page with the head of the finding. A longer list breaks, so that it cannot push the finding off a page that has room.
- A request and its answer keep to one page up to 28 lines. Longer listings break. Lines past 84 characters wrap under themselves with a warning, which is the kit's.

The blank is a **document**: the words "Security report" and today's date.

## Fixtures

`minimal` (one low finding, two dates), `a4` (the example), `payloads` (quotes that must stay straight in an address, a target and a command, headings in two remediations, a weakness given as a bare number, a long name beside a long address), `retest` (a cover, six findings in every status and severity, typed numbers, a 4.0 vector, a finding with no body), `maximal` (five testers, 22 systems, ten findings, twelve affected addresses, long tokens, a 46-line log, a finding with no title or severity and with a broken vector and a number already taken, a vector with environmental metrics, and a typed score of 3.7 beside a vector that scores 9.8).

`maximal` prints its warnings on every run of the gate: they are what it shows.

## Fields no click reaches

`cover_page` and `paper` switch the layout and print nothing.

## What Word cannot hold

Seen in the Word file of `retest`, opened in LibreOffice.

- On a cover, the names and facts at the foot move up under the title, since Word has no flexible space (`docx::spacing_dropped`).
- The second line of a long finding title starts at the margin, not under the first word.
- A long vector breaks between two characters and not between two metrics, and starts on the line below its score.
- Each page that names a running finding in its header starts a section of its own in Word, on a new page, so text added before it does not flow on into it.
- The tint behind a status has square corners and is a little wider, so the list of findings can stand a little past the right margin.
