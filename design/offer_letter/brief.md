# Offer letter

## The document's job

An offer letter tells one person that they have the job, says on what terms, and asks for a signature by a day. The owner of a small firm or whoever does its hiring fills it in, often from a list of agreed terms and in a hurry. The candidate reads it three times: once for the news, once for the money, and once before signing. Afterwards it is the paper both sides go back to. So the news and a few human words come first, the terms stand in one table that can be checked line by line, and the last thing on the letter is the place to sign.

## Convention, and what it is not

A US offer letter carries the position, the start date, whether it is full or part time, who it reports to, the place, the pay and how often it is paid, any bonus or equity, the benefits, what the offer depends on, a deadline, and a line for the candidate to countersign. Elsewhere the letter commonly also states notice. Florida State University's sample offer letter runs in the same order: letterhead, date and address, the offer with title, start and salary, what it is contingent on, how to accept, the signature, then "I accept this offer" over lines for a signature and a date. The quill offers all of these and requires none.

It is a layout and not legal advice, and both descriptions say so. No lawyer has read its wording. The fixed sentences are kept few and plain: the offer, "This offer depends on", the at-will sentence, the request to sign, and the acceptance.

**The letter never says more than its data does.** A figure the page works out prints only where the dates and the kind of job support it; where they do not, the page prints the rate and how often it is paid, and stops.

**At-will is a choice.** `termination` has no default. A letter whose writer never touches it says nothing about how the job ends. Choosing `at_will` prints one sentence; choosing `notice` prints a notice period among the terms, so a letter can never state both. The description says that the sentence belongs to the United States and is limited in some states, and the plate warns at the field where the currency is not USD or the paper is A4. With an end date a second sentence says that the date is not a promise that the job will last until then, so the fixed term does not contradict it.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `position` | text | Typed once, printed in the offer, the terms and the acceptance. The fixed wording waits for it, the conditions and the at-will sentence included, and the plate warns where other terms are filled without it. |
| `start_date`, `end_date` | date | The page adds the weekday. An end date makes a fixed term of any employment type. Warnings where the end comes before the start, or the start before the letter. |
| `employment_type` | enum | `full_time`, `part_time`, `temporary`, `seasonal`, `internship`. No contractor: a contractor is not employed. |
| `hours_per_week` | number | What annualizes an hourly rate. |
| `reports_to` | text | |
| `location`, `work_arrangement` | text, enum | Either stands alone: "Remote", or "Providence (hybrid)". The bracket goes where the location already says it. |
| `pay`, `pay_period`, `currency` | `number?`, enum, enum | The gallery's money shape. Zero is an answer ("Unpaid"), so blank is told apart. The rate prints to as many places as it is given: $18.255 an hour is the term agreed. |
| `pay_schedule` | enum | Drives the pay period figure, and prints alone where no pay is given. |
| `bonus`, `equity` | richtext, lines | Their conditions are the point, and they do not fit typed amounts. |
| `benefits`, `contingencies` | array of text | |
| `termination` | enum, `notice` carries `notice_period` | See above. |
| `other_terms` | rows of `name`, `detail`, max 8 | Anything the form has no field for, set as rows of the ledger: overtime status, which a US offer should state, probation, what the letter replaces. A row with a name and no detail warns. |
| `respond_by` | date | The day the signed letter must arrive. A warning if it falls before the letter's date or after the first day of work. |
| `from.legal_name` | text | The company that employs, where the letterhead carries a trading name. The offer, the at-will sentence and the acceptance name it. |
| `date`, `closing`, `enclosures`, `notation`, `paper`, `to`, `signature`, `from` | as in `letter` | The same keys, shapes and order. `to` loses `title` and `organization`, which a candidate does not have. |
| body | richtext | The writer's own words, between the opening line and the terms. |

Left out on purpose: the letter's `salutation` choice (an offer has a named reader), `subject` (always "Offer of employment"), `cc`, references, postscript and fold marks; a field for the US exempt or non-exempt classification (a row of `other_terms`); a payday or annual figure to type.

## What the plate computes

| Pay is given | The terms add |
| --- | --- |
| A year | What a full pay period comes to: the year over 52, 26, 24 or 12 |
| A month or a week | The sum over 12 months or 52 weeks, and the pay period where the schedule differs from the rate's own |
| An hour, with hours | "About" the rate × hours × 52, to the whole unit, and "about" the pay period |
| An hour, without hours | Nothing but how often it is paid |

When each prints:

- **The year** prints for a full-time, part-time or unstated type with no end date, or where both dates show at least a year: 364 days for a weekly or hourly rate, twelve months for a monthly one. A temporary, seasonal or internship job with no end date says nothing about its length, so it prints none.
- **The pay period** prints for the same open-ended jobs, or where the two dates span at least two of the schedule's longest periods, so that the job holds a full one wherever the paydays fall. It speaks of "a full period" because the first and last are usually part ones.
- **"About"** is left off only where the periods divide the calendar evenly (a year or month into months and half months, a week into weeks) and the figure returns the year to the cent. A year is not quite 52 weeks, and some hold a 53rd weekly or a 27th two-weekly payday, so $78,000 every two weeks is about $3,000.

Checked by hand: 78,000 ÷ 26 = 3,000; 28.75 × 22.5 × 52 = 33,637.50 and ÷ 24 = 1,401.56; 4,250 × 12 = 51,000; 124,500 ÷ 26 = 4,788.46.

The acceptance prints whenever the letter asks for a signature. Without the candidate's name it is captioned with the name they are greeted by, or "Signature", and the plate warns.

## Design

- **The practice's ordinary letter**, envelope window included, until the terms, which stand in the kit's ledger: a bold label, a value, a hairline, across the full width of the text, as a contract's schedule of terms is set. Nothing is boxed or tinted.
- The pay line is the only one with a second voice: the figure in ink, what it comes to in grey at 10 pt.
- The deadline is the one bold phrase in the letter.
- The example is two pages: the offer, its terms and what it depends on on the first, everything to be signed on the second. The acceptance goes wherever the sign-off goes and neither is ever split, so the candidate's signature shares a page with the employer's and with the sentence that asks for it.

The blank is a **document**: it prints the date its default determines and nothing else.

## What Word cannot hold

- `docx::font_weight_flattened`: Hanken Grotesk's regular and medium become one weight.
- The address is placed for the envelope in the PDF; print from the PDF to post it.
- Where the letter breaks to keep the signatures together is worked out for the PDF's pages. In LibreOffice the Word file broke in the same places.

The ledger, the lists, the running head and the signing rules all arrive as Word's own.

## Fields no click reaches

`paper`, which sets the page and prints nothing.

## Showcase

`showcase.md` is the example with its organisation's logo, which an example document cannot hold.

## Fixtures

`minimal` (one page, three terms); `maximal` (every term, other terms, an inexact pay period, an end date with at-will, three pages); `hourly` (part time, remote, a summer job, so a pay period and no yearly figure); `seasonal` (no end date, so neither figure; a rate with three decimal places; a location that already says remote); `a4` (GBP by the month, a notice period, the paper's dates and comma).
