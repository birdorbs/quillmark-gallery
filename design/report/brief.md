# Report

## The document's job

A report tells a reader what was looked into, what was found and what should happen next. It is the document people and AI models are asked for most ("write me a report on…"), so the writer is anyone: an engineer, an analyst, a consultant, or a model given a schema and a subject. The reader is usually busier than the writer. They read the title, the summary and the recommendations, and consult the rest, so the page puts those first and makes everything else easy to find: numbered sections, numbered figures and tables, working cross-references, a contents list when the report is long.

This quill also founds the report kit, which seven sibling quills are built on (`kits/report/README.md`).

## Convention

No standard governs a general report. The quill follows what the technical-report tradition settled on and what ISO 5966 and ANSI/NISO Z39.18 describe for scientific and technical reports, without claiming either: front matter (title, authors and their roles, issuing organisation, date, report number, distribution marking, summary, contents), a body of numbered sections, then back matter in the order references, appendices lettered A, B, C. Figures, tables, listings and equations are numbered through the document, each kind on its own count. Captions sit above a table or a listing and below a picture.

Real reports looked at for proportion and restraint, copying nothing: Trail of Bits' security review of December 2024 (black headings over a plain table of facts, one accent, a cover that is mostly paper), Sound Transit's monthly status report of October 2025 (plain facts, tables as wide as the text), and Berkshire Hathaway's shareholder letter (one serif, one size, a full measure). All three set titles at 16 to 22 pt.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `title` | richtext, 160 | The level-1 heading and the PDF's title. Richtext so a title can carry an italic term. |
| `subtitle` | richtext, 200 | What the report covers, under the title. |
| `authors` | rows of `name`, `role`, `email`; at most 8 | A row each, credited in order. The cap is what a cover holds with two-line details; a larger team is credited as the organisation. `role` serves a role, a team or an employer, whichever the report credits, and is the kit's one key for it. |
| `organization` | text | The publisher, at the head of the first page and in the running header. |
| `logo` | image | The organisation's, beside its name at the head of the first page. A wordmark replaces the name. |
| `prepared_for` | text | The client or commissioning body. Many reports have none. |
| `issued` | date, default `today` | The gallery's name for a document's own date. |
| `number` | text | The report's number in its series, the gallery's shared key. Titled "Report number" in the form. Printed at the head of the first page, across from the organisation, and in the footer. |
| `version` | text | "1.0", "Draft 3". Text, since 1.10 is not 1.1. |
| `status` | enum `draft`, `in_review`, `final`, no default | A word among the facts. Blank prints none, so a report made by code that never mentions status is clean. |
| `marking` | text, 60 | A confidentiality or distribution marking in the organisation's own words, printed in the footer of every page, the cover's included, since a cover is the page most likely to travel alone. Free text: organisations' schemes differ, and a closed set would be wrong for most. |
| `summary` | richtext blocks, 2000 | Under the title, before the first section. A field rather than a body section so that it is never numbered, always comes first, and a model is prompted to write one. |
| `references` | bibliography | BibTeX. Only cited entries print; with none cited there is no References heading, and a `qm.warn` at the field says so. |
| `citation_style` | enum `numeric`, `author_date` | IEEE and Chicago author-date: the two families a general report uses. |
| `cover_page` | boolean, default false | A choice, because a three-page report with a cover is mostly cover. With a cover the report is laid out as a long document: the contents close the page after the cover and each appendix starts a new page. One switch, not three. |
| `table_of_contents` | boolean, default false | A choice for the same reason. |
| `numbered_sections` | boolean, default true | Numbering is what makes "see section 3.2" work; short or narrative reports turn it off. Appendices are lettered either way. |
| `paper` | enum `us_letter`, `a4` | Last. |
| body | Markdown | The sections. `#` or `##` may open a section; the highest level used becomes the section level. |
| `appendix` card | body only | Each card is one appendix, opened by its own `# Title`. |

Decisions worth a reason:

- **Appendices are cards.** The plate must know where the body ends, because the references sit between the body and the appendices and the lettering starts there. An appendix carries its title as a heading in its body, not as a field, so that it can take a label (`# Data {#sec:data}`) and be referred to as "Appendix A". An appendix that opens with no heading gets a `qm.warn` at its body.
- **No `date` beside `issued`, no `keywords`, no `abstract` beside `summary`.**
- **No stored page count, section numbers or figure numbers.** The plate computes them all.
- **Running header and footer are not fields.** The header carries the title and the organisation from the second page; the footer carries the marking, the number and the version, across from "Page 2 of 14". A single-page report has no page number, and neither has a cover.
- **Section numbers stop at three levels** (1.1.1). A fourth-level heading is set unnumbered.

## What the plate computes

Section, figure, table, listing, equation and footnote numbers; the appendix letters; cross-reference text; citation labels and the reference list, in the chosen style; the contents with page numbers; the page count; the size of a long title on the cover.

## Design

