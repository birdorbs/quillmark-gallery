# Status report

## The document's job

A status report tells the person paying for a piece of work, or answering for it, whether it is all right. One project manager or team lead writes it every week or month; a sponsor with ten others to read gives it a minute. So the page answers in the order that reader asks: is it all right, why not, what do you need from me, which part is the trouble, will it be on time, will it cost more, and then the rest.

## What real ones look like

No standard governs it. Three were read for structure and proportion, and nothing was copied from them:

- Sound Transit's System Expansion Monthly Status Report, October 2025, from page 27: a project's name over a rule, a list of plain facts, short bulleted activities, and cost tables as wide as the text with a total row. Baseline and forecast dates stand beside each other. The type is one plain sans.
- BART's quarterly capital programme report, FY25 Q4: a header table of facts for each project, then what was done, what comes next, and the money by budget, spent and forecast.
- The project office convention behind both: one status scale with one meaning for each word, used for the whole and for each part.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `title` | richtext | The kit's key, titled "Project or team". The plate adds the words "Status report" and the period. |
| `health` | enum `on_track`, `at_risk`, `off_track`, `done`, no default | The writer's judgement, not computed from the workstreams: one part off track does not put the whole off track, and saying so is the report's job. |
| `previous_health` | the same enum | A status means more beside the last one. Prints "(was on track)" or "(unchanged)". |
| `summary` | richtext blocks, 600 | The kit's key, titled "In a sentence or two". |
| `period_start`, `period_end` | date | Printed as one range. Either may be blank. An end before the start warns, and the two print in order. |
| `issued` | date, default `today` | |
| `decisions` | rows of `decision`, `owner`, `due` | The shape of the kit's `actions`, so a decision not taken can become an action. High on the page and in the form, since it is what the reader has to do. |
| `workstreams` | rows of `name`, `health`, `note`, `owner` | Rows, not cards: a workstream that needs a paragraph belongs in the body. Its dates are milestones. |
| `milestones` | rows of `name`, `baseline`, `forecast`, `happened` | Baseline beside forecast is what a sponsor checks a promise against. `happened` marks the forecast as an actual. |
| `budget`, `currency` | rows of `item`, `budget`, `spent`, `forecast` | All three amounts are `number?`, because nothing spent is an answer. |
| `metrics` | rows of `name`, `previous`, `current`, `unit`, `better_when` | The change is computed. `better_when` says which way is good, which the page cannot know; without it no verdict prints. Bounded at a million million either way. `unit` is what a writer types, and the plate reads it: `percent`, `pct` and `%` are one unit, and `$M`, `M$`, `US$` and `$/ride` each put the sign before the number and the rest after. |
| `highlights`, `next_steps` | lists of richtext | What was done and what comes next. |
| `risks` | rows of `risk`, `mitigation`, `owner` | No rating: the rows are in order of seriousness. |
| `authors`, `organization`, `logo`, `prepared_for`, `number`, `marking`, `paper` | the kit's shapes | After the parts, since they stay the same from report to report. |
| body | Markdown | For what has no place above. Most reports leave it blank, and so does the example. |

Left out: a percentage complete, which is a guess that looks like a measurement; a target for a measure, which goes in its name ("Missed connections, goal 6%"); the kit's `status` and `version`, since a status report is issued, not drafted.

## What the plate computes

The period as a range; how many days late or early each milestone is; the totals of the budget and what the forecast leaves of it or runs past it; each measure's change, to as many decimal places as the longer of its two values, in points where the unit is %, and whether it is better or worse. A column nobody filled is left out. A total with a gap in its column stays empty.

## Design

A plain report in one sans face at 10 pt, black on white. The organisation and the report's number stand over a rule, then the project's name at 20 pt, a line that says what the page is and for which days, and a table of four facts, the first of them the overall status. The summary is a paragraph. Everything after it is a table or a short list under an 11.5 pt heading, and every table is as wide as the text.

- **A status is a word.** At risk and off track are bold and in a dark amber or oxblood, so they stand out in grey too; on track and done are plain. Colour has no other job on the page.
- **Dates carry their year**, since a schedule crosses one, and stand flush left; amounts and measures stand flush right.
- **A short table keeps to one page.** The example fills one page with status and schedule, and the second opens with the money.
- A row added in the form and not yet typed prints nothing, heading included.
- Up to two authors stand in the table of facts; more get a list at the foot of the report.
- A measure with no value for the period prints a dash and warns.

The blank is a **document**: "Status report" and the report date.

## The example

Week of December 7, 2026 on the kit's transfer-protection project, the day the extension proposal goes out. The arithmetic holds: 42 consoles at $640 are $26,880; ordered by December 18 they arrive on February 12, and four weeks of fitting end on March 12, two days before the spring service change. The extension's budget is the proposal's $115,880. The measures move both ways, so both verdicts show, and one has none.

## The showcase

`showcase.md` is the example with Birdorbs Systems' logo, which an example document cannot hold.

## Fixtures

`minimal` (a status and a sentence), `first-report` (on track, no earlier status, measures of every kind of unit, a budget with no forecast, a body), `done` (A4, a final report over its budget, in euros), `a4` (the example with its logo), `maximal` (off track, every array at its cap or near it, nine pages).

## What Word cannot hold

`check` prints no Word note. Seen through LibreOffice: a table's right edge may pass the block by about 3 pt, and a long row may split across pages where the PDF keeps it whole.

## Fields no click reaches

`paper` and `currency`, which print nothing of their own, and `happened` where it is not ticked.

## Check notes

The note on those fields and nothing else.
