# offer_letter 0.1.0, round 1

**Verdict: not good enough to ship yet, because the letter can promise things that are not true.** The design is right: a letter first, a ledger of terms second, both signatures on one page with the sentence that asks for them, and at-will never printed unasked. For an ordinary open-ended salaried job every figure and sentence is sound. But a two-week job says a monthly payday comes to about $4,983, a seasonal job with no end date is shown a full year's earnings, an hourly rate can be printed rounded while the sums use the unrounded one, and a letter with no candidate name asks for a signature on a form that is not there. The at-will sentence with an end date is hard to parse, and the letter names a trading name, not the company, as the employer. All are fixable without touching the layout.

The gate passes, with two notes (Hanken Grotesk's weight in Word; no click reaches `paper`).

## The pay lines, by hand

Rates $78,001 a year, $4,250 a month, $1,000 a week, $28.75 an hour at 22.5 hours. Printed values all agree with the arithmetic.

| | year's figure | weekly ÷52 | two weeks ÷26 | twice a month ÷24 | monthly ÷12 |
| --- | --- | --- | --- | --- | --- |
| year | (the rate) | ~1,500.02 | ~3,000.04 | ~3,250.04 | ~6,500.08 |
| month | 51,000 | ~980.77 | ~1,961.54 | 2,125 | "Paid every month" |
| week | 52,000 | "Paid every week" | 2,000 | ~2,166.67 | ~4,333.33 |
| hour | ~33,637.50 | ~646.88 | ~1,293.75 | ~1,401.56 | ~2,803.13 |

"About" appears where it should. JPY rounds to whole yen (5,000,000 ÷ 12, about ¥416,667). The formulas are right; the faults below are about when a line is printed, and what rate it prints.

## Must fix

1. **A payday figure is printed for a job too short to have that payday.** June 1 to June 12, 2026, $28.75 an hour, 40 hours, paid monthly, prints "About $4,983.33 before tax, paid every month". The whole job earns $2,300. A job of one day prints the same. A candidate can hold this up as a promise.
   - *Where:* `plate.typ` 78–85; `payday-note` ignores `brief`, which guards only the yearly line.
   - *Suggestion:* where start and end are known and the job is shorter than one interval of the schedule, print only "Paid every month". Better, for any brief job consider naming it a full payday: "About $1,401.56 before tax for a full pay period, paid twice a month", since first and last are part periods.
2. **A year's earnings are printed for jobs that are plainly not a year long.** `brief` needs both dates. "Seasonal, 40 hours a week", start June 1, no end date, prints "About $59,800 over 52 weeks". So does any job with an end date and no start date (`end_date: 2026-08-28` alone). The brief promises "a job shorter than a year prints no yearly figure, which the candidate would never earn".
   - *Where:* `plate.typ` 71–72.
   - *Suggestion:* print the yearly line only for `full_time`, `part_time` or a blank type with no end date, or where both dates show at least a year. For `temporary`, `seasonal` and `internship`, only with both dates. Say so in the descriptions of `pay_period`, `hours_per_week` and `end_date`.
3. **The printed rate and the sums below it can disagree, and the printed rate is wrong.** `pay: 18.255` an hour prints "$18.26 an hour" then "About $37,970.40" (which is 18.255 × 2,080; 18.26 gives 37,980.80). Wage rates with a third decimal are ordinary (union scales, percentage raises). The rate is the term being agreed, and it is misprinted.
   - *Where:* `plate.typ` 63 and 89: `money` is called without `exact`.
   - *Suggestion:* print the rate with the money kit's `exact: true` where the period is `hour`, check how it combines with `whole`, and add such a rate to a fixture.
4. **The letter asks for a signature on a form it does not print.** With `to.name` blank (say only `greeted_as: Elena`), the letter ends "To accept, please sign and date the form below…", states a deadline, and stops at the signature: the kit's `acceptance` prints nothing without a name. The same happens with no `to` at all.
   - *Where:* `plate.typ` 128–130, 178, 187.
   - *Suggestion:* print the request only with a form, or (better, since a letter that cannot be accepted is no offer) always print the form once `position` is filled, captioned with `greeted_as` or "Signature" when the name is missing, and `qm.warn("to.name", …)`.

## Should fix

1. **The at-will sentence with an end date is clumsy and open to argument.** "You or Calder & Wynn may end it at any time, before the end date above as well as on it, with or without notice, for any reason the law allows." A candidate reads it twice. "On it" suggests the job needs ending on its last day. "For any reason the law allows" can also be read as requiring a reason, where at-will means none is needed. Try: "Your employment will be at will. You or Calder & Wynn may end it at any time, with or without notice and with or without a reason, as the law allows." and, with an end date, "The end date above is the latest day it will run to, not a promise that it will last until then." As the owner says, a lawyer should read it, but the draft should at least say what is meant.
2. **The employer is named by its trading name.** In the example the letterhead, the offer, the at-will sentence and the acceptance all say "Calder & Wynn"; only the footer says "Calder & Wynn Architects LLC". In `maximal` the signer signs "for and on behalf of Calder & Wynn Architects LLC" while the candidate accepts a position "at Calder & Wynn". The one thing an acceptance must get right is who the employer is. Add an optional `from.legal_name` ("the company that will employ them, if it differs from the name above") used in the offer and the acceptance; at the least, say so in `from.name`'s description and in the example.
3. **"The offer lapses after that day" does not say what must have happened.** Signed, posted or received? Prefer "We must have it by **Friday, March 27, 2026**; after that day the offer lapses." The letter also never says how to return it, which matters to anyone offered a job by email. Where `from.email` is filled, "return it to us at studio@…" is there to be used.
4. **There is nowhere to put any other term.** The brief sends the exempt or non-exempt classification to "the text", but the text prints before "The terms are these:", its description says to leave out the terms, and no description mentions overtime status, probation, or "this letter replaces anything we have discussed". A US employer expects the first in an offer letter, and many the last. Add a short array of `other_terms` rows (`name`, `detail`) set as ledger rows, or one `other_terms` richtext after the contingencies; either way, mention overtime classification where the writer will see it.
5. **Without a position the rest of the fixed wording still prints.** The schema says the fixed wording "appears once it is filled". With `position` blank the letter prints "This offer depends on:", the at-will sentence, the terms and "Sincerely," with no offer, no lead-in and no request. Guard `contingencies` (line 171) and `at-will` (177) with `offered`, as the brief claims, or correct the description.
6. **Three answers vanish without a word.** `termination: notice` with no `notice_period` prints nothing, so the employer believes the letter gives notice terms; `pay_schedule` with no `pay` prints nothing, though "Paid every week" is a fact on its own; `respond_by` later than `start_date` prints a deadline after the first day of work. Warn at the field for the first and third; for the second print a row or warn.
7. **"Remote (remote)".** The likeliest thing to type in Location for a remote job is "Remote", and the brief itself expects it; with the arrangement also chosen the page prints it twice. Omit the bracket where the location already contains the arrangement's word.
8. **The maximal fixture contradicts itself.** A two-year job (September 14, 2026 to September 29, 2028) carries equity "vesting in four equal parts on each anniversary of your start date", so half could never vest, and the letter to the finalist speaks of five years. It is the sample a developer will copy; vest in two parts, or drop the end date and give the at-will-with-end-date case its own fixture.
9. **Header separators in Word.** `#h(0.5em)·#h(0.5em)` (line 136) comes out as uneven gaps: the date floats well away from its dot on every later page. Use no-break or en spaces.

## Polish

1. **"1 hours a week".** Line 74 has no singular, though line 54 does: at one hour a week the two rows disagree. Name the phrase once.
2. **The year test is a day off in places.** `days() < 364` counts January 1 to December 30, 2028 and March 1, 2027 to February 28, 2028, both a day short, as a year; and hides the figure for January 5, 2026 to January 3, 2027, exactly 52 weeks, whose wording "over 52 weeks" would be literally true. Compare weekly and hourly pay with 364 days inclusive, monthly pay with the same date a year later.
3. **False precision.** "About $33,637.50 over 52 weeks" is an estimate to the cent. Round an estimated year to the whole unit: "About $33,638". Keep cents on the payday.
4. **Paydays in long years.** The page states 26 or 52 paydays as fact. The description says so; the brief admits 27 and 53. A salaried reader in a 27-payday year is paid either less each time or more in total. A half-sentence in `pay_schedule`'s description is enough.
5. **"Unpaid" beside "Internship" or at-will.** An unpaid job is unlawful in many cases. The `pay` description should say so where it explains 0.
6. **The boxed employer name leaves ragged lines.** `hourly` and `a4` page 1: "…Drafting Assistant at / Calder & Wynn." With a name near its 48-character bound the box throws a hole into the offer and the acceptance. Join only the last two words, or box only names short enough to be worth it.
7. **Contingencies as typed.** "A valid visa." prints as "– A valid visa." under "This offer depends on:". The description asks for the right form; adding "in lower case, without a full stop" would stop the commonest slip.
8. **Benefits run together.** On `maximal` page 2 eight benefits are told apart only by a 1 em hanging indent, at the same spacing as wrapped lines. Two points between items would make them countable. Bonus paragraphs have the same problem, and no indent.
9. **Pages that look unfinished.** `hourly` leaves a third of page 1 and `a4` and `maximal` a quarter of a page before a short signature page. Keeping the signatures together justifies it, but a short offer such as `hourly` might fit one page if the acceptance's signing room (2.6 lines above the rule) and the two-paragraph lead-in were tighter.
10. **UK fixture.** "One month from either side after a three-month probation" leaves notice during probation unsaid, which is the question the reader will ask.
11. **The form.** Order is good, and the compact pairs help. "Position" to "Notation" is eighteen fields before the candidate's name, which the letter cannot do without; if groups must come last, the `position` description is a place to say that To, below, matters. "Contingencies" is a lawyer's word; a `title` of "The offer depends on" would match the page and the grammar the rows need.

## What I checked for contradiction and found sound

At will and a notice period never print together. At will warns off USD or on A4. An end before the start warns, as does a deadline before the date. A blank period, schedule, bonus, employer name or signer closes up cleanly; "you or we may end it" is grammatical. Zero pay prints "Unpaid" with no schedule, currency or payday. Part time with 40 hours and full time with 0 hours print what was typed. The description and Quill.yaml both say this is a layout, not legal advice; provenance is true to what is in the directory, and all sample names, numbers and domains are fictional. The blank form prints the date alone.

The kit's `entry` and `ledger` serve this letter well: baselines agree, no row splits, the lead-in never strands. "The terms are these:" followed by a single row before the break can happen (22 lines of text); it reads acceptably.

## Renders looked at

`example` 1–2 (110 and 200 ppi), `blank`, `minimal`, `hourly` 1–2, `a4` 1–2, `maximal` 1–3; Word through LibreOffice: example 1–2, maximal 1–3; form screenshot, whole. Hostile: names past their bounds, a leap-day start, ten-day term, SEK 999,999,999.99 a week, a blank closing, twelve benefits, an eight-line address, Greek and Polish and Turkish text (2 pages); eight lengths of text around the page break. Read as text: 22 pay and schedule combinations, 13 term lengths including leap years, and 26 combinations of blank, zero, late and conflicting fields. Their sources are in `/home/user/scratch/offer_letter/critic/m/`.
