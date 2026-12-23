# Lesson plan

## The document's job

A lesson plan sets out one lesson: what students will be able to do by the end, how the period is spent, and how the teacher will know it worked. A teacher or club leader fills it in, usually the evening before. The teacher glances at it mid-lesson for the next step and the clock; a substitute runs the lesson from it cold; a mentor reads it before an observation. The page puts objectives and timing first.

## Convention

No standard governs it. Teacher-preparation templates (Kansas, Utah Valley, SUNY Oswego) carry the same parts: header, standards, measurable objectives, assessment, materials, timed phases, differentiation, accommodations, often a reflection. Frameworks (Hunter, 5E, gradual release) differ only in their phase names, so the quill takes ordered **phase** cards the writer names, and the help lists the common sequences. No framework enum: it would only relabel them. The page follows Understanding by Design's order: results, evidence, then the learning plan.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `title` | text, max 80 | The level-1 heading. Blank prints "Lesson plan". |
| `subject` | text, max 40 | |
| `grade` | text, max 24 | "Grade 7", "K–2", "Adult". |
| `section` | text, max 40 | Period, room or group. Same key and bound as the syllabus. |
| `unit` | text, max 80 | Unit and lesson number. |
| `taught_on` | date, no default | Written the day before, so `today` would be wrong. |
| `start_time` | text, max 5 | The bell, 24-hour, as `9:05` or `13:05`. Optional. |
| `period_minutes` | integer?, min 1, max 480 | Absent means no fixed period. |
| `objectives` | array of richtext line, max 5, each max 160 | Help: "Write what students will do ('model energy flow in a food web'); the page prints 'By the end of the lesson, students will be able to' once." |
| `standards` | rows of `code` (text, max 24), `summary` (text, max 200), max 4 | Published code, summary in the teacher's words. |
| `essential_question` | richtext line, max 160 | |
| `assessment` | richtext lines, max 600 | How the teacher will know the objectives were met. |
| `vocabulary` | array of text, max 12 | Printed as one run. |
| `materials` | array of text, max 16 | A tick list. |
| `support` | richtext lines, max 600; title "Support and scaffolds" | Including language support; the title stops "Support" reading as tech support. |
| `extension` | richtext lines, max 400 | |
| `accommodations` | richtext lines, max 400 | By need. Help: "Don't name students: observers and shared drives see the plan, outside the student's records." |
| `homework` | richtext line, max 200 | |
| `reflection` | richtext lines, max 800 | Written after. |
| `paper` | enum `us_letter`, `a4`, default `us_letter` | Last among the ungrouped fields. |
| `teacher` | object: `name` (max 48), `email` (max 48) | The shared person shape, so a substitute can reach the teacher. |
| `school` | object: `name` | The shared organisation shape. |
| `phase` cards | `name` (text, max 40), `minutes` (integer?, min 1, max 240), `grouping` (enum `whole_class`, `small_groups`, `pairs`, `individual`), `check_for_understanding` (richtext line, max 200); body: what teacher and students do | A written part, so a card (rule 9). Untimed is a blank `minutes`, never 0, as with `period_minutes`. |
| body | richtext | Notes for a substitute or observer, under "Notes". |

A `datetime` would force a clock time on plans with no bell. Left out: stored start times and totals (computed), student names, and teacher and student columns (crowded, and poor read aloud).

## What the plate computes

- **Total**, at the foot of the sequence: "50 of 50 minutes"; over, `qm.warn` on `period_minutes` ("The phases add to 58 minutes; the period is 50."); under, "8 minutes unplanned", no warning. With no period, "50 minutes"; with no timed phase, no foot.
- **Clock times.** With `start_time`, the lesson's range (header) and each timed phase's (rail) up to the first untimed phase, as later ones would be guesses: 12-hour without a.m. or p.m. on `us_letter` ("1:05–1:17"), as US bell schedules are, 24-hour on `a4` ("13:05–13:17"), as UK and European timetables are. An untimed phase prints no range. A `start_time` that is not `H:MM` or `HH:MM` within 0:00 to 23:59 warns and prints no times.
- **Date** with its weekday: "Tue, Mar 9, 2027" on Letter, "Tue 9 Mar 2027" on A4, as in the syllabus.
- **Phase numbers**, counting only phases that print. A phase with no name, minutes or body prints nothing, so the blank form's empty card leaves no label; one with content but no name prints "Phase 2".

## Design

The idea is the **period ruler**: a bar under the header, the full text width (504 pt Letter, 487 pt A4), a segment per timed phase in proportion to its minutes.

