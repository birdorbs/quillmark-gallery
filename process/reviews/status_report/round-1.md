# status_report, round 1

## Verdict

Close to excellent, not yet shippable. The example passes the five-second read: "At risk", the reason and the workstream count land before anything else, and in greyscale every state still has its word and its shape. The arithmetic in the example and in the brief is right, periods across a month and a year end print correctly, and nothing overlaps on the six-page maximal. What fails is in the computed detail a sponsor would act on. A due date can print without its year when it belongs to another year. A measure whose unit is typed as "percent" reports a change that is mathematically false, and money typed as "$M" or "US$" prints with the sign on the wrong side. The strip of admin facts also sits between "is it all right" and "what do you need from me", which contradicts the brief's own reading order.

## Must fix

1. **A year is dropped from dates that are ambiguous.** `plate.typ:92` hides the year for any date within 300 days of `issued`. On a report issued January 8, 2027, a workstream finished 2026-03-20 prints "Mar 20", which reads as ten weeks ahead, and one due 2027-10-25 prints "Oct 25", which could as well be last October's. Seen on `h/hostile.png`, rows 1 and 2. The comment on line 90 claims the opposite. A day is unambiguous only within about half a year. Use 180 days or fewer, or print the year whenever the date's year differs from the issue year and it is not within the next few months. The same rule serves `decisions`, where a wrong year costs most.

2. **Unit "percent" prints a false change.** From 5 to 6 with unit `percent` gives "+1 percent from 5 percent"; the rise is one point, or 20 percent. Only the literal `%` is handled (`plate.typ:147`, `176`). A stranger or a model will type `percent`, `pct` or ` %`. Normalise those to `%`, and tell the writer in the `unit` description to use `%`.

3. **Money in any form but a lone sign prints wrong.** `is-currency` (`plate.typ:143`) matches exactly one `\p{Sc}` character. `$M` prints "1.4 $M" and `US$` prints "1,350 US$ / +150 US$ from 1,200 US$". Budget in millions is among the commonest measures on a status report, and the field help promises that "a currency sign prints before the number". Split the unit into a leading currency part (`US$`, `CA$`, `€`) and a scale suffix (`k`, `M`, `bn`), and print "$1.4M" and "US$1,350". `first-report` should carry one of each.

## Should fix

4. **The admin strip interrupts the read.** Reported by, Prepared for and Issued stand between the banner and Decisions needed (`plate.typ:98-111`). The brief orders the page "is it all right, why not, what do you need from me". With three or more authors the gap grows to a whole list, pushing the first decision to the foot of page 1 of `maximal`. Put the facts above the banner, or at the foot of the page, and let Decisions follow the reason directly.

5. **Decisions look like every other table.** The one part that asks the reader for something has the same grey label and the same hairlines as Risks. Give it one mark of its own, such as the accent on its label or on the "By" column, or a line in the banner: "2 decisions needed, the first by December 18". That line would complete the five-second read.

6. **In greyscale, trouble does not stand out in the table.** The four tones are close in weight: contrast on white is 5.7 for at risk, 5.8 for on track, 6.5 for off track and 8.1 for done. In grey, "At risk" is the palest state and "Done" the darkest, the reverse of what matters. Words and shapes save the meaning, but not the scan. Set off track (and perhaps at risk) as a solid pill with white text, or outline the good states instead. This is a plate choice about how the row is drawn; the frozen `pill` need not change.

7. **Blank rows leave debris.** A highlight added and not yet typed leaves a stray "Highlights" label with nothing under it (`plate.typ:208` tests the array length, not its contents). A blank decision, workstream or risk draws an empty table row, and a table of only blank rows prints its headings. See `h/w20-2.png` and `h/w20-1.png`. The form creates exactly these states at each "+ Add". Filter all five arrays the way `metrics` already is.

8. **A workstream with no health vanishes from the count.** Three rows, two with a health, prints "1 on track, 1 done". The sponsor is not told that one was never rated. Add a "1 not stated" line, or warn at the blank `health`.

