# timesheet 0.1.0: critic review, round 1

## Verdict

The filled page is good: the week reads as a shape, the totals close both edges, the arithmetic is right, and it is plainly a sibling of the invoice. As an exemplar it is not ready, because its own distinguishing feature, the paper form, is the weaker half. The blank gives the writer no cells to write the daily totals in, though the brief says the totals matter most, and an ordinary client address pushes the form onto a second page holding one row and the signatures. On either page, a client typed without a name vanishes with no warning. Behind those sit a false "more than 24 hours" warning, day columns that stop being equal as soon as someone works a quarter hour, and a week's bill of $5,840 that no other document in the kit knows about. All are small changes to the plate or the example. None needs a redesign or a kit change.

Counts: **Must fix 3, Should fix 9, Polish 7.** Kit, not counted: 3.

## Must fix

1. **The blank has nowhere to write the totals.** `blank.png`, y 821 to 850; `plate.typ:83`. The verticals stop dead at the strong rule. Under it stands the word "Total" and then white paper: no cell for any day, none for the week, no rule beneath. The row is also about 22 pt tall where the rows above it are 37. This is the one row every hand-filled timesheet needs, and it is where the approver looks. When `by-hand`, let `summary` carry cells like the rows': the same `blank-row` height, the same `divider`, and a closing rule. If `summary` cannot be ruled below, draw the Total as an eleventh row of the form.
2. **The form spills onto a second page with an ordinary client.** `blank-rows = 10` is fixed (`plate.typ:8`), so whatever is prefilled above the table pushes the last row, the total and both signatures over. `h/b2_a4long` shows it: nine rows on page 1 under an inch of nothing, then page 2 with one empty row and the signatures. I swept a US Letter form with the cast's sender, a dated week, a client with an attention line, and 2 to 5 address lines:

   | Client address | Bare | With a note | With worker and approver titled | Both |
   | --- | --- | --- | --- | --- |
   | 2 lines | 1 page | 1 | 1 | 1 |
   | 3 lines | 1 | 1 | 1 | **2** |
   | 4 lines | 1 | **2** | **2** | **2** |
   | 5 lines | **2** | **2** | **2** | **2** |

   A4 held one page in all sixteen. The brief sells this very use ("fill in its own name once and print a stack"), and a stack of two-page forms is waste. Either count the rows from the room left, or print only the client's name on the form, which is all a person filling it in needs, and lower the count until the worst case fits. Add a fixture with a five-line client and a note: `by_hand` has a name alone, so it cannot catch this.
3. **A client without a name is dropped in silence.** `plate.typ:60` prints the client only `if d.bill_to.name != ""`. With `attention: Dana Whitfield, Operations` and an address but no name, a filled timesheet prints no client at all (`h/g1.png`), and the form prints an empty "Client" rule as though nothing had been typed (`h/b4_title`, attention only). `check --strict` passes both. No other sibling can do this: `kit.party` is already `none` when everything is blank. Pass `kit.party(d.bill_to)` with no guard, as the README's first blank-form habit says, and let `answer` draw its rule where `printed == none` instead of comparing the body with `none` and `[]`. I tried both changes on a scratch copy: the client prints, and the blank is unchanged (`try/m.png`).

## Should fix

