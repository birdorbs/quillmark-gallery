# Report

## The document's job

A report tells a reader what was looked into, what was found and what should happen next. It is the document people and AI models are asked for most ("write me a report on…"), so the writer is anyone: an engineer, an analyst, a consultant, or a model given a schema and a subject. The reader is usually busier than the writer. They read the title, the summary and the recommendations, and consult the rest, so the page puts those first and makes everything else easy to find: numbered sections, numbered figures and tables, working cross-references, a contents list when the report is long.

This quill also founds the report kit, which eight sibling quills are built on (`kits/report/README.md`).

## Convention

No standard governs a general report. The quill follows what the technical-report tradition settled on and what ISO 5966 and ANSI/NISO Z39.18 describe for scientific and technical reports, without claiming either: front matter (title, authors and their roles, issuing organisation, date, report number, distribution marking, summary, contents), a body of numbered sections, then back matter in the order references, appendices lettered A, B, C. Figures, tables, listings and equations are numbered through the document, each kind on its own count. Captions sit above a table or a listing and below a picture.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `title` | richtext, 160 | The level-1 heading and the PDF's title. Richtext so a title can carry an italic term. |
| `subtitle` | richtext, 200 | What the report covers, under the title. |
| `authors` | rows of `name`, `role`, `email`; at most 8 | A row each, credited in order. The cap is what a cover holds with two-line details; a larger team is credited as the organisation. `role` serves a role, a team or an employer, whichever the report credits, and is the kit's one key for it. |
| `organization` | text | The publisher, as the label over the title and in the running header. |
| `prepared_for` | text | The client or commissioning body. Many reports have none. |
| `issued` | date, default `today` | The gallery's name for a document's own date. |
| `number` | text | The report's number in its series, the gallery's shared key. Titled "Report number" in the form. Without one, the version takes the label of the fact and of the footer. |
| `version` | text | "1.0", "Draft 3". Text, since 1.10 is not 1.1. |
| `status` | enum `draft`, `in_review`, `final`, no default | A pill beside the facts. Blank prints none, so a report made by code that never mentions status is clean. |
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
- **No `date` beside `issued`, no `keywords`, no `abstract` beside `summary`, no logo.** The cover is typographic. A sibling that needs a logo adds an `image` field and places it in the kicker.
- **No stored page count, section numbers or figure numbers.** The plate computes them all.
- **Running header and footer are not fields.** The header carries the title and the organisation from the second page; the footer carries the marking, the number and the version, across from "Page 2 of 14". A single-page report has no page number, and neither has a cover.
- **Section numbers stop at three levels** (1.1.1). A fourth-level heading is set unnumbered.

## What the plate computes

Section, figure, table, listing, equation and footnote numbers; the appendix letters; cross-reference text; citation labels and the reference list, in the chosen style; the contents with page numbers; the page count; the size of a long title on the cover.

## Design

Editorial and technical. **Source Serif 4** carries the reading text at 11 pt on a 5.2 in measure, about 72 characters, with old-style figures; **Public Sans** carries headings, tables, captions, labels and the running lines, with lining figures (tabular in right-aligned columns); **JetBrains Mono** carries code at 8.5 pt with its ligatures off; **STIX Two Math** sets equations so that math matches a serif text. One accent, a deep blue, marks section numbers, links and references and nothing else. The recurring device is the tracked small-cap label: over the title, over each fact, over the summary and the contents, over each appendix.

The page is the same on US Letter and A4: the measure is fixed and the side margins take up the difference, so line breaks and page breaks are nearly identical on both. Margins are generous on purpose; a 5.2 in column on office paper is what makes eleven-point text comfortable.

Hierarchy runs title 34 pt (28 or 24 for a long one), section 16, subsection 12.5, sub-subsection 11, all semibold sans, with space above each in proportion (30, 24, 18 pt). The title is twice a section, so the first page reads as the front of something. The summary is set at 12.5 pt and ragged, larger than the text it stands over, because most readers stop after it; one of more than 700 characters is set as text. One strong rule crosses the first page, over the facts. Tables have a strong rule at the head, a medium rule under the headings and hairlines between rows, and never a box. A table that needs more than the measure is set smaller, down to 7 pt, and then runs on into the right margin; past that it shrinks further and warns. A display equation too wide for its line shrinks, and warns below three quarters of its size. Code sits on a pale wash with a muted three-colour theme. Quotes and callouts are marked by a rule down the left. The cover is the title block set large under a short accent rule, with the authors and the facts at the foot.

