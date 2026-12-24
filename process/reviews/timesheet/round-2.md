# timesheet 0.1.0: critic review, round 2

## Verdict

Ready to merge as it stands: nothing on the page is wrong, broken or embarrassing. The paper form, the weaker half last time, is now a real form. It has a ruled grid with a cell for every total, dark enough to print, and it holds one page on both papers whatever is typed above it. All three Must fix findings of round 1 are cured, the arithmetic is right, and the week now agrees to the cent with the invoice the statement lists for it. What is left is about using the form. Exported to Word, any form with a business's name on it puts its signatures alone on a second page. The approver still prints a name and signs on one two-inch rule. A business that types its usual jobs gets no form at all, though the plate's comment says it would. An approver's title without a name vanishes in silence. And two inches of white paper on Letter, 2.6 on A4, stand where a note could be written. I tried a cure for each on scratch copies; every one is a few lines, and the example came out identical.

Counts: **Must fix 0, Should fix 5, Polish 6.** Kit, not counted: 1.

## Must fix

None.

## Should fix

1. **In Word, a prefilled form breaks before its signatures.** The brief sells this very use: fill in the business once and print a stack. Through LibreOffice, `by_hand`, `by_hand_full` and all eight documents of a sweep (both papers, client addresses of 2 and 5 lines, with and without a note) come to two pages, the second holding nothing but the two signatures (`h/w/bh-2.png`). Only the wholly empty blank stays on one. The form fills the PDF's page to the last point (`block(height: 1fr)`, `plate.typ:135`), so any line Word sets a hair taller pushes the foot over. "What Word cannot hold" does not mention it. Leave slack: with `v(2 * kit.unit)` after `signatures` in the `by-hand` branch, `by_hand`, `by_hand_full` and an A4 form with the cast's client all came to one page (`try/w/q2_*`). Word itself is untested; if the slack is not wanted, record the limit in the brief.
2. **The approver still has one line for two things.** `blank.png`, right of the foot, on both papers. "Name and signature" sits under a single rule 2.04 in long, shorter than the worker's 2.57. A printed name and a signature side by side in that space is a squeeze, and the approver, unlike the worker, has no line anywhere else. This is the caption round 1 suggested, and on paper it is not enough. `kit.signature` prints whatever content it is given as `name`, so a plate can add the line without touching the kit: when `by-hand` and `approval.name` is blank, pass "Signature", a short rule and "Printed name" (`try/blank.png`). For the worker, whose name is already on the band's rule or in print, "Signature" alone is enough.
3. **Job names without hours print neither a form nor a timesheet.** `plate.typ:32` says "With no hours typed the page is a form to fill in by hand"; line 33 tests `d.jobs.len() == 0`. Type "Café signage" and "Menu boards" with no hours, as any business printing sheets for a crew would, and the page shows two rows with no cells, "Hours 0", a Total of 0, and a warning to type the week (`h/prejobs.png`). One empty row, `{}`, does the same (`h/emptyrows.png`). The brief records "no jobs typed" but gives no reason. Make the code do what the comment says: test that every row's `hours` is `none`, and print the names that were typed in the first rows of the grid. It took two lines on the copy (`try/pre.png`); more than ten names needs `calc.max(blank-rows, d.jobs.len())`. Otherwise correct the comment, and say in the description of `jobs` that leaving it empty prints the form.
4. **An approver's title without a name is dropped.** `plate.typ:117`: with `approval.title: Operations` and no name, the word prints nowhere, on the form or on a filled page, and nothing warns (`h/blankname.png`, `h/notitle.png`). A stack of forms for whichever manager is on shift is exactly this case, and the name's own description invites it: "Leave blank to sign on an unnamed line." The worker's title got its fix in the band; this is the same fault at the foot. Print it under the line, as "Name and signature · Operations" or beside the caption of finding 2 (`try/bn.png`).
5. **The form has nowhere to write a note, and white paper where one would go.** `blank.png`, y 828 to 1038, 1.9 in; `h/blank_a4.png`, 2.6 in. The filled page has Notes, and the schema gives the reason for one ("what held a job up"), but the person with a pen gets none, and the gap reads as unfinished, most of all on A4. Three light rules under "Notes" fit beside ten full-height rows and finding 2's extra line on one Letter page (`try/blank.png`). When a note is typed, print it there as now.

## Polish

1. "Week of" and "Reference" get 1.04 in each to write in (`plate.typ:87`), while "Worked by" and "Client" get 2.77 in. "PO HL-2304" in ordinary handwriting fills it, and the field allows 32 characters. The Client rule also starts at x 411 and the approver's at 506, so the form's band has lost the one line the filled page keeps down its right half. On the form, take `kit.aside` for the right half: Worked by over Client on the left, Week of over Reference from that line. Not tried.
2. On a dated form JOB and HOURS float half way up the two-line day headings (`by_hand_full.png`, y 427 against 421 and 434), because the grid's `horizon` alignment reaches the header. The filled table tops them together. Align the header row to the top, or to the bottom so every label sits on the rule.
3. The rows have no floor. With every field near its longest and a three-line note they fall to 0.18 in (`h/worst.png`), too low to write in, and with about 530 words of house rules, or a shorter note under that longest band, they collapse to nothing with "Total" struck through (`h/longnote.png`, `h/worst_long.png`). Nothing warns. No ordinary document gets there; the cast's client with a note keeps rows near 0.4 in. A `qm.warn("$body", ..)` below about 0.25 in would do.
4. `rate` typed on a form does not print. The brief says so; the field's description does not, and a person filling the form in the app never reads the brief. Add "It prints once there are hours."
5. A typed answer on the form hangs from its label while its neighbours' rules sit 18 px lower (`by_hand.png`, "Harbor Light Coffee Co." at y 219 beside a rule at 237). Seat a one-line answer at the height of the rule. Open since round 1, and the brief gives no reason for it.
6. The `a4` fixture has Theo Okafor surveying shop signs. In the cast he keeps the accounts. Mara, or someone new, would do.

