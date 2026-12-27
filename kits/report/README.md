# The report kit

One design for reports and the papers around them, plain enough to pass for the report, minutes or proposal an agency or a consultancy sends. Black text on white, one grey for the running lines, a navy for links, and thin rules. A document takes one of three faces: a serif text under sans headings (Source Serif 4 and Public Sans), all serif, or all sans. Code is JetBrains Mono. The text block is 6.5 in wide on every paper, with an inch at each side of US Letter, and text, tables, facts and running lines share its two edges. The quills in `kit.yaml` share it.

It was drawn against documents that organisations publish: Sound Transit's monthly status report of October 2025, a Trail of Bits security review of December 2024, the board minutes of two transit agencies, Google's example postmortem, and Berkshire Hathaway's letter to shareholders. What they have in common is what the kit holds to. A title is 16 to 20 pt and never a display. Facts, statuses, figures and dates stand in ruled tables as wide as the text. A status is a word. Colour is close to absent. A figure that matters is a row in a table and not a large numeral, and nothing sits in a tinted box.

The kit is a Typst package, `report-kit`, under `package/`. `npm run kits` copies it into each member quill at `packages/report-kit/`; a quill joins by writing `kit: report` in its `provenance.yaml`. Edit the kit here, never the copy.

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/report-kit:0.1.0" as kit
```

`lib.typ` lists the kit's public names, which are the ones on this page. `kit.typ` holds them and the helpers they use; a helper not listed in `lib.typ` cannot be imported and may change. The fonts travel inside the package (`package/fonts/`), so a member quill carries no `assets/fonts/` of its own unless it sets math (see `math-font`).

## Starting a sibling

1. Read `quills/report/0.1.0/` and `design/report/brief.md`. The report is the kit's reference member.
2. Copy from the report's `Quill.yaml`, key for key and type for type, every field your document shares with it (below). Data moves between the kit's quills only while these agree. Rename a title where the document calls the thing something else ("Incident number"); never the key.
3. Fill every example from the cast below.
4. Write the plate from [the worked example](#a-page-top-to-bottom), replacing parts, and keep to [Four habits](#four-habits).
5. `npm run kits`, then `npm run check -- <name>`. Look at the example, the blank form and the Word file.

What the kit does not supply, and a sibling writes itself: its schema, its computed figures (a severity count, an elapsed time, a total), its status words and the tones they take, and any wording in a language other than English.

### Shared keys

| Key | Shape | Holds |
| --- | --- | --- |
| `title`, `subtitle` | `richtext` | The document's name, and what it covers |
| `organization` | `text` | Who publishes it, at the left of the first page's head |
| `logo` | `image`, optional | Its logo, beside the name. A sender that is an object holds it as `from.logo` |
| `prepared_for` | `text` | The client or body it was written for |
| `authors`, `attendees`, `reviewers` | rows of `name`, `role`, `email` | People. `role` is a role, a team or an organisation |
| `issued` | `date`, `default: today` | The document's own date. A meeting has `held_on` |
| `number`, `version` | `text` | Its number in your series, and its revision |
| `status` | `enum`, no default | Where it stands, printed as a word among the facts. A blank prints none |
| `marking` | `text` | A confidentiality marking, printed at the foot of every page |
| `summary` | `richtext`, `shape: blocks` | What a busy reader stops after |
| `table_of_contents`, `cover_page`, `numbered_sections` | `boolean` | The layout switches, where the document is long enough to need them |
| `paper` | `enum` of `us_letter`, `a4` | Last |

A repeated part with a title and one text, such as a finding, is a card with a body: its title is a field, its facts are fields, and its Markdown is `$body`. A repeated record, such as an action, is a row: `action`, `owner`, `due`. The items of a meeting are rows too, `items` of `title`, `presenter`, `duration_minutes`, `purpose` and `background`: minutes add what was said and decided beside the background, and a card has one body.

### The cast

<p>
<img src="https://raw.githubusercontent.com/birdorbs/quillmark/main/crates/fixtures/resources/birdorbs/systems.svg" height="64" alt="Birdorbs Systems">
<img src="https://raw.githubusercontent.com/birdorbs/quillmark/main/crates/fixtures/resources/birdorbs/transit.svg" height="64" alt="Birdorbs Transit">
</p>

Every example is the paperwork of one project, held in full in `kit.yaml` under `cast`. Use its values as they are.

| Part | Value |
| --- | --- |
| Author, `organization` | Birdorbs Systems, a transit software consultancy, 410 Tidemark Street, Floor 6, Port Calloway, WA 98013. `hello@systems.birdorbs.example`, (360) 555-0164 |
| Its people | Priya Raman, Director of Engineering; Tomás Okafor, Staff Engineer; Ingrid Halvorsen, Program Manager; Wen Castellane, Security Engineer. `first@systems.birdorbs.example` |
| Client, `prepared_for` | Birdorbs Transit, 1 Union Depot Plaza, Port Calloway, WA 98011 |
| Its people | Lorna Beckett, Chief Operating Officer; Devon Pryce, Director of Service Planning; Amara Nwosu, Bus Operations Superintendent |
| The project | Transfer protection: a light on the operator's console asks a bus to wait up to 90 seconds for a late connection. Its parts are the prediction service, the hold console and the vehicle location feed |
| The pilot | Routes 4, 11 and 27, September 8 to October 31, 2026. Missed connections fell from 14.3% to 6.0% of 61,699 transfers; the mean hold was 37 seconds |
| Dates | Debrief November 4, report November 20, steering group December 2, proposal December 11, 2026; work starts January 11, spring service change March 14, 2027 |
| Numbers | `SYS-TR-2026-014` a report, `SYS-SR-` a status report, `SYS-PR-` a proposal, `SYS-SEC-` a security report, `SYS-IR-` an incident, `SYS-DD-` a design document |
| The extension | Six more transfer points for $115,880; its four lines are in `kit.yaml` |

Dates in prose and in tables take the American form, "November 20, 2026", on US Letter and the day-first form, "20 November 2026", on A4. `kit.dates` follows the paper by itself; words in an example do not.

## A page, top to bottom

A whole quill: a review with cards. It passes `quillmark check --strict` as written.

```yaml
quill:
  name: findings
  version: "0.1.0"
  backend: typst
  description: A review as a list of findings, each with its rating and its write-up
  author: Quillmark Gallery
  license: Apache-2.0
  homepage: https://github.com/birdorbs/quillmark-gallery
  requires: ">=0.156"