The blank is a **document**: with nothing typed the page prints the word "Report" as its title and the one fact a default determines, the issue date.

## The example

*Holding the Connection* is an invented consultancy report on a transit pilot, four pages. It shows three heading forms (section, subsection, appendix), a footnote, a citation with a locator, a citation in the sentence, a numbered display equation and inline math, a captioned listing, two captioned tables, a link, a quotation, a bulleted and a numbered list, and references to a section, a table, a listing, an equation and an appendix.

**Figures in the example.** An example document cannot carry a picture: an image in a body names an attachment, an example has no attachments, and a missing one warns, which fails `check --strict`. The docs' own figure examples name files a reader is expected to supply. So the example's figures are a table and a code listing, which need no file, and the picture figure is exercised by `maximal.md`, which reads `fixtures/images/freshness.png` (drawn for this gallery with Typst).

## The showcase

`showcase.md` is the same report with what an example cannot hold, a picture. It puts the findings first, so that the chart of eight weeks of missed connections stands on the first page under the summary, and leaves out one author and the closing definition so that its four pages end full. The chart, `images/missed-by-week.png`, was drawn for this gallery in the kit's typeface and accent at the width of the text block. Its weekly figures average to the pilot's 14.3% and 6.0%. What stands over it names its axis; the page numbers and captions it.

## Fixtures

| Fixture | Shows |
| --- | --- |
| `minimal` | A title, one author, two paragraphs. One page, no page number. |
| `maximal` | Every field at its bound, eight authors with long details, cover and contents, four heading levels, nested and task lists, a nine-column table, a 38-row table across pages, an HTML table with merged cells, a picture figure, long code, four display equations, the last as wide as the measure, eight references of different kinds, three appendices. |
| `a4` | The example on A4. |
| `cover`, `cover-a4` | The example with a cover and contents, on each paper. |
| `plain` | Unnumbered sections, author-date citations, a draft pill, contents on the first page, no number, version or marking. |
| `long` | A companion report of eighteen route profiles, each with its own table: twelve pages of repeated structure, with a two-level contents. |

A 32-page render (the `long` body three times over) was also checked for page breaks, header and footer; it is not kept as a fixture.

## Known limits

- A table with more columns than a readable size can hold, about ten of ordinary words, prints small and warns.
- A table's columns shrink from the widest, so a long first column wraps before a short one does. An HTML table with `widths` says otherwise, and is held to them: narrow ones cost it type size.
- Public Sans has no Greek or Cyrillic; headings and tables fall back to Source Serif 4 for them. Neither face has CJK, which draws the engine's missing-glyph warning.

## What Word cannot hold

Checked through LibreOffice 24.2. The export keeps: the title as Heading 1 and sections as Heading 2 to 5 with their numbers; the contents as linked entries with page numbers; lists as Word lists; tables as Word tables with repeating header rows; footnotes as footnotes; captions in the Caption style; equations as Word equations (OMML); links, cross-references and citations as hyperlinks to bookmarks; the header and the footer, with PAGE and NUMPAGES fields; the embedded fonts.

It loses:

- `docx::spacing_dropped` on a cover: the space that pushes the authors and facts to the foot of the cover has no Word equivalent, so they follow the title.
- Semibold becomes bold.
- A title of several lines is exported justified with a right indent, though the plate sets it ragged.
- Code ligatures: the plate turns JetBrains Mono's ligatures off, Word turns them back on, so `<=` may draw as `≤`.
- A word that just fits a column of the writer's own `widths` may break in Word, whose bold is wider than the page's semibold.
- LibreOffice without its Math component draws no equations at all; they are in the file and Word shows them.

## Fields no click reaches

In the example, `citation_style`, `cover_page`, `table_of_contents`, `numbered_sections` and `paper` print nothing to click: each switches the layout. The reference list is claimed for `references`.

## Check notes

`npm run check -- report` prints the regions note above and nothing else.
