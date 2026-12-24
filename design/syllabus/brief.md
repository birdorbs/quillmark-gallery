# Syllabus

## The document's job

A syllabus tells students what a course is, what it asks of them and how they will be graded. An instructor fills it in before the term, for a college, school, community or club course. Students come back to it for what is due when, how to reach the instructor and how grades are worked out; a department checks the required parts. The schedule, the facts at the head and a grading table that visibly adds to 100 answer them.

## Convention

No law prescribes a syllabus, but teaching centres agree on its parts (Illinois CITL, Utah State). Three are easy to forget, and the quill carries each: reply time, the course site and an accessibility statement. Accessibility guides (Accessible Syllabus, Duke, UW) ask for real headings, left-aligned text, real tables, a welcoming "you", nothing carried by colour alone, and 12 to 14 pt type. The design meets each but the last: it is set at 10.5 pt, the size a printed handout takes, and the PDF is tagged, so a reader who needs larger type can reflow it. The PDF aims for PDF/UA-1.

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
| `revised` | date, no default | Prints beside "Revised" in the facts; students check for the latest copy. |
| `prerequisites` | richtext line, max 200 | |
| `outcomes` | array of richtext line, max 8, each max 160 | Help: the page prints "By the end of this course you will be able to" once. |
| `materials` | rows of `title` (richtext, so a book title can be italic), `detail` (text), `need` (enum `required`, `recommended`, default `required`), max 10 | |
| `grading` | rows of `component`, `weight` (number?, 0–100), `detail`, max 10 | Percent. Optional, so a weight not yet written prints nothing, stays out of the total and warns, rather than printing as 0%. |
| `grade_scale` | rows of `grade` (text, max 12), `minimum` (number?, 0–100), max 13 | Lowest percentage, highest grade first. A blank one prints the grade alone and warns, since 0 is the lowest grade's answer. Empty for pass/fail. Max 12, not 4, so Distinction, Merit and Credit fit, the scales British and Australian courses use (critic round 2). |
| `schedule` | rows of `meets_on` (date, title "Date"), `topic`, `prepare`, `due` (richtext line each), `no_class` (boolean), max 40 | `meets_on` help: "Leave blank for a week after the row above. Meeting more than weekly, date each row or write one row a week." `no_class` help speaks of a class, not a week ("Tick for a class that does not meet"), since a twice-weekly course ticks it for a single day. |
| `accessibility` | richtext lines, max 1500, **no default**, an example only | Help: "Most institutions have required wording: paste it here as given." A default would print a first-person promise naming an office that may not exist, in a syllabus whose instructor never read it (the owner's review). Max 1500, since required wording often runs to several paragraphs with an office, a phone, an address and a counselling line, and the writer has no right to shorten it. |
| `assistants` | rows of `name`, `role`, `email`, `office_hours` (text lines), max 4 | Ungrouped, so the editor draws it above the Instructor group. `role` is the printed label; blank prints "Assistant". |
| `paper` | enum `us_letter`, `a4`, default `us_letter` | Last among the ungrouped fields. |
| `teacher` | object, title **Instructor**: `name`, `pronouns`, `email`, `phone`, `office`, `office_hours` (text lines), `reply_time` (text) | The school kit's key for the person who teaches, decided across both quills, so a teacher's details move between the lesson plan and the syllabus; titled and printed "Instructor", as a college handout says. `name` and `email` copy the lesson plan's bounds and help. |
| `school` | object: `name`, `logo` (image), `department`, `website` | The shared organisation shape; `name` copies the lesson plan. |
| `policy` cards | `title` (text, max 60); body | Attendance, late work, integrity, AI use: written parts, in the instructor's order. A card with a body and no title prints "Policy"; an empty card prints nothing; a card with a title and no body prints nothing and warns on its body ("The policy “Empty” has no text, so it does not print."), rather than leave a bare heading. |
| body | richtext | The description and welcome, under "About". |

Grading is in percent; points can come later as `grading_by`, default `percent`. Left out: stored dates and week numbers (computed) and a contents list (headings become PDF bookmarks).

## What the plate computes

- **Schedule dates.** The first row falls on `first_day`, an undated row seven days after the row above, a dated row on its date (and the count runs on from it). A row dated before the row above, or before `first_day`, warns on that row's date. With no `first_day` and no dated first row, the schedule prints week numbers only.
- **Week numbers** count teaching weeks. A row starts a new week when it falls in a later calendar week, Monday to Sunday, than the last numbered row, so a Tuesday and a Thursday share a number, printed on the first. It prints again on a teaching row whose row above has no class, so the Saturday after a Thanksgiving Thursday reads "Week 13", not as part of the holiday; and on a row that opens a page, where the row that numbered it is out of sight (the plate finds the page from a marker in each row, so the kit's table needs no change). `maximal` shows both. Calendar weeks rather than seven-day blocks from the first day, so a Monday–Wednesday course that starts on a Wednesday numbers the next Monday as Week 2. A `no_class` row prints "No class", advances its week and uses no number, as an LMS counts teaching weeks. Undated rows with nothing to count from each take the next number.
- **Dates** print "Tue, Mar 30" and a term span "Mar 30 – Jun 1" on Letter, "Tue 30 Mar" and "30 Mar – 1 Jun" on A4, with the years where they differ, from the kit's `dates` and `span`. The span runs from `first_day` (else the earliest dated row) to the latest dated row, so a mis-ordered schedule never prints a backward span. Where the schedule ends on the day it starts (a one-meeting course), it prints the day alone, "Mar 30, 2027"; "From Mar 30, 2027" only where nothing dated ends it, such as a first day with no schedule.
- **Grading total**, a last row "Total 100%". The weights may miss 100 by their rounding: half a unit of the last decimal place written, for each weight, each held to its own precision and the allowances added. Three weights of 33.3 add to 99.9, inside 3 × 0.05, and print "Total 100%" with no warning; three of 33.33 the same; 16.7 six times (100.2) the same; 66.67 and 33.3 (99.97, inside 0.005 + 0.05) the same, the case `thirds` holds. A weight of 0 or a whole number allows nothing. Whole-number weights must add to exactly 100. Outside that, the total prints as it adds and `grading` warns: "The weights add to 95%. They should add to 100%." An empty table prints no section and no warning.
- **Grade scale.** Each minimum prints "93% and above"; a minimum of 0 after the first row prints "below 60%", from the row above. A minimum that does not fall below the row above warns on that row's `minimum`, so a click opens the row. A hyphen prints as a true minus ("A−"). The grade column is as wide as the widest grade, so "B+" and "Distinction" each take what they need, and the scale sets in as many columns as fit that grade and its words.
- **Running header** from page 2: code, title, page of pages.

## Design

**Looked at.** Carnegie Mellon's syllabus template (cmu.edu/teaching, June 2025): course facts as bold labels and values, headed sections, and plain tables for the grade breakdown and the schedule; and the teaching centres' guidance under Sources. Taken from them: the facts block at the head, the order of the parts, and tables that name every column.

- **Page order.** The title, "HORT 120: Growing Food in Small Spaces" ("Syllabus" where there is none), at 19 pt with the school, department and website on the line under it; the facts; then level-2 sections: About, Prerequisites, Outcomes, Materials, Grading, Grade scale, Schedule, Policies (each card a level-3 head), Accessibility. Every heading stands over text the full width of the page. Grade scale has its own heading, since "what is an A?" is a question students scan for.
- **The logo.** A college prints its mark once at the head of the page. It stands at the right of the title and the line under it, at most 96 by 38 pt, and reaches a little over and under them, so nothing below moves when one is added. The round mark is the showcase's, since the line beside it says the name; a wide wordmark works too (`maximal`) and only narrows the title. With none, the title has the full width.
- **Facts.** Two columns between two hairlines, the names in semibold beside their values. On the left the people: Instructor (name and pronouns, email, phone), Office hours, Office, Reply time, Course site, then the assistants, each under their role. On the right the course: Term (term, section, then the span), Meets, Format, Credits, Revised. A name prints only beside a value, and says what is there (Section or Dates where the term is blank).
- **Links.** `course_site`, `school.website` and every email in the facts are live links through the kit's `email` and `website`, adding `https://` where none is typed; an address in a richtext field, such as the accessibility statement's, is a link where it is written as a Markdown link. Links are underlined, never told by colour.
- **Addresses** break as the school kit has it: after `//`, `:` or `@` and before every other mark (Chicago 14.18), so a line never ends in a dot, slash or hyphen that reads as punctuation. The kit applies the rule in running text too, so an address in About, a policy or the accessibility statement breaks the same way. No character is added: `pdftotext` and `pypdf` read every address as typed, and Word's `document.xml` holds it as typed.
- **Materials** and **Grading** rows set the name over its detail in grey, so a detail reads as one line where a third column would wrap it. Materials' need stands in small grey at the right of the title's line.
- **Grading** stays whole on one page with its heading and its total wherever it fits one.
- **Grade scale** in up to three columns read down (a column per four rows, at most three: 10 rows set 4, 4, 2; 13 set 5, 5, 3), and no more than fit side by side with their widest grade and words. The grade in semibold in a column as wide as the widest grade, a hairline under each row.
- **Schedule.** Week in semibold over its date in grey; a second meeting in the week prints its date alone. A `no_class` row prints "No class" in place of the week, and its topic in grey italic. The Prepare and Due columns print only where some row fills them. The header row repeats on each page and no row splits.
- **Type and colour.** All black, with a grey for details. Vollkorn SemiBold for the title; Fira Sans for the rest: 10.5 pt text, 12 pt semibold section headings, 9.5 pt facts and tables.
- **Little and a lot.** A six-week club course (`minimal`) fills half a page. The maximal fixture (every field at length, 40 dated rows of several lines, four assistants, four long policies) strands no heading, splits no row, and carries the running header on every page.

## The blank

A **document**. The empty document and the blank form both print only the heading "Syllabus": with no default, the accessibility statement leaves no heading, and the blank form's empty policy card prints nothing.

## Paper sizes

US Letter and A4, portrait, 1 in margins at the sides: office paper and the course site.

## Fonts and scripts

Latin, Greek and Cyrillic; other scripts draw `typst::missing_glyph`, as the main description says. Tested with names (hostile documents `scratch/syllabus/hostile/h1.md`, `scratch/syllabus/fix-2/h1.md` and `h4.md`): Greek "Ζωή Παπαδοπούλου-Νικολαΐδου" sets as the instructor and in a grading component, Cyrillic "Олена Шевченко-Коваленко" and "Осень 2027" set in the facts; the Japanese assistant "山田 太郎" draws empty boxes and the warning, as expected. A 54-character email breaks before its dot ("…@ferncliff" / ".example") inside its panel column, adding no character.

## Example content

"HORT 120: Growing Food in Small Spaces", Spring 2027, Section 02, at the invented University of Birdorbs (`university.birdorbs.example`), Horticulture and Food Systems: a 3-credit hybrid evening course on Tuesdays from March 30, 2027, taught by Priya Halvorsen (`p.halvorsen@university.birdorbs.example`, 555-0132) with one lab assistant, revised April 12. Ten undated schedule rows, one a `no_class` spring break, ending June 1, so nine numbered weeks. Grading: growing journal 25, labs 20, plot plan 25, quizzes 20, participation 10; an A to F scale with minus grades; three materials; the accessibility example names the kit's Accessibility Resource Center (`access@university.birdorbs.example`, 555-0147).

**One card of each kind** (the owner's fifth lesson): the engine's example holds one policy card, "Late work and grace days". Policies stay cards, since each is written prose with paragraphs and lists. The syllabus with all three policies (attendance, late work, AI tools) is the showcase.

## Showcase

The example with the university's mark, which an example document cannot hold, and three policies instead of one, so its third page ends well down.

## Fixtures

`minimal` (a six-week non-credit Saturday course: title, term, meeting, first day, six topics, teacher, school), `maximal` (above; a twice-weekly course with fortnightly Saturday labs, every row dated, two `no_class` rows, ten weights in halves, thirteen grades A+ to F, an accessibility statement of 1,240 characters with an address in its text), `a4` (the showcase on A4, graded on a British Distinction / Merit / Pass / Fail scale, so the grade column widens for "Distinction"), `twice_weekly` (dated Monday and Wednesday rows sharing week numbers, a week's break and a single Monday holiday whose Wednesday prints its week, running genuinely onto a second page, and the owner's case of three weights of 33.3, which prints "Total 100%" with no warning), `thirds` (a one-credit pass/fail course graded 66.67 and 33.3, which prints "Total 100%" with no warning), `undated` (no first day: week numbers only, online, 0 credits, no grade), and `weights_off` (weights adding to 95 beside one still blank, and a grade with no minimum: the total prints 95%, and each of the three warns on its own field, as it should; the one fixture whose notes `npm run check` prints).

## What Word cannot hold

Word keeps the facts, every table with its repeating header and the running header with its page count. It does not keep the "Schedule" heading with the table under it, so it can stand alone at a page's foot. Rows of the schedule, grading and grade-scale tables can split across a page in Word, since the kit's unbreakable cells do not reach Word as such (`process/feedback/syllabus--docx-row-split.md`). An address keeps its typed characters in Word, but Word chooses its own line breaks and may end a line after its hyphen. The title's lining figures (`number-type: "lining"`) do not reach the `.docx`, so Word sets "HORT 120" in Vollkorn's old-style figures (`process/feedback/syllabus--docx-number-type-not-exported.md`). A week label repeated at a PDF page's top stays in Word, where it falls mid-page; it repeats a number the row shares, so it reads as correct.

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
