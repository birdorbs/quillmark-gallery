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
| `school` | object: `name` (max 80) | The shared organisation shape. |
| `phase` cards | `name` (text, max 40), `minutes` (integer?, min 1, max 240), `grouping` (enum `whole_class`, `small_groups`, `pairs`, `individual`), `check_for_understanding` (richtext line, max 200); body: what teacher and students do | A written part, so a card (rule 9). Untimed is a blank `minutes`, never 0, as with `period_minutes`. |
| body | richtext | Notes for a substitute or observer, under "Notes". |

A `datetime` would force a clock time on plans with no bell. Left out: stored start times and totals (computed), student names, and teacher and student columns (crowded, and poor read aloud).

## What the plate computes

- **Total**, at the foot of the sequence, as a sum stands under its addends: "50 min" in the rail's column of minutes, and beside it "Total for the 50-minute period"; over, "· 8 minutes over" and `qm.warn` on `period_minutes` ("The phases add to 58 minutes; the period is 50."); under, "· 25 minutes unplanned", no warning. With no period, "Total" alone; with no timed phase, no foot.
- **Clock times.** With `start_time`, the lesson's range (header) and each timed phase's (rail) up to the first untimed phase, as later ones would be guesses: 12-hour without a.m. or p.m. on `us_letter` ("1:05–1:17"), as US bell schedules are, 24-hour on `a4` ("13:05–13:17", "09:05"), as UK and European timetables are. A lesson running past midnight wraps to 0:00. An untimed phase prints no range. A `start_time` that is not `H:MM` or `HH:MM` within 0:00 to 23:59 warns and prints no times.
- **The lesson's span** in the header: start to start plus the period; with no period, start to the end of the phases where every phase is timed, else "From 9:05"; with a period and no start, "50 minutes".
- **Date** with its weekday: "Tue, Mar 9, 2027" on Letter, "Tue 9 Mar 2027" on A4, as in the syllabus.
- **Phase numbers**, counting only phases that print. A phase with no name, minutes, grouping, check or body prints nothing, so the blank form's empty card leaves no label; one with content but no name prints "Phase 2".

## Design

The idea is the **period ruler**: a bar under the header, the full text width (504 pt Letter, 487 pt A4), a segment per timed phase in proportion to its minutes, with the clock under each boundary, so the page answers "where should I be at 9:25?" from arm's length.

