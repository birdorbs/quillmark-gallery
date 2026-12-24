# The school kit

One design for a teacher's paperwork: Vollkorn SemiBold for titles with Fira Sans for everything read, one chalkboard-green accent, and a **rail**, a 1.4 in column down the left edge that carries every section's heading, so a reader scans one edge for "Materials" or "Grading". The quills in `kit.yaml`, `lesson_plan` and `syllabus`, share it, so a plan and the course it belongs to read as one school's papers.

The kit is a Typst package, `school-kit`, under `package/`. `npm run kits` copies it into each member quill at `packages/school-kit/`; a quill joins by writing `kit: school` in its `provenance.yaml`. Edit the kit here, never the copy. The fonts travel inside the package (`package/fonts/`), so a member quill carries no `assets/fonts/` of its own.

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/school-kit:0.1.0" as kit
```

Import it under a name, never with `*`. A name that opens with an underscore is the kit's own; everything else is listed on this page and will not change its name or its arguments.

## Starting a sibling

1. Read `quills/lesson_plan/0.1.0/` and `design/lesson_plan/brief.md`. The lesson plan is the kit's reference member.
2. Copy, key for key and description for description, the fields your document shares with it: `title`, `section` (text, max 40: a period, room or group), `paper` (declared last among the ungrouped fields), and the groups `school` (`name`, then what the page prints of `department` and `website`) and `teacher`, the person who teaches (`name`, then what the page prints of `email`, `phone`, `office` and the rest of the shared person shape). The key is `teacher` in every member, a syllabus too: give the group `title: Instructor` and print "Instructor" over it where a college handout says so, but keep the key, so a teacher's details move between the kit's quills. Data moves between them only while these agree.
3. Fill every example from the cast below.
4. Write the plate from the worked example at the end of this page.
5. `npm run kits`, then `npm run check -- <name>`.

What the kit does not supply, and a sibling writes itself: its schema; what it computes (a lesson's clock times and total, a syllabus's schedule dates, week numbers and grading total); the words it prints for an enum; and the rows of its tables.

## The cast

<p>
<img src="https://raw.githubusercontent.com/birdorbs/quillmark/main/crates/fixtures/resources/birdorbs/elementary.svg" height="64" alt="Birdorbs Elementary School">
<img src="https://raw.githubusercontent.com/birdorbs/quillmark/main/crates/fixtures/resources/birdorbs/university.svg" height="64" alt="University of Birdorbs">
</p>

Two schools, held in `kit.yaml` under `cast`, since a lesson plan and a syllabus come from different ones: an elementary school and a university.

| Part | Value |
| --- | --- |
| The elementary school | Birdorbs Elementary School, `school.birdorbs.example` |
| Its teacher | Dana Okafor, `d.okafor@school.birdorbs.example`, Grade 5 life science, Period 3, Room 214 |
| The lesson | "Who eats whom? Building a food web", Tue, Mar 9, 2027, 9:05 to 9:55, in five 5E phases (Engage 5, Explore 15, Explain 12, Elaborate 12, Evaluate 6 minutes) |
| The university | University of Birdorbs, `university.birdorbs.example`, Department of Horticulture and Food Systems |
| Its instructor | Priya Halvorsen: HORT 120, Growing Food in Small Spaces, Spring 2027, Section 02, Tuesdays from Mar 30 to Jun 1, 2027, revised Apr 12 |
| The access office | the Accessibility Resource Center, `access@university.birdorbs.example`, 555-0147 |

## The page's grid

| Name | Holds |
| --- | --- |
| `palette` | `ink`, `accent` (`#1F5B4E`), `tint` (the accent at 40% on white), `wash` (at 12%), `muted`, `hairline` |
| `font` | The two families, `font.serif` (Vollkorn) and `font.sans` (Fira Sans) |
| `size` | The type scale: `label` 8.5 pt, `small` 10, `body` 11, `reading` 12, `card` 14, `title` 28 |
| `unit` | 4 pt, of which every vertical space is a multiple |
| `rail` | `width` 1.4 in, `gap` 12 pt (kept clear between the rail's text and the column), `measure` (what is left for the rail's text, about 89 pt) |
| `rule` | `strong`, `light` and `accent`, the three strokes |

The margins are 0.75 in on both papers, so the column beside the rail is 5.6 in on US Letter and 5.37 in on A4. Use a size, a colour or a measure by name. A plate that writes `9pt` or `rgb(..)` has left the design.