A plain technical report. **Source Serif 4** carries the text, the tables and the captions, the text at 11 pt across 6.5 in; **Public Sans** semibold carries the headings alone; **JetBrains Mono** carries code at 8.5 pt with its ligatures off; **STIX Two Math** sets equations so that math matches a serif text. Figures are lining, and tabular in right-aligned columns. Everything is black but links and references, which are a navy, and the running lines, which are grey.

The first page opens with the organisation and the report's number over a rule, then the title at 20 pt, a line that says what it covers, the authors, and a table of facts: date, client, version, status. The summary is a section like any other, without a number. The text block is centred and 6.5 in wide on both papers, so line breaks and page breaks are nearly identical on both; text, tables, rules and running lines share its edges.

Hierarchy runs title 20 pt, section 14, subsection 11.5, sub-subsection 11, all semibold. Tables have a rule at the head, one under the headings and hairlines between rows, and never a box. A table fills the measure unless it is a very narrow one; one that needs more is set smaller, down to 8 pt, and then runs on into the right margin, and past that shrinks further and warns. A display equation too wide for its line shrinks, and warns below three quarters of its size. Code sits on a pale wash. A quotation is set in from both sides. The cover is the same head and title on a page of their own, a third of the way down, with the authors and the facts under them.

The blank is a **document**: with nothing typed the page prints the word "Report" as its title and the one fact a default determines, the issue date.

## The example

*Holding the Connection* is an invented consultancy report on a transit pilot, four pages. It shows three heading forms (section, subsection, appendix), a footnote, a citation with a locator, a citation in the sentence, a numbered display equation and inline math, a captioned listing, two captioned tables, a link, a quotation, a bulleted and a numbered list, and references to a section, a table, a listing, an equation and an appendix.

**Figures in the example.** An example document cannot carry a picture: an image in a body names an attachment, an example has no attachments, and a missing one warns, which fails `check --strict`. The docs' own figure examples name files a reader is expected to supply. So the example's figures are a table and a code listing, which need no file, and the picture figure is exercised by `maximal.md`, which reads `fixtures/images/freshness.png` (drawn for this gallery with Typst).

## The showcase

`showcase.md` is the same report with what an example cannot hold, a picture and the publisher's logo. It puts the findings first, so that the chart of eight weeks of missed connections stands on the first page under the summary, and leaves out one author and the closing definition so that its four pages end full. The chart, `images/missed-by-week.png`, was drawn for this gallery in the kit's typeface and accent at the width of the text block. Two lines on one axis from zero, in the navy and a grey, each named at its end. Its weekly figures average to the pilot's 14.3% and 6.0%. What stands over it names its axis; the page numbers and captions it.

## Fixtures

| Fixture | Shows |
| --- | --- |
| `minimal` | A title, one author, two paragraphs. One page, no page number. |
| `maximal` | Every field at its bound, eight authors with long details, cover and contents, four heading levels, nested and task lists, a nine-column table, a 38-row table across pages, an HTML table with merged cells, a picture figure, long code, four display equations, the last as wide as the measure, eight references of different kinds, three appendices. |
| `a4` | The example on A4. |
| `cover`, `cover-a4` | The example with a cover and contents, on each paper. `cover-a4` carries a wordmark, which stands in place of the publisher's name. |
| `plain` | Unnumbered sections, author-date citations, a draft, contents on the first page, no number, version or marking. |
| `long` | A companion report of eighteen route profiles, each with its own table: ten pages of repeated structure, with a two-level contents. |

A 32-page render (the `long` body three times over) was also checked for page breaks, header and footer; it is not kept as a fixture.

## Known limits

- A table with more columns than a readable size can hold, about ten of ordinary words, prints small and warns.
- A table's columns shrink from the widest, so a long first column wraps before a short one does. An HTML table with `widths` says otherwise, and is held to them: narrow ones cost it type size.
- Public Sans has no Greek or Cyrillic; headings and tables fall back to Source Serif 4 for them. Neither face has CJK, which draws the engine's missing-glyph warning.

## What Word cannot hold

Checked through LibreOffice 24.2. The export keeps: the title as Heading 1 and sections as Heading 2 to 5 with their numbers; the contents as linked entries with page numbers; lists as Word lists; tables as Word tables with repeating header rows; footnotes as footnotes; captions in the Caption style; equations as Word equations (OMML); links, cross-references and citations as hyperlinks to bookmarks; the header and the footer, with PAGE and NUMPAGES fields; the embedded fonts.

It loses:

- `docx::spacing_dropped` on a cover: the space over the title has no Word equivalent, so the title follows the head of the page.
- Semibold becomes bold.
- A title of several lines is exported justified with a right indent, though the plate sets it ragged.
- Code ligatures: the plate turns JetBrains Mono's ligatures off, Word turns them back on, so `<=` may draw as `≤`.
- A word that just fits a column of the writer's own `widths` may break in Word, whose bold is wider than the page's semibold.
- LibreOffice without its Math component draws no equations at all; they are in the file and Word shows them.

## Fields no click reaches

In the example, `citation_style`, `cover_page`, `table_of_contents`, `numbered_sections` and `paper` print nothing to click: each switches the layout. The reference list is claimed for `references`.

## Check notes

`npm run check -- report` prints the regions note above and nothing else.
