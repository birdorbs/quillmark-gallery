# Newsletter

## The document's job

A newsletter tells a community what happened, what is coming, and who to ask. A PTA, club or residents' association writes it, usually one volunteer editor gathering pieces. Families read it on paper from a book bag or as an emailed PDF: the name (is this mine?), the dates, the headlines, then the articles. The page answers the first two first and still gives the lead story the top half of a column.

## Convention

There is no standard. Newsletters carry, in designers' terms:

- **Nameplate** (the everyday "masthead"): the name, a tagline, and the **folio line** with volume, issue number and date. The publisher's details (the true masthead) are here the **contact box**.
- **Articles**: a headline, often a section label above it (a **kicker** such as "From the principal"), a byline, sometimes a photo with a caption and a pull quote.
- **A calendar** of the next four to six weeks. PTA guidance puts it in every issue.
- **Notices**: volunteer calls, lost and found, each with a way to respond.
- A running head from page two.

School newsletters are one or two sheets printed both sides, monthly, on letter or A4.

## Fields

Ordered by what changes each issue: the issue's facts and dates first, the standing name and contacts after.

| Field | Type | Why |
| --- | --- | --- |
| `number` | text, max 8 | The issue's own number (shared vocabulary). Printed "No. 3". |
| `issued` | date, default `today` | The folio line prints its month and year unless `edition` is given. |
| `edition` | text, max 32 | "Spring 2027", "Back to school", printed in place of the month and year. |
| `calendar` | rows of `event` (max 40), `date`, `until`, `time` (max 20), `place` (max 32); max 10 | `event` comes first because it names the row in the editor. `date` is a `date`. `until` (date, blank for one day) makes a range: spring break, book fair week. `time` is text ("6:30–8 pm", "All day"), since "after school" is no `datetime`. Ten dates is a busy five weeks. |
| `title` | text, max 30 | The newsletter's short name. The level 1 heading and the PDF title. |
| `tagline` | text, max 80 | A line under the name. |
| `volume` | text, max 8 | Printed "Vol. 6". Text, since some write Roman numerals. |
| `contacts` | rows of `role` (max 24), `name` (max 40), `email` (max 48), `phone` (max 20); max 6 | "Principal", "PTA chair". The description says "include the editor", so no editor field repeats the name. |
| `layout` | enum `two_column`, `one_column`; default `two_column` | Two columns for print; one for reading zoomed in. |
| `paper` | enum `us_letter`, `a4` | Last among the ungrouped fields; it cannot follow `from` (`quill::field_after_object`). |
| `from` | object: `name`, `logo`, `address`, `email`, `phone`, `website` | The organisation (shared party shape). Its name prints in the folio line, its logo in the nameplate, the rest in the contact box. |

Card kind `article` (title "Articles"): `headline` (max 60; the description says "keep it under ten words"), `section` (max 32: the kicker), `byline` (max 64), `photo` (image; the description asks for alt text and a JPEG under about 2 MB, to keep the PDF emailable), `caption` (max 160), `pull_quote` (max 160, a sentence from the article). Body: the article.

Card kind `notice` (title "Notices"): `heading` (max 48), `action` (max 100: "Sign up with Ms. Okafor in the office"), `reply_by` (date, drawn as a date tile beside the notice). Body: a few sentences. Boxed, so short items do not compete with articles.

Cards keep the writer's order. `main` declares no body; its description says every word goes in an article or a notice.

Left out: a mailing panel for self-mailers (most go home in book bags or by email); a table of contents (two to four pages need none); jump lines (articles flow); a second language (see Open questions).

## What the plate computes

The folio line from `volume`, `number` and `issued` or `edition`. The calendar sorted by first day, with each day's month, weekday and a range's last day ("to Fri, Mar 27"); past dates are kept, and an `until` before its `date` warns and prints the single day. The nameplate's size. The lead: the first `article` card. The pull quote's place. The running head and page numbers ("2 of 4").

## Design

The idea is the **notice board**: a confident serif nameplate over a heavy rule, and one recurring device, the **date tile**, a 12 mm square with the day's number over a band holding its three-letter month ("MAR"), used down the calendar and beside any notice with a `reply_by`, so a date is whole wherever it stands. One accent, slate blue (#2B4C6F, 8.9:1 on white), on the nameplate rule and its answer over the contact box, the kickers and contact roles, the pull quote, the notice's border and the tiles' month band; it prints dark grey on a black-and-white laser and carries nothing alone.

