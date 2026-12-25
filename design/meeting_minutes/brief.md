# Meeting minutes

## The document's job

Minutes are read by two people. One was not there, or was and forgot, and wants to know in ten seconds what was decided and what they owe. The other comes back in a year to check what was agreed and why. The note taker writes for both, during the meeting or an hour after it, usually starting from the agenda. So the first page answers the first reader, and the record behind it, in the order of the meeting, answers the second.

## Convention

No standard governs it. The parts are those that committee practice agrees on: the body, the day, time and place, who chaired and who took notes, who was present, who sent apologies and who was missing; then each item with what was said, decided and promised; the next meeting; and whether the minutes have been approved. Items are "for information", "for discussion" or "for decision", as on committee papers.

Two sets of real minutes were read for structure and proportion, copying nothing: the Sound Transit board's summary minutes of July 24, 2025 (title, body and date; the roll of members with who was present; then each item as a heading and plain paragraphs, with the motion and its result in bold) and Mountain Line's board minutes of April 16, 2025 (present, excused, numbered items, each motion with its outcome, lines for the chair and the clerk).

## The agenda becomes the minutes

A document of `meeting_agenda` is valid here when its `$quill` line is changed, and the writer only adds. Every key keeps its name, type and meaning. The `from-agenda` fixture is the agenda's example with that one line changed.

Two of those keys print nothing here: `items.duration_minutes` and `preparation`. Without them an agenda opened as minutes would warn at every item and lose the value. Printing them would add a planned length and a finished to-do list that no reader of minutes wants. Their descriptions say so.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| everything in `meeting_agenda` | as there | `starts_at` and `ends_at` are when it did start and end |
| `summary` | richtext blocks | The outcome in a sentence or two. The lists under it are computed, so the description says not to repeat them |
| `items[].discussion`, `items[].decision` | richtext | What was said, and what was agreed. Apart, because the page prints the decision twice and the discussion once |
| `items[].actions` | rows of `action`, `owner`, `due` | The kit's shape, written on the item they came from |
| `attendees[].attendance` | enum `present`, `remote`, `excused`, `absent` | No default, so nobody is recorded as present unchecked. A blank prints under "Attendance not recorded" |
| `status`, `approved_on` | enum `draft`, `approved`; date | Minutes are a draft until the group approves them, and the page says which. No default: one of `draft` would print a paragraph and a footer on the blank form, and claim a standing nobody gave. The description tells whoever converts an agenda to choose it |
| `signature_lines` | boolean | Many boards sign their minutes; most groups do not |
| `next_meeting` | object of `held_on`, `starts_at`, `location` | The same three keys as the meeting itself |

Left out: a mover and a seconder, vote counts and a quorum. A board that needs them writes them in the decision, whose description asks for the vote. As fields they would sit blank in nearly every other document.

## What the plate computes

The list of decisions and the list of actions, gathered from the items; the item numbers and the links to them; who came, apart from who did not; the day of the week; the times in one style. Nothing is typed twice, so the lists cannot disagree with the record.

**Actions are sorted by owner**, then by date. The record already has them in the order of the meeting; what the list adds is that a person finds their own name once and everything they owe under it. Names compare without case. An action with no owner prints "Unassigned" and comes last.

An item that was for decision and has none prints "None recorded", in the record and in the list of decisions on the first page, since a meeting that did not decide is what a reader most needs to be told. Minutes with a status and no decision of any kind say "None recorded" under Decisions, so that nothing decided is told from nothing written down. Once some action has a date, one without says "no date".

It warns at the field when a time does not read, when one could mean the early morning or the afternoon, when the end is the start or more than twelve hours after it, when the next meeting is dated before this one or has a time and no day, when the approval is dated before the meeting, when a date of approval stands beside a status that is not approved, when an item has no name, and when a row says who or when but not what.

## Design

Board minutes in one serif face, black on white, at the full 6.5 in measure. The head of the page is the agenda's, so the two papers match: the body over a rule, the group's name at 20 pt, "Approved minutes of" the day, and a table of time, place, chair and note taker. Then who was present and who was not, the objective, the summary, and the two lists, decisions and actions, as tables. The record follows, item by item.

- An item is its number and name, a line with who led it and what it was for, the note it went in with, what was said, and then "Decision." and "Action." as bold words opening their own paragraphs, where a reader of minutes looks for them. An action ends with its owner and date in brackets.
- The item numbers in the two lists link to the record and are the page's only colour, the kit's navy.
- The approval is in the words under the title, "Draft minutes of" or "Approved minutes of" the day of the meeting, so the day cannot be taken for the day of approval, and a draft repeats it at the foot of every page. A draft ends by saying where to send corrections, with the note taker's address where the attendees list holds it. The next meeting and the approval close the record, as they closed the meeting.
- An item keeps to one page until it is a third of a page tall, and one that runs on says "6, continued" on a line of its own.
- The last item stays with the approval under it.

The blank is a **document**: the word "Minutes" and nothing else.

## The example

The meeting of `meeting_agenda`'s example, December 2, 2026, a week later and approved. It is that example with every word kept and only what was said, decided and promised added, apart from the end, which is when the meeting did end, and Tomás Okafor, who was excused. The summary says what the lists under it cannot, as its description asks. It ended ten minutes early and led to the proposal, the status report and the console order in the kit's other papers.

## The showcase

`showcase.md` is the example with Birdorbs Transit's logo, which an example document cannot hold.

## Fixtures

`minimal` (two items, one decision, one action), `from-agenda` (the agenda's example, nothing added), `draft` (A4, 24-hour, over midnight, online, a break, a decision not reached, unassigned and undated actions, a person whose attendance is unknown, lines to sign), `a4` (the example), `maximal` (32 people, 18 items, one longer than a page, decisions and owners' names of several lines, an action holding a link of 190 characters).

## What Word cannot hold

`check` prints no Word note. Seen through LibreOffice the items are rows of a table and take a little more room. An item longer than a page loses its "6, continued", which `render` reports as pieces of text dropped. The links from the lists to the items work.

## Fields no click reaches

`paper` and an unticked `signature_lines`, which print nothing, and `items.duration_minutes` and `preparation` as above. `attendance` prints as the heading a name stands under, which belongs to several people at once; only "remote" opens it. The gate notes these.
