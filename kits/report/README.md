# The report kit

One design for reports and the papers around them: Source Serif 4 for reading, Public Sans for headings, tables and labels, JetBrains Mono for code, one accent colour, tracked small-cap labels and hairlines. The text block is 5.2 in wide on every paper, about 72 characters of the body face. The quills in `kit.yaml` share it, and a quill may bring its own accent.

The kit is a Typst package, `report-kit`, under `package/`. `npm run kits` copies it into each member quill at `packages/report-kit/`; a quill joins by writing `kit: report` in its `provenance.yaml`. Edit the kit here, never the copy.

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/report-kit:0.1.0" as kit
```

`lib.typ` lists the kit's public names, which are the ones on this page. `kit.typ` holds them and the helpers they use; a helper not listed in `lib.typ` cannot be imported and may change. The fonts travel inside the package (`package/fonts/`), so a member quill carries no `assets/fonts/` of its own unless it sets math (see `math-font`).

The cast for every example is Brightwater Systems, a transit software consultancy, and its client the Lakeshore Transit Authority.

## A page, top to bottom

A whole plate for a weekly status report, with fields `project`, `owner`, `issued`, `status`, `workstreams` (rows of `name`, `status`, `due`), `decision`, `paper` and a Markdown body. It passes `quillmark check --strict` as written.

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/report-kit:0.1.0" as kit

#let d = qm.data
#let states = (
  on_track: (word: "On track", tone: "good"),
  at_risk: (word: "At risk", tone: "warn"),
  off_track: (word: "Off track", tone: "bad"),
)
#let state(id) = if id in states { kit.pill(states.at(id).word, tone: states.at(id).tone) }

#show: kit.sheet.with(
  paper: d.paper,
  title: if d.project != "" { qm.str(d.project) } else { "Status report" },
  accent: rgb("#0b6e69"),
  numbered: false,
  running-title: qm.ink(d, "project"),
  running-note: [Status report],
)

#kit.title-block(
  if d.project != "" { qm.ink(d, "project") } else [Status report],
  kicker: [Status report],
  facts: kit.facts(
    kit.fact[Week ending][#qm.ink(d, "issued", "[day padding:none] [month repr:long] [year]")],
    kit.fact[Owner][#qm.ink(d, "owner")],
    kit.fact[Status][#qm.region("status", state(d.status))],
  ),
)

#kit.sections(d.at("$body", default: ""))

#if d.workstreams.len() > 0 { kit.plain-heading[Workstreams] }
#kit.data-table(
  d.workstreams,
  kit.field-column([Workstream], "name", width: 1fr),
  kit.column([Status], (row, i) => qm.region(row.at("$path") + "status", state(row.status))),
  kit.field-column([Next date], "due", format: "[day padding:none] [month repr:short]", align: right),
)

#kit.callout(title: [Needs a decision], tone: "warn", qm.ink(d, "decision"))
```

Three habits keep a plate on the kit sound:

- **Pass values straight in.** Every part is blank-safe: `fact`, `pill`, `callout`, `summary` and `appendices` print nothing for a blank value, `facts` and `byline` close up around what is missing, and `data-table` draws nothing with no rows. A blank is `none`, `""`, empty content, or a `qm.region` around any of those. Only a heading the plate writes itself, such as Workstreams above, needs its own guard.
- **Give the title a fallback.** The title is the document's level-1 heading, which a PDF needs; the blank form has no title, so the plate supplies the document's word.
- **Words are the plate's.** The kit prints no English of its own except four defaults, each a parameter: `folio` on `sheet`, `title` on `summary` and `contents`, and `word` on `appendices`. The words Figure, Table, Listing, Section and Equation come from Typst and follow `lang`.

## Constants

