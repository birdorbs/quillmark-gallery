# Resume

## The document's job

A resume gets its writer an interview. An engineer, an analyst or anyone applying for a salaried job fills it in. It has two readers: an applicant tracking system that extracts its text and looks for section names, employers, titles and dates, and then a recruiter who gives it well under a minute. The page serves both: one column of real text in reading order, standard section names, and a hierarchy a skimming eye can follow (who, where, what role, when, then what was achieved).

## Convention

- **Layout** follows the reverse-chronological resume as North American employers expect it: name and contact at the head, then sections of dated entries, one page for most careers.
- **Fields** follow [JSON Resume](https://jsonresume.org/schema) (`schema.json` on the master branch of `jsonresume/resume-schema`, MIT, Copyright 2024 JSON Resume), read on 2026-12-23. Its keys are camelCase and Quillmark's are `snake_case`, so the mapping is mechanical: `startDate` → `start_date`, `endDate` → `end_date`, `studyType` → `study_type`, `countryCode` → `country_code`, `postalCode` → `postal_code`, `releaseDate` → `release_date`; every other key is unchanged. JSON Resume's dates are strings matching `YYYY`, `YYYY-MM` or `YYYY-MM-DD`.
- **Look** derives from `ttq-classic-resume` 0.1.0 (MIT), the project owner's Typst Universe template. See Design.

## Fields

All twelve of JSON Resume's sections earn a place, since each collapses when empty and data people already keep should lose nothing on the way in.

| Field | Type | Why |
| --- | --- | --- |
| `work`, `volunteer` | rows | `name`/`organization`, `position`, `location` (work), `start_date`, `end_date`, `highlights`, `summary`, `description` (work), `url`. Successive rows with the same name and location print under one employer line, which is how JSON Resume data records a promotion. |
| `education` | rows | `institution`, `study_type`, `area`, dates, `score`, `courses`, `url`. `score` is free text printed as typed ("GPA 3.9/4.0", "summa cum laude"), as in JSON Resume. |
| `skills`, `interests` | rows | `name`, `level` (skills), `keywords`. A row with keywords is a labelled line; rows without run together. |
| `projects` | rows | `name`, `url`, `roles`, `entity`, dates, `description`, `highlights`, `keywords`. `type` is left out: nothing on the page uses it. |
| `certificates`, `awards`, `publications` | rows | One line each: title, issuer and a single date. |
| `languages` | rows | `language`, `fluency`, on one line. |
| `references` | rows | `name`, `reference`. |
| `section_order` | array of enum | The gallery's addition. See below. |
| `paper` | enum | `us_letter`, `a4`. Last of the ungrouped fields. |
| `basics` | object | `name`, `label`, `email`, `phone`, `url`, `location` (`city`, `region`, `country_code`, `postal_code`, `address`), `profiles`, `summary`. The resume prints city and region only; the street address and postal code are kept because `cover_letter` shares this object and prints them. `image` is left out: a photo is unwelcome on a North American resume and is not text. |

Not in JSON Resume and left out on purpose: section titles as fields (the standard names are what a tracking system matches), a per-row "current" checkbox (a blank end date says it), GPA as a number, and any stored "years of experience".

### Dates are text

`start_date`, `end_date`, `date` and `release_date` are `text` holding JSON Resume's partial ISO form, not `date`. A Quillmark `date` needs a day; a resume dates by month or by year, and a picker that insists on a day asks for something the writer does not know and the page does not print. As text the mapping from JSON Resume is the identity, and the plate reads the value: `2022-03` prints `Mar 2022`, `2022` prints `2022`, a full date drops its day. Anything else ("Summer 2019") prints as typed, so the field is forgiving. A blank end beside a start prints "Present", which is what a missing `endDate` means in JSON Resume; an end alone prints alone (a graduation year). Nothing is computed across fields. A document may write `start_date: 2019` unquoted; the engine reads it as the text `2019`.

### Sections are arrays with an order field, not cards

Both were built and looked at in the editor (`/home/user/scratch/resume/proto/form.png`, `form-full.png`).

- As **arrays**, each section is a list of collapsed rows labelled by employer or school, rows reorder by dragging, and `section_order` is a short list of dropdowns that also drags. A ten-job resume is ten lines of form. JSON Resume data fills it by renaming six keys.
- As **cards**, each entry is a full open panel in document order. Moving a section means moving every card in it, a long career is a very long form, highlights become a Markdown body where JSON Resume has an array, and a model reading the schema has to learn a second shape for the same data.

AUTHORING rule 9 agrees: a job is a repeated record, so it is a row. `section_order` names sections by their field (`work`, not "Experience"); sections it does not name follow in the standard order, so the empty default is a complete answer and a document that names only `[education]` moves one section to the top.

The cost of arrays is in the form: the engine draws ungrouped fields above every group, so `basics` ("About you") comes after the sections, although a writer starts with their name. Grouping the sections under an object would fix the order and break the mapping to JSON Resume, so the order stands (feedback filed).

## What the plate computes

The order of sections; each date and date range; "Present"; the contact line (links for email, phone and addresses, addresses printed without their scheme); the degree line from `study_type` and `area`; which rows continue the employer above; the footer's page count on a document longer than a page; the PDF's title.

## Design

Kept from `ttq-classic-resume`: EB Garamond; the name large at the left over one contact line with diamond separators; section headings over a full-width rule; a bold title over an italic role with place and dates flush right; a dense page. Its code is not carried: the package takes Typst content rather than data, names a `Courier New` it does not ship, and sets 12 pt in 0.5 in margins, so the layout is written afresh in the resume kit.

Refined:

- **One idea**: a Garamond page in black with a single brick accent, used only for the section headings and the contact diamonds.
- **Type scale**: name 26 pt regular, headline 12.5 pt italic grey beside it, section headings 12 pt letterspaced small capitals, body 11 pt, contact line 9.5 pt. Margins 0.65 in.
- **Rhythm**: space grows with rank. Lines 5.5 pt apart, bullets 6.4, a second role 8, entries 10, sections 13 above and 7 below their hairline.
- **Lining figures.** EB Garamond's old-style 1 reads as a small capital I, and a resume is full of numbers ("X12", "14 minutes").
- **Successive roles** at one employer print the employer once, each role with its own dates.
- **Dates sit on the role line** where the entry has a place or several roles, and beside the title otherwise, so the right edge of the first line is never empty.
- **Breaks**: a section heading stays with its first entry, an entry's title and role lines never split and stay with the first bullet or line under them. From two pages on, a footer carries the name and "Page 2 of 3".
- **Long values**: a headline too long to sit beside the name drops under it; contact items wrap whole.

The blank is a **document**: with nothing typed the page is empty, and a label appears only over rows.

## Applicant tracking systems

Checked with `pdftotext -layout` and plain `pdftotext` on the example and the maximal fixture: every line extracts in reading order, with ligatures (fi, ff, ffi) and the small-cap headings as plain letters. Two choices were made for it. Skills print as run-in lines ("Languages: Rust, Go") and not as an aligned grid, which plain extraction read column by column. The contact diamonds sit on the baseline at a small size and are not raised, because a raised glyph split the contact line into one fragment per item and moved the headline into the middle of it. The PDF is tagged, with the name as H1 and sections as H2. One case is left: an employer line long enough to wrap beside its place extracts with the place between its two lines.

## Fonts and scripts

EB Garamond (OFL, no reserved name) in four static styles, carried in the kit. It covers Latin, Greek and Cyrillic; another script draws the engine's missing-glyph warning. Bold in a highlight prints in the semibold.

## What Word cannot hold

`quillmark render -f docx` raises no warning. In LibreOffice the example is the same page, on one sheet. Small-cap headings, the hairlines, the hanging bullets, links and the footer's page field are Word's own. Lines run a fraction taller than in the PDF, so a resume that fills its PDF page to the last line can spill in Word; the example leaves room.

## Fields no click reaches

In the example: `paper` (it sets the page); `basics.location.country_code`, `postal_code` and `address` (the resume prints city and region; the others are for the letter and for data that already holds them); and each profile's `network` and `username`, which print only where the profile has no address. `section_order` is reached through the section headings it places.

## Check notes

`npm run check -- resume` prints the regions note above and nothing else.
