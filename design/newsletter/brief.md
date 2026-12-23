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
| `calendar` | rows of `date`, `until`, `time` (max 20), `event` (max 40), `place` (max 32); max 10 | `date` is a `date`. `until` (date, blank for one day) makes a range: spring break, book fair week. `time` is text ("6:30–8 pm", "All day"), since "after school" is no `datetime`. Ten dates is a busy five weeks. |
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

The idea is the **notice board**: a confident serif nameplate over a heavy rule, and one recurring device, the **date tile**, a 12 mm square with the day's number over a band holding its three-letter month ("MAR"), used down the calendar and beside any notice with a `reply_by`, so a date is whole wherever it stands. One accent, slate blue (#2B4C6F, 8.9:1 on white), on the nameplate rule, the kickers, the pull quote's rules and the tiles' month band; it prints dark grey on a black-and-white laser and carries nothing alone.

- **Typefaces.** DM Serif Display for the nameplate, headlines and pull quotes (italic); Atkinson Hyperlegible for body, labels and the calendar, chosen for low-vision and early readers. Tile numbers are Atkinson Hyperlegible Bold with `tnum`, since DM Serif Display has no tabular figures.
- **Type scale.** Nameplate fitted between 40 and 25 pt; lead headline 24 pt; headline 17 pt; pull quote and tile number 14 pt; body and calendar event 10.5 pt (15 pt leading in body, 13 in the calendar); kicker, byline, caption, month band, calendar detail and folio 8.5 pt, kickers in tracked capitals. Nothing below 8.5 pt.
- **Grid.** 0.6 in margins. Two columns with a 0.25 in gutter: 89 mm on letter (about 55 characters a line), 86.6 mm on A4 (about 54). Text ragged right, unhyphenated, never justified. Space between articles (18 pt) is larger than space within (6 pt). One column: a 4.75 in measure, centred (about 75 characters).
- **Nameplate.** About 38 mm, spanning the page. A logo sits at its left in a box at most 24 mm tall and 36 mm wide, and the title takes the 143 mm left (137.5 on A4), or the full width with no logo. DM Serif Display sets 0.45 to 0.51 em a character ("The Wren Street Window" is 448 pt at 40 pt), so the title takes the largest size that sets it on one line: 30 characters fit at about 26 pt beside a logo on letter, 25 on A4, and 34 pt without. Below 25 pt it warns.
- **The calendar band.** Under the nameplate, before the columns, a "Dates" band spans the text width (185 mm; 179.5 on A4), its rows in two sub-columns on the column grid, read down the first and then the second. A row is the tile beside three lines: the event (10.5 pt, 40 characters in 64 mm), then weekday, range end and time, then the place (8.5 pt, at most 48 and 41 mm), against 74 mm of text beside the tile (72 on A4). Rows are 15 mm, the band's head 8 mm, and the tiles carry the month, so there are no month headings. At the cap of ten dates the band is 5 × 15 + 8 = 83 mm, 39% of the 211 mm column under the nameplate (A4 228 mm); the example's seven take 68 mm. So the lead headline always starts in the upper half of the left column. In `one_column` the band is one sub-column on the measure, so a zoomed reader sees it whole: 158 mm at ten dates, the lead following on page 1 or 2. The band never breaks.
- **Articles.** The lead headline is 24 pt: 60 characters make at most three lines, and an ordinary 17 pt headline two. A photo sets at column width after the byline, its caption under it in 8.5 pt. A headline keeps two lines of text under it; photos and notices stay whole. The pull quote sits after the article's second paragraph, or after its first if it has two; an article of one paragraph drops it with a warning. It is set across the column, DM Serif Display italic 14 pt, between 1 pt slate rules.
- **The contact box** ends the issue: a bottom float spanning both columns of the last page (`place(bottom, float: true, scope: "parent")`), so the columns above it take their height from the room it leaves. Organisation details head it; contacts sit two across on the column grid, three rows at most, so the box is at most about 75 mm. If the last page has no room, it takes a page of its own.
- **Little and a lot.** One article and three dates make one page: the band, the article in the left column, the contact box at the foot. Typst does not balance columns, so a short right column above the box is accepted as the issue's end. A lot flows through columns and pages.

## Accessibility

Every render aims for PDF/UA-1. Tags run nameplate, dates, the columns as one stream, then the contact box. The pull quote repeats the article, so it is an artifact. Photos need alt text (`qm.image` warns). Headings: the title is level 1; headlines, notices, "Dates" and "Contact us" are level 2.

## The blank

A **document**: a newsletter is never filled by hand. With nothing typed, it prints the default date's month and year in the folio line over the nameplate rule, and nothing else: no empty calendar or contact box.

## Paper

`paper`: `us_letter` (default) and `a4`. Two to four pages, duplex. A4's extra height goes to the flow.

## Fonts and scripts

DM Serif Display and Atkinson Hyperlegible (SIL OFL 1.1) are static TTFs on Google Fonts and cover Western European Latin, enough for English, Spanish, French and Portuguese. Both have the true minus, × and en dash. The plate's own words (Vol., No., weekdays, months, "Contact us") are English in this version.

## Example

"The Wren Street Window", the newsletter of the invented Wren Street Elementary PTA, Vol. 6, No. 3, February 2027: a principal's note leading, a piece on the spring book swap with a pull quote, a garden-beds update, two notices (science fair volunteers; lost and found), seven calendar dates through March including spring break as a range, and a contact box with `wrenstreetpta.example` addresses and 555-01xx numbers. A fixture carries a photo.

## To settle at build

- The contact box as a parent-scoped float under Quillmark's tagging and in Word. Fallback: it ends the flow in one column's width, unbreakable.
- That `pdf.artifact` works for the pull quote.
- The character widths behind the caps (0.43 em for Atkinson Hyperlegible, 0.44 em for DM Serif Display), at the maximal fixture on both papers.
- Word: two-column flow becomes section columns; the date tile may raise `docx::rasterized`; the band and the contact box need section breaks.
- Regions: computed weekdays and the sorted calendar claim their `calendar` rows; `layout` and `paper` print nothing to click.

## Open questions for the gallery's owner

1. Languages: many school newsletters go home in two languages. Offer a `language` enum that sets `text(lang:)` and translates the plate's own words (Typst prints weekday and month names only in English, so the plate carries them), or keep this version English?
2. Should `one_column` become a true screen page (a narrow page of auto height for phones) rather than a column on office paper? That breaks the `paper` rule for that layout.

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