| Name | Holds |
| --- | --- |
| `ink`, `accent`, `muted`, `hairline`, `wash` | The palette. `accent` is the default a quill replaces through `sheet(accent: ..)` |
| `tones` | The status colours `neutral`, `good`, `warn`, `bad` |
| `serif`, `sans`, `mono` | The families. `sans` and `mono` fall back to the serif for a script they lack, such as Greek |
| `size` | The type scale: `label` 7 pt, `running` 7.5, `small` and `table` 8.5, `fact` 9, `body` 11, `subsection` 12.5, `section` 16, `title` 26, `covers` 34, 28 or 23 |
| `unit` | 6 pt; every vertical space is a multiple of it |
| `text-width` | 5.2 in, the width of the text block |
| `rule` | `strong`, `medium` and `light`, the three strokes |
| `margins`, `papers` | The top and bottom margins, and the `paper` enum's ids mapped to Typst's names and widths |

## Page and body

**`sheet(paper: "us_letter", title: none, author: (), lang: "en", accent: accent, numbered: true, running-title: none, running-note: none, marking: none, folio: (page, total) => [Page #page of #total], math-font: none, margin: (:), body)`** sets the page, the PDF's title and author, and the typography of everything after it. Use it once, as `#show: kit.sheet.with(..)`.

- `paper` is `us_letter` or `a4`. The side margins centre the text block; `margin` overrides any side.
- `accent` is the quill's colour: section numbers, links, references, the kicker, and the `accent` tone.
- `numbered` numbers sections 1, 1.1, 1.1.1. Deeper headings carry no number.
- `running-title` and `running-note` print left and right in the header from the second page on, over a hairline. `marking` prints in every footer, across from the page number. Each stays on one line while both fit, and the longer wraps when they do not.
- `folio` words the page number and is called only when there is more than one page: `folio: (page, total) => [Seite #page von #total]`. `none` prints no number. In Word the two numbers are page fields.
- `math-font` names a math face the quill carries under `assets/fonts/`; without it equations draw in the engine's Noto Sans Math.

Styling the body is `sheet`'s documented job, so its rules reach all content after it, the quill's own included: justified paragraphs with old-style figures; headings at levels 2 to 4 (level 1 is the title); lists, quotes, links, footnotes and thematic breaks; inline and block code in the kit's quiet syntax theme; tables with hairlines, a zero left inset so text aligns with the margin, and tabular figures in right-aligned columns; figures set left with captions above a table or listing and below an image; numbered equations; the bibliography; the outline. No other part of the kit sets a rule that outlives its own content.

## Openings

**`title-block(title, kicker: none, subtitle: none, byline: none, facts: none)`** heads a first page: `kicker` as a label in the accent (the organisation, or the kind of document), the title as the level-1 heading, a subtitle in italic, then a `byline` and a strip of `facts`.

**`cover(title, kicker: none, subtitle: none, byline: none, facts: none)`** sets the same parts on a page of their own, the title large under a short accent rule and the byline and facts at the foot. A long title is set smaller: at the largest of `size.covers` that keeps it to about three lines, else the smallest. The cover carries no header or footer and ends its page.

```typst
#let opening = if d.cover_page { kit.cover } else { kit.title-block }
#opening(qm.ink(d, "title"), kicker: qm.ink(d, "organization"), byline: kit.byline(..people), facts: facts)
```

**`byline(..people)`** lists the people behind a document, one to a line. Each is `(name: .., detail: ..)`; the detail, a role or an address, sits beside the name in small type. A person with a blank name is left out.

```typst
#kit.byline(..d.reviewers.map(person => (name: qm.ink(person, "name"), detail: qm.ink(person, "role"))))
```

## Labels, facts and pills

**`label(body, fill: muted)`** is the tracked small-cap label, the kit's recurring device.

**`fact(name, body)`** is a label over its value, and `none` when the value is blank.

**`facts(..cells, columns: auto, ruled: true)`** is a strip of facts between two hairlines. Without `columns`, the cells that exist stand in one row from edge to edge, each as wide as it needs, and wrap onto further rows when they do not fit. With `columns`, they fill that grid and a `none` cell leaves its place empty, which keeps the others in place. `ruled: false` drops the lines. With no cell it prints nothing.

```typst
#kit.facts(columns: (1fr, 1fr, 1fr), kit.fact[Held][#qm.ink(d, "held_on")], kit.fact[Chair][#qm.ink(d, "chair")], kit.fact[Room][#qm.ink(d, "location")])
```

