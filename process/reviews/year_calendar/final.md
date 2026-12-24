# year_calendar: final review

Must fix 0, Should fix 0, Polish 4. No earlier review file exists for this quill, so nothing could be checked for coming back.
Test documents in `/home/user/scratch/final/year_calendar/`: `ord.md` (an allotment society, 2026, Monday with week numbers, A4), `awk.md` (Portuguese, July start, Saturday week, Greek title, overlapping spans, leap birthdays, missing parts), `grid.py` (the script below).

## Must fix

None.

## Should fix

None.

## Polish

1. **Two events that overlap read as one.** `awk.md`: Projeto A (2 to 20 August) and Projeto B (10 to 27 August) draw one unbroken grey band, so nothing in the grid shows where B begins; the list gives its dates. Two children's camps would do this. The brief records only the overlap of a holiday span with an event span. Say it in the `through` help or the brief if it stays.
2. **What kind of day it is reaches no one who cannot see the shapes.** The list copies out as "1 New Year's Day", "4 Block party", "14 Ama (9)": the pill, outline and bar carry the kind and have no text behind them. Either an `alt` on the list's mark or a line in the brief saying it is left out.
3. A row with a day and no label prints "10" and a red pill in the list and nothing after them (`awk.md`, January). The warning is right; the entry would be better left out, since the grid already marks the day.
4. `year`'s help, "Leave blank for the calendar in use two months after the day it is printed", took me two readings. "Leave blank for this year; from November on, for next year" says the same for a January start.

## Checked and sound

- **Every grid, by script.** `grid.py` renders a calendar, reads each number's place out of the PDF and compares its column with Python's `datetime`, and its week number with `isocalendar()`. Twelve calendars, 4,384 dates, all right, none missing or doubled: 2024, 2026, 2027, 2020, 2015 (Monday, week numbers, both papers, 53-week years among them), 2032 from September, 9998 from December, 1583, 2025 and 1999 from October (Saturday week), 2028 and 2100 from July (Sunday week). Every page is one sheet.
- Holidays in the example (all eleven US federal days and their observed days, New Year's Day 2028 observed on 31 December 2027) and in the fixtures recomputed: Easter dates for Germany, Italy, Brazil and Mexico, Mexico's Monday holidays, Koningsdag, Ascension and Whit Monday. All right.
- Counts: Ama (9), Jonas (12), the wedding (14), a founding in 1926 (100), 1899 (128), a 29 February birthday in a leap February (24); none for a birth in the year shown.
- Blank `year`: 31 October 2026 gives 2026, 1 November 2026 gives 2027; a September calendar stays 2026–27 on both, 2027–28 from 31 October 2027.
- Example, blank and eight fixtures looked at: aligned, no clipping except the one-word 30-wide-capital label, which warns and stays inside its month. Seven languages' month and weekday names read right; the CLDR source itself was not fetched, so its exact text is unchecked.
- Every warning I raised (outside the months, no day, no label, too-long word, missing glyph) names the right field and gives advice that works.
- Word: the example, `ord.md` and `awk.md` each hold to one page and read the same.
- Schema: filled right first time, the `value` and `week_numbers` pair included.
- Code: no dead names found; comments true. Provenance and the CLDR licence file in place, every font used.
- `npm run check` passes with the notes the brief lists, `npm run references` says same.

## For the page-design review

- With few days marked, the space for names under each month is empty and the page is mostly white below the lists; the text of the lists (7.5 pt) is small for a page read from a fridge door.