- **Typefaces.** DM Serif Display for the nameplate, headlines, section headings ("Dates", "Contact us", notices) and pull quotes (italic); Atkinson Hyperlegible for body, labels and the calendar, chosen for low-vision and early readers. Tile numbers are Atkinson Hyperlegible Bold in its default proportional figures: each tile holds one number centred, so tabular widths buy nothing, and the face's tabular 1 carries a slab foot that looked clumsy in a 12 mm square. Atkinson Hyperlegible's zero is slashed in every style and has no alternate; that is part of its legibility design and is kept.
- **Type scale.** Nameplate fitted between 40 and 25 pt; lead headline 24 pt; headline 17 pt; pull quote, section and notice headings and tile number 14 pt; body and calendar event 10.5 pt (15 pt baseline to baseline in body, 13 in the calendar, half a line between paragraphs); kicker, byline, caption, month band, calendar detail, contact details, folio and running head 8.5 pt, kickers, folio and contact roles in tracked capitals. Nothing below 8.5 pt. Leading is set from each face's measured cap height (0.668 em and 0.66 em), so the pitches are exact.
- **Grid.** 0.6 in margins. Two columns with a 0.25 in gutter: 89 mm on letter (about 55 characters a line), 86.6 mm on A4 (about 54). Text ragged right, unhyphenated, never justified. Space between articles (18 pt) is larger than space within (6 pt). One column: a 4.75 in measure, centred (about 75 characters).
- **Nameplate.** About 38 mm, spanning the page. A logo sits at its left in a box at most 24 mm tall and 36 mm wide, and the title takes the 143 mm left (137.5 on A4), or the full width with no logo. DM Serif Display sets 0.45 to 0.51 em a character ("The Wren Street Window" is 448 pt at 40 pt), so the title takes the largest size that sets it on one line: 30 characters fit at about 26 pt beside a logo on letter, 25 on A4, and 34 pt without. Below 25 pt it warns. The tagline sits under the name in 10.5 pt grey. Under both, the folio line: the publisher's name at the left and "Vol. 6 · No. 3 · February 2027" at the right, in 8.5 pt tracked capitals, over the 3 pt slate rule. A publisher's name too long to share the line wraps within its half.
- **The calendar band.** Under the nameplate, before the columns, a "Dates" band spans the text width (185 mm; 179.5 on A4), its rows in two sub-columns on the column grid, read down the first and then the second, closed by a hairline. A row is the tile beside three lines: the event (10.5 pt, 40 characters in 64 mm), then weekday, range end and time, then the place (8.5 pt, at most 48 and 41 mm), against 74 mm of text beside the tile (72 on A4). Rows are at least 15 mm and grow when a cross-year range or a long place wraps, the band's head 9 mm, and the tiles carry the month, so there are no month headings. At the cap of ten dates the band is about 5 × 15 + 9 = 84 mm, 39% of the 211 mm column under the nameplate (A4 228 mm); the example's seven take 68 mm. So the lead headline always starts in the upper half of the left column. In `one_column` the band is one sub-column on the measure (its head too), so a zoomed reader sees it whole: 158 mm at ten dates, the lead following on page 1 or 2. The band never breaks.
- **Articles.** The lead headline is 24 pt: 60 characters make three lines on letter and A4 (the maximal fixtures), and an ordinary 17 pt headline two. Headlines and pull quotes are balanced: the plate narrows the block until one more point would add a line, so no headline ends on an orphan word. A photo sets at column width after the byline, its caption under it in 8.5 pt. A headline keeps two lines of text under it; photos and notices stay whole. The pull quote sits after the article's second paragraph, or after its first if it has two; an article of one paragraph drops it with a warning. It is set across the column, DM Serif Display italic 14 pt in slate, between 1 pt slate rules. A blank article body, or a heading typed in it ("# Subhead" prints as a bold 10.5 pt run-in level 3), is handled; lists take the paragraph rhythm.
- **The contact box** ends the flow, in one column's width (the brief's fallback, taken at build: see Settled at build). It opens with a 3 pt slate rule that answers the nameplate's, then "Contact us", the organisation's name in bold, its address and its email, phone and website in 8.5 pt; then each contact on two lines, the role in tracked slate capitals beside the name, and email and phone under them. Contacts sit one across, since a 48-character address is 69 mm at 8.5 pt and two across would give it 42. Each email, phone, website, role and name is kept whole on its line. The box may break between entries (its rule and heading stay with the first), so a long list continues in the next column rather than leaving one empty.
- **Little and a lot.** One article and three dates make one page (`minimal`). A lot flows through columns and pages (`maximal`: six pages). The running head (the name in DM Serif Display, then the month or edition and "2 of 4") prints from page 2, over a hairline.
- **The short last column.** Typst does not balance columns, so the last page of an issue can end with a full left column and a short right one. `short-column.md` (the full Wren Street issue, two pages) ends this way: page 2's right column holds the lost-and-found notice and the contact box, and stops about half way down. Judged honestly: it reads as an ending rather than a mistake, because the contact box's heavy rule closes the issue the way the nameplate's opens it, and the box itself is the thing readers look for on the last page; but the white under it is the weakest part of the design. A plate-level balancer was built and dropped (see Open questions). An editor who wants a balanced last page can move a notice or trim a paragraph.

## Accessibility

Every render aims for PDF/UA-1. Tags run nameplate, dates, the columns as one stream, then the contact box (checked from the structure tree of the example and `short-column`). The pull quote repeats a sentence of its article and is tagged as an ordinary paragraph, so a screen reader reads that sentence twice: `pdf.artifact` would hide it, but the Word export turns an artifact into a text box floating over the next paragraph (see Word), and a doubled sentence costs less than a broken Word file. Photos need alt text (`qm.image` warns); the logo is decorative, since the name beside it says it. Headings: the title is level 1; headlines, notices, "Dates" and "Contact us" are level 2; headings typed in a body are offset to level 3 and 4.