1. **The 24-hour warning fires on exactly 24.** `plate.typ:35` compares the raw float. Monday hours of 4.4, 11.8 and 7.8 print a total of 24 and warn "Mon adds up to more than 24 hours." (`h/f1`). In tenths of an hour there are 200 such ordered triples of up to 12 hours each. Compare a rounded sum, such as `calc.round(worked(key), digits: 6) > 24`.
2. **The seven columns are equal only for whole and half hours.** The brief says they "stand in equal narrow columns" so that a gap shows as a shape. `day-column` is 0.48 in, 34.6 pt, and the kit adds 18 pt to the widest cell, so a total of 7.25 needs 38.1 pt and 11.75 needs 44.1 (computed from Figtree SemiBold). Quarter hours are the commonest increment on a timesheet. In `h/h1_110.png` the steps between columns run from 53 to 67 px, and `sunday.png` and `maximal-1.png` show it too. At 0.54 in 8.25 fits, tried on a copy with `sunday`, and the job column keeps about 2.4 in; the hand-written cells gain as well. For 11.75 and up, take one width for all seven from the widest cell.
3. **The example bills $5,840 that the kit's own statement never charges.** 36.5 h at $160 under PO HL-2304 agrees with the order in `design/purchase_order/fixtures/services.md`, which bills hours as worked, due on receipt. But the statement of account for 1 January to 31 March lists only INV-2026-016, "Café photography", $2,480.00, and INV-2026-019, "Launch signage and menu boards", $3,692.50, which is $3,500 plus 5.5% tax. This week alone with tax is $6,161.20. The menu boards also have two prices and two orders: quoted at a fixed $180 a board, shipped against PO HL-2291 on the packing slip, and here worked by the hour under HL-2304. Settle it once: leave menu boards out of this week and make the statement's later invoice hold these hours, or change the hours and jobs here to come to what it bills. Add HL-2304 to `kit.yaml`'s cast if it stays.
4. **On paper, the approver has one line for two things.** The rule to sign on is captioned "Name" (`blank.png`, y 1134), and there is no other place for a printed name, so the form collects either an unreadable signature or a name with no signature. The worker at least has the line in the band. `kit.signature` takes `labels`: pass `labels: (name: "Signature")` for the worker when `by-hand`, and "Signature and printed name" for the approver.
5. **The form's grid is drawn in the kit's faintest line.** The verticals (`plate.typ:28`) and the row rules are `rule.light`, 0.5 pt at `#d6cfc1`: a contrast of 1.55 to 1 with white paper. On a filled table that is a pleasant hairline. On a form the lines are the content, and an office laser has to screen a grey that light into sparse dots. AUTHORING asks for a page that is print-honest. Draw the verticals in `kit.rule.signature`, or 0.5 pt of `palette.muted`, and lay a row rule of the same stroke in each cell by hand. Not tested on a real printer.
6. **The form cannot take an order number or a timesheet number.** `answer` serves the worker, the client and the week; `reference` stays a plain `fact` (`plate.typ:63`) and disappears when blank. The client's accounts desk needs the order number more than anything except the hours, and the sheet that is filled in by hand is the one that cannot carry it. There is room under "Week of" for `answer("Reference", ..)`.
7. **Half a name leaves no line to write the other half.** On the form, a `worker.title` with no `worker.name` prints "Principal" alone under "Worked by", and again under the signature, with no rule for the name in either the band or the caption (`h/b4_title`). Someone printing a stack for all their roasters will type exactly that. Draw the rule in the band whenever the name is blank, with the title under it.
8. **A filled timesheet can go out with no week on it.** Hours without `week_starting` print undated columns, no "Week of" and no date anywhere on the page (`h/h3_nodate`), and nothing warns. A signed record of hours that does not say when is worthless. Keep the field optional, for the form, and call `qm.warn("week_starting", ..)` when there are jobs and no date.
9. **Page 2 of an unnumbered timesheet does not say whose it is.** The number is optional and the description invites leaving it blank; the running head and foot then read "Timesheet" and no more (`h/nonum-2`). Two such second pages from one studio in one week differ only by the name under the signature, and neither gives a month. Put the worker and the week in `running-title`: "Mara Lindqvist, week of Feb 9, 2026".

## Polish

