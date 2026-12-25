# Resume

## The document's job

A resume gets its writer an interview. An engineer, an analyst or anyone applying for a salaried job fills it in. It has two readers: an applicant tracking system that extracts its text and looks for section names, employers, titles and dates, and then a recruiter who gives it well under a minute. The page serves both: one column of real text in reading order, standard section names, and a hierarchy a skimming eye can follow (who, where, what role, when, then what was achieved).

## Convention

- **Layout** follows the reverse-chronological resume as North American employers expect it: name and contact at the head, then sections of dated entries, one page for most careers.
- **Fields** follow [JSON Resume](https://jsonresume.org/schema) (`schema.json` on the master branch of `jsonresume/resume-schema`, MIT, Copyright 2024 JSON Resume), read on 2026-12-23. Its keys are camelCase and Quillmark's are `snake_case`, so the mapping is mechanical: `startDate` → `start_date`, `endDate` → `end_date`, `studyType` → `study_type`, `countryCode` → `country_code`, `postalCode` → `postal_code`, `releaseDate` → `release_date`; every other key is unchanged. JSON Resume's dates are strings matching `YYYY`, `YYYY-MM` or `YYYY-MM-DD`.
- **Look** is the gallery's own. See Design.

## Fields

All twelve of JSON Resume's sections earn a place, since each collapses when empty and data people already keep should lose nothing on the way in.

| Field | Type | Why |
| --- | --- | --- |
| `work`, `volunteer` | rows | `name`/`organization`, `position`, `location` (work), `start_date`, `end_date`, `highlights`, `summary`, `description` (work), `url`. Successive rows with the same name print under one employer line, which is how JSON Resume data records a promotion. Two different locations part them; a blank one does not, since exported data often gives the place on one row only. The employer line takes the first description, website and place any row of the run gives, and a later row that gives another description or website draws a warning. |
| `education` | rows | `institution`, `study_type`, `area`, dates, `score`, `courses`, `url`. `score` is free text printed as typed ("GPA 3.9/4.0", "summa cum laude"). JSON Resume's own examples are bare numbers (`3.67/4.0`), and a bare number prints with "GPA" before it. |
| `skills`, `interests` | rows | `name`, `level` (skills), `keywords`. A row with keywords is a labelled line; rows without run together. |
| `projects` | rows | `name`, `url`, `roles`, `entity`, dates, `description`, `highlights`, `keywords`. `type` is left out: nothing on the page uses it. |
| `certificates`, `awards`, `publications` | rows | One line each: title, issuer and a single date. |
| `languages` | rows | `language`, `fluency`, on one line. |
| `references` | rows | `name`, `reference`. |
| `section_order` | array of enum | The gallery's addition. See below. |
| `paper` | enum | `us_letter`, `a4`. Last of the ungrouped fields. |
| `basics` | object | `name`, `label`, `email`, `phone`, `url`, `location` (`city`, `region`, `country_code`, `postal_code`, `address`), `profiles`, `summary`. The resume prints city and region only; the street address and postal code are kept so that JSON Resume data loses nothing, and no quill of the kit prints them: a home address does not belong on an application. `image` is left out: a photo is unwelcome on a North American resume and is not text. |

Not in JSON Resume and left out on purpose: section titles as fields (the standard names are what a tracking system matches), a per-row "current" checkbox (a blank end date says it), GPA as a number, and any stored "years of experience".

### Dates are text

`start_date`, `end_date`, `date` and `release_date` are `text` holding JSON Resume's partial ISO form, not `date`. A Quillmark `date` needs a day; a resume dates by month or by year, and a picker that insists on a day asks for something the writer does not know and the page does not print. As text the mapping from JSON Resume is the identity, and the plate reads the value: `2022-03` prints `Mar 2022`, `2022` prints `2022`, a full date drops its day. Anything else ("Summer 2019") prints as typed, so the field is forgiving. A blank end beside a start prints "Present", which is what a missing `endDate` means in JSON Resume; an end alone prints alone (a graduation year). The plate does not guess at today, so a job or degree still to come needs an end; the help text says to type `expected May 2028`. A value shaped like a date with no such month (`2023-13`) and a range that ends before it starts print as typed and draw a warning at the field. A document may write `start_date: 2019` unquoted; the engine reads it as the text `2019`.

### Sections are arrays with an order field, not cards

Both were built and looked at in the editor (`/home/user/scratch/resume/proto/form.png`, `form-full.png`).

- As **arrays**, each section is a list of collapsed rows labelled by employer or school, rows reorder by dragging, and `section_order` is a short list of dropdowns that also drags. A ten-job resume is ten lines of form. JSON Resume data fills it by renaming six keys and dropping `$schema`, which the engine refuses as an unknown `$` key (`image`, `type` and `meta` only draw a warning).
- As **cards**, each entry is a full open panel in document order. Moving a section means moving every card in it, a long career is a very long form, highlights become a Markdown body where JSON Resume has an array, and a model reading the schema has to learn a second shape for the same data.

AUTHORING rule 9 agrees: a job is a repeated record, so it is a row. `section_order` names sections by their field (`work`, not "Experience"); sections it does not name follow in the standard order, so the empty default is a complete answer and a document that names only `[education]` moves one section to the top.

The cost of arrays is in the form: the engine draws ungrouped fields above every group, so `basics` ("About you") comes after the sections, although a writer starts with their name. Grouping the sections under an object would fix the order and break the mapping to JSON Resume, so the order stands (feedback filed).

## What the plate computes

The order of sections; each date and date range; "Present"; the contact line (links for email, phone and addresses, addresses printed without their scheme); the degree line from `study_type` and `area`; which rows continue the employer above; the footer's page count on a document longer than a page; the PDF's title.

## Design

A modern resume: one sans-serif face from one left edge, sections set apart by space and not by rules, and one dark colour. `classic_resume` is the gallery's other resume, a dense serif page with ruled capitals whose sections the writer names; the two are told apart at thumbnail size and by how they are filled in.

- **IBM Plex Sans**, whose open shapes stay clear at 9.5 pt, on screen and in print.
- **One colour, two jobs**: navy on the name and on the section headings. In black and white both still lead by weight and size.
- **A header on the left edge**, shared with `cover_letter`: the name, the headline under it, then the contact line.
- **Type scale**: name 23 pt bold, headline and section headings 11.5 pt, body 9.5 pt, contact line 8.8 pt. The face runs large for its size: 9.5 pt of it reads like 11 pt of a book serif. Margins 0.75 in at both sides.
- **Two edges**: headings, employers and bullets start on the left margin, and dates end on the right one. Nothing hangs outside them.
- **Rhythm**: space grows with rank. Bullets 6.75 pt apart, a second role 11, entries 14, sections 20 above their heading and 9.5 below it. The example's bullets are one line each, which pays for the space.
- **Dates stay on the first line** of every entry, flush right, so the eye runs down one column. Dates and places are grey, so the employer's name, the only bold thing on its line, is found first. They never move for what else was typed. The place, or a project's address, takes the end of the second line; where there is no role to share that line it starts it.
- **Successive roles** at one employer print the employer once, over the first. Each further role is its own first line, the role with its own dates.
- **One-line sections**, such as certifications without summaries, close up into a list.
- **Breaks**: a section heading stays with its first entry, an entry's title and role lines never split and stay with the first bullet or line under them. A role that opens after a page break prints its employer over it again, "(continued)". From two pages on, a footer carries the name and "Page 2 of 3".
- **Long values**: a long name wraps; contact items wrap whole, and one longer than the line breaks after its punctuation. A date or place wider than half the line wraps within that half.

The blank is a **document**: with nothing typed the page is empty, and a label appears only over something printed. A row or bullet added and left blank prints nothing, and a section of such rows prints no heading.

## Applicant tracking systems

What holds everywhere: every word is real text, with ligatures (fi, ff, ffi) and small-cap headings as plain letters; section names are the standard ones; the PDF is tagged, the name as H1 and sections as H2; and the file's own order is the page's order.

What depends on the tool is where the flush-right dates and places land. Checked on the example and on `short_bullets`:

| Extraction | Result |
| --- | --- |
| `pdftotext -raw`, `pypdf` (the file's order) | Every line in place: "Rio Nuevo Clinic 2015 – 2017" |
| `pdftotext -layout` | Every line in place |
| `pdftotext` with no flags | Dates stay with their entry in the example's jobs, whose bullets are long. Under short bullets the right edge reads as a second column: dates and places come after the entry's bullets, and three certification dates or two degree dates come together after the last row |
| `pdfminer` | The same, and worse: on `short_bullets` every date is at the end of the page |

An employer line long enough to wrap beside its dates extracts with the dates between its two lines in the modes that read in place. `pypdf` also puts a space into tightly kerned pairs ("T ypeScript", "A WS"), as it does with any kerned face.

The cause is the geometry, not the order. Stretching the gap with a space or filling it with real ones changes nothing; running the dates in after the title fixes it. Dates stay flush right because that is the convention and what a recruiter scans, and the quill's description claims no more than plain text under standard names.

Two choices were made for extraction. Skills print as run-in lines ("Languages: Rust, Go") and not as an aligned grid, which plain extraction read column by column. The contact separators sit on the baseline, because a raised glyph split the contact line into one fragment per item.

## Fonts and scripts

IBM Plex Sans (OFL, reserved name Plex) in regular, italic, bold and bold italic, unmodified, carried in the kit. It covers Latin, Greek and Cyrillic; another script draws the engine's missing-glyph warning.

## What Word cannot hold

`quillmark render -f docx` raises no warning. In LibreOffice the example is the same page, on one sheet. Headings, the bullets, links and the footer's page field are Word's own. Two things follow the PDF's page breaks and not Word's: a "(continued)" line stays where the PDF needed it, and an entry that opens a page in the PDF has no space above it if Word sets it lower down.

## Fields no click reaches

In the example: `paper` (it sets the page); `basics.location.country_code`, `postal_code` and `address` (the resume prints city and region; the others are kept for data that holds them); and each profile's `network` and `username`, which print only where the profile has no address. `section_order` is reached through the section headings it places.

## Fixtures

`minimal` is a first resume of two sections; `maximal` is four pages with every field, long names, a run of five roles that crosses a page and a different voice in each job; `a4` is the A4 page with sections reordered; `short_bullets` is a nurse's resume, the case that detaches dates in extraction, with blank rows and bullets, a phone extension, an address with a port, a bare grade and an expected degree.

## Check notes

`npm run check -- resume` prints the regions note above and nothing else.