9. **The count disappears when there is no overall health or summary.** `banner` is drawn only for those two (`plate.typ:54`), so a report with rated workstreams alone loses it, although the `workstreams` description promises it. `previous_health` is silently dropped in the same case. Warn on `health` when `previous_health` or a rated workstream exists without it.

10. **The verdict drops to its own line in an uneven way.** "better" and "worse" sit beside short figures and under long ones, pushing the change line down for the whole row: "Overrun" and "Huge" in `h/hostile.png`, and columns 1 and 3 of every row in `maximal` page 4. Lift the verdict out of the figure's line and put it at the start of the change line ("worse, +150 from 1,200"), where every column has room.

11. **The body runs too wide.** Its 11 pt serif is set across the full 6.8 in, about 95 characters, as in `first-report` under "How we will retire the old processor". The kit chose 5.2 in for 72. Constrain `kit.sections(d)` (`plate.typ:222`) to `kit.text-width`.

12. **A backwards period still prints as a range.** With the dates swapped, the page says "January 8, 2027 – December 28, 2026" in the subtitle and in every running header. The warning is right, but the export can go out. Print the end alone, or the two in order, beside the warning.

13. **`previous` alone reads as a current value.** With `current` missing, "Missing current" shows an empty figure and "Was 12 riders", with no warning; a measure with only a name prints a bare label. Print an en dash in the figure's place and warn at `current`.

## Polish

14. "+1 pts": the singular should be "+1 pt". The change is also rounded to the values' places, so tiny values print "from 0.000000 s"; harmless, but a value that rounds to zero could be warned.
15. Measures with a two-to-four-line name push their figure down while a one-line neighbour's label stays at the top, leaving a hole (`maximal` page 4). Align the labels to the bottom of their row.
16. In `maximal` the "Where it stands" column gets barely more width than "Workstream", in spite of 3.3fr to 1.1fr, and notes run to eleven lines. The kit's fitting gives way to the natural widths of long owner names. Worth trying a cap on the Owner column.
17. "Reported by" is a label in the form and on the page, but the key is `authors`, which is right; say in the description that up to two print in the strip and more get a list.
18. `better` as a key reads oddly to a model filling JSON: `better: lower`. The description rescues it. `better_when`, matching its own title, would need none.
19. In the example, "Location feed" is off track with a due date of December 11, the day of issue, while "Next" plans the fix for December 16. A reader wonders what the new date is. Say it in the note.

## The kit functions

- `labelled` is sound: its label stays with its table across pages, and blank content prints nothing. It cannot see through a list of blank points; that is finding 7, for the plate.
- `date-span` is right for the same day, one month, two months, across a year end (December 28, 2026 – January 8, 2027; December 31, 2026 – January 1, 2027) and either end alone. It has no opinion on a reversed pair; the README should say the caller must check.

## Checks that passed

`npm run check -- status_report` passes with the one `paper` note. Hand-checked: −0.6, −0.5, −1 and +14 in the example; 42 × $640 = $26,880; the December 18, February 12 and March 12 chain. Zero to zero gives "No change" and no verdict; zero in either place counts as an answer; negatives use a true minus before the sign; a missing previous prints no change; 0.1 to 0.3 shows no float dust. Provenance is complete and true, contact details are fictional, and the blank form is sound. The Word file reads as the same page. The form's order and labels are good.

Rows out of a script the fonts lack (Chinese, "Ⅱ") print empty boxes, with an engine warning; that is the kit's known limit.

## Renders looked at

Example at 110 and 200 ppi, and in greyscale; blank; `minimal`, `first-report`, `done`, `a4`, `maximal` pages 1-6; Word through LibreOffice; the form in full; and my own `hostile`, `onlyws` (reversed period, no health), `grey` (all four states), `h-on_track`, `h-done` and `w20` (twenty workstreams, blank rows), all under `/home/user/scratch/status_report/critic/`.
