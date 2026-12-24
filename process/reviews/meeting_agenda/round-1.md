# meeting_agenda, round 1

## Verdict

A handsome and useful page: the clock down the margin is a real idea, the example is a finished document, and the ordinary arithmetic is right, noon and midnight crossings included. It is not ready, because the clock is the whole promise and several plausible inputs make it state something false. An agenda with a start time and no lengths prints the same time beside every item without a word of warning. "Noon" as a start is dropped from the page. "2:00" to "3:30", typed by the American office worker this Letter-paper quill is for, becomes two in the morning, silently. The field names mostly carry to `meeting_minutes`, but two of them, `minutes` and `notes`, mean something else in that document and should be renamed now, before the version is frozen.

## Must fix

1. **No lengths, a start time: every item prints at the same time.** `starts_at: 9:00 AM` with three items and no `minutes` prints "9:00 AM" three times (`h/nomin-1.png`). `starts` is computed whenever a start exists (`plate.typ:33`), and the warning is skipped when the total is 0 (`plate.typ:42`). Many real agendas give a start and no lengths. Print item times only when `total > 0`, and none after the first unmeasured item.

2. **An unmeasured item makes the later times wrong on the page.** One blank `minutes` among timed items warns in the form, but the page still prints exact times known to be too early, and the closing "End" with them (`h/somemin-1.png`). The person in the room sees no warning. Stop the clock after that item, showing lengths only, and drop or qualify the end.

3. **A start that does not read is deleted when the end does.** `noon` to `1:30 PM` prints "Until 1:30 PM"; `midnight`, `9:30AM PT` and full-width `9：30` go the same way (`plate.typ:68-73`: the branch for a readable end comes before the one that prints the start as typed). The meeting's start time is missing from its agenda. Print what was typed for both ends whenever either fails to read. The mirror case, an unreadable end such as `later` or `24:00`, is replaced by the items' own end, so the page shows "23:30–00:45" as if that had been stated.

4. **Bare afternoon times become the small hours.** `2:00` to `3:30` prints "02:00–03:30", with 02:00 and 02:30 down the margin and no warning. The description's cue ("AM and PM or on the 24-hour clock") is not enough for text that looks complete. Warn when a time from 1:00 to 6:59 is typed with neither a leading zero nor AM/PM: "This reads as 2:00 in the morning. Write 2:00 PM or 14:00." `02:00` stays silent.

5. **Rename `items[].minutes` and `items[].notes` before release.** The brief says every key keeps its name and meaning in `meeting_minutes`. These two keep the name but not the sense. In a document called minutes, `minutes` on an item is where a person or a model will look to write the minutes, and `notes` is where they will write what was said, not the note the item went in with; the brief then has to add `discussion` beside it and print `notes` "small, or not at all", so a mis-filled `notes` would vanish from the record. Suggest `duration` with the title "Minutes" (or `duration_minutes`), and `background`. AUTHORING.md rule 12 makes this the last moment to do it.

## Should fix

6. **The common spellings `noon`, `midnight`, `0930` and `24:00` do not read.** `read-time` (`kit.typ:73`) accepts "9.30 a.m.", "14h30" and "2 pm" but not these. A model given "starts at noon" will write `noon`; `24:00` is the ISO way to end a day. All four are additive. `24:00` should mean 1440, not 0.

7. **`9 AM` to `9:00` is silently a twelve-hour meeting.** It prints "9:00 AM – 9:00 PM" and "10 hours 45 minutes to spare", because the check at `plate.typ:27` is strictly greater than twelve hours, and `read-span` turns a zero length into a full period. The same time twice is a typing slip: warn at 720 as well.

8. **`0:30` to `2:00 PM` moves the start to half past noon.** `read-span` treats 0:30 as a 12-hour time, though no 12-hour clock has an hour 0. Exclude minutes under 60 from the "nearest" rule, as it already does for 13:00 and later.

9. **`clock-span` hides a day.** 2:00 PM to 1:00 PM the next day prints "2:00–1:00 PM", and 9 AM to 9 AM prints "9:00–9:00 AM"; both look like errors rather than 23 and 24 hours. Drop the first AM/PM only when the span is under twelve hours. The time fact should also name the next day where the end falls on it, as the items do.

10. **"next day" is printed for every later day.** With no `held_on`, an item two days on still says "next day" (`h/somemin-1.png`, items 4 and 5). Say "day 3", or cap the total. With a date it correctly names the weekday.