- **Page order.** School line (10 pt), title, header, ruler. Then the essential question, set as the page's `lead` in the serif since it is the line that goes on the board, Objectives, Standards, Assessment, Vocabulary, Materials; **Sequence** (the phases, then the total); Support and scaffolds, Extension, Accommodations, Homework; Reflection; Notes. Each label is a level-2 heading in the rail.
- **Header.** Two rows of label-over-value cells, 10 pt values, on the page's own grid: the rail, then two equal columns beside it, so the second column stands on the edge every section's text stands on. The rail holds when and who for: the date over the clock range (or "50 minutes"), then the grade. Beside it, teacher (name over email) and unit, then subject and section. Each column closes up its blank cells, and a column with none filled gives its place to the next. With no date the first cell is labelled Time over a clock range, or Length over "50 minutes". Measured in Fira Sans at 10 pt: running text sets 4.7 pt a character, an address 5.3 pt; "Wed, Sep 29, 2027" is 79 pt in the rail's 89, and a 30-character email 160 pt in the 190 (181 on A4) beside it. A 48-character email breaks after its `@` or before a dot onto a second line; a full subject, section or unit takes two.
- **Ruler rules.** It prints only when some phase has minutes. Its scale is the larger of the total and the period; a tick marks the bell. Unplanned minutes are an open outlined segment, drawn where the first untimed phase stands (that phase takes the open time, as the clock times stop there), else at the end. An overrun runs past the tick, hatched in the accent from the tick on. A label prints its phase's name and minutes ("EXPLORE · 15", 8.5 pt capitals) where it fits with 6 pt to spare, else its name ("ENGAGE"), else its number and minutes ("3 · 12"), else nothing; the rail carries it either way. A phase that runs past the tick and is too short before it for its label labels its hatched part instead, in the accent on a small white ground ("QUIZ · 10" in `overrun`), since that is the phase the eye goes to. White on accent and ink on tint are both 7.9:1. A 5-minute phase is 49 pt on A4 against a 23 pt need ("1 · 5" is 17 pt); a 3-minute one still labels, a 2-minute one does not. The bar and its tick are rectangles, so Word keeps them. The clock stands under each boundary at 8.5 pt, the two ends and the bell first, and one that would touch another is left out. It stops where the clock times stop, at the first untimed phase, and picks up only at the bell; with no start time there is none.
- **Print-honest.** Segments alternate accent and 40% tint with 1 pt white gaps, so a mono laser shows the divisions. The ruler repeats the rail, so it is a `pdf.artifact`.
- **Rail.** A 1.4 in (101 pt) column on every page; content takes the rest (`1fr`): 5.6 in on Letter, 5.37 in on A4, as in the syllabus. Rail headings set ragged in an 89 pt measure (12 pt kept clear of the column), two lines at most: in Fira Sans Semibold 11 pt "Accommodations" is 86 pt and fits one line, "Essential question" (92 pt) and "Support and scaffolds" (110 pt) take two. Parts are 20 pt apart. A part of up to about eight lines never breaks across a page; a longer one breaks between lines with two kept at each end of a paragraph.
- **Phase block.** Rail: the number at 14 pt Regular in the muted colour, in a 24 pt column that holds two digits, then the minutes (14 pt Semibold accent, tabular, "15 min" with "min" at 10 pt), so "10  2 min" never reads as one figure; the clock range under the minutes (10 pt muted). Content: the name as a level-3 heading in the serif, so phases bookmark under Sequence, the grouping after it on its baseline in 8.5 pt capitals ("SMALL GROUPS"), the body, then "Check for understanding:" in Semibold before its text; a phase with no body sets its check straight under the heading. A heading typed in a body nests under the phase in the outline and prints as a semibold line at the body size (the kit's `written`); the Notes body does the same under Notes. A table typed in a body takes the kit's table look: 10 pt, labels over a strong rule, hairlines between rows. A phase of up to about twelve lines is never split across pages, since a teacher glances at it mid-lesson; a longer one breaks between lines. "Sequence" heads its own rail row, kept with the first phase. A hairline divides one phase from the next, so the sequence reads as a timetable; it is the `foot` of the phase above it, so it never opens a page. A strong rule closes the run, over the total. The total is the last phase's `foot` (the kit's `rail-row`), so it never opens a page alone: a short last phase goes over with it whole; a long one, which breaks, sets it at the end of its column and makes its check, or else its body's last paragraph where that is short (240 characters or fewer), sticky, so those lines go over with it. A long last phase that ends in a long paragraph and no check can still leave the total under that paragraph's last two lines on a new page; Typst gives a paragraph no keep-with-next, and moving the whole paragraph would leave a page half empty.
- **Typefaces.** Vollkorn SemiBold for the 28 pt title, the 14 pt phase names and the essential question: a sturdy, warm book face, made for everyday reading, which suits a school. Fira Sans for the rest (Regular, Italic, Medium for labels, SemiBold, SemiBold Italic): a humanist sans clear at 8.5 pt, with tabular figures for minutes and clock times. No other quill or kit uses Vollkorn or this pairing; Fira Sans also sets the body of `kits/columns` (`resume_two_column`, `cover_letter`). Both SIL OFL, no Reserved Font Name, static TTF: Vollkorn from its own repository (Google Fonts carries only the variable font), Fira Sans from Google Fonts. Vollkorn sets `?` with a wide left side, so the kit closes the gap in its headings.
- **Type scale.** 28 pt title, twice the size of anything under it; the gallery's own lesson title fills the line on both papers. 14 pt phase names, essential question, rail minutes and their total. 11 pt body on 15 pt lines and Semibold accent rail headings: a size below the syllabus; measured in Fira Sans, 78 characters a line on Letter, 75 on A4. 10 pt header values, clock ranges, tables, school line. 8.5 pt tracked capitals for labels and running header. The running header is one line at that size, never scaled: the title first, then the date; where both do not fit the date goes (the page count already says which plan it is), and where the title alone does not, it is cut at its last word break that fits and ends in an ellipsis (`maximal` drops the date). The objectives stem prints once in italic.
- **Palette.** Near-black ink, one accent (chalkboard green, about `#1F5B4E`) and its 40% tint. Text clears 4.5:1.
- **Little and a lot.** Unfilled sections print nothing, so a short plan (`minimal`) fills half a page and looks finished. The five-phase lesson (the showcase) takes two pages on Letter. The maximal fixture, every field at its cap and eight phases, runs to four, with a running header (title, date, page), no phase split from its heading, no short phase split at all, the ruler on page one only.
- **Materials** print as a tick list in two columns, read down, where more than three items each take at most two lines of half the column and the pair comes out shorter than one column; the split is the one that balances the columns' heights. Otherwise one column.
- **Standards** print in a table with the code in a fixed 96 pt column, semibold, breaking after its dots where it is long ("CCSS.MATH." / "CONTENT.8.F.B.5"), as printed standards lists set it, and after a hyphen only within a part too wide for the column, so a grade band such as "6-8" or "11-12" never parts, so one long code does not push every summary aside.
- **Vocabulary.** One run, the terms joined by accent middle dots. Each dot stays on the line of the term before it, so no line starts on one. No term is boxed, because Word turns the spaces and hyphens of a box into U+00A0 and U+2011.

