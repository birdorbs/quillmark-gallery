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

Ordered by what changes each issue: the issue's facts and dates first, the standing name and contacts after. `volume` and `number` sit side by side, in the folio line's order.

| Field | Type | Why |
| --- | --- | --- |
| `volume` | text, max 8 | Printed "Vol. 6". Text, since some write Roman numerals. |
| `number` | text, max 8 | The issue's own number (shared vocabulary). Printed "No. 3". |
| `issued` | date, default `today` | The folio line prints its month and year unless `edition` is given. |
| `edition` | text, max 32 | "Spring 2027", "Back to school", printed in place of the month and year. |
| `calendar` | rows of `event` (max 40), `date`, `until`, `time` (max 20), `place` (max 32); max 10 | `event` comes first because it names the row in the editor. `date` is a `date`. `until` (date, blank for one day) makes a range: spring break, book fair week. `time` is text ("6:30–8 pm", "All day"), since "after school" is no `datetime`. Ten dates is a busy five weeks. |
| `title` | text, max 30 | The newsletter's short name. The level 1 heading and the PDF title. |
| `tagline` | text, max 80 | A line under the name. |
| `contacts` | rows of `role` (max 24), `name` (max 40), `email` (max 48), `phone` (max 20); max 6 | "Principal", "PTA chair". The description says "include the editor", so no editor field repeats the name. |
| `layout` | enum `two_column`, `one_column`; default `two_column` | Two columns for print; one for reading zoomed in. |
| `paper` | enum `us_letter`, `a4` | Last among the ungrouped fields; it cannot follow `from` (`quill::field_after_object`). |
| `from` | object: `name`, `logo`, `address`, `email`, `phone`, `website` | The organisation (shared party shape). Its name prints in the folio line, its logo in the nameplate, the rest in the contact box. |

Card kind `article` (title "Articles"): the card's title is the headline (max 60; the description says "keep it under ten words"), `section` (max 32: the kicker), `byline` (max 64), `photo` (image; the description asks for alt text and a JPEG under about 2 MB, to keep the PDF emailable), `caption` (max 160), `pull_quote` (max 160, a sentence from the article). Body: the article.

Card kind `notice` (title "Notices"): the card's title is its heading (max 48), `action` (max 100: "Sign up with Ms. Okafor in the office"), `reply_by` (date, printed beside the notice). Body: a few sentences. Boxed, so short items do not compete with articles.

Cards keep the writer's order. `main` declares no body; its description says every word goes in an article or a notice.

Left out: a mailing panel for self-mailers (most go home in book bags or by email); a table of contents (two to four pages need none); jump lines (articles flow); a second language (see Open questions).

## What the plate computes

The folio line from `volume`, `number` and `issued` or `edition`. The calendar sorted by first day, with each day's month, weekday and a range's last day ("to Friday, Mar 26" on letter, "to Friday 26 Mar" on A4, which writes the day first); past dates are kept, and an `until` before its `date` warns and prints the single day. The nameplate's size. The lead: the first `article` card. Each photo's and pull quote's place, from the room left in the column and the paragraph the quote comes from. The column height of a one-page issue. The running head and page numbers ("2 of 4").

## Design

**Looked at.** The text of a school PTA's February newsletter (alpine.alpineschools.org): a name and month, a dated list of events with times and places, the principal's message, the president's, a boxed notice for the book fair, a short closing list. The order of this page, dates before articles and the principal near the top, is that one.