- **Page order.** School line (10 pt), title, header, ruler. Then Objectives, Standards, Essential question, Assessment, Vocabulary, Materials; **Sequence** (the phases, then the total); Support and scaffolds, Extension, Accommodations, Homework; Reflection; Notes. Each label is a level-2 heading in the rail.
- **Header.** Two rows of label-over-value cells, 10 pt values, two lines at most. Row one: teacher (name over email) 2 fr, subject 1 fr, grade 1 fr. Row two: section 1 fr, unit 2 fr, date 1 fr (clock range or "50 minutes" under it). On A4 with 12 pt gaps, 1 fr is 116 pt; at about 4.8 pt a character, a 48-character email takes one 231 pt line, a full subject, section or unit two, "Wed, Sep 29, 2027" (82 pt) one.
- **Ruler rules.** It prints only when some phase has minutes. Its scale is the larger of the total and the period; a tick marks the bell, unplanned minutes are an open outlined segment, and an overrun runs past the tick. A label ("3 · 12", 8.5 pt capitals) prints only where the measured label plus 6 pt fits; the rail carries it either way. White on accent, ink on tint, both over 7:1. The example's 5-minute phase is 49 pt on A4 against a 22 pt need.
- **Print-honest.** Segments alternate accent and 40% tint with 1 pt white gaps, so a mono laser shows the divisions. The ruler repeats the rail, so it is a `pdf.artifact`.
- **Rail.** A 1.4 in (101 pt) column on every page; content takes the rest (`1fr`): 5.6 in on Letter, 5.37 in on A4, as in the syllabus. Rail headings set ragged in an 86 pt measure, two lines at most ("Support and / scaffolds").
- **Phase block.** Rail: number, minutes (14 pt Semibold accent, printed only here), clock range (10 pt). Content: the name as a level-3 heading, so phases bookmark under Sequence, the grouping after it in 8.5 pt capitals ("SMALL GROUPS"), the body, then "Check for understanding:" in Semibold before its text.
- **Typefaces.** Source Serif 4 Text Semibold (24 pt title) and SmText Semibold (14 pt phase names), the nearest optical cuts (drawn for about 20 and 16 pt). Source Sans 3 Regular, Italic and Semibold for the rest, tabular figures for minutes. SIL OFL, static OTF from Adobe.
- **Type scale.** 24 pt title. 14 pt phase names and rail minutes. 11 pt body on 15 pt leading and Semibold accent rail headings: a size below the syllabus; about 78 characters a line on Letter, 74 on A4. 10 pt header values, clock ranges, tables, school line. 8.5 pt tracked capitals for labels and running header. The objectives stem prints once in italic.
- **Palette.** Near-black ink, one accent (chalkboard green, about `#1F5B4E`) and its 40% tint. Text clears 4.5:1.
- **Little and a lot.** Unfilled sections print nothing, so a short plan fills half a page and looks finished. A long one runs to three pages with a running header (title, date, page), no phase split from its heading, the ruler on page one only.

## The blank

A **document**. The empty document and blank form print only the "Lesson plan" heading: no date, ruler or empty phase.

## Paper sizes

US Letter and A4, portrait, 0.75 in margins: office paper or a screen.

## Fonts and scripts

Latin, Greek and Cyrillic. Other scripts draw `typst::missing_glyph`; the `vocabulary` help says so.

## Example content

"Who eats whom? Building a food web", Grade 7 life science, Period 3, Room 214, at the invented Saltmeadow Middle School, taught by Dana Okafor (`d.okafor@saltmeadow-ms.example`): 50 minutes from 9:05 on a Tuesday, in five 5E phases (Engage 5, Explore 15, Explain 12, Elaborate 12, Evaluate 6). Standards MS-LS2-3 and MS-LS2-4, summarised for the gallery. Students sort species cards from an invented salt marsh into a web, then predict the effect of losing one; an exit ticket checks it.

## To settle at build

- **Word.** The ruler rasters or drops (`docx::`); the rail likely becomes a table.
- **Fields no click reaches.** `period_minutes` and `start_time` print only through computed text; claim them with `qm.region` on the foot total and clock ranges.
- **Risk.** Check the header's 4.8 pt a character against Source Sans 3, and eight short phases on the ruler.

## Open questions for the owner

1. A shared school kit with `syllabus` (and perhaps `newsletter`)? The two briefs already agree on typefaces, accent, rail, scale, date style and shared shapes.
2. A paper-form variant with ruled phase boxes for teachers who plan by hand, as a second quill or a later choice?

## Sources

- https://csun.edu/science/ref/plans/lesson_design_hunter.html
- https://www.uky.edu/~jwi229/saas/5E.pdf
- https://k20center.ou.edu/wp-content/uploads/2020/02/5E-Lesson-Framework.pdf
- https://www.isbe.net/Documents/Understanding-by-Design-Teacher-Guide.pdf
- https://lincs.ed.gov/federal-initiatives/teal/guide/gradrelease
- https://soehs.ku.edu/sites/soehs/files/documents/student-life/field-experience/student-teaching/2023-Student-Teaching_Lesson-Plan-format.pdf
- https://www.uvu.edu/education/docs/mentors/v2lesson.plan.template.tips.2019.pdf
- https://www.oswego.edu/curriculum-and-instruction/sites/www.oswego.edu.curriculum-and-instruction/files/ced.lp_.template.sept15-1_1.pdf
- https://github.com/adobe-fonts/source-serif/releases/tag/4.004R
- https://community.adobe.com/questions-438/optical-size-range-for-source-serif-4-738848
