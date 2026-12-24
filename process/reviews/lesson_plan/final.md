# lesson_plan: final review

Must fix 0, Should fix 4, Polish 4. No earlier review file exists for this quill, so nothing could be checked for coming back.
Test documents: `/home/user/scratch/final/lesson_plan/ord.md` (Year 4 maths, A4), `awk.md` (long names, 29 Feb 23:30, untimed phase, table, footnote), `t1.md`.

## Must fix

None.

## Should fix

1. **A list typed in Reflection prints its hyphen, with no word of warning.** `awk.md`: `- Next time cut phase 2.` prints as "- Next time cut phase 2." while the same line in a phase body is a bullet. `reflection`, `assessment`, `support`, `extension` and `accommodations` are all `shape: lines`; a teacher will reach for a list in each. Say in the help that each line prints as typed and lists do not, or make the shape one that holds a list.
2. **A Markdown table in a phase or in Notes prints Typst's bare default**: a full black 1 pt grid (`awk.md`, phase 2), heavier than anything else on the page. The kit's `written` styles headings and lists but not tables. Give it the kit's own table look (hairlines, `size.small`). Kit: `kits/school`.
3. **A phase with only a grouping disappears silently** (`t1.md`: card 1, `grouping: pairs`; the page starts at "Z" numbered 1). The plate's `phases` skips a card on name, minutes, body and check, and does not look at `grouping`. Add it to the test: the blank card has no grouping, so the blank stays blank.
4. **The kit and the catalogue name a quill that does not exist.** `kits/school/kit.yaml`, its README and the head comment of `lib.typ` present `syllabus` as a member ("The quills in `kit.yaml`, `lesson_plan` and `syllabus`, share it"); `gallery.yaml` lists `syllabus`, and in the home section `menu` and `character_sheet`. None is under `quills/`. Drop them until they are built, or say they are planned.

## Polish

1. The example is an American school (Grade 7, NGSS codes, month-first dates) in British spelling: "colours", "labelled"; `maximal` has "Programme", "neighbour", "harbour", "centre", "grey".
2. `maximal`'s Notes say "skip the data-logger step in the Explore phase"; that lesson has no Explore phase (it is "Reading the gauge").
3. A footnote prints "¹The note." with no space after its number and an indent no other text has (`awk.md`, page 1). Kit.
4. `brief.md` still carries working notes as if open: "whether two kits may share a body face is the owner's call", "(round 1 fix, `fix-1/hostile/h8.md`)", "hostile `h6`". Those files are not in the repository.

## Checked and sound

- Every page of the example, blank and six fixtures, at 110 ppi: no overlap, clipping, stranded heading or total. Letter and A4 both hold.
- Every total and clock range recomputed: 50, 90, 45, 58 of 50 (8 over), 35 of 60 (25 unplanned), 43 of 45; 11:30 to 12:15 across midnight; ranges stop at the untimed phase. Weekdays right (9 Mar 2027 Tue, 29 Sep 2027 Wed, 19 Jan 2027 Tue, 13 Apr 2027 Tue, 2 Feb 2027 Tue, 29 Feb 2028 Tue).
- PDF text copies out as typed, CJK draws a box and warns as the description says.
- A start time of `9.05` warns on `start_time` with advice that works; overrun warns on `period_minutes`.
- Word: example and `ord.md` read as the same document, rail and ruler kept.
- Form order, labels and help: I filled both documents first time from the schema alone, apart from item 1 above.
- NGSS MS-LS2-3 and MS-LS2-4 summaries agree with the standards as I know them; the standards' own pages were not fetched.
- Provenance and fonts: every shipped face is used. `npm run check` passes, `npm run references` says same.

## For the page-design review

- The example shows one phase, so the period ruler, the quill's one idea, is a single solid bar in the preview; `five_e` is the page that sells it.
