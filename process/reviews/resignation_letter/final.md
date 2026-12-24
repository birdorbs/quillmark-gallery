# resignation_letter 0.1.0, final review

Counts: **Must fix 1, Should fix 0, Polish 2.** The example, blank, seven fixtures and two new letters were looked at, and fourteen small documents were read for their dates and warnings.

## Must fix

1. **A long email domain runs off the sheet, with no warning.** `from.email: bo@massachusettshistoricalpreservationtrust.example` (51 characters, the bound is 60) prints past the right edge of the paper and loses its end, on the line meant to reach the writer after they leave. Cause: `details` in `plate.typ` offers a break after `@` only; the 10 pt text makes the column hold fewer characters than the letter's. Let a word wider than the column break anywhere. Personal addresses are usually shorter, so this is rarer than in `letter`. Shown by `/home/user/scratch/final/resignation_letter/e/mail.md`.

## Should fix

None.

## Polish

1. **A telephone field with two numbers breaks inside the second**, "(401) 555-0182 or (401) / 555-0183" (`maximal`). Keep a number's parts together.
2. **`to.greeted_as` is titled "Greeting name"** here and has no title in `letter`, where the form shows "Greeted as". Use one.

## Dates, counted by script and compared with the page

| Date | Notice | Counted | Page |
| --- | --- | --- | --- |
| Oct 2, 2026 (example) | 2 weeks | Fri Oct 16 | same |
| Jan 31, 2027 | 1 month | Sun Feb 28 | same, says when the notice ends, warns |
| Aug 31, 2027 | 6 months | Tue Feb 29, 2028 | same |
| Dec 15, 2026 | 12 months | Wed Dec 15, 2027 | same |
| Aug 14, 2026 | 11 days | Tue Aug 25 | same |
| Aug 14, 2026 | 366 days | Sun Aug 15, 2027 | same, warns |
| Aug 15, 2026 | 2 weeks | Sat Aug 29 | same, warns; typed as the last day, prints and is silent |
| Nov 30, 2026 | 3 months, Feb 26 typed | Sun Feb 28, 2027 | takes the Friday, silent |

A later day, an earlier day, a day before the letter, a notice of 0 with a later day, and no notice at all each draw the warning the brief promises, on the right field, with advice that works. The `a4`, `disagrees`, `weekend`, `leaving_today` and `maximal` fixtures are right too. The way of counting is general knowledge, as the brief says; no statute was checked.

## What holds

Window and fold, measured: the address starts at 2.24 in on US Letter and 62.5 mm on A4, as in `letter`, and five and six lines end inside the window. `check` passes with the intended notes; references say `same`. Word opens as the same document. The form took me two minutes; "Leave blank to have it counted" is clear. Provenance and the catalogue line are true.

Earlier review: weekend days are no longer called working days; two days' notice while leaving today warns; a missing sender or recipient warns; the sender's name has its own size; the label no longer touches the date in Word. Nothing has come back.

## For the page-design review

- With no address, a minimal letter leaves a large gap between the names and "Resignation". It is the price of the window position.
