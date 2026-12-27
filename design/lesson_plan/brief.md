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
| `grade` | text, max 24 | "Grade 5", "K–2", "Adult". |
| `section` | text, max 40 | Period, room or group. Same key and bound as the syllabus. |
| `unit` | text, max 80 | Unit and lesson number. |
| `taught_on` | date, no default | Written the day before, so `today` would be wrong. |
| `start_time` | text, max 5 | The bell, 24-hour, as `9:05` or `13:05`. Optional. |
| `period_minutes` | integer?, min 1, max 480, no `example` | Absent means no fixed period. Left without an example so the one-phase example reads as finished (see The example document); the help gives 50. |
| `objectives` | array of richtext line, max 5, each max 160 | Help: "Write what students will do ('model energy flow in a food web'); the page prints 'By the end of the lesson, students will be able to' once." |
| `standards` | rows of `code` (text, max 32), `summary` (text, max 200), max 4 | Published code, summary in the teacher's words. Real codes run to 29 characters (`CCSS.ELA-LITERACY.W.11-12.1.A`), so the cap is 32. |
| `essential_question` | richtext line, max 160 | |
| `assessment` | richtext blocks, max 600 | How the teacher will know the objectives were met. Like the parts below, it holds a list as well as prose, since a teacher reaches for one in each. |
| `vocabulary` | array of text, max 12 | Printed as one run. |
| `materials` | array of text, max 16 | A tick list. |
| `support` | richtext blocks, max 600; title "Support and scaffolds" | Including language support; the title stops "Support" reading as tech support. |
| `extension` | richtext blocks, max 400 | |
| `accommodations` | richtext blocks, max 400 | By need. Help: "Don't name students: observers and shared drives see the plan, outside the student's records." |
| `homework` | richtext line, max 200 | |
| `reflection` | richtext blocks, max 800 | Written after. |
| `paper` | enum `us_letter`, `a4`, default `us_letter` | Last among the ungrouped fields. |
| `teacher` | object: `name` (max 48), `email` (max 48) | The shared person shape, so a substitute can reach the teacher. The email is a live link. The syllabus takes the same key, titled Instructor there, so a teacher's details move between the kit's quills (AUTHORING rule 10). |
| `school` | object: `name` (max 80), `logo` (image) | The shared organisation shape. |
| `phase` cards | the card's title is the phase's name (max 40), `minutes` (integer?, min 1, max 240), `grouping` (enum `whole_class`, `small_groups`, `pairs`, `individual`), `check_for_understanding` (richtext line, max 200); body: what teacher and students do | A written part, so a card (rule 9). Untimed is a blank `minutes`, never 0, as with `period_minutes`. |
| body | richtext | Notes for a substitute or observer, under "Notes". |

A `datetime` would force a clock time on plans with no bell. Left out: stored start times and totals (computed), student names, and teacher and student columns (crowded, and poor read aloud).

## What the plate computes

- **Total**, at the foot of the sequence, as a sum stands under its addends: "50 min" in the column of minutes, and beside it "Total for the 50-minute period"; over, "· 8 minutes over" and `qm.warn` on `period_minutes` ("The phases add to 58 minutes; the period is 50."); under, "· 25 minutes unplanned", no warning. With no period, "Total" alone; with no timed phase, no foot.
- **Clock times.** With `start_time`, the lesson's range (in the facts) and each timed phase's (beside it) up to the first untimed phase, as later ones would be guesses: 12-hour without a.m. or p.m. on `us_letter` ("1:05–1:17"), as US bell schedules are, 24-hour on `a4` ("13:05–13:17", "09:05"), as UK and European timetables are. A lesson running past midnight wraps to 0:00. An untimed phase prints no range. A `start_time` that is not `H:MM` or `HH:MM` within 0:00 to 23:59 warns and prints no times.
- **The lesson's span** in the facts, labelled Time over a clock range and Length over minutes: start to start plus the period; with no period, start to the end of the phases where every phase is timed, else "From 9:05"; with a period and no start, "50 minutes".
- **Date** with its weekday: "Tue, Mar 9, 2027" on Letter, "Tue 9 Mar 2027" on A4, as in the syllabus.
- **Phase numbers**, counting only phases that print. A phase with no name, minutes, grouping, check or body prints nothing, so the blank form's empty card leaves no label; one with content but no name prints "Phase 2".

