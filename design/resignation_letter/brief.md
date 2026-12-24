# Resignation letter

## The document's job

It tells an employer that a person is leaving and on what day. The writer is often anxious and wants it done; the readers are a manager, who reads it once, and whoever keeps the personnel file, who needs the last day and the date it was given. It is the gallery's shortest form: a job, a number of weeks, two names, and the letter is complete.

## Convention

A private person's business letter in block style: the sender's address, the employer's, the date, a greeting, a plain statement of resignation, the notice and the last working day, thanks and handover if the writer likes, a close and a signature. A reason is not part of it. The form never asks for one, and the help for the text says that none is owed.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `position` | text | The first thing the writer knows, and what the statement names. The offer letter's key |
| `notice` | integer?, 0 to 366 | Optional, since 0 is an answer: "effective immediately" |
| `notice_unit` | enum `days`, `weeks`, `months`, default `weeks` | Contracts count in all three |
| `date` | date, default `today` | The day the notice is given; the count starts from it |
| `last_day` | date | Blank in the ordinary case, when the page counts it. Typed, it wins and is checked against the notice |
| `closing`, `cc`, `paper` | As in `letter` | |
| `to` | `name`, `greeted_as`, `title`, `organization`, `address` | The letter's object. `organization` is titled Employer and also prints in the statement |
| `from` | `name`, `address`, `email`, `phone` | A person, so no tagline, logo, website or registration. The help asks for a personal email, since a work one stops with the job |
| body | richtext | Optional. The letter is whole without it |

Left out on purpose: a reason; a salutation menu ("Dear" with a name, a role or Human Resources covers it); a subject (always "Resignation"); a scan of the signature, which would add a field to every form for the few who have one (the space above the name is there to sign, on paper or in a PDF reader); a delivery notation.

## Counting the last day

The day the notice is given is not counted.

- **Weeks and days**: seven or one calendar days each. Two weeks from Friday, October 2 is Friday, October 16.
- **Months**: the day with the same number, or the last day of a month that has none. January 31 and one month is February 28, or 29 in a leap year; August 31 and one month is September 30; September 30 and one month is October 30.

This is the usual way of counting, from general knowledge; no statute was read for it, and a contract can say otherwise. That is why a typed `last_day` always prints.

A day and a notice that disagree never print together in silence:

| Case | What happens |
| --- | --- |
| The typed day is the counted one | Nothing |
| The count ends at a weekend and the Friday before is typed | Nothing: that is the last working day inside the notice |
| The count ends at a weekend and no day is typed | Prints it, and warns the writer to say which day they will last be at work |
| Any other typed day | Prints both as typed, and the warning names the counted day and the two ways out: leave the day blank, or clear the notice |
| The typed day is before the letter's date | Warns |
| A notice and no date to count from | Prints the notice alone, and warns |
| A position with neither a notice nor a day | Resigns without a day, and warns |

Holidays are not known to the page.

An American "two weeks" given on a Monday often means the Friday of the next week. By the count that is three days short, and it warns; clearing the notice leaves a letter that states the day alone and claims nothing about its length.

## What the plate words

"I am resigning from my position as Job Captain at Calder & Wynn, with two weeks' notice. My last working day will be Friday, October 16, 2026." Either part closes up when its field is blank, numbers to ten are words, an employer whose name ends in a full stop does not get a second one, and the day of the week is computed. The two sentences come first and are plain, so that nothing the writer adds under them can blur them.

## Design

- **One idea: the last day stands in the narrow column.** The letter kit keeps the practical matter beside the address, and here that is the date and, under the page's only touch of colour, the last day. The person filing the letter has both dates without reading it.
- **No letterhead.** The sender is a person. Their details stand in the type and size of the address below them, on the same edge, as anyone would type them. A wordmark, small type in the corner and the kit's return-address line on A4 were each left out as a company's manners.
- **A comma after the greeting** on both papers. The kit's colon on US Letter is for business letters between firms; this goes to somebody the writer knows.
- The page keeps the kit's positions, so it folds into the same window envelope, and a letter handed over with no address under the name looks the same.

The blank is a **document**: it prints the date its default determines and nothing else.

## Check notes

- `disagrees` draws the warning it exists to show.
- No click reaches `paper`, which sets the page and prints nothing.

## What Word cannot hold

The text, both addresses, the running head and the page numbers arrive as Word's own. The label Last day stands closer to the date under it than in the PDF, and on a second page Hanken Grotesk's regular becomes medium (`docx::font_weight_flattened`).

## Fixtures

`minimal` (no text and no addresses), `maximal` (two pages; three months from a Saturday, with the Friday typed), `a4` (one month from the 31st), `immediate` (notice of 0, an employer ending in a full stop), `disagrees`.
