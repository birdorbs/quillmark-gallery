# Offer letter

## The document's job

An offer letter tells one person that they have the job, says on what terms, and asks for a signature by a day. The owner of a small firm or whoever does its hiring fills it in, often from a list of agreed terms and in a hurry. The candidate reads it three times: once for the news, once for the money, and once before signing. Afterwards it is the paper both sides go back to. So the news and a few human words come first, the terms stand in one table that can be checked line by line, and the last thing on the letter is the place to sign.

## Convention, and what it is not

A US offer letter carries the position, the start date, whether it is full or part time, who it reports to, the place, the pay and how often it is paid, any bonus or equity, the benefits, what the offer depends on, a deadline, and a line for the candidate to countersign. Elsewhere the letter commonly also states notice. The quill offers all of these and requires none.

It is a layout and not legal advice, and both descriptions say so. No lawyer has read its wording. The fixed sentences are kept few and plain: the offer, "This offer depends on", the at-will sentence, the request to sign, and the acceptance.

**At-will is a choice.** `termination` has no default. A letter whose writer never touches it says nothing about how the job ends. Choosing `at_will` prints one sentence; choosing `notice` prints a notice period among the terms, so a letter can never state both. The description says that the sentence belongs to the United States and is limited in some states, and the plate warns at the field where the currency is not USD or the paper is A4. With an end date the sentence adds "before the end date above as well as on it", so the fixed term does not contradict it.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `position` | text | Typed once, printed in the offer, the terms and the acceptance. The fixed wording waits for it, so a blank form prints none. |
| `start_date`, `end_date` | date | The page adds the weekday. An end date makes a fixed term of any employment type. It warns if it comes before the start. |
| `employment_type` | enum | `full_time`, `part_time`, `temporary`, `seasonal`, `internship`. No contractor: a contractor is not employed. |
| `hours_per_week` | number | What annualizes an hourly rate. |
| `reports_to` | text | |
| `location`, `work_arrangement` | text, enum | Either stands alone: "Remote", or "Providence (hybrid)". |
| `pay`, `pay_period`, `currency` | `number?`, enum, enum | The gallery's money shape. Zero is an answer ("Unpaid"), so blank is told apart. |
| `pay_schedule` | enum | Drives the payday figure. |
| `bonus`, `equity` | richtext, lines | Their conditions are the point, and they do not fit typed amounts. |
| `benefits`, `contingencies` | array of text | |
| `termination` | enum, `notice` carries `notice_period` | See above. |
| `respond_by` | date | A warning if it falls before the letter's date. |
| `date`, `closing`, `enclosures`, `notation`, `paper`, `to`, `signature`, `from` | as in `letter` | The same keys, shapes and order. `to` loses `title` and `organization`, which a candidate does not have. |
| body | richtext | The writer's own words, between the opening line and the terms. |

Left out on purpose: the letter's `salutation` choice (an offer has a named reader), `subject` (always "Offer of employment"), `cc`, references, postscript and fold marks; a US exempt or non-exempt classification (put it in the text where it applies); a payday or annual figure to type.

## What the plate computes

| Pay is given | The terms add |
| --- | --- |
| A year | What each payday comes to: the year over 52, 26, 24 or 12 |
| A month or a week | The sum over 12 months or 52 weeks, and the payday where the schedule differs from the period |
| An hour, with hours | "About" the rate × hours × 52, and "about" the payday |
| An hour, without hours | Nothing but how often it is paid |

Paydays are rounded by the money kit to the currency's minor unit. The page says "about" whenever hours are involved, and whenever the payday times the count does not return the year exactly: $124,500 over 26 paydays is about $4,788.46, and $78,000 is $3,000. A job shorter than a year prints no yearly figure, which the candidate would never earn. Weeks are counted as 52, which is payroll's convention; some years hold a 53rd weekly or a 27th two-weekly payday.

Checked by hand: 78,000 ÷ 26 = 3,000; 28.75 × 22.5 × 52 = 33,637.50 and ÷ 24 = 1,401.56; 4,250 × 12 = 51,000; 124,500 ÷ 26 = 4,788.46.

## Design

- **One idea: the terms are a ledger inside a letter.** Everything about it is the practice's ordinary letter, envelope window included, until the terms, which stand in the kit's ledger: a tracked label, a value, a hairline. Nothing is boxed or tinted. The page reads as a letter first and as a contract second.
- The ledger keeps to the text column, so the letter's narrow column stays quiet beside it.
- The pay line is the only one with a second voice: the figure in ink, what it comes to in grey at the note size.
- The deadline is the one bold phrase in the letter.
- The example is two pages: everything about the job on the first, everything to be signed on the second. The acceptance goes wherever the sign-off goes and neither is ever split, so the candidate's signature shares a page with the employer's and with the sentence that asks for it.

The blank is a **document**: it prints the date its default determines and nothing else.

## What Word cannot hold

- `docx::font_weight_flattened`: Hanken Grotesk's regular and medium become one weight.
- The address is placed for the envelope in the PDF; print from the PDF to post it.
- Where the letter breaks to keep the signatures together is worked out for the PDF's pages. In LibreOffice the Word file broke in the same places.

The ledger, the lists, the running head and the signing rules all arrive as Word's own.

## Fields no click reaches

`paper`, which sets the page and prints nothing.

## Fixtures

`minimal` (one page, three terms); `maximal` (every term, an inexact payday, an end date with at-will, three pages); `hourly` (part time, remote, a summer job, so no yearly figure); `a4` (GBP by the month, a notice period, the paper's dates and comma).
