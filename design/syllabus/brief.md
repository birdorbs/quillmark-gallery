# Syllabus

## The document's job

A syllabus tells students what a course is, what it asks of them and how they will be graded. An instructor fills it in before the term, for a college, school, community or club course. Students come back to it for what is due when, how to reach the instructor and how grades are worked out; a department checks the required parts. The schedule, contact panel and a grading table that visibly adds to 100 answer them.

## Convention

No law prescribes a syllabus, but teaching centres agree on its parts (Illinois CITL, Utah State). Three are easy to forget, and the quill carries each: reply time, the course site and an accessibility statement. Accessibility guides (Accessible Syllabus, Duke, UW) ask for real headings, left-aligned text, real tables, a welcoming "you", nothing carried by colour alone, and 12 to 14 pt type. The design meets each but one: its tables are 11 pt, a point under, to keep the schedule short. The PDF aims for PDF/UA-1.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `title` | text, max 90 | Blank prints "Syllabus". |
| `code` | text, max 24; title "Course code" | "HORT 120". |
| `term` | text, max 40 | |
| `section` | text, max 40 | Same key and bound as the lesson plan. |
| `credits` | number?, min 0 | Prints "1 credit", "1.5 credits"; absent, nothing. |
| `format` | enum `in_person`, `online`, `hybrid` | Checklists require it. |
| `meets` | text lines, max 200 | Days, times, place; one pattern a line. |
| `course_site` | text, max 120 | Site or LMS address. |
| `first_day` | date | Schedule dates count from it. |
| `revised` | date?, no default | Prints "Revised Apr 12, 2027" in the panel; students check for the latest copy. |
| `prerequisites` | richtext line, max 200 | |
| `outcomes` | array of richtext line, max 8 | Help: "Write what students will do; the page prints 'By the end of this course you will be able to' once." |
| `materials` | rows of `title`, `detail` (author, edition, where to get it), `need` (enum `required`, `recommended`, default `required`), max 10 | |
| `grading` | rows of `component`, `weight` (number, 0–100), `detail`, max 10 | Percent. |
| `grade_scale` | rows of `grade` (text, max 4), `minimum` (number, 0–100), max 13 | Lowest percentage, highest grade first. Empty for pass/fail. |
| `schedule` | rows of `meets_on` (date, optional), `topic`, `prepare`, `due` (richtext line each), `no_class` (boolean), max 40 | `meets_on` help: "Leave blank for a week after the row above. Meeting more than weekly, date each row or write one row a week." |
| `accessibility` | richtext lines, max 800, default below | Help: replace with your institution's required wording. |
| `assistants` | rows of `name`, `role`, `email`, `office_hours` (text lines), max 4 | Ungrouped: the editor draws it above `instructor`. |
| `paper` | enum `us_letter`, `a4`, default `us_letter` | Last among the ungrouped fields. |
| `instructor` | object: `name`, `pronouns`, `email`, `phone`, `office`, `office_hours` (text lines), `reply_time` (text) | The shared person shape, plus what students look for. |
| `school` | object: `name`, `department`, `website` | The shared organisation shape. |
| `policy` cards | `title` (text, max 60); body | Attendance, late work, integrity, AI use: written parts, in the instructor's order. |
| body | richtext | The description and welcome, under "About this course". |

The `accessibility` default, written for the gallery:

> I want everyone to be able to take full part in this course. If you have a disability, or think you may, and something about how the course is taught or assessed gets in your way, please contact the disability services office. They will work with you and with me to arrange accommodations. Please also tell me early about anything else that would help you learn: many changes are easy to make for everyone.

Its `example` names the office: "the Accessibility Resource Center (`access@ferncliff.example`, 555-0147)".

Grading is in percent; points can come later as `grading_by`, default `percent`. Left out: stored dates and week numbers (computed) and a contents list (the rail is the index; headings become PDF bookmarks).

## What the plate computes

- **Schedule dates.** The first row falls on `first_day`, an undated row seven days after the row above, a dated row resets the count. A row dated before the row above, or before `first_day`, warns. With no `first_day` and no dated first row, the schedule prints week numbers only, with no term span.
- **Week numbers.** A row starts a new week when its date falls in a new seven-day block (from `first_day`, else the first dated row), so two meetings in a week share a number, printed once. A `no_class` row advances seven days, prints "No class" and uses no number, as an LMS counts teaching weeks.
- **Dates** print "Tue, Mar 30" and a term span "Mar 30 – Jun 1" on Letter, "Tue 30 Mar" and "30 Mar – 1 Jun" on A4, as in the lesson plan.
- **Grading total** as a last row ("Total 100%"). Weights not adding to 100 warn on `grading`: "The weights add to 95%. They should add to 100%." An empty table prints no section and no warning.
- **Grade scale.** Each minimum prints "80% and above"; a minimum of 0 prints "below 60%", from the row above. Minimums that do not fall row to row warn. A trailing hyphen becomes a true minus ("A−").
- **Running header** from page 2: code, title, page.