schema:
  document:
    label: Review
    description: What was reviewed and what was found. Each finding is a card.
    body:
      description: What was looked at and how, as Markdown. Leave blank to open with the findings.
      example: We read the configuration of the prediction service and tested it from the depot network.
    fields:
      title: { type: richtext, example: Prediction Service, description: What was reviewed. }
      organization: { type: text, example: Birdorbs Systems, description: Who did the review. Leave blank for none. }
      issued: { type: date, default: today, example: 2026-12-04, description: "The day the review is issued, as YYYY-MM-DD, or today." }
      actions:
        type: array
        description: What was agreed, one row each. Leave empty for none.
        items:
          type: object
          properties:
            action: { type: text, description: What will be done. }
            owner: { type: text, description: Who does it. }
            due: { type: date, description: When it is due. }
        example:
          - { action: Rotate the feed's key, owner: Wen Castellane, due: 2026-12-11 }
          - { action: Limit the console to the depot network, owner: Tomás Okafor, due: 2027-01-08 }
      paper: { type: enum, values: [us_letter, a4], default: us_letter, description: The paper size the review is printed on. }
  finding:
    label: Finding
    description: One thing that was found.
    body:
      description: What is wrong, how it was found and what to do, as Markdown. Use "# Heading" for a part of it.
      example: |
        The key that signs the location feed has not changed since the pilot began.

        # What to do

        Rotate it now, and every quarter.
    fields:
      title: { type: text, example: The feed's signing key is never rotated, description: "What is wrong, in a few words." }
      severity: { type: enum, values: [high, medium, low], example: medium, description: How much harm it could do. }
      component: { type: text, example: Vehicle location feed, description: Where it was found. Leave blank for none. }
```

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/report-kit:0.1.0" as kit

#let d = qm.data
#let findings = d.at("$cards", default: ()).filter(card => card.at("$kind") == "finding" and card.title != "")
#let severities = (high: (word: "High", tone: "bad"), medium: (word: "Medium", tone: "warn"), low: (word: "Low", tone: "neutral"))
#let severity(finding) = if finding.severity in severities {
  let (word, tone) = severities.at(finding.severity)
  qm.region(finding.at("$path") + "severity", kit.status(word, tone: tone))
}

#show: kit.sheet.with(
  paper: d.paper,
  title: if d.title != "" { qm.str(d.title) } else { "Review" },
  face: "sans",
  running-title: qm.ink(d, "title"),
  running-note: [Review],
)

#kit.title-block(
  if d.title != "" { qm.ink(d, "title") } else [Review],
  organization: qm.ink(d, "organization"),
  kind: if d.title != "" [Review],
  facts: kit.facts(
    kit.fact[Date][#qm.ink(d, "issued", kit.dates.long)],
    if findings.len() > 0 { kit.fact[Findings][#findings.len()] },
  ),
)

#kit.sections(d)

#kit.data-table(
  findings,
  kit.column([No.], (finding, i) => [#(i + 1)]),
  kit.field-column([Finding], "title", width: 1fr),
  kit.column([Severity], (finding, i) => severity(finding)),
)

#for finding in findings {
  kit.section(
    qm.ink(finding, "title"),
    finding,
    facts: kit.facts(kit.fact[Severity][#severity(finding)], kit.fact[Component][#qm.ink(finding, "component")]),
  )
}

#if d.actions.len() > 0 { kit.plain-heading[Actions] }
#kit.data-table(
  d.actions,
  kit.field-column([Action], "action", width: 1fr),
  kit.field-column([Owner], "owner"),
  kit.field-column([Due], "due", format: kit.dates.row, align: right),
)
```

### Four habits

- **Pass values straight in.** Every part but `signatures` is blank-safe: `fact`, `status`, `run-in`, `summary`, `section` and `appendices` print nothing for a blank value, `facts` and `byline` close up around what is missing, and `data-table` draws nothing with no rows. A blank is `none`, `""`, empty content, or a `qm.region` around any of those.
- **Guard a number and a heading.** A blank `number` is `0` and prints as one, so declare it `number?` or test it. A heading the plate writes itself, such as Actions above, needs its own test.
- **Leave out the empty card.** The blank form carries one card of each kind with nothing typed in it. Filter on the field that names the card, as `findings` does, or a computed table prints a row for it.
- **Give the title a fallback.** The title is the document's level-1 heading, which a PDF needs; the blank form has no title, so the plate supplies the document's word.

The kit prints no English of its own except in parameters: `folio` on `sheet`, `title` on `summary` and `contents`, `word` on `appendices` and `words` on `signatures`. Figure, Table, Listing, Section and Equation come from Typst and follow `lang`; month names are English in any language, so a page in another one passes its own date pattern.

## Constants

| Name | Holds |
| --- | --- |
| `ink`, `accent`, `muted`, `hairline`, `wash` | The palette. `accent` is the colour of links and references, and a chart's one colour. `sheet(accent: ..)` replaces it |
| `tones` | The colours of a status: `neutral` and `good` are the ink, `warn` a dark brown, `bad` a dark red |
| `serif`, `sans`, `mono` | The families. `sans` and `mono` fall back to the serif for a script they lack, such as Greek |
| `size` | The type scale: `running` 8.5 pt, the smallest; `small`, `table` and `fact` 9.5; `sans-body` 10, the text of a sans document; `body` 11; `subsection` 11.5; `section` 14; `title` 20, which falls to 17 or 14 for a long one; `covers` 26, 22 or 18 |
| `unit` | 6 pt; vertical space is a multiple of it |
| `text-width` | 6.5 in, the width of the text block |
| `rule` | `strong`, `medium` and `light`, the three strokes |
| `margins`, `papers` | The top and bottom margins, and the `paper` enum's ids mapped to Typst's names and sizes |
| `dates` | Date patterns, below |

Print every date through `kit.dates`, for `qm.ink` or `datetime.display`:

| Pattern | Prints on US Letter | On A4 | Use |
| --- | --- | --- | --- |
| `dates.long` | November 20, 2026 | 20 November 2026 | A fact, a sentence |
| `dates.weekday` | Friday, November 20, 2026 | Friday 20 November 2026 | The day of a meeting |
| `dates.short` | Nov 20, 2026 | 20 Nov 2026 | A small table of facts, a table that spans years |
| `dates.row` | Nov 20 | 20 Nov | A table column |
| `dates.day` | November 20 | 20 November | A sentence that needs no year |
| `dates.iso` | 2026-11-20 | 2026-11-20 | A log, a timeline |

The order of day and month is read from the document's `paper` field, so a plate never writes a pattern of its own. A pattern may be joined to another string: `kit.dates.row + ", [hour]:[minute]"`.

**`date-span(record, from, to)`** prints two date fields of a record, named by their keys, as one range: "December 7–11, 2026", "November 30 – December 11, 2026", and "7–11 December 2026" on A4. One of them alone prints alone, and a click on either end opens its field: `kit.date-span(d, "period_start", "period_end")`. Two in the wrong order print in the right one, so warn of them in the plate.

### Times of day

The engine has no type for a time of day, so a quill declares one as `text` and reads it here. Every time is a count of minutes after the midnight that starts the day; one past 1440 is on a later day and still shows its own clock time.

- **`read-time(value)`** reads "9:30 AM", "2 pm", "14:30", "14.30", "0930", "noon", "midnight" or "24:00" into `(minutes: .., halved: .., clock: .., certain: ..)`, or `none` where it cannot. `certain` is `false` from "1:00" to "6:59" with neither AM or PM nor a leading zero, which people type for the afternoon. `halved` says whether the time names its half of the day, and `clock` is 12, 24 or `none` for the clock it was written on.
- **`read-span(from, to)`** reads a start and an end into `(start: .., end: .., twelve-hour: ..)`. Beside a time with AM or PM the other is read as the time nearest it, so "2:00" and "3:30 PM" are both in the afternoon, and an end before the start is the next day. `start` and `end` are `none` for a time that is blank, does not read or is not certain, and `end` for one that is the same as the start. Print such a time as it was typed, count nothing from it, and warn at its field.
- **`clock(minutes, twelve-hour: true)`** prints one, "2:30 PM" or "14:30".
- **`clock-span(from, to, twelve-hour: true)`** prints two, "2:00–3:30 PM", "11:00 AM – 12:30 PM" or "14:00–15:30". It names no day: say so beside it where the end is past 1440.

## Page and body

**`sheet(paper: "us_letter", title: none, author: (), lang: "en", face: "mixed", accent: accent, numbered: true, running-title: none, running-note: none, marking: none, folio: (page, total) => [Page #page of #total], math-font: none, margin: (:), body)`** sets the page, the PDF's title and author, and the typography of everything after it. Use it once, as `#show: kit.sheet.with(..)`.

- `paper` is `us_letter` or `a4`. The side margins centre the text block; `margin` overrides any of `left`, `right`, `top` and `bottom`.
- `title` and `author`, an array of names, are plain text for the PDF's properties, so take them through `qm.str`: `author: d.authors.map(person => qm.str(person.name)).filter(name => name != "")`.
- `face` is the document's type. `"mixed"` is a serif text under sans headings, for a long report. `"serif"` is all serif, for minutes, an agenda or a proposal. `"sans"` is all sans at 10 pt and ragged, for a page of tables, addresses or code. Tables, facts and captions take the face of the text.
- `accent` is the colour of links, references and citations, and of nothing else.
- `numbered` numbers sections 1, 1.1, 1.1.1. Deeper headings carry no number. A heading without one keeps the size of its level.
- `running-title` and `running-note` print left and right in the header from the second page on, over a hairline. The header is one line: a title too long for it is cut at a word and ends in "…". A top margin of 0.7 in keeps it 8 mm from the paper's edge, and a smaller one would not. `marking` prints in the footer of every page, a cover's included, across from the page number; the longer of the two wraps when both do not fit.
- `folio` words the page number and is called only when there is more than one page: `folio: (page, total) => [Seite #page von #total]`. `none` prints no number. In Word the two numbers are page fields.
- `math-font` names a math face the quill carries under `assets/fonts/`; without it equations draw in the engine's Noto Sans Math.

Styling the body is `sheet`'s documented job, so its rules reach all content after it, the quill's own included: justified paragraphs, ragged in the sans, with lining figures; headings at levels 2 to 5 (level 1 is the title); lists, whose task items carry their box in place of a dash; links, footnotes and thematic breaks; a quotation, set in from both sides, whose last paragraph names the speaker where it opens with an em dash; inline and block code in the kit's quiet syntax theme; tables and figures; numbered equations; the bibliography; the outline. No other part of the kit sets a rule that outlives its own content.

**Tables**, a writer's and `data-table`'s alike, take a strong rule above, a medium one under the headings and hairlines between rows, and their first and last columns meet the ends of the rules. A table fills the text block, unless its words need less than about half of it. A caption stands above a table or a listing and below an image. A captioned table keeps to one page until it is half a page tall; past that it breaks between rows and repeats its headings, and starts only where its caption, its headings and a few rows have room. A table of up to eight short rows keeps to one page.

**What does not fit shrinks, then warns.** A table whose words need more than the text block is set down to 8 pt, then runs on into the right margin, and only then goes smaller, with a `qm.warn` that names it. A display equation too wide for its line shrinks, and warns below three quarters of its size. The warning shows at the field `sections` or `data-table` was printing. A table with its own `stroke` keeps its own design and is left alone.

**Code** stands on a pale wash, and a block of up to 28 lines keeps to one page. A line holds 87 characters at full size and is set down to 8 pt, where 93 fit. Past that each long line wraps under its own indentation, a run with no space in it breaks where it must, and a `qm.warn` says so. A drawing, which is a block with box-drawing characters or lines of `+--` and `-->` in text, is never wrapped while it can be read: at 8 pt it runs on into the right margin, to about 98 characters, and then shrinks as far as 5.5 pt with a warning. A run of 50 characters or more in inline code breaks where it must.

## Openings

**`title-block(title, organization: none, mark: none, kind: none, subtitle: none, byline: none, facts: none)`** heads a first page. `organization` stands at the left and `kind`, the word for the document and its number, at the right, over a rule. Under it come the title as the level-1 heading, a subtitle that says what it covers, a `byline`, and a table of `facts`. The title is 20 pt on up to two lines, 17 on three, else 14. Where a blank title has made the document's word the title, leave `kind` out.

`mark` is the organisation's logo, a function that takes `image`'s size arguments: `mark: qm.image.with(d, "logo")`, which prints nothing for a blank field. It is 0.4 in tall and at most 2 in wide, beside the name; one more than twice as wide as it is tall is a wordmark, and stands in place of the name. The head then rises into the top margin, so that the page under it is the same with a logo and without. The first page alone carries it. The kit's companies show their round mark, since their signs are dark slabs that repeat the name.

**`cover(..)`** takes the same parts and sets them on a page of their own, the title at 26 pt or less about a third of the way down, with the byline and the facts under it. The cover carries the marking and no running header or page number, and ends its page.

```typst
#let opening = if d.cover_page { kit.cover } else { kit.title-block }
#opening(qm.ink(d, "title"), organization: qm.ink(d, "organization"), kind: [Report #qm.ink(d, "number")], byline: kit.byline(..people), facts: facts)
```

**`byline(..people)`** lists people, one to a line: authors, reviewers, those present. Each is `(name: .., detail: ..)`; the detail sits beside the name in small type, an email address in the apostrophes it was typed with. An array of details runs on one line between dots, or stands one to a line where it does not fit. A person with a blank name is left out. Where a long name stands beside a long address the names wrap to make room, and where that is not enough the details go under them.

```typst
#kit.byline(..d.reviewers.map(person => (name: qm.ink(person, "name"), detail: (qm.ink(person, "role"), qm.ink(person, "email")))))
```

**`credits(rows, most: 3, title: [Authors], word: "author")`** takes rows of `name`, `role` and `email` and gives `(opening: .., closing: ..)`. `opening` is the byline of the title. More people than `most` are named there in one line, so that they push nothing off the first page, and `closing` lists them in full under `title`: print it at the end of the document. It is `none` otherwise. A row with no name goes by its role, or else its address, with a warning at the field that calls it by `word`.

```typst
#let authors = kit.credits(d.authors)
#kit.title-block(qm.ink(d, "title"), byline: authors.opening)
// the document
#authors.closing
```

**`people(..people, columns: 2)`** lists those at a meeting, filling its columns downwards. Each is what `byline` takes; the first detail stands beside the name and any more under it. Put it under a heading: `kit.labelled[Present][#kit.people(..)]`.

## Facts and statuses

**`facts(..cells, columns: 2)`** is a small table of names and values between two rules, `columns` of them to a row, as wide as the text. The columns of values share the room by what they need, and none wraps where another has room to spare. `columns: 1` puts one fact to a row, which suits a card's facts and values of several lines. A blank fact closes up, and with none it prints nothing.

**`fact(name, body)`** is one cell of it, and `none` when the value is blank. It is data and not content, so it prints only through `facts`.

```typst
#kit.facts(kit.fact[Held][#qm.ink(d, "held_on")], kit.fact[Chair][#qm.ink(d, "chair")], kit.fact[Place][#qm.ink(d, "location")])
```

**`lines(..parts)`** joins the parts that exist with line breaks and drops the break a `lines` field ends in.

**`breaking(body)`** is text in which a run of 30 characters or more with no space in it, such as a web address, breaks where the line cannot hold it. A double-barrelled name breaks at its own hyphen. It copies as it was typed. `#show par: kit.breaking` does it for every paragraph after it.

**`status(word, tone: "neutral")`** is a status as a word, in a table's column or among the facts. `tone` is `neutral`, `good`, `warn`, `bad` or a colour. `warn` and `bad` print bold as well as dark brown or dark red, so that a black and white print picks them out; the other two print as the text does. Keep the two for what a reader must act on.

```typst
#let severities = (high: (word: "High", tone: "bad"), medium: (word: "Medium", tone: "warn"), low: (word: "Low", tone: "neutral"))
```

## Parts of a document

**`sections(source, under: 1, field: none)`** prints a Markdown body as sections. `source` is a record, `d` or a card, whose `$body` prints; print every body through it. The highest heading in the body, `#` or `##` as the writer chose, stands one level beneath `under`: beneath 1, the title, it is a section; beneath 2, a card's own heading, a subsection. A short paragraph that ends in a colon stays with the list, table or equation it introduces.

`source` may also be content, such as a `richtext` field with `shape: blocks`. Name the field then, so that a warning shows at it: `kit.sections(qm.ink(d, "impact"), field: "impact")`. A paragraph or two that holds no heading or table needs only `qm.ink`.

**`section(title, source, facts: none, under: 1, numbered: true, field: none)`** is a titled part from fields, such as a finding: a heading in the numbering of the page, a table of `facts` kept with it, and its body, whose headings stand beneath the title. `source` and `field` are what `sections` takes. `under: 2` makes the part itself a subsection; `numbered: false` takes the numbers off it and its headings. A blank title prints no heading. What belongs to the card and follows its body, such as a decision or a table of actions, comes after the call:

```typst
#for finding in findings {
  kit.section(qm.ink(finding, "title"), finding, facts: kit.facts(kit.fact[Component][#qm.ink(finding, "component")]))
  kit.run-in([Recommendation], qm.ink(finding, "recommendation"))
}
```

**`timed-section(title, source, time: none, note: none, detail: none, aside: none, after: none, field: none, sticky: false, ruled: true, numbered: true, width: time-width, continued: [continued])`** is a section on a clock, such as an item of a meeting. `time`, with a `note` under it such as a length, stands in a column `width` wide on the left; `0pt` leaves the column out, for a meeting with no times. Beside it are the title, numbered with the page's sections and set at `size.subsection`; a line of `detail`, such as who leads it; an `aside` at the right edge, such as what the item is for; and the body of `source`. `after` follows the body in the same column: a decision, a table of actions. `numbered: false` suits a break.

A hairline opens each item, but not at the top of a page, under the header's own; `ruled: false` drops it and sets the items closer. An item stays on one page until it is a third of a page tall, and one that runs on repeats its number over `continued`, in the column of times or, with no such column, on a line of its own. `sticky` keeps it with the one after. `quills/meeting_agenda/` is built on it, and `quills/meeting_minutes/` on it with no column of times.

**`plain-heading(title)`** is an unnumbered section heading that still appears in the contents, such as References.

**`summary(body, title: [Summary])`** is the summary that opens a report: a section with no number, in the type of the text.

**`contents(title: [Contents], depth: 2)`** is the table of contents: the sections after it, to `depth` levels.

**`labelled(title, body)`** is a part under a small heading with no number, close over a table, a list or a few lines. It suits a page of short parts, where numbered sections would shout: `kit.labelled[Risks][#kit.data-table(d.risks, ..)]`. A blank body, or a table with no rows, prints nothing, heading included. The space above and below it is less than a section's.

**`appendices(body, numbered: true, word: [Appendix])`** makes everything in `body` appendix matter: its sections are headed "Appendix A", "Appendix B" under `word`, the headings beneath them are numbered A.1 where `numbered`, and a reference to one reads "Appendix A".

```typst
#kit.appendices(for card in cards { kit.sections(card) })
```

**`run-in(title, body)`** is a passage that opens with its name in bold on the same line, such as "Decision.", "Why not." or "To roll back.": what other designs put in a box. A blank body prints nothing.

## Tables from fields

**`data-table(rows, ..columns, foot: none)`** draws rows from a field in the style of the body's tables. It repeats its headings on every page and keeps a row on one. `foot` closes it under a rule: one row of cells, or an array of rows, the last of them bold, and keeps the last row beside it on one page. Give a cell for every column passed; a `none` column is left out and takes its foot cells with it. With no rows nothing is drawn.

A column is **`column(heading, cell, width: auto, align: left, breaks: false)`**, where `cell` is a function of `(row, index)`; a computed table passes rows the plate built itself. **`field-column(heading, key, width: auto, align: left, format: none, breaks: false)`** prints the field at `key` with `qm.ink`, and `format` is the pattern a date takes. One column of `width: 1fr` makes the table as wide as the text; several share the room by weight, and what one does not need goes to the others. `breaks: true` suits a column that may hold a web address or a token: a run of 30 characters or more in it breaks where it must, and leaves the other columns their room. With it a column of a set width still widens to its longest word.

**`kept(body, above: 1.25 * unit)`** keeps a short table, or a table and the note under it, to one page until it is two fifths of a page tall, and past that lets it break: `kit.kept(kit.data-table(d.risks, ..))`. `above` is the space over it, small since a heading most often stands there. A blank body prints nothing.

A log or a timeline is a `data-table` with a column for the time, as in `quills/incident_postmortem/`. A count by severity is one over rows the plate computes:

```typst
#kit.data-table(
  severities.keys().map(id => (id: id, count: findings.filter(finding => finding.severity == id).len())),
  kit.column([Severity], width: 1fr, (row, i) => severities.at(row.id).word),
  kit.column([Findings], (row, i) => [#row.count], align: right),
  foot: ([Total], [#findings.len()]),
)
```

**Money** is not this kit's. Add `money` to the quill's kits (`kits: [report, money]` in `provenance.yaml`), import `money-kit` beside this one and format through it; its README has the rounding and the currencies.

```typst
#import "@local/money-kit:0.1.0" as money-kit
#let money = money-kit.money.with(currency: d.currency)
#let subtotal = d.items.map(item => money-kit.round-money(item.quantity * item.rate, currency: d.currency)).sum(default: 0)

#kit.data-table(
  d.items,
  kit.field-column([Item], "description", width: 1fr),
  kit.column([Amount], (item, i) => qm.region(item.at("$path") + "rate", money(item.quantity * item.rate)), align: right),
  foot: (([Subtotal], money(subtotal)), ([Tax], money(tax)), ([Total], money(subtotal + tax))),
)
```

## Signatures

**`signatures(..parties, lead: none, words: (:))`** is where two parties sign, side by side. Each is `(organization: .., name: .., title: .., date: ..)`: the organisation in bold, then a rule each for the signature, the name, the title and the date. A document signed on paper leaves `date` out. `lead` is the sentence they sign under; it and the rules keep to one page, so the block never stands alone. One party takes the left half; a third starts a second row.

This is the kit's one exception to blank safety. A value of two lines makes its row taller. A blank name or title keeps its rule to write on by hand, so the block prints whenever a party is passed; where a document may go unsigned, test for it in the plate. `words` replaces any of `signature`, `name`, `title` and `date`.

```typst
#kit.signatures(
  lead: [Signed for the two parties, who agree to the work and the terms above.],
  (organization: qm.ink(d, "from.name"), name: qm.ink(d, "from.signer"), title: qm.ink(d, "from.signer_title")),
  (organization: qm.ink(d, "to.name"), name: qm.ink(d, "to.signer"), title: qm.ink(d, "to.signer_title")),
)
```

## Clicks

`field-column` prints with `qm.ink`, so a click on a cell opens its field. Content a plate passes in keeps whatever links it carries; claim a computed cell or a status with `qm.region`, as the examples do.

## Word

A plate on the kit exports to Word with its structure whole: the title and sections are Word's headings, the contents a table of links, lists, tables with repeating headers, footnotes, captions and equations Word's own, and the running header, marking and page numbers a real header and footer. The space over a cover's title is lost, so the title follows the head of the page. A table may run a point or two wider than the text, and semibold prints as bold.

## Fonts

| Family | Files | Licence |
| --- | --- | --- |
| Source Serif 4 4.005 | Regular, Italic, Semibold, Semibold Italic | OFL 1.1, `package/fonts/OFL-SourceSerif4.txt`. Reserved Font Name "Source" |
| Public Sans 2.001 | Regular, Italic, SemiBold, Bold | OFL 1.1, `package/fonts/OFL-PublicSans.txt` |
| JetBrains Mono 2.304 | Regular, Bold | OFL 1.1, `package/fonts/OFL-JetBrainsMono.txt` |

The files are whole and unmodified, which the reserved name allows. Source Serif 4 covers Latin, Greek and Cyrillic. Public Sans covers Latin only, so the sans and the mono fall back to the serif for a glyph they lack.
