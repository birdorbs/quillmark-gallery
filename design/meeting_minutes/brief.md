# Meeting minutes

## The document's job

Minutes are read by two people. One was not there, or was and forgot, and wants to know in ten seconds what was decided and what they owe. The other comes back in a year to check what was agreed and why. The note taker writes for both, during the meeting or an hour after it, usually starting from the agenda. So the first page answers the first reader, and the record behind it, in the order of the meeting, answers the second.

## Convention

No standard governs it. The parts are those that committee practice agrees on: the body, the day, time and place, who chaired and who took notes, who was present, who sent apologies and who was missing; then each item with what was said, decided and promised; the next meeting; and whether the minutes have been approved. Items are "for information", "for discussion" or "for decision", as on committee papers.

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

The page keeps the agenda's grid, a 1.1 in margin column beside the kit's text measure, so the two papers match side by side. In the agenda the margin holds the clock. Here it holds the outcome: "For decision" beside the title and DECISION under it, beside the answer. On the first page the same column holds the item numbers of the decisions and the owners of the actions. Running an eye down the left edge of any page finds everything that came of the meeting.

- Decisions are the only bold text in the record and in the list at the top, which opens with a strong rule as the table of actions does, and their label in the record is the only one in the accent. The summary is set at 12.5 pt, for whoever stops after it.
- The approval is in the words under the title, "Draft minutes of" or "Approved minutes of" the day of the meeting, so the day cannot be taken for the day of approval, and a draft repeats it at the foot of every page. A draft ends by saying where to send corrections, with the note taker's address where the attendees list holds it.
- In the list of actions an owner's name is bold in the first row and grey in the others, cut to one line there, so a long name makes only its first row taller. The grey name stays so that a row at the head of a page still says whose it is. No count of actions stands beside a name: a figure there reads as part of the name, next to the column of item numbers.
- An item that runs on to a page says "6, continued" on a line of its own, so the labels in the margin stay level with what they name.
- More than ten people present take the full width in two columns.
- The last item stays with the approval under it, so a last page never holds one line.

The blank is a **document**: the word "Minutes" and nothing else.

## Kit change

`kit.timed-section` gained `outcomes`, rows under an item whose names stand in the margin column, and `continued-line`, which gives "6, continued" its own line. Table columns gained `breaks`, and `kit.breaking` breaks a long run anywhere else: a link with a share token in an action, a title or the discussion wraps and leaves the owner's column its room. The defaults leave the kit's other pages as they were.

## The example

The meeting of `meeting_agenda`'s example, December 2, 2026, a week later and approved. It is that example with every word kept and only what was said, decided and promised added, apart from the end, which is when the meeting did end, and Tomás Okafor, who was excused. The summary says what the lists under it cannot, as its description asks. It ended ten minutes early and led to the proposal, the status report and the console order in the kit's other papers.

## Fixtures

`minimal` (two items, one decision, one action), `from-agenda` (the agenda's example, nothing added), `draft` (A4, 24-hour, over midnight, online, a break, a decision not reached, unassigned and undated actions, a person whose attendance is unknown, lines to sign), `a4` (the example), `maximal` (32 people, 18 items, one longer than a page, decisions and owners' names of several lines, an action holding a link of 190 characters).

## What Word cannot hold

`check` prints no Word note. Seen through LibreOffice the items are rows of a table and take a little more room, so the example's approval moves to a third page. An item longer than a page loses its "6, continued", which `render` reports as pieces of text dropped. The links from the lists to the items work.

## Fields no click reaches

`paper` and an unticked `signature_lines`, which print nothing, and `items.duration_minutes` and `preparation` as above. `attendance` prints as the heading a name stands under, which belongs to several people at once; only "remote" opens it. The gate notes these.
