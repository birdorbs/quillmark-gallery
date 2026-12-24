# Incident postmortem

## The document's job

A postmortem turns one bad day into changes that keep it from happening again. The writer is an engineer who was there, usually with a chat log beside them, or an AI agent given that log and asked to fill the fields. The readers are the team, who check the story; engineers elsewhere, who look for the lesson; and a manager or client, who reads the first page. All of them look for the same thing first: when did it start, when did anyone know, and when did it stop hurting.

## Convention

No standard governs it. The model is the example postmortem in Google's *Site Reliability Engineering*: a title, the date, the authors and the status, a summary, the impact, the causes, a plain table of action items with a type and an owner, lessons under three headings, and a timeline of clock times with the turning points in bold. It has no colour and no figure larger than its text. Taken from it: that order of parts, the bold turning points, the `type` of an action as a column, and the plainness. The parts are those that published site-reliability practice has settled on: severity, times, impact, timeline, root cause, contributing factors, what went well and badly and where the team was lucky, and actions with an owner, a type and a date. The writing is blameless: roles and not names in the story, conditions and not faults in the causes. The descriptions in the schema ask for this, since a model follows them. No organisation's wording or template was used.

## The four times

`started`, `detected`, `mitigated` and `resolved` are the only times the document stores beside the timeline. The plate computes the rest:

| Printed | From | To |
| --- | --- | --- |
| Users affected | started | mitigated |
| Time to detect | started | detected |
| Time to mitigate | detected | mitigated |
| Total duration | started | resolved |

They print as a small table, **Duration**, each length with the two clock times it runs between, so that a reader can check it against the timeline. A length whose two ends are not both known is left out. "Time to resolve" is not printed. Teams disagree on where it begins, and it differs from the total only by the time to detect. The time zone stands over the timeline, or under the durations where there is no timeline.

An incident with no `resolved` is open. The page says "Ongoing" where it is not mitigated either and "Not resolved" where it is, and names no end date.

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
| `actions` | rows of `action`, `type`, `owner`, `due`, `state` | `action`, `owner` and `due` are the kit's. `type` is a column of one word, "Prevent", "Detect", "Mitigate" or "Process". The page prints "Unassigned" for a blank owner, and warns where a final document holds an action with neither owner nor date. The due date takes its year where one falls outside the year of issue. |

Left out: a list of responders, which puts names back into a blameless document; a separate tracker field, since an action is `richtext` and takes a link; money lost, which belongs in the impact.

## Design

The kit's sans face throughout, in black, with no colour but a link's. The first page holds the facts, the summary, the durations and the impact, and most often the opening of the timeline.

The timeline is a table of date, time, event and elapsed time. A turning point opens its row with its name in bold: **Started.**, **Detected.**, **Mitigated.**, **Resolved.** The date stands in the first row of each day. Elapsed time counts from the start, and is negative before it.

The writer types only a time and a sentence. The plate sorts the rows, names each day, counts the elapsed time, and turns the event at one of the four times into that turning point. It matches to the second, and to the minute only where one of the two is given without seconds. Where several events share a minute, they take the marks in turn and the last of them is the resolution, so the closing entry is inside the incident. Where no event matches, the turning point stands alone. An event without a time stays under the row it was typed after.

More than three authors are named on a line under the title and listed with their roles and addresses at the end, so that a long list does not push the durations off the first page.

Severity, status and an action's state are words, so nothing rests on colour.

The blank is a **document**: the words "Incident postmortem" and today's date.

## The example

An outage during the kit cast's pilot: an expired certificate, found by a bus operator before any alert. It is dated inside the pilot and its figures agree with the report's (6.0% missed in the pilot, 14.3% before). It has a lead-up a month long, so the timeline shows times before its start as well as after. It shows every part the quill has, so there is no showcase.

## The showcase

`showcase.md` is the example with Birdorbs Systems' logo, which an example document cannot hold.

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

Checked through LibreOffice. The timeline and the actions are Word tables with repeating headings, a point or two wider than the text, and a row of the timeline may break between two pages there. Semibold becomes bold.

Equations draw in the engine's Noto Sans Math. A math face of its own, as `design_doc` carries, would add a font to every copy for a line that few postmortems have.

## Fields no click reaches

`paper` prints nothing.