11. **Two sources say items are cards; the quill has rows.** The brief's reasons for rows are good, but AUTHORING.md rule 9, and the kit README in "Shared keys" and at `section`, still give the agenda item as the example of a card (with a key `topic`). The author of `meeting_minutes` will read those first. This owner can correct the README; the AUTHORING line is for the supervisor.

12. **Nested actions need proving before the names are frozen.** The minutes plan puts `actions` (rows) and `discussion` inside rows of `items`. The engine nests containers, but the form for a table within a collapsed row has not been looked at. If it is poor, minutes will want cards, and agenda rows will not carry over. Make a throwaway schema and take the form screenshot now.

13. **With an overrun, the head and the foot disagree quietly.** The Time fact says 9:00 AM – 5:00 PM on page 1 of `maximal`, while the page ends at 6:15 PM five pages later. The red line is seen only by someone who reaches the end. An agenda is read from the top: put a short mark beside the time as well.

## Polish

14. On every page after the first, an item's opening hairline falls just under the header's hairline, a double rule with nothing between them (`maximal` pages 3, 5 and 6; page 4 opens with one over a paragraph mid-item). The minimal shows the same pair under the facts strip on page 1. Dropping the rule for an item that opens a page would clean both.
15. An item continued on a new page has an empty time column (`maximal` page 4). A small "6, continued" would help the reader in the room.
16. A break is numbered like business (`overrun`, "3 Break"), so the motion numbers shift around it. Let an item go unnumbered: one with no presenter and no purpose is not a reliable test, so perhaps a fourth `purpose`, `break`.
17. "85 minutes" in the last line is the sum of the items; beside "End" it may be read as the booked length. "85 minutes of items" is clearer.
18. The gap between a presenter's name and the notes is tight against the space above the title; one more half unit would separate small sans from serif.
19. `maximal` ends page 5 with a third of the page empty because item 13 is kept whole. Allowed by the rule, but the half-page threshold is generous for text that breaks well.

## Will the names carry to `meeting_minutes`?

Yes, unchanged: `title`, `held_on`, `starts_at`, `ends_at`, `time_zone`, `location`, `link`, `objective`, `chair`, `note_taker`, `attendees` with its three keys, `preparation`, `organization`, `marking`, `paper`, and `items` with `title`, `presenter`, `purpose`. `starts_at` and `ends_at` become actual times, which their names allow. `purpose: decide` sits well beside a later `decision`. No, as they stand: `items[].minutes` and `items[].notes` (finding 5). `attendance` defaulting to `present` is a risk for the minutes' own review, since it records people as present whom nobody checked.

## The kit functions

- `read-time`: good on "9.30 a.m.", "14h30", "16h", "9 AM" and "12"; rejects 13:00 PM and 00:00 AM, rightly. See 6.
- `read-span`: right for 1:30 to 3:00 PM, 9:30 PM to 10, 10:00 AM to 14:00, 11:45 PM to 1:00 AM. See 7 and 8.
- `clock`: right at 12:00 AM, 12:00 PM and past 1440.
- `clock-span`: see 9.
- `people`: sound; columns fill downwards and names stay with their details.
- `timed-section`: the best of the additions, and suited to the minutes through `after`. See 14 and 15.

## Checks that passed

`npm run check -- meeting_agenda` passes, with the two intended overrun warnings and the `paper` note. Hand-checked: 20+10+15+25+10+5 = 85, 11:00 AM to 12:25 PM, five to spare; December 2, 2026 is a Wednesday; `overrun` 22:30 + 150 = 01:00, thirty over; `maximal` 555 against 480; twenty items of 13 minutes, 260, ending 5:20 PM. The blank form is the one word it claims. Provenance is complete and true and the sample text is original. The Word file reads as the same document. The form is well ordered, though Ends falls on the row below Starts; pairing them would read better.

## Renders looked at

Example at 110 and 200 ppi; blank; `minimal`, `untimed`, `overrun`, `a4`, `maximal` pages 1-6; Word through LibreOffice; the form in full; my own `nomin`, `somemin`, `one`, `items20` pages 1-2. Read as text only, not as images: `untimedend` and 32 start and end pairs (`h/t1` to `h/t32`). All are under `/home/user/scratch/meeting_agenda/critic/`.