| Size | Its job |
| --- | --- |
| `title` | The level-1 heading, in the serif |
| `card` | A level-3 heading in the serif (a phase, a policy); the page's `lead`; a course's code over its title; a figure in the rail (a phase's minutes, their total) |
| `body`, `reading` | The reading size, set by `sheet`: `body` (11 pt on 15 pt lines, about 78 characters a line on Letter) for a page a teacher keeps, `reading` (12 pt on 16 pt, about 72) for one handed to students, as accessible-syllabus guidance asks. Rail headings take the reading size, in semibold accent |
| `small` | Fact values, tables in a lesson plan, the school line, clock times |
| `label` | Tracked capitals: labels, the running header, words inside the bar |

Lines run 4 pt deeper than their type on body text (11 on 15, 12 on 16) and 3 pt deeper in facts and tables (10 on 13, 11 on 14).

## Dates

**`dates(paper)`** gives the patterns of a paper size, so both quills date themselves one way: US Letter month first, as American schools write it, A4 day first, as British and European ones do.

| Pattern | US Letter | A4 | Use |
| --- | --- | --- | --- |
| `full` | Tue, Mar 9, 2027 | Tue 9 Mar 2027 | The day of a lesson |
| `day` | Tue, Mar 30 | Tue 30 Mar | A schedule row, where the term gives the year |
| `short` | Mar 9, 2027 | 9 Mar 2027 | A revised date |
| `month-day` | Mar 30 | 30 Mar | A part of a span |

```typst
#let days = kit.dates(d.paper)
#qm.ink(d, "taught_on", days.full)
```

**`span(first, last, paper: "us_letter")`** prints two days as `Mar 30 – Jun 1`, adding the years where they differ (`Dec 7, 2026 – Jan 5, 2027`). It is `none` while either is blank. Claim it for the field it counts from: `qm.region("first_day", kit.span(..))`.

## Page

**`sheet(paper: "us_letter", title: none, author: none, lang: "en", body-size: size.body, running: none, page-label: (n, total) => [Page #n of #total], body)`** sets the page, the text and the PDF's title. Use it as `#show: kit.sheet.with(..)`. From the second page a header prints `running` on the left, in tracked capitals, and the page count on the right. `running` is content, or an array of parts printed joined by middle dots. It stays on one line at the label's size: where it is too long, its later parts are left out first, then the first is cut at its last word break that fits and ends in an ellipsis (a single word too long for the line is cut between letters). So pass the parts that matter most first, such as `(title, date)`. It also sets the heading styles below, bold as semibold, links underlined in the accent (so a link is never told by colour alone), and lists and numbered lists hung from the column's edge. An address in running text, anywhere on the page, breaks as one in a `fact` does (see below), so a link in a policy or an accessibility statement never ends a line on a dot, slash or hyphen.

**`school-line(..parts)`** is the small line over the title: the school's name, then a department. Blank parts are left out, and with none there is no line. **`joined(..parts)`** joins the parts that exist with middle dots, for a running header or "Spring 2027 · Section 02".

**`title(body, code: none)`** is the page's one level-1 heading, 28 pt Vollkorn SemiBold. `code`, such as a course's, prints on its own line over it, 14 pt in the accent, outside the heading; put it in the document's `title` too. A word too long for the line breaks rather than running off the page.

**`lead(body)`** is the one sentence that leads a page, such as a lesson's essential question: 14 pt Vollkorn SemiBold, on the baseline of the rail heading beside it. Pass it to `section`; a page has at most one. `none` where it is blank.

## Facts

**`fact(name, body)`** is a label in tracked capitals over its value at `size.small`. It is `none` where the value is blank. A run with no space too long for the cell breaks without adding a character, so the value copies out as typed and a click still reaches its field. An address breaks as the Chicago Manual has it (14.18): after `//`, `:` or `@`, and before every other mark, so a line opens with the dot, slash or hyphen and never ends in a dot, slash or hyphen a reader takes for punctuation or for a word broken at its end (`…@university` / `.birdorbs.example`, `…/2027-autumn` / `/hort-120…`, `…/home-page` / `-and-weekly-modules`). A run is an address where it has `@` or `://` in it, opens `www.`, or has a lower-case dotted host followed by a slash or by nothing but punctuation (`learn.university.birdorbs.example/hort120`, `school.birdorbs.example`); everything `email` and `website` print is one too. Its parts are set in boxes. A hyphen stays bare between them, because Word turns a hyphen inside a box into U+2011, which copies out as another character; `hide(sym.wj)` after the hyphen refuses the break after it. Neither the box nor the hidden joiner reaches the text: `pdftotext` and `pypdf` read the PDF's address as typed, with no U+2060, and Word's `document.xml` holds the address as typed, with no U+2060, U+2011 or U+200B. Word lays out its own lines, though, and can still end one after a hyphen or a slash in the address. Any other run, such as a standard's code, breaks after its punctuation: first after a dot, slash, colon, `@` or the like, and after a hyphen only within a part still too wide for the cell, so `CCSS.ELA-LITERACY.WHST.6-8.1.B` sets as `CCSS.ELA-` / `LITERACY.WHST.` / `6-8.1.B` and keeps its grade band whole. Only a piece still too long breaks between its letters.

**`stacked(..cells)`** sets facts one under another in a single cell, leaving the blank ones out.

**`facts(..cells, columns: auto)`** sets cells in a row on `columns`, 12 pt apart. A blank cell keeps its place, so two rows on the same columns stay aligned, and a row of blanks prints nothing. Both members set their head on the page's grid, `(rail.measure, 1fr, 1fr)`, so its second column stands on the rail's edge with everything under it: the lesson plan as two rows, the syllabus's contact panel as one row of three `stacked` cells.

```typst
#kit.facts(columns: (kit.rail.measure, 1fr, 1fr),
  kit.fact[Date][#qm.ink(d, "taught_on", days.full)],
  kit.fact[Teacher][#kit.lines(qm.ink(d, "teacher.name"), kit.email(d.teacher, "email"))],
  kit.fact[Subject][#qm.ink(d, "subject")],
)
```

**`email(record, key)`** prints the address at `key` as a live `mailto:` link, and **`website(record, key)`** the web address as a live link, adding `https://` where none is typed. Each prints the address as typed, breaking as an address does under `fact`, and claims it for the field with `qm.region`, so a click still opens it; each is `none` where it is blank.

**`lines(..parts)`** joins the parts that exist with line breaks and drops the break a `lines` field ends in. **`caps(body, fill: palette.muted)`** is the tracked-capital label. Greek in it is set as ICU's Greek upper-casing and a browser's `text-transform: uppercase` set it: it drops its accents, as Greek capitals do, and keeps its diaeresis and iota subscript (`Εισαγωγή` prints `ΕΙΣΑΓΩΓΗ`, `καΐκι` `ΚΑΪΚΙ`); an accent on a vowel before ι or υ becomes a diaeresis on the ι or υ, so the pair does not read as one sound (`Μάιος` prints `ΜΑΪΟΣ`, `ρολόι` `ΡΟΛΟΪ`, `άυλος` `ΑΫΛΟΣ`); and the disjunctive `ή` ("or"), a word on its own, keeps its accent (`Ή`), unlike the article `Η`. Latin keeps its accents (`CAFÉ CRÈME`).

## The rail

Every part of the page after its head is a row of the rail: its heading on the left, its text in the column beside it.

**`section(name, body)`** is a part: `name` as a level-2 heading in the rail, `body` beside it, 20 pt below the part before. It is `none` where the body is blank, so an unfilled part leaves no heading and a short document looks finished. Level-2 headings belong in the rail: write them only through `section` and `section-head`.

**`section-head(name)`** is a heading alone on its row, kept on the page of the row after it, for a part whose body is a run of `rail-row`s (a lesson's phases) or a table across the full width (a syllabus's schedule).

**`rail-row(side, body, above: 3 * unit, sticky: false, keep: 30 * unit, foot: none)`** is a row with anything in the rail: a phase's number, minutes and clock times; a schedule's week. A row less than `keep` high (by default about eight lines) never breaks across pages; a longer one breaks between lines, Typst keeping two lines together at each end of a paragraph, and its first lines stay with `side`. `foot` is set under the row across the rail and the column, such as the lesson plan's light rule between phases and its total under a strong one, and never opens a page alone: a short row goes over with it whole, and a long one sets it at the end of its column, after the body's last block, so a body that ends in a `block(sticky: true, ..)` carries that block's lines over with it. `section` keeps its rows the same way. The lesson plan keeps a phase whole up to about twelve lines (`keep: 50 * kit.unit`), since a teacher glances at a phase mid-lesson.

```typst
#kit.section("Assessment", kit.written(qm.ink(d, "assessment")))

#kit.section-head("Sequence")
#for phase in phases { kit.rail-row(rail-of(phase), body-of(phase), above: 3.5 * kit.unit) }
```

A level-3 heading, as a phase's or a policy's title, sets in 14 pt Vollkorn SemiBold and stays with the lines after it.

**`written(body, under: 2)`** sets a writer's Markdown body, a card's or the document's, under the heading of level `under` that holds it. Pass every body, and every `richtext` field of `shape: blocks`, through it. Its shallowest heading, typed `#` or `##`, nests one level below `under` in the PDF's outline, so no level is skipped, and the body's headings print as a semibold line at the body size with a paragraph's space below. A Markdown table prints as `rows-table` does, its first row in tracked capitals. Without it, a `##` in a body would take the rail's level-2 style.

```typst
#kit.section("Notes", kit.written(d.at("$body", default: ""), under: 2))
#kit.written(card.at("$body"), under: 3)   // inside a card headed at level 3
```

## Parts

**`outcomes(stem, items)`** prints what students will be able to do: `stem` once in italic ("By the end of the lesson, students will be able to", "By the end of this course you will be able to"), then the items numbered beneath, each completing the sentence, so the help text tells writers to start each with a verb. It takes no colon, since the items finish its sentence. `none` with no item.

**`rows-table(rows, columns: auto, header: none, foot: none, align: auto, size: size.small, fill: none)`** is a table: `rows` is an array of rows, each an array of cells. Rows are divided by hairlines and never split across pages. A long run in a cell breaks as in `fact`, so a standard's code in a narrow first column breaks after its dots (`CCSS.MATH.` / `CONTENT.8.F.B.5`). `header` is an array of column names, printed in tracked capitals over a strong rule and repeated on each page; `foot` is a last row in semibold under a strong rule, for a total. `columns` defaults to `auto` widths with the last column taking the rest; `align` gives one alignment per column; `size` is `small` for a lesson plan's tables and `body` for a syllabus's. Each column but the last keeps 12 pt clear on its right inside its width, so a first column `rail.width` wide puts the second on the rail's edge: a syllabus's schedule spans the full width with its week and date in the rail. `fill` is a function of a row's index in `rows` returning a background or `none`, such as `i => if d.schedule.at(i).no_class { kit.palette.wash }`; the cell's text keeps no inset from the fill's edge.

```typst
#kit.rows-table(
  d.grading.map(row => (qm.ink(row, "component"), [#qm.ink(row, "weight")%])),
  header: ("Component", "Weight"), columns: (1fr, auto), align: (left, right),
  size: kit.size.body, foot: ([Total], qm.region("grading", [#total%])),
)
```

**`bar(segments, mark: none, height: 5 * unit, scale: none)`** is the kit's recurring device: a bar across the line divided in proportion, the lesson plan's period ruler and the syllabus's grading bar. `segments` is an array of `(amount: number, label: content)`. They alternate the accent and its tint with a 1 pt white gap, so a black-and-white laser still shows each, and a label prints inside a segment only where it fits with 6 pt to spare, in tracked capitals with tabular figures, its Greek set as `caps` sets it, in white on the accent and ink on the tint (both over 7:1). A segment that runs past the mark and is too short before it for its label prints the label in its hatched part instead, in the accent on a small white ground. A label may be an array, longest first, and the first that fits prints: the lesson plan gives `("Explore · 15", "Explore", "2 · 15")`. `scale` sets words under the boundaries, as a ruler has figures: a function of the amount a boundary stands at, returning its words or `none`, such as the lesson plan's clock times. The two ends and the mark are set first, and a figure that would touch another is left out. `mark` draws a tick at that amount. Where the segments fall short of it, the rest is an open outlined segment, drawn where the first segment with `amount: none` stands (an untimed phase, whose length is the open time) and otherwise at the end; with no mark, such a segment is left out. Where the segments pass the mark, the part past the tick is hatched in the accent. The bar repeats in shape what the page says in words, so it is a PDF artifact a screen reader skips; print the figures in words too. It is `none` where the segments add to nothing.

```typst
#kit.bar(phases.map(p => (amount: p.minutes, label: (p.name + " · " + str(p.minutes), str(p.number) + " · " + str(p.minutes)))), mark: d.period_minutes)
#kit.bar(d.grading.map(row => (amount: row.weight, label: str(row.weight) + "%")))
```

## Blank forms

Both members' blanks are **document** blanks: with nothing typed, the page prints its title and nothing else. The kit carries the rule, provided the plate keeps to three habits.

1. Print every labelled value through `fact`, and every part through `section`. Each is `none` when its value is blank, so neither needs an `if`.
2. Guard what is computed: a total over no rows is a real 0, so print a total, a bar or a foot only when there are rows.
3. Leave out a card with nothing written: the blank form holds one empty card of each kind.

## Clicks

Print a field with `qm.ink`, as `fact`, `email` and `website` do, and claim what the plate computes with `qm.region`: a clock time for `start_time`, a total for `period_minutes`, a span for `first_day`. `quillmark check --regions` lists what no click reaches; `paper` is reached by nothing, since it changes only the page.

## A complete sibling

The lesson plan, `quills/lesson_plan/0.1.0/plate.typ`, is the worked example, top to bottom as the page reads. A sibling copies its opening; here is the syllabus's, shortened:

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/school-kit:0.1.0" as kit

#let d = qm.data
#let paper = if d.paper == "a4" { "a4" } else { "us_letter" }
#let days = kit.dates(paper)

#show: kit.sheet.with(
  paper: paper,
  title: if d.title != "" { qm.str(d.title) } else { "Syllabus" },
  author: qm.str(d.teacher.name),
  body-size: kit.size.reading,
  running: kit.joined(qm.ink(d, "code"), qm.ink(d, "title")),
)

