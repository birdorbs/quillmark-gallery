# timesheet 0.1.0: final review

**Must fix 0, Should fix 0, Polish 1.**

## Must fix

None.

## Should fix

None.

## Polish

1. Hours typed with many decimals narrow the job column until ordinary words break inside themselves: in `awkward.md` "description" prints as "descripti / on" beside two days of six decimals. Thirds of an hour typed as 0.333333 do this. The help could ask for two decimals ("such as 1.5 or 0.33"); the brief already accepts the layout.

## What was checked

- Two new documents: a bank nurse's week from Sunday with no client and an unnamed approver (`ordinary.md`), and 28 long jobs from a Wednesday across the new year with six-decimal hours in rupees (`awkward.md`, A4, seven pages). No overlap or clipping; the days and dates are right.
- A week with no date, and a row with no job name (`noweek.md`): warns about the week and adds up to 22 hours and $880.00. A date that does not exist (February 30) is refused with a clear message.
- Example, blank and all eight fixtures, every page. The text of each PDF holds everything typed, apart from unsupported scripts, which warn.
- Sums by hand: example days 7, 7.5, 8, 8 and 6 make 36.5; times 160 is 5,840; `maximal`, 28.08 × 162.125 = 4,552.47; `a4`, 33.5 × 85 = 2,847.50; `awkward`, 626,039,550.25.
- Weekdays: February 9, March 9, March 30, April 6, May 4 and December 28, 2026 are Mondays; March 29 is a Sunday.
- The blank is a form a person can fill in; its cells and rules have room for a pen on screen. It was not printed.
- Word through LibreOffice for the example and the blank: one page each, signatures whole.
- Editor form: the table scrolls sideways past Friday, with an arrow; otherwise clear.
- Shared fields agree with the invoice in key, type and bounds.
- `provenance.yaml` is true. `npm run check` passes; `npm run references` says `same`.

## Against round 4

Its Should fix has not come back: `by_hand_long` carries two jobs, two empty rows and the total over with the signatures, and the worker's line asks for the name. Of its polish, seen settled: rows fill page 1 of a two-page form, named jobs leave two empty rows, and the help of `jobs` says how many fit on a page. One long job among short ones, and the dot before a detail that wraps, were not rendered again.

## For the page-design review

- None.