## The blank

A **document**. The empty document and blank form print only the "Lesson plan" heading: no date, ruler or empty phase.

## Paper sizes

US Letter and A4, portrait, 0.75 in margins: office paper or a screen.

## Fonts and scripts

Latin, Greek and Cyrillic. Other scripts draw `typst::missing_glyph`; the main description says so, for every field. Tested with names: Greek "Ζωή Παπαδοπούλου-Νικολαΐδου" sets in both faces, the tonos with diaeresis included, and breaks after its hyphen in a narrow section cell; Cyrillic "Олена Шевченко-Коваленко" sets in both; Japanese "山田 太郎" draws empty boxes and the warning, as expected.

## Example content

"Who eats whom? Building a food web", Grade 5 life science, Period 3, Room 214, at the invented Birdorbs Elementary School, taught by Dana Okafor (`d.okafor@school.birdorbs.example`): 50 minutes from 9:05 on a Tuesday, in five 5E phases (Engage 5, Explore 15, Explain 12, Elaborate 12, Evaluate 6). Standards 5-LS2-1 and 5-PS3-1, summarised for the gallery. Students sort species cards from an invented salt marsh into a web, then predict the effect of losing one; an exit ticket checks it.

## The kit

The owner approved a shared kit: this quill founds `kits/school/` with `syllabus`. The kit holds what both briefs share: the typefaces, palette, type scale, the rail (`section`, `section-head`, `rail-row`), the head (`school-line`, `title`, `facts`), `outcomes`, `rows-table`, the segmented `bar` (this quill's ruler, the syllabus's grading bar), live `email` and `website` links, and the date patterns by paper. The clock arithmetic, the phases and the tick list stay in this quill. The person who teaches is `teacher` in both members, titled Instructor in the syllabus. A paper-form variant is not in 0.1.

## What Word cannot hold

Word keeps the rail as a table, the header cells, the ruler with its tick, the standards table and the running header with its page count. An overrun's hatching becomes a picture (`docx::rasterized`, on `overrun` only). It shows Fira Sans Medium (the labels) as Regular (`docx::font_weight_flattened`), and lets "Sequence" stand alone at a page's foot, since it does not keep a row with the next.

## Fields no click reaches

`paper`, which changes only the page's size and how dates and times read. `period_minutes` and `start_time` print only through computed text and are claimed by `qm.region` on the total, the header's range and each clock range.

## The example document

The engine builds the example from `Quill.yaml` with one card of each kind, so the example shows one phase, Explore. **Rows or cards** (the owner's fifth lesson): a phase stays a card. AUTHORING rule 9 makes a written part a card, and a phase is one: its body holds the steps as paragraphs and lists, which a row's richtext line cannot hold, and the teacher writes it as prose. Rows would let the example show five phases, at the cost of the phase's content; the showcase shows the five-phase lesson instead.

To make the one-phase example read as finished, as the gallery's preview: `period_minutes` has no example, so the ruler is one whole "EXPLORE · 15" bar and the foot reads "15 min · Total", not "Total for the 50-minute period · 35 minutes unplanned"; and the example's longest values are trimmed (standards summaries to a line, a two-line assessment, six vocabulary terms on one line, four materials in two pairs, a shorter Explore body) so the Sequence, its phase and the total sit together on page 1. `showcase.md` leads in the gallery: the whole 50-minute lesson, two phases on its first page and three on its second, since the ruler and the timetable are what a teacher would want the quill for.

## Fixtures

`minimal` (three phases, no period, no times), `maximal` (every field at length, eight phases, one unnamed, 90 minutes, a table in the Notes; a title with a hyphen before a digit, which the running header keeps; its four standards summarised in the gallery's own words, with codes up to `CCSS.ELA-LITERACY.WHST.6-8.1.B`, 30 characters, which breaks after its dots before its hyphens, as "CCSS.ELA-" / "LITERACY.WHST." / "6-8.1.B", so a grade band stays whole), `a4` (a longer form of the showcase's lesson on A4, from 13:05), `unplanned` (60 minutes with 35 planned, an untimed phase that stops the clock times) and `overrun` (58 minutes against 50: the ruler runs past the tick, and the render warns on `period_minutes`, as it should; that is the one note `npm run check` prints for a fixture).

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
