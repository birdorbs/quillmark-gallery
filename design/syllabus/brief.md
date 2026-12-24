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
| `section` | text, max 40 | Key and bound copied from the lesson plan, as the kit asks. Help: "Which class this is, such as Section 02, Period 3 or the group's name", leading with the college's own word (critic round 1); the lesson plan's help still reads "Period 3, Room 214" and should take the same words at its next change. |
| `credits` | number?, min 0, max 30 | Prints "1 credit", "1.5 credits", and "No credit" for 0; absent, nothing. |
| `format` | enum `in_person`, `online`, `hybrid` | Checklists require it. |
| `meets` | text lines, max 200 | Days, times, place; one pattern a line. |
| `course_site` | text, max 120 | Site or LMS address, a live link. |
| `first_day` | date | Schedule dates count from it. |
| `revised` | date, no default | Prints under "Revised" in the panel; students check for the latest copy. |
| `prerequisites` | richtext line, max 200 | |
| `outcomes` | array of richtext line, max 8, each max 160 | Help: the page prints "By the end of this course you will be able to" once. |
| `materials` | rows of `title` (richtext, so a book title can be italic), `detail` (text), `need` (enum `required`, `recommended`, default `required`), max 10 | |
| `grading` | rows of `component`, `weight` (number, 0–100), `detail`, max 10 | Percent. |
| `grade_scale` | rows of `grade` (text, max 12), `minimum` (number, 0–100), max 13 | Lowest percentage, highest grade first. Empty for pass/fail. Max 12, not 4, so Distinction, Merit and Credit fit, the scales British and Australian courses use (critic round 2). |
| `schedule` | rows of `meets_on` (date, title "Date"), `topic`, `prepare`, `due` (richtext line each), `no_class` (boolean), max 40 | `meets_on` help: "Leave blank for a week after the row above. Meeting more than weekly, date each row or write one row a week." `no_class` help speaks of a class, not a week ("Tick for a class that does not meet"), since a twice-weekly course ticks it for a single day. |
| `accessibility` | richtext lines, max 1500, **no default**, an example only | Help: "Most institutions have required wording: paste it here as given." A default would print a first-person promise naming an office that may not exist, in a syllabus whose instructor never read it (the owner's review). Max 1500, since required wording often runs to several paragraphs with an office, a phone, an address and a counselling line, and the writer has no right to shorten it. |
| `assistants` | rows of `name`, `role`, `email`, `office_hours` (text lines), max 4 | Ungrouped, so the editor draws it above the Instructor group. `role` is the printed label; blank prints "Assistant". |
| `paper` | enum `us_letter`, `a4`, default `us_letter` | Last among the ungrouped fields. |
| `teacher` | object, title **Instructor**: `name`, `pronouns`, `email`, `phone`, `office`, `office_hours` (text lines), `reply_time` (text) | The school kit's key for the person who teaches, decided across both quills, so a teacher's details move between the lesson plan and the syllabus; titled and printed "Instructor", as a college handout says. `name` and `email` copy the lesson plan's bounds and help. |
| `school` | object: `name`, `department`, `website` | The shared organisation shape; `name` copies the lesson plan. |
| `policy` cards | `title` (text, max 60); body | Attendance, late work, integrity, AI use: written parts, in the instructor's order. A card with a body and no title prints "Policy"; an empty card prints nothing; a card with a title and no body prints nothing and warns on its body ("The policy “Empty” has no text, so it does not print."), rather than leave a bare heading. |
| body | richtext | The description and welcome, under "About this course". |

Grading is in percent; points can come later as `grading_by`, default `percent`. Left out: stored dates and week numbers (computed) and a contents list (the rail is the index; headings become PDF bookmarks).

## What the plate computes

- **Schedule dates.** The first row falls on `first_day`, an undated row seven days after the row above, a dated row on its date (and the count runs on from it). A row dated before the row above, or before `first_day`, warns on that row's date. With no `first_day` and no dated first row, the schedule prints week numbers only.
- **Week numbers** count teaching weeks. A row starts a new week when it falls in a later calendar week, Monday to Sunday, than the last numbered row, so a Tuesday and a Thursday share a number, printed on the first. It prints again on a teaching row whose row above has no class, so the Saturday after a Thanksgiving Thursday reads "Week 13", not as part of the holiday; and on a row that opens a page, where the row that numbered it is out of sight (the plate finds the page from a marker in each row, so the kit's table needs no change). `maximal` shows both: page 7 opens "Week 9 / Thu, Oct 28", page 8 "Week 13 / Sat, Nov 27". Calendar weeks rather than seven-day blocks from the first day, so a Monday–Wednesday course that starts on a Wednesday numbers the next Monday as Week 2. A `no_class` row prints "No class", advances its week and uses no number, as an LMS counts teaching weeks. Undated rows with nothing to count from each take the next number.
- **Dates** print "Tue, Mar 30" and a term span "Mar 30 – Jun 1" on Letter, "Tue 30 Mar" and "30 Mar – 1 Jun" on A4, with the years where they differ, from the kit's `dates` and `span`. The span runs from `first_day` (else the earliest dated row) to the latest dated row, so a mis-ordered schedule never prints a backward span. Where the schedule ends on the day it starts (a one-meeting course), it prints the day alone, "Mar 30, 2027"; "From Mar 30, 2027" only where nothing dated ends it, such as a first day with no schedule.
- **Grading total**, a last row "Total 100%". The weights may miss 100 by their rounding: half a unit of the last decimal place written, for each weight, each held to its own precision and the allowances added. Three weights of 33.3 add to 99.9, inside 3 × 0.05, and print "Total 100%" with no warning; three of 33.33 the same; 16.7 six times (100.2) the same; 66.67 and 33.3 (99.97, inside 0.005 + 0.05) the same, the case `thirds` holds. A weight of 0 or a whole number allows nothing. Whole-number weights must add to exactly 100. Outside that, the total prints as it adds and `grading` warns: "The weights add to 95%. They should add to 100%." An empty table prints no section and no warning.
- **Grade scale.** Each minimum prints "93% and above"; a minimum of 0 after the first row prints "below 60%", from the row above. A minimum that does not fall below the row above warns on that row's `minimum`, so a click opens the row. A hyphen prints as a true minus ("A−"). The grade column is as wide as the widest grade, so "B+" and "Distinction" each take what they need, and the scale sets in as many columns as fit that grade and its words.
- **Running header** from page 2: code, title, page of pages.

## Design

The convention is the college handout: contact panel, then sections in fixed order. The idea is the kit's **left rail**: a 1.4 in (101 pt) column carrying every section heading and, in the schedule, week and date, so a student scans one edge for "Week 6" or "Grading".

- **Page order.** School line (name, department, website); the level-1 heading "{code}: {title}" (the title alone with no code, "{code} Syllabus" with no title); contact panel; then level-2 sections: About this course, Prerequisites, Outcomes, Materials, Grading (table and bar), Grade scale, Schedule, Policies (each card a level-3 head), Accessibility. Grade scale has its own rail heading, since "what is an A?" is a question students scan for.
- **Contact panel.** Two equal columns of the kit's facts, label over value at 10 pt. Left, the course: Term (term · section, then the span), Meets, Format (format · credits), Course site, Revised. Right, the people: Instructor (name and pronouns, email, phone), Office, Office hours, Reply time, then each assistant under their role. A label prints only over a value, and names what is there (Section, Dates or Credits where the term, or the format, is blank). The right column runs longer on the example (an assistant); balancing it by moving people left would split who-to-contact across the panel.
- **Links.** `course_site`, `school.website` and every email in the panel are live links through the kit's `email` and `website`, adding `https://` where none is typed; an address in a richtext field, such as the accessibility statement's, is a link where it is written as a Markdown link, as the example's is (`[access@ferncliff.example](mailto:access@ferncliff.example)`; an autolink `<access@…>` reaches the PDF without `mailto:`, `process/feedback/syllabus--email-autolink-has-no-mailto.md`). Links are underlined in the accent, never told by colour alone.
- **Addresses** break as the school kit has it: after `//`, `:` or `@` and before every other mark (Chicago 14.18), so a line opens ".example", "/hort-120…" or "-and…" and never ends in a dot, slash or hyphen. `maximal`'s course site sets "https://learn.ferncliff.example/courses/2027-autumn" / "/hort-120-hybrid-sections-02-and-02l/home-page" / "-and-weekly-modules". The kit treats as an address a run with `@` or `://`, one opening `www.`, and a bare host with a path, the form `course_site`'s help invites ("learn.ferncliff.example/assignments/…" in a Due cell sets "Upload to learn" / ".ferncliff.example" / "/assignments" …); and it applies the rule in running text too, so an address in About this course, a policy or the accessibility statement breaks the same way (critic round 2). A hyphen stays a plain hyphen, never U+2011, and `hide(sym.wj)` after it refuses the break after it. Checked in `maximal`, the hostile documents and a lesson plan with a long hyphenated email: `pdftotext` and `pypdf` read every address as typed, with no U+2060, and Word's `document.xml` holds it as typed, with no U+2060, U+2011 or U+200B (`scratch/syllabus/fix-2/proof/`). Word breaks its own lines and can still end one after a hyphen or slash in an address; the text it holds is unchanged.
- **Rail and tables.** Content takes the rest: 5.6 in on Letter, 5.37 in on A4. The schedule spans the full text width with its first column exactly the rail; other tables span the content column. Tables are the kit's `rows-table` at 11 pt on 14 pt lines: they repeat their header row and never split a row.
- **Materials** and **Grading** rows set the name over its detail in the muted colour, so a detail reads as one line where a third column would wrap it. Materials' need prints in tracked capitals at the right of the title's line, on the title's first baseline, and the detail runs the full width under both, so the example's "Free on the course site; printed copies at the campus store at cost" takes one line, not two with "at cost" alone (critic round 1). The title and need are a two-column grid inside the row, which Word keeps.
- **Grading bar.** Under the total, the kit's `bar` of the weights, accent and 40% tint alternating, 1 pt white gaps; a segment carries its percentage only where it fits with 6 pt to spare. The example's 10% is 40 pt on Letter, 39 pt on A4, against a 23 pt need; the maximal fixture's 5% (about 20 pt) still labels. Where the weights miss 100 beyond rounding, the bar is drawn against 100 with the kit's tick there: a shortfall is an open segment at the end, an excess runs past the tick hatched. The table names every component, so the bar is a PDF artifact.
- **Grade scale** in up to three columns read down (a column per four rows, at most three: 10 rows set 4, 4, 2; 13 set 5, 5, 3), and no more than fit side by side with their widest grade and words: thirteen grades named like "Distinction+" set in two columns on A4. The grade in semibold in a column as wide as the widest grade, a hairline under each row.
- **Schedule.** Week in semibold over its date in the muted colour; a second meeting in the week prints its date alone. A `no_class` row prints "No class" in muted semibold in place of the week, and its topic in muted italic. The brief planned a 12% tint for these rows; the kit's tables keep no inset at a fill's edge, so the band touched "No class" on its left. The words and the muted colour carry it instead, and the tint is left out. The Prepare and Due columns print only where some row fills them.
- **Typefaces.** The school kit's pairing: Vollkorn SemiBold for the 24 pt title and the 14 pt policy titles; Fira Sans Regular, Italic, Medium (labels) and SemiBold for reading text. Both are text faces, so the 8.5 pt labels keep their strokes in print. SIL OFL, static TTF, carried in the kit's package.
- **Type scale.** 24 pt title; 14 pt policy titles; 12 pt body on 16 pt leading (`size.reading`, the kit's size for a page handed to students), about 72 characters a line on Letter, 69 on A4; 12 pt Semibold accent rail headings ("Prerequisites" fits the 89 pt measure, "About this course" takes two lines); 11 pt tables on 14 pt; 10 pt panel values and school line; 8.5 pt tracked capitals for labels, the running header and the bar. Spacing in multiples of 4 pt.
- **Palette.** The kit's: near-black ink, chalkboard-green accent `#1F5B4E`, its 40% tint in the bar, the muted grey for details. Text clears 4.5:1.
- **Little and a lot.** A six-week club course (`minimal`) fills half a page. The example takes three pages on Letter and A4, the schedule running across pages 2 and 3 under its repeated header. The maximal fixture (every field at length, 40 dated rows of four- and five-line cells, four assistants, four long policies) runs to ten pages: the schedule alone takes four and a half, which the planned "two pages of two-line rows" underestimated; with two-line rows it would take two. No heading is stranded, no row splits, and every page carries the running header.

## The blank

A **document**. The empty document and the blank form both print only the heading "Syllabus": with no default, the accessibility statement leaves no heading, and the blank form's empty policy card prints nothing.

## Paper sizes

US Letter and A4, portrait, 0.75 in margins: office paper and the course site.

## Fonts and scripts

Latin, Greek and Cyrillic; other scripts draw `typst::missing_glyph`, as the main description says. Tested with names (hostile documents `scratch/syllabus/hostile/h1.md`, `scratch/syllabus/fix-2/h1.md` and `h4.md`): Greek "Ζωή Παπαδοπούλου-Νικολαΐδου" sets as the instructor and in a grading component, Cyrillic "Олена Шевченко-Коваленко" and "Осень 2027" set in the panel; the Japanese assistant "山田 太郎" draws empty boxes and the warning, as expected. In the running head and other tracked capitals, a Greek title drops its accents, as Greek capitals do ("Εισαγωγή στη Βοτανική" heads page 2 as "ΕΙΣΑΓΩΓΗ ΣΤΗ ΒΟΤΑΝΙΚΗ"); polytonic accents go the same way, and the diaeresis and iota subscript stay. A 54-character email breaks before its dot ("…@ferncliff" / ".example") inside its panel column, adding no character.

## Example content

"HORT 120: Growing Food in Small Spaces", Spring 2027, Section 02, at the invented Ferncliff Community College (`ferncliff.example`), Horticulture and Food Systems: a 3-credit hybrid evening course on Tuesdays from March 30, 2027, taught by Priya Halvorsen (`p.halvorsen@ferncliff.example`, 555-0132) with one lab assistant, revised April 12. Ten undated schedule rows, one a `no_class` spring break, ending June 1, so nine numbered weeks. Grading: growing journal 25, labs 20, plot plan 25, quizzes 20, participation 10; an A to F scale with minus grades; three materials; the accessibility example names the kit's Accessibility Resource Center (`access@ferncliff.example`, 555-0147).

**One card of each kind** (the owner's fifth lesson): the engine's example holds one policy card, "Late work and grace days". Policies stay cards, since each is written prose with paragraphs and lists. The syllabus with all three policies (attendance, late work, AI tools) is the fixture `hort120.md`.

## Fixtures

`minimal` (a six-week non-credit Saturday course: title, term, meeting, first day, six topics, teacher, school), `maximal` (above; a twice-weekly course with fortnightly Saturday labs, every row dated, two `no_class` rows, ten weights in halves, thirteen grades A+ to F, an accessibility statement of 1,240 characters with an address in its text; page 10 carries its last eight lines), `hort120` (the example with three policies), `a4` (the same on A4, graded on a British Distinction / Merit / Pass / Fail scale, so the grade column widens for "Distinction"), `twice_weekly` (dated Monday and Wednesday rows sharing week numbers, a week's break and a single Monday holiday whose Wednesday prints its week, running genuinely onto a second page, and the owner's case of three weights of 33.3, which prints "Total 100%" with no warning), `thirds` (a one-credit pass/fail course graded 66.67 and 33.3, which prints "Total 100%" with no warning), `undated` (no first day: week numbers only, online, 0 credits, no grade), and `weights_off` (weights adding to 95: the total prints 95%, the bar shows the open 5% against the tick, and `grading` warns, as it should; the one note `npm run check` prints for a fixture).

## What Word cannot hold

Word keeps the rail as a two-column table, the panel, every table with its repeating header, the bar and the running header with its page count. It shows Fira Sans Medium (the labels) as Regular (`docx::font_weight_flattened`) and does not keep the "Schedule" heading with the table under it, so it can stand alone at a page's foot. The bar's hatched excess becomes a picture (`docx::rasterized`), on a document whose weights pass 100 only. Rows of the schedule, grading and grade-scale tables can split across a page in Word: only the rail's rows carry `w:cantSplit`, since the kit's unbreakable cells do not reach Word as such, and LibreOffice sets the example's Week 5 as "Week 5 / Watering, drainage and" at the foot of page 2 and "Tue, May 4 / self-watering pots" on page 3 (`process/feedback/syllabus--docx-row-split.md`). The bar's segments are placed at their position on the PDF's page (`relativeFrom="page"`), so where Word's text runs longer than Typst's the bar lands off its table: on A4 LibreOffice draws it beside the grade scale (`process/feedback/syllabus--docx-bar-anchored-to-page.md`). An address keeps its typed characters in Word, but Word chooses its own line breaks and may end a line after its hyphen. The title's lining figures (`number-type: "lining"`) do not reach the `.docx`, so Word sets "HORT 120" in Vollkorn's old-style figures (`process/feedback/syllabus--docx-number-type-not-exported.md`). A week label repeated at a PDF page's top stays in Word, where it falls mid-page; it repeats a number the row shares, so it reads as correct.

## Fields no click reaches

`paper`, which changes only the page's size and how dates read. Everything computed is claimed: the term span by `first_day`, the total by `grading`, each row's percentage by its `weight`, each grade's words by its `minimum`, each schedule date by its `meets_on` (an undated row's computed date too, so a click opens the field that would change it), each "Week n" or "No class" by its `no_class`, the format and credits words by their fields.

## Sources

- https://citl.illinois.edu/node/627
- https://www.usu.edu/teach/help-topics/teaching-tips/syllabus-sections.php
- https://accessiblesyllabus.com/text/
- https://accessiblesyllabus.com/policy/
- https://sites.duke.edu/dukeaccessiblesyllabus/designing-the-document/
- https://www.washington.edu/doit/node/7598
- https://accessibility.emory.edu/faculty-resources/accommodation-guidance/sample-syllabus-statement.html
