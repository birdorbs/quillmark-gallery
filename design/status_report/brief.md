# Status report

## The document's job

A status report tells the person paying for a piece of work, or answering for it, whether it is all right. One project manager or team lead writes it every week or month; a sponsor with ten others to read gives it seconds. So the page answers in the order that reader asks: is it all right, why not, what do you need from me, which part is the trouble, and then the rest. It is one page when the parts are written tersely, and runs on cleanly when they are not.

## Convention

No standard governs it. The quill keeps what project offices agree on: a health on a red, amber and green scale with one meaning for each, the same scale for each workstream, highlights and next steps for the period, a risk list with an owner and a mitigation for each, the decisions asked for, and the measures against last time.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `title` | richtext | The kit's key, titled "Project or team". The plate adds the words "Status report". |
| `health` | enum `on_track`, `at_risk`, `off_track`, `done`, no default | The writer's judgement, not computed from the workstreams: one part off track does not put the whole off track, and saying so is the report's job. |
| `previous_health` | the same enum | A health means more beside the last one. Prints "Was on track" or "Unchanged". |
| `summary` | richtext blocks, 600 | The kit's key, titled "In a sentence or two". |
| `period_start`, `period_end` | date | Printed as one range. Either may be blank. An end before the start warns, and the two print in order. |
| `issued` | date, default `today` | |
| `decisions` | rows of `decision`, `owner`, `due` | Counted in the band with the first date an answer is needed by. The shape of the kit's `actions`, so a decision not taken can become an action. High on the page and in the form, since it is what the reader has to do. |
| `workstreams` | rows of `name`, `health`, `note`, `owner`, `due` | Rows, not cards: a workstream that needs a paragraph belongs in the body. |
| `highlights`, `next_steps` | lists of richtext | Side by side. One alone takes the full width. |
| `risks` | rows of `risk`, `mitigation`, `owner` | No rating: the rows are in order of seriousness, and a second colour scale beside health would blur the first. |
| `metrics` | rows of `name`, `previous`, `current`, `unit`, `better_when` | The change is computed. `previous` and `current` are `number?`, because zero is an answer. `better_when` says which way is good, which the page cannot know; without it no verdict prints. Bounded at a million million either way, past which no figure is readable in its column. `unit` is what a writer types, and the plate reads it: `percent`, `pct` and `%` are one unit, and `$M`, `M$`, `US$` and `$/ride` each put the sign before the number and the rest after. |
| `authors`, `organization`, `prepared_for`, `number`, `marking`, `paper` | the kit's shapes | After the parts, since they stay the same from report to report. |
| body | Markdown | For what has no place above. Most reports leave it blank, and so does the example. |

Left out: a percentage complete, which is a guess that looks like a measurement; a target for a measure, which goes in its name ("Missed connections, goal 6%"); a budget, which is a measure; the kit's `status` and `version`, since a status report is issued, not drafted, and the word would sit beside `health` and confuse.

## What the plate computes

The count of workstreams by health; the period as a range; each measure's change, to as many decimal places as the longer of its two values, in points where the unit is %, and whether it is better or worse; "Unchanged" or "Was …"; the year in a table's dates where one is more than 180 days from the issue date, since only within half a year can a bare day mean one year. A workstream with no health counts as not stated beside the rated ones. A column nobody filled is left out.

## Design

The pill grown to the width of the page: the kit marks a status word with a pale tinted field, and here the overall health is that same field across the whole measure, with the state at 34 pt, larger than the project's name at 28, the reason in the reading face at 12.5 pt and the count of workstreams at its right. Its last line counts the decisions, so the band alone is a five-second read. The strip of who wrote it, for whom and when stands above the band with the title, as on the kit's other papers, so that the decisions follow the reason with nothing between. Below it everything is quiet, small and tabular, so the eye has one place to land.

- **Never colour alone.** Each state has a word, a colour and a shape: a disc for on track, a triangle for at risk, a square for off track, a tick for done. The shapes are glyphs of the kit's mono face, so they survive a black and white printer. The Word file names the face on them for Western text only, and LibreOffice may draw them as empty boxes where the face is not installed; the word stands beside each. A verdict on a measure is a word. In the table, off track and at risk are solid pills and the two good states pale ones, so trouble stands out in grey as well.
- **A wider block than the report's.** 6.8 in on both papers, against the kit's 5.2 in: this page is scanned, not read, and its tables hold five columns. The body, when there is one, keeps the kit's 5.2 in measure.
- **Labels, not section headings.** Seven parts on one page at 16 pt would shout. The kit gained `labelled` for this.
- Parts stand 3 to 3.25 units apart. Vertical space inside a table is the kit's.
- Measures are figures at section size in four columns, not a table: the number is what is read, and the change is its footnote. A figure too long for its column is set smaller. The verdict opens the line of the change, where every column has room, and names stand on a common foot. A measure with no value for the period prints a dash and warns.
- A row added in the form and not yet typed prints nothing, heading included.
- Decisions carry the accent on their label, the only part that does, since they are the only one that asks for something.
- Up to two authors stand in the strip of facts; more get a list at the foot of the report, where it pushes nothing down.
- The margins are 0.7 in and 0.8 in, so that the full example is one page. The kit's running header stands 8 mm from the paper's edge there.

The blank is a **document**: "Status report" and the issue date.

## The example

Week of December 7, 2026 on the kit's transfer-protection project, the day the extension proposal goes out. The arithmetic holds: 42 consoles at $640 are $26,880; ordered by December 18 they arrive on February 12, and four weeks of fitting end on March 12, two days before the spring service change. The measures move both ways, so both verdicts show, and one has no verdict.

Two highlights and two next steps are what the page has room for: the third of each only repeated a workstream.

## Fixtures

`minimal` (a health and a sentence), `first-report` (on track, no earlier health, measures of every kind of unit, `percent`, `$M` and `US$` among them, a body), `done` (A4, a final report), `a4` (the example), `maximal` (off track, every array at its cap or near it, six pages).

## What Word cannot hold

`check` prints no Word note. Seen through LibreOffice: pills lose their rounded corners; a table's right edge overhangs the block by about 2 pt; a long row may split across pages where the PDF keeps it whole; a title of several lines is justified (the kit's known limit); the gap before "Was on track" is a single space.

## Fields no click reaches

`paper`, which prints nothing.

## Check notes

The note on `paper` and nothing else.