## Kit

1. In Word, `foot`'s accent rule can land directly under the last line of a note and read as an underline: "cost" on the last page of `maximal` (`docx/max-3.png`). The brief records that the rule "sits close". A little space above it that survives the export would cure it for every member.

## Earlier findings, retested

| Round 1 | Result | How tested |
| --- | --- | --- |
| Must 1, no cells for totals | Fixed | `blank.png`: a full-height Total row with eight cells and a closing rule |
| Must 2, second page with an ordinary client | Fixed in the PDF; not in Word | Eight-document sweep, `by_hand_full` on both papers and every field near its longest: all one page. Word: Should fix 1 |
| Must 3, client without a name dropped | Fixed | `h/noname.png` prints the attention and address |
| Should 1, warning at exactly 24 | Fixed | 4.4 + 11.8 + 7.8 prints 24 and no warning; 24.123456 and 26 still warn |
| Should 2, unequal columns | Fixed | 7.25 and 11.75 in one week keep seven equal steps; only `unbroken`'s six decimals widen their own days, as the brief says |
| Should 3, a week billed nowhere | Fixed | 36.5 × $160 = $5,840.00, plus 5.5% = $6,161.20, the statement's INV-2026-016, "Launch support, week of February 9" |
| Should 4, one line for name and signature | Relabelled, not cured | Should fix 2 |
| Should 5, faint grid | Fixed | `palette.muted` at 0.5 pt, 6.1 to 1 on white by calculation |
| Should 6, no order number on the form | Fixed; narrow | "Reference" has a rule; Polish 1 |
| Should 7, title without a name | Fixed for the worker, open for the approver | `by_hand_full.png`; Should fix 4 |
| Should 8, no week, no warning | Fixed | `h/prejobs` warns at `week_starting` |
| Should 9, anonymous second page | Fixed | `h/n11-2.png`: "Mara, week of Feb 9, 2026" at head and foot |
| Polish 1, 2, 6, 7 | Fixed | Headings centred; Saturday's written 0 totals 0 (`sunday.png`); note reworded; plate names |
| Polish 3, answers off the rules' baseline | Open | Polish 5 |
| Polish 4, rate dropped on the form | Recorded in the brief | Polish 4 |
| Polish 5, Word grid and capacity | Fixed | The grid is a real table in Word; ten detailed jobs fit one Letter page and eleven take two, as the brief says |

## Claims checked

- Sums by hand: days 7 + 7.5 + 8 + 8 + 6 and jobs 10.5 + 10 + 6.5 + 7.5 + 2 both make 36.5. `maximal`: 28.08 × 162.125 = 4,552.47. `a4`: 33.5 × 85 = 2,847.50.
- Dates: 9 February 2026 is a Monday, 29 March a Sunday, 28 February a Saturday. The columns turn with each, and run across the end of a month and a year.
- The story: PO HL-2304 is also the packing slip's; Mara and Dana hold the same titles as on the purchase order. The printed boards and cards are billed on INV-2026-019, the hours on INV-2026-016. I found no contradiction in the example.
- Scripts: the brief is true. Greek prints in a fallback face with no semibold; Cyrillic and Japanese draw empty boxes and warn; "Łukasz Żółć & Ærøskøbing Straße" is whole.
- Typed values: no format or private-use character in the PDF text of the example, `unbroken` or `h/worst`. In Word the 71-character part number and the long reference are each one unbroken string.
- Long names: a 78-character worker, a 75-character client and a 60-character sender wrap at full size and never shrink.
- `npm run check -- timesheet` passes with only the notes the brief records. References say `same`, the preview is identical to the example, and the kit copy matches the kit.

## Renders looked at

All under `/home/claude/scratch/critic-timesheet-2/`.

- Example and blank at 110 and 200 ppi; the blank on A4 (`h/blank_a4`); all seven fixtures at 110, every page
- `h/`: `full_a4`, `worst`, `worst_a4`, `worst_long`, `longnote`, `mednote`, `blankname`, `ex_none`, `prejobs`, `emptyrows`, `emptyrow`, `zeros`, `noname`, `notitle`, `names`, `greek`, `huge`, `money`, `leadweek`, `detail`, `n11`, `noname110`; `one`, `n12`, `n13` and the sweep `sw_*` rendered but counted only
- Word through LibreOffice: example, blank, `by_hand`, `by_hand_full`, `maximal` (pages 1 and 3), one A4 form; the rest by page count
- `try/`: a scratch copy with the changes named above, on the blank and two documents

Not done: the editor form (no Chromium, so judged from the schema, the field order and the help text), a real print, and Word proper.