1. The form's headings are right-aligned for figures and end on the cell's right line; the last letter of MON and WED stands over it (200 ppi crop, `h/c1.png`). Centre them over the cells when `by-hand`.
2. A written 0 prints in its cell and its day's total stays blank (`sunday.png`, Saturday), because `summary` tests `> 0`. The brief makes a point of a written 0 being an answer. Test for whether any row has a value that day.
3. In `by_hand.png` the filled client hangs from its label while the rules beside it sit 18 px lower, so the band's three answers share no baseline. Give a filled answer the height of the rule and seat its last line on it when it is one line.
4. A rate typed on the form is dropped (`h/b1_full`), though the brief says what the writer has filled prints in its place. Print a line for it, or correct the brief.
5. The brief says everything but three items is Word's own. The blank's grid is not: its verticals are 84 floating drawings laid over the table. They land well in LibreOffice, but they will not follow a row someone resizes. Say so. It also has no line on capacity: with the example's furniture I measured 10 jobs with a detail line on one Letter page, and 11 to 30 on two.
6. "Weekly review with Dana" has an hour on Monday and another on Friday. "Friday's posts wait on the menu photographs" sits beside five hours of Launch posts on that Friday; a reader cannot tell whether Friday is when they were made or when they go out. "The posts due on Friday are waiting for ..." would settle it.
7. Plate: `#let heading(i)` shadows Typst's own `heading`; `day-heading` would not. `divider` knows the kit's private row inset as the bare numbers 1.25 and 2.5; give it a name once.

I found nothing wrong in the schema beyond the above. The day keys are unambiguous, `number?` is right, the shared fields match the invoice's in name and bounds, and the descriptions would let a model fill the grid first time. The `Mon` to `Sun` titles are what the table's headings need. Provenance is complete.

## Kit

1. In Word, the rule over the total touches "Total · USD" (`w/mw.png`, first and third pages). Seen through LibreOffice only.
2. `summary` accepts cells but no height and no closing rule, which is why a form cannot rule its Total row the easy way. An optional parameter would do.
3. `signature` with a title and no name prints the title as the caption and drops "Name", so no one is told to write a name (Should fix 7). A plate can avoid it only by withholding the title.

## Claims checked

- Sums by hand: days 7 + 7.5 + 8 + 8 + 6 = 36.5, and jobs 10.5 + 10 + 6.5 + 7.5 + 2 = 36.5; × $160 = $5,840.00. `maximal` 28.08 × 162.125 = 4,552.47. `a4` 33.5 × 85 = 2,847.50. `h1` 62.75 × 95.5 = 5,992.625, printed 5,992.63.
- Dates: 9 February 2026 is a Monday, 29 March a Sunday, 26 December a Saturday. The columns turn with them, and across the month and the year.
- Scripts: the brief is true. Greek prints from Noto Sans Math (named by `pdffonts`) with no semibold, Cyrillic and Japanese draw empty boxes with `typst::missing_glyph`, and "Łukasz Żółć & Ærøskøbing Straße" is whole.
- Long tokens: no invisible character in the PDF's text or the Word file; the 71-character part number is one unbroken string in the Word file.
- Long names: an 80-character worker and a 58-character sender wrap at full size, in the band and under the signature.
- `npm run check -- timesheet` passes with only the notes the brief records; references say `same`; the preview is identical to the example.

## Renders looked at

All under `/home/claude/scratch/critic-timesheet-1/`.

- Example at 110 and 200 ppi; the blank at 110, with two crops at 200; all six fixtures, every page
- `h/`: `b1_full`, `b2_a4long`, `b3_worker`, `b4_title`, `logo` (forms, prefilled); `h1_quarters`, `h2_float`, `h3_nodate`, `h4_empty`, `h5_long`, `h6_wordless`, `f1`, `g1`, `nonum`, `scripts`
- Sweep `s01` to `s30` by page count, with 10, 11, 12, 28, 29 and 30 looked at; form sweep `p_*` (32 documents) by page count only
- Word through LibreOffice: example, blank, `unbroken`
- `try/`: a scratch copy of the quill with the changes named in Must fix 3 and Should fix 2, blank and two documents

Not done: the editor form (no Chromium here, so judged from the schema and field order), a real print, and Word proper.
