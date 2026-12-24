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
| `starts_at`, `ends_at` | text | The engine has no time of day, so the kit reads one from text. What is typed also chooses the clock: "2:30 PM" prints a 12-hour agenda and "14:30" a 24-hour one, which saves a setting. What does not read as a time warns at its field. |
| `time_zone` | text | For a meeting joined from several. |
| `location`, `link` | text | A meeting has either or both. With a link alone the label reads "Online". |
| `objective` | richtext blocks | What the meeting has to settle. Not `summary`, which in the kit says what a document found. |
| `chair`, `note_taker` | text | Facts of the meeting, not of a person's job, so not a role in `attendees`. |
| `items` | rows of `title`, `presenter`, `minutes`, `purpose`, `notes` | See below. |
| `attendees` | rows of `name`, `role`, `email` | The kit's shape. |
| `preparation` | list of richtext | One line each. |
| `organization`, `marking`, `paper` | the kit's | |

**Items are rows, not cards.** `AUTHORING.md` names an agenda item as a card, and as a card its notes would be a body. Three things decided for rows. The example document holds one card of each kind, so an agenda of cards would show a single item in the gallery, in the app and in the preview, and an agenda with one item shows neither the clock nor the page. In minutes an item needs both the note it went in with and what was said, which are two texts, and a card has one body. And collapsed rows labelled by their titles are the shortest way to see and reorder an agenda in the form.

`minutes` is `integer?`, so an item nobody timed can be told from one that takes no time. `purpose` is blank for a welcome or a break.

## What the plate computes

The day of the week; each item's number and clock time; the end; the total; the minutes to spare or over. Noon and midnight need no care from the writer: a time past midnight prints its own clock time with the weekday under it, and an end before the start is the next day. Where only one of the two times carries AM or PM the other is read as the time nearest it.

It warns, at the field, when the items run past the stated end, when a time does not read, when start and end are more than twelve hours apart, and when one item has no minutes and others do. An overrun also prints on the last line in red words, so a draft passed round says so too.

## Design

The clock runs down the margin: the block is the kit's 5.2 in text measure plus a 1.1 in column of times, and everything about an item hangs beside its time. The last line of the page is the time everyone can leave.

- A hairline opens each item, and no boxes, no table. Titles stand at the kit's subsection size, since there are many on a page and none is a chapter.
- `decide` takes the accent and the other two purposes are grey, because the decisions are what people must not miss. The word is always there.
- Attendees and preparation stand side by side, until there are more than ten people; then the people take the full width in two columns.
- An item keeps to one page until it is half a page tall, and the last one keeps the closing line with it.
- With no start time, the lengths stand alone in the column and the page is still an agenda.

The blank is a **document**: the word "Agenda" and nothing else, since no default determines anything.

## The minutes of the same meeting

`meeting_minutes` should be this document afterwards, so that someone opens the agenda, changes `$quill`, and writes. Every key above keeps its name, its type and its meaning.

- **Keep unchanged:** `title`, `held_on`, `starts_at`, `ends_at`, `time_zone`, `location`, `link`, `organization`, `chair`, `note_taker`, `marking`, `paper`, and in `items`: `title`, `presenter`, `minutes`, `purpose`, `notes`. `starts_at` and `ends_at` become when it did start and end, and only their descriptions change.
- **Add to `attendees`:** `attendance`, an enum of `present`, `remote`, `apologies`, `absent`, default `present`. Print `kit.labelled[Present][#kit.people(..)]` and one for apologies.
- **Add to each item:** `discussion` (richtext blocks, what was said), `decision` (richtext, what was agreed) and `actions`, rows of `action`, `owner`, `due`. `notes` stays the agenda's note and should print small, or not at all where there is a `discussion`.
- **Add to the document:** `summary` (the outcome, for those who were not there), `next_meeting` (date), and an approval: `status` of `draft` and `approved`, with `approved_on`.
- **Leave `objective` and `preparation` declared**, so that an agenda opened as minutes loses nothing. `preparation` need not print.
- **Build each item with `kit.timed-section`**, with the discussion as its `source` and the decision (`kit.callout`) and the actions (`kit.data-table`) in `after`. The time column can hold the planned length, or be left empty; the measure stays the same, so the two papers match when laid side by side. Gather every item's actions in one table at the end, under `kit.labelled[Actions]`.
- **Read times with `kit.read-span`** and print them with `kit.clock-span` and `kit.dates.weekday`.

## Kit parts this quill added

`read-time`, `read-span`, `clock`, `clock-span`, `people`, `timed-section`, `time-width`, `dates.weekday`. The minutes need all of them.

## The example

The transfer-protection steering group of December 2, 2026, which decides the pilot's future and asks for the proposal that the kit's other papers follow from. It starts at eleven so that the clock crosses noon, and ends five minutes early.

## Fixtures

`minimal` (three items and a start), `untimed` (lengths with no start, names in two columns), `overrun` (A4, 24-hour clock, over midnight and 30 minutes over), `a4` (the example), `maximal` (40 people, 18 items, one longer than a page, 75 minutes over; six pages).

## What Word cannot hold

`check` prints no Word note. Seen through LibreOffice: items are rows of a table with their hairlines and numbers; the space between an item's title, presenter and notes is a little wider, so a page the PDF fills to the last line may run over; pills lose their rounded corners.

## Fields no click reaches

`paper`, which prints nothing. The title and times of an item that is only a clock time open its `minutes`.

## Check notes

`paper` as above, and the overrun warnings of `overrun` and `maximal`, which those fixtures are there to show.