**`lines(..parts)`** joins the parts that exist with line breaks and drops the break a `lines` field ends in.

**`pill(word, tone: "neutral")`** is a status word on a tinted field. `tone` is `neutral`, `good`, `warn`, `bad`, `accent` (the quill's colour) or any colour, for a scale the four do not cover:

```typst
#let severities = (critical: rgb("#7a1f5c"), high: "bad", medium: "warn", low: "neutral")
#kit.pill(upper(finding.severity), tone: severities.at(finding.severity))
```

A pill prints its word, never the colour alone, so it reads in black and white.

## Parts of a document

**`sections(body)`** prints a Markdown body so that its highest heading, `#` or `##` as the writer chose, is a section one level under the title. Print every `$body` through it.

**`summary(body, title: [Summary])`** is the summary that opens a report, under its own label and closed by a hairline.

**`contents(title: [Contents], depth: 2)`** is the table of contents: the sections after it, to `depth` levels.

**`plain-heading(title)`** is an unnumbered section heading that still appears in the contents, such as References.

**`appendices(body, numbered: true, word: [Appendix])`** makes everything in `body` appendix matter: its sections are lettered A, B, C under `word`, the headings beneath them are numbered A.1 where `numbered`, and a reference to one reads "Appendix A".

```typst
#kit.appendices(for card in cards { kit.sections(card.at("$body", default: "")) })
```

**`callout(body, title: none, tone: "accent")`** sets a passage apart with a rule in its tone down the left and an optional label: a note, a decision, a risk. `tone` takes what `pill` takes.

## Tables from fields

**`data-table(rows, ..columns, foot: none)`** draws rows from a field in the style of the body's tables. It repeats its headings on every page and never splits a row. `foot` is a closing row of cells, one per column, set bold between rules: a total. A `none` column is left out, and with no rows nothing is drawn.

A column is **`column(heading, cell, width: auto, align: left)`**, where `cell` is a function of `(row, index)`; a computed table passes rows the plate built itself. **`field-column(heading, key, width: auto, align: left, format: none)`** prints the field at `key` with `qm.ink`, and `format` is the pattern a date takes.

```typst
#kit.data-table(
  d.actions,
  kit.field-column([Action], "action", width: 1fr),
  kit.field-column([Owner], "owner"),
  kit.field-column([Due], "due", format: "[day padding:none] [month repr:short]", align: right),
)

#kit.data-table(
  d.items,
  kit.field-column([Item], "description", width: 1fr),
  kit.column([Amount], (row, i) => qm.region(row.at("$path") + "rate", money(row.quantity * row.rate)), align: right),
  foot: ([Total], money(total)),
)
```

## Clicks

`field-column` prints with `qm.ink`, so a click on a cell opens its field. Content a plate passes in keeps whatever links it carries; claim a computed cell or a pill with `qm.region`, as the examples do.

## Word

A plate on the kit exports to Word with its structure whole: the title and sections are Word's headings, the contents a table of links, lists, tables with repeating headers, footnotes, captions and equations Word's own, and the running header, marking and page numbers a real header and footer. The cover's vertical spacing is lost, so its byline follows the title, and semibold prints as bold.

## Fonts

| Family | Files | Licence |
| --- | --- | --- |
| Source Serif 4 4.005 | Regular, Italic, Semibold, Semibold Italic | OFL 1.1, `package/fonts/OFL-SourceSerif4.txt`. Reserved Font Name "Source" |
| Public Sans 2.001 | Regular, Italic, SemiBold, Bold | OFL 1.1, `package/fonts/OFL-PublicSans.txt` |
| JetBrains Mono 2.304 | Regular, Bold | OFL 1.1, `package/fonts/OFL-JetBrainsMono.txt` |

The files are whole and unmodified, which the reserved name allows. Source Serif 4 covers Latin, Greek and Cyrillic. Public Sans covers Latin only, so the sans and the mono fall back to the serif for a glyph they lack.
