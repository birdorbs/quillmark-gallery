# The school kit

One design for a teacher's paperwork, set as schools set it: a plain title, a block of facts between two rules, then headed sections that run the full width of the page, all in black. The title is in Vollkorn SemiBold and everything else in Fira Sans. The quills in `kit.yaml`, `lesson_plan` and `syllabus`, share it, so a plan and the course it belongs to read as one school's papers.

The kit is a Typst package, `school-kit`, under `package/`. `npm run kits` copies it into each member quill at `packages/school-kit/`; a quill joins by writing `kit: school` in its `provenance.yaml`. Edit the kit here, never the copy. The fonts travel inside the package (`package/fonts/`), so a member quill carries no `assets/fonts/` of its own.

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/school-kit:0.1.0" as kit
```

Import it under a name, never with `*`. A name that opens with an underscore is the kit's own; everything else is listed on this page and will not change its name or its arguments.

## Starting a sibling

1. Read `quills/lesson_plan/0.1.0/` and `design/lesson_plan/brief.md`. The lesson plan is the kit's reference member.
2. Copy, key for key and description for description, the fields your document shares with it: `title`, `section` (text, max 40: a period, room or group), `paper` (declared last among the ungrouped fields), and the groups `school` (`name`, `logo`, then what the page prints of `department` and `website`) and `teacher`, the person who teaches (`name`, then what the page prints of `email`, `phone`, `office` and the rest of the shared person shape). The key is `teacher` in every member, a syllabus too: give the group `title: Instructor` and print "Instructor" over it where a college handout says so, but keep the key, so a teacher's details move between the kit's quills. Data moves between them only while these agree.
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

## The page's measures

| Name | Holds |
| --- | --- |
| `palette` | `ink` (black), `muted` (a grey, for small words that name or count), `hairline` |
| `font` | The two families, `font.serif` (Vollkorn, the title's) and `font.sans` (Fira Sans) |
| `size` | The type scale: `small` 9.5 pt, `body` 10.5, `heading` 12, `title` 19 |
| `unit` | 4 pt, of which every vertical space is a multiple |
| `rail` | The first column of a run of `rail-row`s: `width` 1.2 in, `gap` 12 pt (kept clear on its right), `measure` (what is left for its text, about 74 pt) |
| `rule` | `strong` and `light`, the two strokes |

The margins are 1 in at the sides on both papers. Use a size, a colour or a measure by name. A plate that writes `9pt` or `rgb(..)` has left the design.

| Size | Its job |
| --- | --- |
| `title` | The level-1 heading, in the serif |
| `heading` | A section's level-2 heading, semibold |
| `body` | The reading size, set by `sheet`; a level-3 heading (a phase, a policy) in semibold |
| `small` | The facts, tables, the running header |

Lines run 4 pt deeper than their type on body text and 3 to 3.5 pt deeper in facts and tables.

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

**`sheet(paper: "us_letter", title: none, author: none, lang: "en", running: none, page-label: (n, total) => [Page #n of #total], body)`** sets the page, the text and the PDF's title. Use it as `#show: kit.sheet.with(..)`. From the second page a header prints `running` on the left and the page count on the right. `running` is content, or an array of parts printed joined by middle dots. It stays on one line: where it is too long, its later parts are left out first, then the first is cut at its last word break that fits and ends in an ellipsis (a single word too long for the line is cut between letters). So pass the parts that matter most first, such as `(title, date)`. It also sets the heading styles below, bold as semibold, links underlined, and lists and numbered lists hung from the left margin. An address in running text, anywhere on the page, breaks as one in `facts` does (see below), so a link in a policy or an accessibility statement never ends a line on a dot, slash or hyphen.

**`title(body, logo: none, ..parts)`** is the page's one level-1 heading, 19 pt Vollkorn SemiBold, with one line under it at the body size that says what the paper is and whose: `parts` joined by middle dots, such as "Lesson plan · Birdorbs Elementary School". Blank parts are left out, and with none there is no line. Put a course's code in the title itself, "HORT 120: Growing Food in Small Spaces". A word too long for the line breaks rather than running off the page. `logo` is the school's, a picture as a function of named size arguments, since it is measured before it is sized: `if d.school.logo != none { (..size) => qm.image(d.school, "logo", ..size) }`. It stands at the right of the title and its line, at most 96 pt wide and 38 tall, and reaches a little over and under the two, so that adding one moves nothing on the page; the text keeps 24 pt clear of it.

**`joined(..parts)`** joins the parts that exist with middle dots, for "Spring 2027 · Section 02".

**`label(body)`** is small grey type for the words that name or count, such as a phase's grouping.

## Facts

**`facts(..columns, widths: (1fr, 1fr))`** is the head of the page, between two hairlines: one or two columns, each an array of `(name, value)` pairs, the name in semibold and the value beside it. A pair with a blank value is left out, and so is a column with none, so a blank form prints no block at all. The names' column is as wide as its longest name, up to 72 pt, where a longer one takes two lines. `widths` shares the page between the two.

```typst
#kit.facts(
  (
    ([Teacher], kit.lines(qm.ink(d, "teacher.name"), kit.email(d.teacher, "email"))),
    ([Subject], qm.ink(d, "subject")),
  ),
  (([Date], qm.ink(d, "taught_on", days.full)), ([Grade], qm.ink(d, "grade"))),
)
```

A run with no space too long for its cell breaks without adding a character, so the value copies out as typed and a click still reaches its field. An address breaks as the Chicago Manual has it (14.18): after `//`, `:` or `@`, and before every other mark, so no line ends in a dot, slash or hyphen that a reader takes for punctuation or for a word broken at its end (`…@university` / `.birdorbs.example`, `…/home-page` / `-and-weekly-modules`). A run is an address where it has `@` or `://` in it, opens `www.`, or has a lower-case dotted host followed by a slash or by nothing but punctuation; everything `email` and `website` print is one too. Any other run, such as a standard's code, breaks after its punctuation: first after a dot, slash, colon, `@` or the like, and after a hyphen only within a part still too wide for the cell, so `CCSS.ELA-LITERACY.WHST.6-8.1.B` keeps its grade band whole. Only a piece still too long breaks between its letters. Neither the PDF's text nor Word's holds a character that was not typed. Word lays out its own lines, though, and can still end one after a hyphen or a slash in an address.

**`email(record, key)`** prints the address at `key` as a live `mailto:` link, and **`website(record, key)`** the web address as a live link, adding `https://` where none is typed. Each prints the address as typed, breaking as an address does in `facts`, and claims it for the field with `qm.region`, so a click still opens it; each is `none` where it is blank.

**`lines(..parts)`** joins the parts that exist with line breaks and drops the break a `lines` field ends in.

## Sections

**`section(name, body, keep: 30 * unit)`** is a part: `name` as a level-2 heading over `body`, 21 pt below the part before. It is `none` where the body is blank, so an unfilled part leaves no heading and a short document looks finished. A body less than `keep` high (by default about eight lines) stays whole on one page with its heading; a longer one breaks, its first lines staying with the heading. The syllabus gives its grading table a larger `keep`.

**`section-head(name)`** is a heading alone, kept on the page of what follows, for a part whose body is a run of `rail-row`s (a lesson's phases) or a table that breaks on its own terms (a syllabus's schedule).

**`rail-row(side, body, above: 3 * unit, sticky: false, keep: 30 * unit, foot: none)`** is a row of a sequence: `side` in a narrow first column, such as a phase's clock times and minutes, and `body` beside it. A row less than `keep` high never breaks across pages; a longer one breaks between lines, and its first lines stay with `side`. `foot` is set under the row across both columns, such as the lesson plan's light rule between phases and its total under a strong one, and never opens a page alone: a short row goes over with it whole, and a long one sets it at the end of its column, after the body's last block, so a body that ends in a `block(sticky: true, ..)` carries that block's lines over with it. The lesson plan keeps a phase whole up to about twelve lines (`keep: 50 * kit.unit`), since a teacher glances at a phase mid-lesson.

```typst
#kit.section("Assessment", kit.written(qm.ink(d, "assessment")))

#kit.section-head("Sequence")
#for phase in phases { kit.rail-row(times-of(phase), body-of(phase)) }
```

**`written(body, under: 2)`** sets a writer's Markdown body, a card's or the document's, under the heading of level `under` that holds it. Pass every body, and every `richtext` field of `shape: blocks`, through it. Its shallowest heading, typed `#` or `##`, nests one level below `under` in the PDF's outline, so no level is skipped, and the body's headings print as a semibold line at the body size with a paragraph's space below. A Markdown table prints as `rows-table` does, its first row in semibold. Without it, a `##` in a body would take a section's level-2 style.

```typst
#kit.section("Notes", kit.written(d.at("$body", default: ""), under: 2))
#kit.written(card.at("$body"), under: 3)   // inside a card headed at level 3
```

## Parts

**`outcomes(stem, items)`** prints what students will be able to do: `stem` once ("By the end of the lesson, students will be able to", "By the end of this course you will be able to"), then the items numbered beneath, each completing the sentence, so the help text tells writers to start each with a verb. It takes no colon, since the items finish its sentence. `none` with no item.

**`rows-table(rows, columns: auto, header: none, foot: none, align: auto, size: size.small)`** is a table: `rows` is an array of rows, each an array of cells. Rows are divided by hairlines and never split across pages. A long run in a cell breaks as in `facts`, so a standard's code in a narrow first column breaks after its dots (`CCSS.MATH.` / `CONTENT.8.F.B.5`). `header` is an array of column names, printed in semibold over a strong rule and repeated on each page; `foot` is a last row in semibold under a strong rule, for a total. `columns` defaults to `auto` widths with the last column taking the rest; `align` gives one alignment per column. Each column but the last keeps 12 pt clear on its right inside its width.

```typst
#kit.rows-table(
  d.grading.map(row => (qm.ink(row, "component"), [#qm.ink(row, "weight")%])),
  header: ("Component", "Weight"), columns: (1fr, auto), align: (left, right),
  foot: ([Total], qm.region("grading", [#total%])),
)
```

## Blank forms

Both members' blanks are **document** blanks: with nothing typed, the page prints its title and nothing else. The kit carries the rule, provided the plate keeps to three habits.

1. Print every labelled value through `facts`, and every part through `section`. Each leaves out what is blank, so neither needs an `if`.
2. Guard what is computed: a total over no rows is a real 0, so print a total or a foot only when there are rows.
3. Leave out a card with nothing written: the blank form holds one empty card of each kind.

## Clicks

Print a field with `qm.ink`, as `email` and `website` do, and claim what the plate computes with `qm.region`: a clock time for `start_time`, a total for `period_minutes`, a span for `first_day`. `quillmark check --regions` lists what no click reaches; `paper` is reached by nothing, since it changes only the page.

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
  running: kit.joined(qm.ink(d, "code"), qm.ink(d, "title")),
)

#kit.title(if d.title != "" { qm.ink(d, "title") } else [Syllabus], qm.ink(d, "school.name"), qm.ink(d, "school.department"))
#kit.facts((([Instructor], qm.ink(d, "teacher.name")), ..), (([Meets], qm.ink(d, "meets")), ..))
#kit.section("About the course", kit.written(d.at("$body", default: ""), under: 2))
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

Word keeps the facts as a table, the tables with their repeating header, the sequence as a two-column table and the page count. A `rail-row` never splits across pages in Word (`w:cantSplit`), but a `rows-table` row can, since its unbreakable cells do not reach Word as such. Word does not keep a `section-head` with the row after it, so a heading can stand alone at a page's foot.

## Fonts

| Family | Files | Licence |
| --- | --- | --- |
| Vollkorn 5.000 | SemiBold | OFL 1.1, `package/fonts/OFL-Vollkorn.txt` |
| Fira Sans 4.203 | Regular, Italic, Medium, SemiBold, SemiBold Italic | OFL 1.1, `package/fonts/OFL-FiraSans.txt` |

Both cover Latin, Greek and Cyrillic, with the true minus, ×, en dash and curly quotes; Fira Sans carries tabular figures, which the sequence and the tables use. Another script, such as Chinese, draws empty boxes and the engine's `typst::missing_glyph` warning. Vollkorn draws `?` and `!` with a wide left side, so the kit closes that gap in its serif headings.
