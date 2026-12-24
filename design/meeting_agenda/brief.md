# Meeting agenda

## The document's job

An agenda gets the right people into the room prepared, and gets them out on time. Whoever calls the meeting writes it; those invited read it twice, once to see when, where and what to bring, and once in the room, to see what they should be on by now and what is wanted of them. So the head answers when, where and what for, and everything under it is a clock.

## Convention

No standard governs it. The quill keeps what committee practice agrees on: the body and the meeting's name, the day, the time and the place, who chairs and who takes notes, who is asked, what to prepare, then numbered items in order, each with a presenter, a length and what is asked of the room.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `title` | richtext | The kit's key, titled "Meeting". |
| `held_on` | date, no default | The kit's key. No `today`: an agenda dated today by accident sends people to the wrong day. |
| `starts_at`, `ends_at` | text | The engine has no time of day, so the kit reads one from text. What is typed also chooses the clock: "2:30 PM" prints a 12-hour agenda and "14:30" a 24-hour one, which saves a setting. What does not read as a time, or could mean two, warns at its field and prints as typed. |
| `time_zone` | text | For a meeting joined from several. |
| `location`, `link` | text | A meeting has either or both. With a link alone the label reads "Online". |
| `objective` | richtext blocks | What the meeting has to settle. Not `summary`, which in the kit says what a document found. |
| `chair`, `note_taker` | text | Facts of the meeting, not of a person's job, so not a role in `attendees`. |
| `items` | rows of `title`, `presenter`, `duration_minutes`, `purpose`, `background` | See below. |
| `attendees` | rows of `name`, `role`, `email` | The kit's shape. |
| `preparation` | list of richtext | One line each. |
| `organization`, `marking`, `paper` | the kit's | |

**Items are rows, not cards.** As a card its background would be a body. Three things decided for rows. The example document holds one card of each kind, so an agenda of cards would show a single item in the gallery, in the app and in the preview, and an agenda with one item shows neither the clock nor the page. In minutes an item needs both the note it went in with and what was said, which are two texts, and a card has one body. And collapsed rows labelled by their titles are the shortest way to see and reorder an agenda in the form.

The names are chosen to survive into the minutes of the same meeting. `duration_minutes` rather than `minutes`, which in a document called minutes is where someone would write them, and rather than `duration`, which leaves a model to guess the unit. `background` rather than `notes`, which is where someone would write what was said; it is what the item went in with.

`duration_minutes` is `integer?`, so an item nobody timed can be told from one that takes no time. `purpose` is blank for a welcome or a close, and `break` for a pause, which takes no number, so that a break does not shift the numbers people refer to.

## What the plate computes

The day of the week; each item's number and clock time; the end; the total; the minutes to spare or over. Noon and midnight need no care from the writer: a time past midnight prints its own clock time with the weekday under it, and an end before the start is the next day. Where only one of the two times carries AM or PM the other is read as the time nearest it.

**A clock time the page cannot be sure of does not print.** The person in the room sees no warning, so the page itself has to be right:

- Items print their times only where some item has a length, and none prints after the first that has none; the lengths alone stand from there on. The last line then gives the stated end, or is left out.
- With no length on any item the column of times is left out and the page is as wide as the text.
- A time that does not read, one from 1:00 to 6:59 with neither AM or PM nor a leading zero, and an end that is the same as the start print as typed. Nothing counts from them.
- A time on a later day names the day beside it, in the strip of facts as well as down the margin: the weekday, or "next day" and "day 3" where the meeting has no date.

It warns at the field for each of these, and when the items run past the stated end or start and end are more than twelve hours apart. An overrun also prints in red words twice, under the time at the head and on the last line, so a draft passed round says so to whoever reads only the first page.

## Design

The clock runs down the margin, its times as large as the titles beside them, so that someone who looks up in the middle of the meeting finds the hour first: the block is the kit's 5.2 in text measure plus a 1.1 in column of times, and everything about an item hangs beside its time. The last line of the page is the time everyone can leave.