A school newsletter is a small newspaper made on an office printer: a nameplate, the dates families need, then articles in two columns. The page is set as one, in black, with one slate blue (#2B4C6F, 8.9:1 on white) for the rule under the nameplate, its answer over the contact box and the heads and rules of a table; it prints dark grey on a black-and-white laser and carries nothing alone.

- **Typefaces.** Two cuts of one design: DM Serif Display, the display cut, for the nameplate alone, which never prints below 28 pt; DM Serif Text, its text cut, for everything else in the serif (headlines, the section headings "Dates" and "Contact us", notice headings, pull quotes in italic and the running head). Atkinson Hyperlegible for body, labels and the calendar, chosen for low-vision and early readers. Its zero is slashed in every style and has no alternate; that is part of its legibility design and is kept.
- **Type scale.** Nameplate fitted between 36 and 28 pt, then wrapped; lead headline 22 or 20 pt, the largest that keeps it to three lines; headline 15 pt; pull quote, section and notice headings 13 pt; body 10.5 pt, calendar event and day the same in bold (15 pt baseline to baseline in body, 13 in the calendar, half a line between paragraphs); section label, byline, caption, calendar detail, contact details, folio and running head 9 pt. Section labels and contact roles are bold grey in sentence case. Nothing is under 9 pt and nothing is set in capitals or letterspaced. Leading is set from each face's measured cap height, so the pitches are exact.
- **Grid.** 0.6 in margins. Two columns with a 0.25 in gutter: 89 mm on letter (about 55 characters a line), 86.6 mm on A4 (about 54). Text ragged right, unhyphenated, never justified. A time's "am" or "pm" stays on the line with its number. Space between articles (18 pt) is larger than space within (6 pt). One column: a 4.75 in measure, centred (about 75 characters).
- **Nameplate.** It spans the page. A logo sits at its left in a box at most 24 mm tall and 36 mm wide, and the title takes what is left, or the full width with no logo. The title takes the largest size, up to 36 pt, that sets it on one line, down to 28 pt; a longer name wraps onto two balanced lines at 28 pt and the 1.05 pitch, so it always stands above the 22 pt lead headline. It warns only when two lines are not enough. The tagline sits under the name in 10.5 pt grey, 0.3 of the name's size plus 5 pt under its baseline, clear of DM Serif Display's long descenders. With no tagline the folio line keeps the same clearance; `minimal` (no tagline) and `a4` (a tagline), both "Larkfield Lane Grapevine", guard the two cases in the reference renders. Under both, the folio line: the publisher's name at the left and "Vol. 6 · No. 3 · February 2027" at the right, over the 1.5 pt slate rule. A publisher's name too long to share the line wraps within its half.
- **The calendar.** Under the nameplate, before the columns, "Dates" spans the text width, its rows in two sub-columns on the column grid, read down the first and then the second, closed by a hairline. It is set as a printed school calendar lists its days: the day in bold in a 14 mm column ("Feb 11", or "11 Feb" on A4), the event in bold beside it, then the weekday, a range's end and the time, then the place. When a row's weekday, range and time do not fit one line, they take a line each, without the dot. At the cap of ten dates the lead headline still starts in the upper half of the left column. In `one_column` the calendar is one sub-column on the measure, so a zoomed reader sees it whole. It never breaks.
- **Articles.** The lead headline is 22 pt, second only to the nameplate, stepping down to 20 only where it would take a fourth line. Headlines, pull quotes and a notice's action are balanced: the plate narrows the block until one more point would add a line, so none ends on an orphan word. A headline holding a word wider than the column (rare in English) is hyphenated, and only then. With a byline, the byline sits 0.22 of the headline's size plus 6 pt under it; without one, the text starts half the headline's size plus 6 pt under it, so the step from headline to text is always clearly larger than a line of text. A headline keeps two lines of text under it; photos and notices stay whole.
- **Photos.** A photo sets at column width, at most as tall as the column is wide: a taller one (a portrait, a phone screenshot) prints that tall and narrower, at the left, with a warning. On the first page the columns stand under the dates, as short as 127 mm under ten of them, and a square photo at the column's width (89 mm) with its headline, caption and two lines does not fit there; moving the headline with it would leave page 1 empty below the dates. So an article starting on page 1 whose photo does not fit under its headline prints the photo smaller, narrower and at the left, just tall enough to fit, down to half the column's width, with a warning (`full-calendar`: ten dates and a square lead photo). Its caption sits under it in 9 pt at the 11 pt pitch, a full paragraph space above the text. The photo goes under the byline when headline, photo and two lines of text fit in what is left of the column; otherwise after the first paragraph that leaves room for it, so a column is never left half empty before a photo article (not after the article's last paragraph when another article follows, where it would seem to belong to that one; a following notice or the contact box is boxed or ruled and reads as its own item). Where no paragraph leaves room, it goes under the byline and the article starts the next column.
- **The pull quote** is set across the column, DM Serif Text italic 13 pt, between hairlines. Its place counts only paragraphs of text, never a subhead or a list: after the second paragraph, or after the first if there are two; an article of fewer than two drops it with a warning. The plate finds the paragraph that holds the quote's words and never sets the quote beside it, taking the nearest place a paragraph away instead (so a reader never meets the sentence twice in a row); with only two paragraphs that cannot be helped. If the column has no room for the quote at that place, it moves to the next such place, so it is not pushed to the next column leaving a hole. The description asks for a sentence from the first paragraph or a later one.
- **Subheads.** "#", "##" or "###" typed in a body all print: the shallowest as a bold 10.5 pt subhead (level 3), deeper ones as bold italic (level 4 and down, ranked by depth so no level is skipped), each 14 pt above and kept with its text, and none more than a level below the heading before it (a "####" before any "##" prints as the shallowest). A blank article body is handled; lists take the paragraph rhythm. A short paragraph that ends in a colon stays with the list after it. A table prints with its header in bold slate over a slate rule and hairlines between rows, and a quotation beside a slate rule. A list, a table or a quotation up to a quarter of the page tall never breaks across columns.
- **Notices.** A boxed grid: the heading (13 pt) half its size plus 6 pt above the text, the same step as a headline's; with a `reply_by`, "Reply by" over the day ("Feb 8") stands at the right of the heading, and the text runs the box's full inner width (80 mm on letter) under both. Without a heading, or with a heading word too wide to stand beside the day, the day moves under the text, after its label. Any email or web address typed in a body or an action is kept whole, so it never breaks at a hyphen or a slash, measured against the text it actually stands in: the notice's inner width, an article's column, the contact box's column, a calendar row's text. One too wide for that in bold prints in regular weight (a 48-character address, the `contacts` cap, does in a notice); one too wide even so may break at a hyphen of its own, and one with none runs past the edge and warns, at the notice's field or at the article's body. No character is ever inserted (the owner's typed-values lesson).
- **The contact box** ends the flow, in one column's width (the brief's fallback, taken at build: see Settled at build). It opens with a 1.5 pt slate rule that answers the nameplate's, then "Contact us", the organisation's name in bold, its address and its email, phone and website in 9 pt; then each contact on two lines, the role in bold grey beside the name, and email and phone under them. Contacts sit one across, since a 48-character address is about 73 mm at 9 pt and two across would give it 42. The parts fill each line in turn, joined by dots, and break between parts, with no dot left at a line's end (the example's email and phone share a line, its website takes the next). The box never breaks, since with six contacts it is about 4.4 in, less than half a column. On a later page, when it would end a left column and leave the right one empty, and the left column already holds at least half its height, it moves to the top of the right column.
- **Little and a lot.** One article and three dates make one page (`minimal`). A one-page issue is balanced: its columns take the least height that holds all of it, so `minimal`, `a4` and the example fill both columns to about the same depth instead of leaving the right one empty. A lot flows through columns and pages (`maximal`: six pages). The running head (the name in DM Serif Text, then the month or edition and "2 of 4") prints from page 2, over a hairline.
- **The short last column.** One-page issues are balanced (above); the last page of a longer issue is not, so it can end with a full left column and a short right one. Judged honestly, fixture by fixture. `short-column` (the full Wren Street issue, two pages) ends with page 2's right column holding the lost-and-found notice and the contact box, stopping about half way down: it reads as an ending rather than a mistake, because the contact box's heavy rule closes the issue the way the nameplate's opens it, and the box is what readers look for on the last page; but the white under it is the weakest part of the design. `maximal-a4` ends with a full column of text on the left and the last notice with the whole contact box on the right, which is even. `one-column` ends with the photo, the last notice and the whole box on page 3. `maximal` is the worst: its last page holds only the contact box, in the left column, because the box does not fit under page 5's last notice; it is a whole box with its heading, a deliberate back page, not a stranded tail, but the right column beside it is empty. Whenever the box goes alone onto a page of its own like this, the plate warns at `contacts`, so the editor can trim. Cards keep the writer's order, so the plate does not move a notice after the box. Long notices, which never break, and photo articles whose headline moves with its photo leave space at the foot of a column; the `notice` description asks for a few sentences. Letting a long notice break would not shrink these holes, since every notice in them is short. An editor who wants a balanced last page can move a notice or trim a paragraph.

## Accessibility

Every render aims for PDF/UA-1. Tags run nameplate, dates, the columns as one stream, then the contact box (checked from the structure tree of the example and `short-column`). The pull quote repeats a sentence of its article and is tagged as an ordinary paragraph, so a screen reader reads that sentence twice: `pdf.artifact` would hide it, but the Word export turns an artifact into a text box floating over the next paragraph (see Word), and a doubled sentence costs less than a broken Word file. Photos need alt text (`qm.image` warns); the logo is decorative, since the name beside it says it. Headings: the title is level 1; headlines, notices, "Dates" and "Contact us" are level 2; headings typed in a body become level 3 and down, ranked by their depth, so a lone "###" is level 3 and PDF/UA sees no skipped level.

## The blank

A **document**: a newsletter is never filled by hand. With nothing typed, it prints the default date's month and year in the folio line over the nameplate rule, and nothing else: no empty calendar or contact box.

## Paper

`paper`: `us_letter` (default) and `a4`. Two to four pages, duplex. A4's extra height goes to the flow.

## Fonts and scripts

DM Serif Display, DM Serif Text and Atkinson Hyperlegible (SIL OFL 1.1) are static TTFs on Google Fonts and cover the Latin of English, Spanish, French, Portuguese, German and the Nordic languages, and Polish (Łukasz Wójcik prints). Welsh does not print whole: ŵ and ŷ (Ŵyn, Llŷn) come apart in every face, a W or y with a circumflex floating beside it. All three have the true minus, × and en dash. The plate's own words (Vol., No., weekdays, months, "Contact us") are English in this version, which is the owner's decision.

Other scripts, tested with a name in each (in the title, a headline, a byline and the contacts): Greek prints, but in the engine's fallback face (Noto Sans Math), a plain sans in regular weight even where the page asks for the serif or bold; Cyrillic and Japanese print as empty boxes; Vietnamese prints except ơ, ư and ị, which are empty boxes. The engine warns in each case. The document's description says so. Carrying no fallback face for names is the builder's choice for 0.1, not the owner's: Noto Sans (Greek, Cyrillic, Vietnamese) and Noto Sans JP would print those names, but in a sans beside the serif, and add several megabytes to every quill download. A Portland PTA will meet Vietnamese and Cyrillic names, so a later version should add one; it is a PATCH.

## Example

"The Wren Street Window", the newsletter of the invented Birdorbs Elementary School PTA, Vol. 6, No. 3, February 2027, on one page: the principal's note as the lead with its pull quote (a sentence from its first paragraph, set after the second), the science-fair notice with its reply-by day, seven calendar dates through March including two ranges, and the contact box with `pta.birdorbs.example` addresses and 555-01xx numbers. The example document holds one card of each kind (an engine limit, filed as feedback), so the gallery shows `showcase.md` instead: the same newsletter's full issue over two pages, led by the garden's opening with its picture and a pull quote, then the judges' notice, the principal's note, the book swap, the crossing guard and the lost and found. The garden picture and the PTA's mark, a wren on the sill of an arched window, are drawn for the gallery as flat block prints in the page's slate with ochre, green and rust, so they are plainly pictures and pretend to be no photograph.

## Fixtures

- `minimal`: a residents' association's first issue: name (with descenders, and no tagline), date, three dates, one article, one contact.
- `maximal` and `maximal-a4`: every field at or near its cap, ten dates (one a cross-year range), six contacts, five articles with pull quotes, two of them with photos, and five notices; six pages on Letter and five on A4.
- `a4`: the minimal issue on A4 with an edition name, a tagline, a notice and an address. Its treasurer's number, 01632 960 118, is from Ofcom's range reserved for drama, the British counterpart of 555-01xx: a 555 number would read as American on a Larkfield Lane newsletter, and both ranges are guaranteed never to ring anyone.
- `short-column`: the full Wren Street issue with photo and logo; ends on a short right column (see above).
- `one-column`: the same issue in `one_column`, a sentence shorter (three pages).
- `rowing-club`: a club's one page on A4, a notice, then an article with a photo, a pull quote and a list, with a range of dates and a contact who has only a phone number.
- `one-story`: one short article under a square photo that is taller than half of everything on the page, with a table, a quotation and a footnote: the balanced columns are as tall as the photo needs.
- `full-calendar`: the Wren Street issue with all ten dates, a square photo on the lead article and a 40-character address in the dated notice's action: the lead photo prints smaller to keep page 1's columns full, on two pages.

## Settled at build

- **The spanning contact box was proved first and refused.** Under `set page(columns: 2)` the parent-scoped bottom float is right in the PDF and tags in source order, but Word gets a 594 pt space-before, a page-anchored rectangle over the text and a squeezed table (and, on a one-page issue, a first-page footer). Inside `columns()` it loses a cell in Word and sits under column one in the PDF. So the fallback was taken before anything depended on it: the box ends the flow in one column. When and how it breaks is under Design.
- **`pdf.artifact` works in the PDF and breaks Word**, so the pull quote is not an artifact (see Accessibility).
- **Character widths**, measured: Atkinson Hyperlegible 0.441 em in running text, 0.477 em in an email address; DM Serif Display about 0.5 em a character with spaces in the nameplate; DM Serif Text, which is no wider at these sizes, 0.46 em in headlines ("A month of saying yes", 21 characters, is 231 pt at 24 pt, against 232 in the display cut). The caps hold at the maximal fixtures on both papers: a 40-character event fits its line on letter and takes two at most on A4, a 48-character address fits the column, a 60-character lead headline makes three lines.
- **Placing by arithmetic.** The plate measures each piece of the flow (a headline with its byline, a photo, each paragraph, a quote, a notice, the contact box) and fills the columns on paper before it sets anything, with Typst's own rules: a paragraph leaves two lines at a column's foot and takes two to the next, and a piece that stays with the next moves with it. Each photo's and pull quote's place, the photo's size, the balanced height of a one-page issue and the move or the warning of the contact box all follow from that count. Nothing reads a position from the last layout, so there is no loop that could fail to settle. Reading the positions of marks from the previous layout is refused: the balanced height and the photo's place then depend on each other, and ordinary one-page issues oscillate. The count matches the page: over 120 varied issues the contact box lands where the count puts it in every one, and all settle. A list or table longer than a quarter of the page breaks between columns, and the count is then a line or three out, with nothing overlapping. It does not see footnotes: an issue with many can put a line or the contact box on the next page unannounced.
- **Word.** The flow is a `columns(2)` call, which exports as a continuous two-column section between one-column sections, and the dates band and contact box come through as tables and bordered paragraphs. The notice is a grid with cell strokes, so it is a Word table (a stroked `box` came out as a floating shape). The one-column measure is a `pad` with an inset computed from the paper, because a centred block exported a right indent only. No `docx::` warning is raised by the example or the fixtures.
- **Regions.** Each day, weekday and range end claims its row's `date` or `until`; every printed text field is inked. `check --regions` reaches every filled field of the example except `layout` and `paper`, which print nothing to click.

## What Word loses

Seen through LibreOffice, the Word file reads as the same issue. The notice and the contact box keep their space between them and the contact entries keep theirs, except where a notice with a reply-by day opens a column, as in the example and `a4`: the spaces after it then close up in Word. The pull quote's rules span the column (they are lines of their own, not borders of the balanced block). It loses: the space between the calendar's rows; the hairline that closes the dates band (it is a border on the section-break paragraph, which LibreOffice does not draw); the exact width of balanced headlines and pull quotes (a right indent, so a line may wrap differently); the one-page issue's balanced column height; and the PDF's column breaks, since Word flows the columns itself, so a photo or pull quote moved for room in the PDF keeps that place in Word, where it may not be needed.

## Fields no click reaches

`layout` and `paper` change the page and print nothing.

## Decided by the gallery's owner

1. Languages: English only in 0.1. An optional `language` field later is a PATCH.
2. `one_column` stays a column on office paper, so `paper` means the same everywhere. The nameplate and the band's closing hairline keep the full text width; the dates and the flow sit on a centred 4.75 in measure.

## Open questions

1. Balanced last pages of issues longer than one page. One-page issues are balanced by giving the columns a height; a longer issue cannot be, since its last page is only part of the flow. A plate-level balancer for it (markers at the ends of the flow, an empty parent-scoped float sized from them on the last page) balanced some issues and failed to converge or stranded the float on a new page for others, so it is not shipped; the contact box moving to an empty right column covers the commonest case. Revisit if Typst or the helper gains column balancing.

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
- https://github.com/google/fonts/tree/main/ofl/dmseriftext