## Design

The convention is the college handout: contact panel, then sections in fixed order. The idea is the **left rail**: a 1.4 in (101 pt) column carrying every section heading and, in the schedule, week and date, so a student scans one edge for "Week 6" or "Grading".

- **Page order.** School line (name, department); the level-1 heading "{code}: {title}" (title alone with no code); contact panel; then level-2 sections: About this course, Prerequisites, Outcomes, Materials, Grading (table, bar, grade scale), Schedule, Policies (each card a level-3 head), Accessibility.
- **Contact panel.** Two columns. Left: term and section ("Spring 2027 · Section 02"), meetings, format, credits, term span, revised date, course site. Right: instructor, then assistants.
- **Links.** `course_site`, `school.website` and every email are live links, since the syllabus lives as a PDF online: the plate wraps the ink in Typst's `link`, adding `https://` where none is typed.
- **Rail and tables.** Content takes the rest (`1fr`): 5.6 in on Letter, 5.37 in on A4, as in the lesson plan. The schedule spans the full text width, its first column exactly the rail; other tables span the content column. Tables repeat their header row and never split a row.
- **Grading bar.** Under the table, a stacked bar of the weights, accent and 40% tint alternating, 1 pt white gaps. A segment carries its percentage (8.5 pt, white on accent, ink on tint) only where the measured label plus 6 pt fits; the table names every component, so the bar is a `pdf.artifact`. The example's 10% is 39 pt on A4 against a 21 pt need.
- **Typefaces.** As the lesson plan: Source Serif 4 Text Semibold (24 pt title) and SmText Semibold (14 pt policy titles); Source Sans 3 Regular, Italic and Semibold for reading text, as the guidance asks. SIL OFL, static OTF.
- **Type scale.** 24 pt title; 14 pt policy titles; 12 pt body on 16 pt leading, about 72 characters a line on Letter, 69 on A4; 12 pt Semibold accent rail headings, at the body size as in the lesson plan ("Prerequisites" is about 80 pt of the 86 pt measure); 11 pt tables and rail dates on 14 pt leading; 10 pt school line; 8.5 pt tracked capitals for panel labels and running header. Spacing in multiples of 4 pt.
- **Palette.** The lesson plan's: dark ink, deep green accent (about `#1F5B4E`). `no_class` rows take a 12% tint, light on a mono laser; the words carry the meaning. Text clears 4.5:1.
- **Little and a lot.** A six-week club course fits one page. A full college syllabus runs to six: 40 two-line schedule rows (34 pt each) take about two pages of the 650 pt column. No heading is stranded.

## The blank

A **document**. The empty document prints the heading "Syllabus"; the blank form adds "Accessibility" and the default statement. A policy card with no title and no body prints nothing, so the blank form's empty card leaves no heading.

## Paper sizes

US Letter and A4, portrait, 0.75 in margins: office paper and the course site.

## Fonts and scripts

Latin, Greek and Cyrillic. Other scripts draw `typst::missing_glyph`.

## Example content

"HORT 120: Growing Food in Small Spaces", Spring 2027, Section 02, at the invented Ferncliff Community College (`ferncliff.example`): a 3-credit hybrid evening course on Tuesdays from March 30, 2027, taught by Priya Halvorsen with one assistant, revised April 12. Ten undated schedule rows, one a `no_class` break, ending June 1. Grading: journal 25, labs 20, plot plan 25, quizzes 20, participation 10; an A to F scale with minus grades; three materials; three policy cards (attendance, late work with grace days, AI tools).

## To settle at build

- **Word.** The rail likely becomes a table column and the bar rasters.
- **Fields no click reaches.** Claim `first_day` on the term span; check that the click survives `link`.
- **Risk.** Long `prepare` cells can push a 40-row schedule to four pages.

## Open questions for the owner

1. A shared school kit with `lesson_plan`? The two briefs already agree on typefaces, accent, rail, scale, dates and shared shapes.
2. Keep the accessibility statement as a default in gallery wording, or leave it blank with only an example?

## Sources

- https://citl.illinois.edu/node/627
- https://www.usu.edu/teach/help-topics/teaching-tips/syllabus-sections.php
- https://accessiblesyllabus.com/text/
- https://accessiblesyllabus.com/policy/
- https://sites.duke.edu/dukeaccessiblesyllabus/designing-the-document/
- https://www.washington.edu/doit/node/7598
- https://accessibility.emory.edu/faculty-resources/accommodation-guidance/sample-syllabus-statement.html
- https://community.adobe.com/questions-438/optical-size-range-for-source-serif-4-738848
