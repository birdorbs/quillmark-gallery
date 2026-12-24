# timesheet 0.1.0: critic review, round 3

## Verdict

Ready to merge as it stands. The paper form is now one a business could print and a crew could use: the band has a proper line for each answer, the approver signs and prints a name on separate lines, named jobs stand in the grid, and there is somewhere to write a note. I rendered 248 random combinations of typed and blank fields on both papers, 140 forms and 108 filled timesheets. No form took a second page, no filled timesheet overprinted or lost a value, and every form that overprinted or fell under a quarter inch a row carried the warning. All five Should fix findings of round 2 are cured. What is left is at the form's edges: a job's detail line is dropped without a word, a long pair of addresses on Letter uses up the rows while three notes lines keep their full height, and a long list of named jobs prints over itself.

Counts: **Must fix 0, Should fix 3, Polish 4.** Kit: nothing new.

## Must fix

None.

## Should fix

1. **A job's `detail` is dropped on the form.** `plate.typ:151` inks `description` alone. `by_hand_full` with "Drawings and site checks" under each job prints no trace of it and gives no warning (`t/detail.pdf`; `check --regions` lists `jobs[0].detail` as unreachable). A row holding only a detail prints as an empty row (`t/detonly.pdf`). It is the one typed value the form loses that neither the help text nor the brief mentions; `rate` has both. Print it after the name in the muted grey, as `Café signage · Drawings and site checks`: one line inside `set-in`, so the size search still governs it (`t/try_detail.png`). Or say in the field's description that it prints once there are hours.
2. **On Letter, long addresses starve the rows while the notes keep three lines.** Take `by_hand_full`'s own sender and client and leave the rest blank, the plainest stack to print: ten rows of 0.23 in, under the quill's own quarter inch, and the warning (`t/S-1.png`). The fixture misses this because its typed note and named approver save the room. With the cast's names, a dated week and both titles, it starts at five client address lines, or four under a three-line sender; A4 never gets there (0.30 in at worst). The warning then says "Shorten this note" and opens a note that is blank. Give up a notes line before the rows go below `least-row`: with `note-lines = 2` the same page has no warning (`t/try_stack.png`). Word the message for what is there.
3. **A long list of named jobs prints over itself.** The schema allows 30 jobs and its help promises a form "with any jobs you name already on it". All of them go on one page, so twenty two-line names on Letter overlap each other and the rules (`t/s335-1.png`), and so does `maximal` with its hours removed, which is how someone would make next week's form (`t/maxblank.png`). The page warns, but AUTHORING asks that nothing overlap. With the cast's sender and client name, the rows stay at a quarter inch up to 13 jobs on Letter and 16 on A4. Past the count that fits, let the grid run to a second page at `least-row`, or state the limit in the help of `jobs`. Not tried.

## Polish

1. A note typed on the form takes all three ruled lines away (`by_hand_full.png`), so a business that prints house rules leaves the worker nowhere to write. Where the rows have room, keep a line or two under the typed note.
2. The brief says `by_hand_full` has "everything above the grid at its longest". Its worker has no name, and finding 2 shows it is not the tightest form. Blank its note and its approver, or add that case.
3. A business whose week starts on Sunday can print only a dated form that way; with `week_starting` blank the columns always run from Monday. The brief should say so. A setting is not worth a field.
4. Eleven detailed jobs on Letter leave one row, the total and the signatures on page 2, with 2.7 in of white at the foot of page 1 (`t/cap11-1.png`). This is the kit keeping the last row with its closing, and it is sound; I note it only because eleven jobs is an ordinary week.

## The form, as someone holding a pen

The band rules are 3.6 and 3.1 in long with about 0.28 in above them. The day cells are 0.54 in wide by 0.37 in high on the empty Letter blank (0.42 in on A4), enough for "11.75" by hand. Notes lines are 0.25 in apart. The approver's name line is 2.0 in with 0.3 in above it, and the date lines are 0.9 in. None is too short to write on. The grid is dark enough to print. A typed answer now sits level with its neighbours' rules.

## Earlier findings, retested

| Round 2 | Result | How tested |
| --- | --- | --- |
| Should 1, Word pushes the signatures to page 2 | Fixed | Through LibreOffice `blank`, `by_hand`, `by_hand_full` and every unwarned form in a sample of 26 stay on one page; the 12 that ran to two all carry the low-row warning |
| Should 2, one line for name and signature | Fixed | "Signature", then "Printed name" on its own rule, in the PDF and in Word |
| Should 3, jobs without hours | Fixed | Names print in the first rows; its detail does not (Should fix 1) |
| Should 4, approver's title without a name | Fixed | Form: "Printed name · Operations". Filled: "Name and signature · Director of Operations and Purchasing", which wraps cleanly |
| Should 5, nowhere for a note | Fixed | `blank.png`; see Should fix 2 and Polish 1 |
| Polish 1, 2, 5: narrow rules, floating headings, answers off the rules | Fixed | `blank.png`, `by_hand.png`, `by_hand_full.png` |
| Polish 3, no floor for the rows | Fixed | Warns below 18 pt, in all 55 such forms of the sweep |
| Polish 4, `rate` on the form | Fixed | "It prints once there are hours." |
| Polish 6, the bookkeeper surveying shops | Fixed | `a4` is Mara's |

Round 1's findings stay cured: total cells, a client without a name, 24 exactly, the missing-week warning, the running title.

## Claims checked

- Sums: 36.5 × 160 = 5,840.00; `maximal` 28.08 × 162.125 = 4,552.47; `a4` 33.5 × 85 = 2,847.50; `sunday` 32.25 + 6 = 38.25. 9 February 2026 is a Monday.
- The story: 5,840 plus 5.5% is 6,161.20, the statement's INV-2026-016, "Launch support, week of February 9". No contradiction with the siblings.
- "One width for all seven days": 7.25, 11.75, 23.75 and 0.33 in one week keep six equal steps of 45.1 pt. Capacity: ten detailed jobs on one Letter page, eleven on two.
- "Never adds a page" holds for any real address. Only thirty-line ones did it, and 22 paragraphs of note.
- Scripts: true as written. "Άννα" and "Έλλη" draw boxes beside a printed "Παπαδοπούλου"; Cyrillic and Japanese are boxes throughout, each with `typst::missing_glyph`; "Łukasz Żółć & Ærøskøbing Straße" is whole.
- What Word cannot hold: as listed, including a row of `maximal` split between pages 2 and 3.
- `npm run check -- timesheet`, on a scratch copy since this checkout has no `node_modules`, passes with only the notes the brief records.

## Renders looked at

All under `/home/claude/scratch/critic-timesheet-3/`.

- `out/`: the example at 110 and 200 ppi, the blank, all seven fixtures, every page; Word through LibreOffice for the example, blank, `by_hand`, `by_hand_full`, `minimal`, `maximal` and `unbroken`
- `t/`: `full_nonote`, `full_titles`, `filled_titles`, `cafe`, `named`, `tall`, `longnote`, `stack`, `cast_t`, `detail`, `cap10`, `cap11`, four scripts, `maxblank`; `try_*` from a scratch copy of the quill in `try/`
- `m/`: the 248 combinations, measured by script (pages, missing words, overlaps, row height, warnings); one looked at (`s3-35`). 44 of them went through Word by page count alone

Not done: the editor form (no Chromium, so judged from the schema and help text), a real print, and Word proper. No logo was tried.