## The blank

A **document**: a newsletter is never filled by hand. With nothing typed, it prints the default date's month and year in the folio line over the nameplate rule, and nothing else: no empty calendar or contact box.

## Paper

`paper`: `us_letter` (default) and `a4`. Two to four pages, duplex. A4's extra height goes to the flow.

## Fonts and scripts

DM Serif Display and Atkinson Hyperlegible (SIL OFL 1.1) are static TTFs on Google Fonts and cover Western European Latin, enough for English, Spanish, French and Portuguese. Both have the true minus, × and en dash. The plate's own words (Vol., No., weekdays, months, "Contact us") are English in this version.

## Example

"The Wren Street Window", the newsletter of the invented Wren Street Elementary PTA, Vol. 6, No. 3, February 2027, on one page: the principal's note as the lead with its pull quote, the science-fair notice with its reply-by tile, seven calendar dates through March including two ranges, and the contact box with `wrenstreetpta.example` addresses and 555-01xx numbers. The example document holds one card of each kind (an engine limit, filed as feedback), so the full issue is the `short-column` fixture: the same note, the book swap with a pull quote, the garden beds with a photo and caption, both notices and the logo, over two pages.

## Fixtures

- `minimal`: a residents' association's first issue: name, date, three dates, one article, one contact.
- `maximal` and `maximal-a4`: every field at or near its cap, ten dates (one a cross-year range), six contacts, five articles with photos and pull quotes and five notices; six pages.
- `a4`: the minimal issue on A4 with an edition name, a tagline, a notice and an address.
- `short-column`: the full Wren Street issue with photo and logo; ends on a short right column (see above).
- `one-column`: the same issue in `one_column`.

## Settled at build

- **The spanning contact box was proved first and refused.** Under `set page(columns: 2)` the parent-scoped bottom float is right in the PDF and tags in source order, but Word gets a 594 pt space-before, a page-anchored rectangle over the text and a squeezed table (and, on a one-page issue, a first-page footer). Inside `columns()` it loses a cell in Word and sits under column one in the PDF. So the fallback was taken before anything depended on it: the box ends the flow in one column. It is breakable between entries rather than whole, so a long list never strands an empty column.
- **`pdf.artifact` works in the PDF and breaks Word**, so the pull quote is not an artifact (see Accessibility).
- **Character widths**, measured: Atkinson Hyperlegible 0.441 em in running text, 0.477 em in an email address, 0.68 em a tracked capital; DM Serif Display 0.441 em ("The Wren Street Window" is 440 pt at 40 pt). The caps hold at the maximal fixtures on both papers: a 40-character event fits its line, a 48-character address fits the column, a 60-character lead headline makes three lines.
- **Word.** The flow is a `columns(2)` call, which exports as a continuous two-column section between one-column sections, and the dates band and contact box come through as tables and bordered paragraphs. The date tile and the notice are grids with cell strokes, so they are Word tables (a stroked `box` came out as a floating shape). The one-column measure is a `pad` with an inset computed from the paper, because a centred block exported a right indent only. No `docx::` warning is raised by the example or the fixtures.
- **Regions.** Each tile, weekday and range end claims its row's `date` or `until`; every printed text field is inked. `check --regions` reaches every filled field of the example except `layout` and `paper`, which print nothing to click.

## What Word loses

Seen through LibreOffice, the Word file reads as the same issue. It loses: the hairline that closes the dates band (it is a border on the section-break paragraph, which LibreOffice does not draw); some of the space between parts; the exact width of balanced headlines and pull quotes (a right indent, so a line may wrap differently); and the PDF's column breaks, since Word flows the columns itself.

## Fields no click reaches

`layout` and `paper` change the page and print nothing.

## Decided by the gallery's owner

1. Languages: English only in 0.1. An optional `language` field later is a PATCH.
2. `one_column` stays a column on office paper, so `paper` means the same everywhere. The nameplate and the band's closing hairline keep the full text width; the dates and the flow sit on a centred 4.75 in measure.

## Open questions

1. Balanced last pages. A plate-level balancer (markers at the ends of the flow, an empty parent-scoped float sized from them on the last page) balanced some issues and failed to converge or stranded the float on a new page for others, so it is not shipped. Revisit if Typst or the helper gains column balancing.

## Sources

- https://www.ptotoday.com/pto-today-articles/create-a-pto-newsletter-theyll-read
- https://blog.groupmail.io/pta-newsletter-ideas/
- https://newsletterfactory.blogspot.com/2011/04/understanding-newsletter-lingo.html
- https://www.w3.org/WAI/WCAG22/Techniques/pdf/PDF3.html
- https://typst.app/docs/changelog/0.14.0/
- https://typst.app/docs/reference/layout/place/
- https://forum.typst.app/t/how-to-balance-columns/1915
- https://github.com/google/fonts/tree/main/ofl/atkinsonhyperlegible
- https://github.com/google/fonts/tree/main/ofl/dmserifdisplay
