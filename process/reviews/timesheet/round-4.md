# timesheet 0.1.0: critic review, round 4 (the form to be filled in by hand)

## Verdict

The change does what it set out to do, and introduces one weakness of its own. Named jobs no longer print over each other: across 81 forms (0 to 40 jobs, short and long names, with and without a long note, both papers) nothing overlaps, nothing is clipped, rows stay at a quarter inch, and the detail now prints. A form of up to 17 jobs on Letter or 20 on A4 is one good page. Beyond that the grid stays on page 1 and the signatures go to page 2 alone, on a sheet that names neither the worker nor the hours being signed for. That is worth curing before release; the rest is small.

Counts: **Must fix 0, Should fix 1, Polish 5.** Scope: the by-hand form only.

## Should fix

1. **The signatures strand on a page of their own.** `plate.typ`, in the branch "Too much for even rows", sets the grid first and then an unbreakable block of notes and signatures. When that block does not fit, page 1 holds every job and the total, and page 2 holds only the notes and two lines to sign. The quill's own fixture `by_hand_long` shows it, as do 20 jobs on Letter (`A.png`) and 30 long ones (`B.png`, where page 4 is only signatures). An approver signs a loose sheet headed "Lumen & Pine Studio, Week of Apr 6, 2026", with no worker and no total. The filled timesheet does not do this: the kit keeps its last row with the closing. It starts at these counts of one-line jobs, with no note:

   | | Two pages from | Total still on page 1 until |
   | --- | --- | --- |
   | Letter, short addresses | 18 | past 25 |
   | Letter, longest addresses | 13 | 22 |
   | A4, short addresses | 21 | past 25 |
   | A4, longest addresses | 16 | 24 |

   Carry the last few rows and the total over with the signatures: when the closing does not fit, break the grid so that at least two jobs and the total stand above it under the repeated heading. If that is too much machinery, repeat "Worked by" with its rule and a "Total hours" cell above the signatures on page 2.

## Polish

1. **Once a form takes two pages, its rows stay at the minimum although page 1 has room.** Ten short jobs, or none at all, with the longest addresses and an eight-line note leave about 3 in of white under quarter-inch rows (`us_10_short_n_f`, `us_0_short_n_f`). Let the rows take the height page 1 has left, up to `blank-row`. That much note is rare, hence polish.
2. **Ten named jobs or more leave no empty row.** The spare rows are what is left of ten, so a crew with ten jobs on the sheet has nowhere to write the eleventh. Use `max(blank-rows, jobs + 2)` where the page has room; ten named jobs on Letter have rows of about 0.3 in to spare from.
3. **One long job shrinks every row.** A single job with a long detail (`us_1_long_s`) drops all nine empty rows to a quarter inch and leaves about 0.6 in unused under the signatures. Share the leftover among the empty rows.
4. When the detail starts a new line, the dot stays behind at the end of the name ("wholesale roastery 1 ·"). Put it with the detail, or drop it at a break.
5. The help of `jobs` allows 30 and promises a form with them on it, but says nothing of the second page. One clause would do: "about seventeen fit on one page". Forty jobs render whole, with the engine's own message about the limit of 30.

## Room to write

| | Row height | Verdict |
| --- | --- | --- |
| Blank, Letter | 0.37 in | comfortable |
| 0 or 10 short jobs, short addresses, Letter | about 0.33 in | good |
| 20 short jobs, one page of A4 | about 0.27 in | tight, usable; no notes lines are left |
| Any two-page form | 0.25 in at least | the floor; usable with a fine pen |

A day's cell is 0.54 in wide throughout, enough for "11.75". The band's rules and the signature lines are untouched by the change and still sound. The approver's printed name keeps its own line in every case, and an approver already named prints under the line instead.

## Round 3, retested

| Finding | Result |
| --- | --- |
| Should 1, a job's detail dropped | Fixed; prints after the name in grey |
| Should 2, long addresses starve the rows | Fixed; the notes lines give way first, and `by_hand_full` has even rows and no warning |
| Should 3, a long list prints over itself | Fixed; but see Should fix 1 |
| Polish 1, a typed note removes the ruled lines | Fixed; two lines stay under it where there is room |
| Polish 3, a blank week always runs from Monday | Stated in the brief, as asked |

A week from Sunday (`blankweek_sun`, and every form with the longest addresses) puts Sunday first with the right dates: 5 April 2026 is a Sunday. `npm run check -- timesheet` passes with the notes the brief records. In Word, through LibreOffice, the blank, ten jobs and `by_hand_long` keep the page counts of the PDF, and the signatures stay whole.

## Renders looked at

Under `/home/user/scratch/timesheet/critic/`: `blank`, `by_hand`, `by_hand_full`, `by_hand_long`, `us_20_short_s`, `us_20_short_n_s`, `us_0_short_n_f`, `us_0_short_n_s`, `us_1_long_s`, `us_1_long_n_s`, `us_10_short_s`, `us_10_short_f`, `us_10_short_n_f`, `us_10_long_s`, `us_30_long_s`, `a4_20_short_s`, `a4_10_short_n_s`, `blankweek_sun` and three Word files (contact sheets `A` to `D` and `W`). The rest of the 81 were measured by script for pages, overlapping text and warnings, not looked at. Not done: a real print filled in with a pen, and the editor form. The filled timesheet was not reviewed again.