## Design

**Looked at.** NSTA's 5E lesson plan template (nsta.org), a header of facts, the standards, then each phase as a labelled row with what teacher and students do; and the teacher-preparation templates under Sources. All are plain word-processed forms in black with bold labels, a header table and headed sections. Taken from them: the facts block, the order of the parts, and the sequence as a table.

- **Page order.** The title at 19 pt with "Lesson plan · " and the school on the line under it; the facts, in two columns between two hairlines (teacher, subject and unit; date, time, grade and section); Essential question, Objectives, Standards, Assessment, Vocabulary, Materials; **Sequence**; Support and scaffolds, Extension, Accommodations, Homework; Reflection; Notes. Each part is a level-2 heading over text the full width of the page.
- **The logo.** The school's mark, small at the right of the title, as in the syllabus: at most 96 by 38 pt, and nothing below moves when one is added.
- **Sequence.** A table of two columns under a strong rule, the one thing on the page a teacher looks for mid-lesson. On the left the clock range, the minutes and, in small grey, the grouping; on the right the phase's number and name in semibold ("2. Explore"), the body, then "Check for understanding:" in semibold before its text. A hairline divides one phase from the next, and a strong rule closes the run over the total. A phase of up to about twelve lines is never split across pages; a longer one breaks between lines. "Sequence" keeps with the first phase. The hairline is the `foot` of the phase above it, so it never opens a page, and the total is the last phase's (the kit's `rail-row`), so it never opens a page alone: a short last phase goes over with it whole; a long one, which breaks, sets it at the end of its column and makes its check, or else its body's last paragraph where that is short (240 characters or fewer), sticky, so those lines go over with it. A long last phase that ends in a long paragraph and no check can still leave the total under that paragraph's last two lines on a new page; Typst gives a paragraph no keep-with-next, and moving the whole paragraph would leave a page half empty.
- **Type and colour.** All black, with a grey for small words that name or count. Vollkorn SemiBold for the title; Fira Sans for the rest: 10.5 pt text, 12 pt semibold section headings, 9.5 pt facts, tables and running header. Tabular figures for minutes and clock times. The running header is one line, never scaled: the title first, then the date; where both do not fit the date goes, and where the title alone does not, it is cut at its last word break that fits and ends in an ellipsis (`maximal`).
- **Bodies.** A heading typed in a phase nests under it in the outline and prints as a semibold line at the body size (the kit's `written`); the Notes body does the same under Notes. A table typed in a body takes the kit's table look.
- **Little and a lot.** Unfilled sections print nothing, so a short plan (`minimal`) fills half a page and looks finished. The maximal fixture, every field at its cap and eight phases, keeps a running header (title, date, page), no phase split from its heading and no short phase split at all.
- **Materials** print as a tick list in two columns, read down, where more than three items each take at most two lines of half the column and the pair comes out shorter than one column; the split is the one that balances the columns' heights. Otherwise one column.
- **Standards** print in a table with the code in a fixed 96 pt column, semibold, breaking after its dots where it is long ("CCSS.MATH." / "CONTENT.8.F.B.5"), as printed standards lists set it, and after a hyphen only within a part too wide for the column, so a grade band such as "6-8" or "11-12" never parts.
- **Vocabulary.** One run, the terms joined by middle dots. Each dot stays on the line of the term before it, so no line starts on one.

## The blank

A **document**. The empty document and blank form print only the "Lesson plan" heading: no facts and no empty phase.

## Paper sizes

US Letter and A4, portrait, 1 in margins at the sides: office paper or a screen.

## Fonts and scripts

Latin, Greek and Cyrillic. Other scripts draw `typst::missing_glyph`; the main description says so, for every field. Tested with names: Greek "Ζωή Παπαδοπούλου-Νικολαΐδου" sets in both faces, the tonos with diaeresis included, and breaks after its hyphen in the facts; Cyrillic "Олена Шевченко-Коваленко" sets in both; Japanese "山田 太郎" draws empty boxes and the warning, as expected.

## Example content

"Who eats whom? Building a food web", Grade 5 life science, Period 3, Room 214, at the invented Birdorbs Elementary School, taught by Dana Okafor (`d.okafor@school.birdorbs.example`): 50 minutes from 9:05 on a Tuesday, in five 5E phases (Engage 5, Explore 15, Explain 12, Elaborate 12, Evaluate 6). Standards 5-LS2-1 and 5-PS3-1, summarised for the gallery. Students sort species cards from an invented salt marsh into a web, then predict the effect of losing one; an exit ticket checks it.

## The kit

This quill founds `kits/school/` with `syllabus`. The kit holds what both share: the typefaces, the type scale, the head (`title`, `facts`), the parts (`section`, `section-head`, `rail-row`), `outcomes`, `rows-table`, live `email` and `website` links, and the date patterns by paper. The clock arithmetic, the phases and the tick list stay in this quill. The person who teaches is `teacher` in both members, titled Instructor in the syllabus. A paper-form variant is not in 0.1.

## What Word cannot hold

Word keeps the facts and the sequence as tables, the standards table and the running header with its page count. It lets "Sequence" stand alone at a page's foot, since it does not keep a row with the next.

## Fields no click reaches

`paper`, which changes only the page's size and how dates and times read. `period_minutes` and `start_time` print only through computed text and are claimed by `qm.region` on the total, the header's range and each clock range.

## The example document

The engine builds the example from `Quill.yaml` with one card of each kind, so the example shows one phase, Explore. **Rows or cards** (the owner's fifth lesson): a phase stays a card. AUTHORING rule 9 makes a written part a card, and a phase is one: its body holds the steps as paragraphs and lists, which a row's richtext line cannot hold, and the teacher writes it as prose. Rows would let the example show five phases, at the cost of the phase's content; the showcase shows the five-phase lesson instead.

To make the one-phase example read as finished, as the gallery's preview: `period_minutes` has no example, so the foot reads "15 min  Total", not "Total for the 50-minute period · 35 minutes unplanned"; and the example's longest values are trimmed (standards summaries to a line, a two-line assessment, six vocabulary terms on one line, four materials in two pairs, a shorter Explore body) so the example stays short. `showcase.md` leads in the gallery: the whole 50-minute lesson with the school's mark, since the timetable is what a teacher would want the quill for.

## Fixtures

`minimal` (three phases, no period, no times), `maximal` (every field at length, eight phases, one unnamed, 90 minutes, a table in the Notes, the school's wide sign as its logo; a title with a hyphen before a digit, which the running header keeps; its four standards summarised in the gallery's own words, with codes up to `CCSS.ELA-LITERACY.WHST.6-8.1.B`, 30 characters, which breaks after its dots before its hyphens, as "CCSS.ELA-" / "LITERACY.WHST." / "6-8.1.B", so a grade band stays whole), `a4` (a longer form of the showcase's lesson on A4, from 13:05), `unplanned` (60 minutes with 35 planned, an untimed phase that stops the clock times) and `overrun` (58 minutes against 50: the total says 8 minutes over, and the render warns on `period_minutes`, as it should; that is the one note `npm run check` prints for a fixture).

## Sources

- https://csun.edu/science/ref/plans/lesson_design_hunter.html
- https://www.uky.edu/~jwi229/saas/5E.pdf
- https://k20center.ou.edu/wp-content/uploads/2020/02/5E-Lesson-Framework.pdf
- https://www.isbe.net/Documents/Understanding-by-Design-Teacher-Guide.pdf
- https://lincs.ed.gov/federal-initiatives/teal/guide/gradrelease
- https://soehs.ku.edu/sites/soehs/files/documents/student-life/field-experience/student-teaching/2023-Student-Teaching_Lesson-Plan-format.pdf
- https://www.uvu.edu/education/docs/mentors/v2lesson.plan.template.tips.2019.pdf
- https://www.oswego.edu/curriculum-and-instruction/sites/www.oswego.edu.curriculum-and-instruction/files/ced.lp_.template.sept15-1_1.pdf
- https://github.com/FAlthausen/Vollkorn-Typeface
- https://github.com/google/fonts/tree/main/ofl/firasans
