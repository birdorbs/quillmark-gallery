# Incident postmortem

## The document's job

A postmortem turns one bad day into changes that keep it from happening again. The writer is an engineer who was there, usually with a chat log beside them, or an AI agent given that log and asked to fill the fields. The readers are the team, who check the story; engineers elsewhere, who look for the lesson; and a manager or client, who reads the first page. All of them look for the same thing first: when did it start, when did anyone know, and when did it stop hurting.

## Convention

No standard governs it. The parts are those that published site-reliability practice has settled on: severity, times, impact, timeline, root cause, contributing factors, what went well and badly and where the team was lucky, and actions with an owner, a type and a date. The writing is blameless: roles and not names in the story, conditions and not faults in the causes. The descriptions in the schema ask for this, since a model follows them. No organisation's template was used.

## The four times

`started`, `detected`, `mitigated` and `resolved` are the only times the document stores beside the timeline. The plate computes the rest:

| Printed | From | To |
| --- | --- | --- |
| Users affected | started | mitigated |
| Time to detect | started | detected |
| Time to mitigate | detected | mitigated |
| Total duration | started | resolved |

Users affected stands alone at 32 pt in the accent, since it is the figure everyone asks for and the one a manager will quote. Detecting and mitigating are its two parts, and under it one strip shows them end to end. The total is a thin line that runs on from them: it counts the hours of tidying up after users were served again. "Time to resolve" is not printed. Teams disagree on where it begins, and it differs from the total only by the time to detect. The three stand under the strip in the columns of the facts above, each with its clock times and the colour it has on the strip. The time zone stands over the times.

The strip runs to the end of the incident, or to four times the stretch that hurt where the end is further off, and the line of the total then stops at a cut. The ordinary incident is mitigated within the hour and resolved the next day, and on a true scale its two parts would be specks. Where the mitigation is not known, the total takes the large figure, in ink, or else the one length that is known; a strip with a single length on it is left out.

An incident with no `resolved` is open. The page says "Ongoing" where it is not mitigated either and "Not resolved" where it is, names no end date, and runs the rail on past the last event.

- They are `datetime` fields, so an incident across midnight or across days is right without further input. The page adds the date to a clock time when the four do not share one, and the year, with the two ends on lines of their own, when they span two.
- **Seconds are used where they are given.** A clock time shows them, and a length under ten minutes counts them. Other lengths are rounded to the minute, and a lead-up of a day or more to the hour.
- **`time_zone` is text and applies to every time.** The engine's `datetime` carries no offset. The description tells the writer to use UTC where the clocks changed during the incident, because then local times would give a wrong duration. The default is UTC, which is what most logs hold.
- A time earlier than the one before it is a mistake. The plate warns at the field and prints no duration, since a wrong one would be quoted.

## Other fields

| Field | Form | Why |
| --- | --- | --- |
| `severity` | enum `sev_1` to `sev_4` | Engineers say "a sev 2", and the form shows the id as "Sev 2". The page adds the word, Major, for the reader who does not know which end of the scale is worse. The description defines each by effect. |
| `status` | enum `draft`, `in_review`, `final` | The document's, as in `report`. An open incident is one with no `resolved`. |
| `authors` | the kit's rows | One with no name goes by the role, with a warning, since a team often signs. |
| `services` | array of `text` | For the reader who wants to know whether it is theirs, and for a script that counts. |
| `timeline` | rows of `at` and `event` | See below. |
| Root cause | the body | It needs log lines, code and headings, and every incident's has its own shape. The other parts are short and alike. |
| `contributing_factors`, `went_well`, `went_badly`, `got_lucky` | arrays of `richtext` | Points, not prose. A field each, because "where we got lucky" is the one that writers skip. |
| `actions` | rows of `action`, `type`, `owner`, `due`, `state` | `action`, `owner` and `due` are the kit's. `type` prints under the action in words that explain themselves, such as "Prevents a repeat", which leaves the action half the width of the table. The page counts those done, prints "Unassigned" for a blank owner, and warns where a final document holds an action with neither owner nor date. The due date takes its year where one falls outside the year of issue. |

Left out: a list of responders, which puts names back into a blameless document; a separate tracker field, since an action is `richtext` and takes a link; money lost, which belongs in the impact.

## Design

The timeline is the document's centre. It is a rail down the page, drawn heavy in the accent from the start to the resolution and as a hairline before and after, so that the incident has a visible length inside its history. The four turning points are filled stops with a label; every other event is an open one. The clock stands to the left of the rail and the time elapsed at the far right, before the start as a negative figure.

The writer types only a time and a sentence. The plate sorts the rows, names each day beside the rail and again at the head of a page it runs on to, counts the elapsed time, and turns the event at one of the four times into that turning point. It matches to the second, and to the minute only where one of the two is given without seconds. Where several events share a minute, they take the marks in turn and the last of them is the resolution, so the closing entry is inside the incident. Where no event matches, the turning point stands alone. The rail is unbroken across midnight, so the length of the violet is the length of the incident. An event without a time stays under the row it was typed after.

More than three authors are named on a line under the title and listed with their roles and addresses at the end, so that a long list does not push the figures off the first page.

The first page carries the same incident as one strip under its largest figure. It shows what the figures alone do not: whether the time went into noticing or into repairing.

The accent is a deep violet, clear of the kit's status colours. Severity, status and action state are words in pills, the severity alone on full colour, since it is the one to be found first, and the turning points differ from other stops by fill, size and label, so nothing rests on colour.

The rail is a new part of the report kit, `timeline`, since a security report's disclosure history or an agenda could use it. The strip stays in the plate.

The blank is a **document**: the words "Incident postmortem" and today's date.

## The example

An outage during the kit cast's pilot: an expired certificate, found by a bus operator before any alert. It is dated inside the pilot and its figures agree with the report's (6.0% missed in the pilot, 14.3% before). It has a lead-up a month long, so the timeline shows all three of its parts. It shows every part the quill has, so there is no showcase.

## Fixtures

| Fixture | Shows |
| --- | --- |
| `minimal` | A start, an end, a summary, one action and two sentences of cause. No timeline |
| `maximal` | Three days, 26 events over seven dates typed in reverse order, eight authors, six services, a table, an equation, code and ten actions |
| `a4` | The example on A4 |
| `undetected` | No detection and no resolution, a mitigation days later, turning points that no event shares, an event with no time, a draft |
| `new-year` | An incident across two years, a time zone by its long name, a long name beside a long address with an apostrophe in it |
| `seconds` | Times to the second, two events in the closing minute, an unassigned action, a due date in the next year |

A list row left empty prints nothing, heading included.

The out-of-order warning has no fixture, because the gate would print it on every run. It was checked with a detection dated a day early.

## What Word cannot hold

Checked through LibreOffice. The timeline is a Word table whose rail is a cell border and whose stops, like the rail beside a day's name, are drawings anchored to the text. A day that runs on to a second page does not repeat its label there (`docx::shape_dropped`, `docx::ink_dropped`). LibreOffice leaves the heading "Timeline", or a day's label, at the foot of the page before; the heading and the line under it are both marked to keep with what follows, and this was not checked in Word itself. Semibold becomes bold.

Equations draw in the engine's Noto Sans Math. A math face of its own, as `design_doc` carries, would add a font to every copy for a line that few postmortems have.

## Fields no click reaches

`paper` prints nothing.