#kit.school-line(qm.ink(d, "school.name"), qm.ink(d, "school.department"))
#kit.title(if d.title != "" { qm.ink(d, "title") } else [Syllabus], code: qm.ink(d, "code"))
#kit.facts(columns: (kit.rail.measure, 1fr, 1fr), kit.stacked(..), kit.stacked(..), kit.stacked(..))
#kit.section("About", kit.written(d.at("$body", default: ""), under: 2))
```

`provenance.yaml` names the kit, and `npm run kits` brings the package:

```yaml
origin: original
kit: school
blank: document
licence:
  layout: Apache-2.0
  example: MIT-0
third_party_files: []
fonts: []
packages:
  - { name: school-kit, version: 0.1.0, licence: Apache-2.0, source: kits/school/package }
recheck: none
```

## Word

Word keeps the rail as a two-column table, the facts, the tables with their repeating header, the bar (its tick too) and the page count. Word holds one weight of Fira Sans where Typst uses both Regular and Medium (`docx::font_weight_flattened`): mostly Regular, so the labels' Medium shows as Regular, as in every syllabus fixture; in some short lesson plans, such as the `minimal` and `overrun` fixtures, Medium, so their Regular text shows as Medium. It does not keep a `section-head` with the row after it, so a heading can stand alone at a page's foot. A rail row never splits across pages in Word (`w:cantSplit`), but a `rows-table` row can, since its unbreakable cells do not reach Word as such. The bar's segments are placed at their position on the PDF's page, so where Word's text runs longer or shorter than Typst's the bar can land away from its table. The bar's hatched overrun becomes a picture (`docx::rasterized`); the rest of the bar stays drawn. Each bar label sits in a text box of its segment's width, centred, and holds its text with the spaces and hyphens it was given: the kit sets a label in a block, not a box, since Word gets the text of a box as one unbreakable run, its spaces turned into U+00A0 and its hyphens into U+2011. A label fits its segment in Typst with 6 pt to spare, so Word keeps it on one line unless its font sets it that much wider.

## Fonts

| Family | Files | Licence |
| --- | --- | --- |
| Vollkorn 5.000 | SemiBold | OFL 1.1, `package/fonts/OFL-Vollkorn.txt` |
| Fira Sans 4.203 | Regular, Italic, Medium, SemiBold, SemiBold Italic | OFL 1.1, `package/fonts/OFL-FiraSans.txt` |

No other quill or kit uses Vollkorn or the pairing; Fira Sans is also the body face of `kits/columns`. Both cover Latin, Greek and Cyrillic, with the true minus, ×, en dash and curly quotes; Fira Sans carries tabular figures, which the rail, the tables and the bar use. Another script, such as Chinese, draws empty boxes and the engine's `typst::missing_glyph` warning. Vollkorn draws `?` and `!` with a wide left side, so the kit closes that gap in its serif headings.