- A hairline opens each item, and no boxes, no table. Titles stand at the kit's subsection size, since there are many on a page and none is a chapter.
- `decide` is a solid pill in the accent and the other two purposes are pale and grey, because the decisions are what people must not miss. The word is always there.
- Attendees and preparation stand side by side, until there are more than ten people; then the people take the full width in two columns.
- An item keeps to one page until it is a third of a page tall, and one that runs on says "6, continued" in the column of times. The last one keeps the closing line with it.
- No hairline opens an item right under another line: at the top of a page, or under the strip of facts.
- With no start time, the lengths stand alone in the column and the page is still an agenda.

The blank is a **document**: the word "Agenda" and nothing else, since no default determines anything.

## The minutes of the same meeting

`meeting_minutes` should be this document afterwards, so that someone opens the agenda, changes `$quill`, and writes. Every key above keeps its name, its type and its meaning.

- **Keep unchanged:** `title`, `held_on`, `starts_at`, `ends_at`, `time_zone`, `location`, `link`, `organization`, `chair`, `note_taker`, `marking`, `paper`, and in `items`: `title`, `presenter`, `duration_minutes`, `purpose`, `background`. `starts_at` and `ends_at` become when it did start and end, and only their descriptions change.
- **Add to `attendees`:** `attendance`, an enum of `present`, `remote`, `excused`, `absent`, with no default, so that nobody is recorded as present unchecked. Print `kit.labelled[Present][#kit.people(..)]` and one for those excused.
- **Add to each item:** `discussion` (richtext blocks, what was said), `decision` (richtext, what was agreed) and `actions`, rows of `action`, `owner`, `due`. `background` stays what the item went in with, and should print small above the `discussion`. Tried in a throwaway schema with `actions` as `ui: { layout: table }`: an open item shows its eight fields and the table of actions inside it, clear and with room, so rows carry over and minutes need no cards.
- **Add to the document:** `summary` (the outcome, for those who were not there), `next_meeting` (an object of `held_on`, `starts_at` and `location`), and an approval: `status` of `draft` and `approved`, with `approved_on`.
- **Leave `objective` and `preparation` declared**, so that an agenda opened as minutes loses nothing. `preparation` need not print.
- **Build each item with `kit.timed-section`**, with the discussion as its `source` and the decision (`kit.callout`) and the actions (`kit.data-table`) in `after`. The time column can hold the planned length, or be left empty; the measure stays the same, so the two papers match when laid side by side. Gather every item's actions in one table at the end, under `kit.labelled[Actions]`.
- **Read times with `kit.read-span`** and print them with `kit.clock-span` and `kit.dates.weekday`.

## Kit parts this quill added

`read-time`, `read-span`, `clock`, `clock-span`, `people`, `timed-section`, `time-width`, `dates.weekday`. The minutes need all of them.

## The example

The transfer-protection steering group of December 2, 2026, which decides the pilot's future and asks for the proposal that the kit's other papers follow from. It starts at eleven so that the clock crosses noon, and ends five minutes early.

## Fixtures

`minimal` (three items and a start), `untimed` (lengths with no start, names in two columns), `no-lengths` (a start and an end with no lengths, so no column of times), `part-timed` (one item without a length, an untitled break, no date), `overrun` (A4, 24-hour clock, over midnight and 30 minutes over), `a4` (the example), `maximal` (40 people, 18 items, one longer than a page, 75 minutes over; six pages).

## What Word cannot hold

`check` prints no Word note. An item longer than a page loses its "6, continued", which `render` reports as one piece of text dropped. Seen through LibreOffice: items are rows of a table with their hairlines and numbers; the space between an item's title, presenter and notes is a little wider, so a page the PDF fills to the last line may run over; pills lose their rounded corners.

## Fields no click reaches

`paper`, which prints nothing. The title and times of an item that is only a clock time open its `duration_minutes`.

## Check notes

`paper` as above, the overrun warnings of `overrun` and `maximal` and the missing length of `part-timed`, which those fixtures are there to show.
