# Year calendar

## The document's job

A whole year on one sheet, for the fridge, the wall or a binder cover. One person fills it once a year; the household reads it to answer "what day is the 14th?" and "how far off is the break?". A real one carries the year, twelve months in order, weekday headings and every date in its column; the good ones mark the household's days and say what each mark means.

## Convention

Twelve 7-column month grids under weekday names, read left to right and down. The week starts on Sunday in the US, Canada, Japan and most of the Americas; on Monday in most of Europe and Oceania and in ISO 8601, whose week 1 holds the year's first Thursday; on Saturday in parts of the Middle East and North Africa. The marking follows the almanac's red-letter day: the day of rest (Sunday, or Friday on a Saturday week) and the holidays in red, each red mark backed by a shape so it survives a black-and-white printer.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `year` | `integer?`, 1583 to 9999 | The year the calendar starts in; blank prints the render year. 1583 is the first full Gregorian year. |
| `title` | text, max 40 | "The Okafor-Lind household". |
| `first_month` | enum `january` … `december`, default `january` | A school or fiscal year; the plate then prints "2027–28". |
| `week_starts` | enum `sunday`, `monday`, `saturday`, default `sunday` | `monday` carries a variant `week_numbers` (boolean, default false), since ISO weeks exist only for a Monday week. |
| `language` | enum `en`, `es`, `fr`, `de`, `it`, `pt`, `nl`, default `en` | Month, weekday and key words, and `text(lang:)`; Typst's date display is English only. Apart from `week_starts`, since a Spanish-speaking family in Texas starts on Sunday. |
| `marked_days` | rows, max 60 | `label` (text, max 30, first so a collapsed row reads as its name); `day`, a date; `kind`, an enum with variants, default `event`: `holiday` and `event` carry `through` (an optional end date, for a span); `birthday` and `anniversary` carry `show_years` (boolean, default true; off when the year is unknown). |
| `paper` | enum `us_letter`, `a4`, default `us_letter` | Office paper, declared last. |

`day`, not `on`, which YAML 1.1 reads as `true`; variants keep the form and JSON Schema from offering a field the plate would ignore. No body. Left out: anything computed, a "today" marker, a picture band, moon phases and computed holidays.

**Recurring days** keep their real date, so next year reuses the rows; the plate places each in the month shown that holds it and prints the count ("Ama (9)"; below 1, none; 29 February on the 28th in a common year).

## What the plate computes

Every date's column and, with week numbers on, each row's ISO week, week 53 and the neighbouring year's included. Six week rows a month, so the blocks line up. Also the year label, and the year after the January month name ("January 2028") when `first_month` is not January; recurring days placed and counted; spans clipped to the months shown and cut at month edges, each month listing its part ("28–31 Winter break", then "1–3 Winter break"); lists sorted by day; and the key, naming only the kinds used.

`qm.warn` fires when a one-off day or a whole span falls outside the months shown (nothing prints), when `through` is before `day` (the first day prints alone), and when a list outgrows its lines.

## Design

**The idea: red-letter days.** One accent, vermilion #C23B22 (5.3:1 on white), for the day-of-rest column and the holidays, and every mark a shape:

- **holiday**: a filled vermilion pill, 17 × 11 pt, the numeral reversed out in semibold;
- **birthday** or **anniversary**: the same pill as a 0.75 pt black outline;
- **event**: a short black bar under the numeral;
- **span**: a 15% grey band behind its days, every numeral on it black, the day of rest included (vermilion on that grey is 3.8:1). A holiday span adds a 1.5 pt vermilion rule along the band's foot, unbroken across its days; an event span is the band alone.

Where marks share a day, the band sits behind and the cell draws only the strongest shape (holiday, then birthday or anniversary, then event); the month's list names every mark, led by its kind's shape, a span's too. The key draws each kind used with its shape, and beside it the band (with its foot rule for a holiday) when that kind has a span, under the same word. Nothing else is coloured.

**Type.** Inter, with Inter Display for the year: tabular figures, and open forms that tell 1 from 7 when small. Four sizes: the year, 40 pt Display semibold; month names and the title, 12 pt semibold; dates, 9.5 pt tabular; weekday names, week numbers, lists and key, 7.5 pt medium. Weekday names are CLDR's stand-alone short forms without periods, in tracked caps (SU MO; LU MA; SEG TER QUA). Month names are CLDR's stand-alone wide forms, capitalised, since es, fr, it, pt and nl give them in lower case.

**Grid.** Half-inch margins; three by four months, portrait; 18 pt between columns and 15 pt between rows, more than any space inside a month. Each month is a table with its weekday row as header, so the PDF reads month by month. Year and title share the top line; the key sits at the foot.

**Width.** Three blocks and two gutters fill the measure, 540 pt on Letter and 523 pt on A4, so a block is 168 or 162 pt and a date cell 24 or 23.2 pt. Week numbers come out of the date cells: 7 × 22 + 14 pt on Letter, 7 × 21 + 15 pt on A4. The 17 pt pill and "QUA" in tracked 7.5 pt caps (about 17.5 pt) fit a 21 pt cell; "Septiembre" at 12 pt is about 70 pt.

**Height.** Header 58 pt, key 22 pt, three row gutters 45 pt:

| | Letter | A4 |
| --- | --- | --- |
| Height inside margins | 720 pt | 770 pt |
| Room per month | 148.7 pt | 161.2 pt |
| Month name and weekday row, with gaps | 30 pt | 30 pt |
| Six date rows | 6 × 13 = 78 pt | 6 × 14 = 84 pt |
| Gap and list lines at 9.5 pt leading | 6 + 3 lines = 34.5 pt | 6 + 4 lines = 44 pt |
| Block | 142.5 pt | 158 pt |

**The month list.** Entries run in, sorted by day and separated by a middle dot, and no entry breaks across a line: day, shape, label ("21 ▬ Block party"). A line holds about 40 characters, so an entry at the 30-character cap fits on one. Letter's three lines hold three entries at the cap and about six of typical length (about 18 characters); A4's four hold four and about eight. An entry that does not fit warns; its mark stays on the grid. Every block keeps its full height, marked or not, so date rows never change size: unused list lines are writing room under it, and with nothing marked the key's 22 pt is left as foot margin.

## The blank

A **document**. Blank, it prints the render year's twelve months, Sunday first, in English, with three (A4: four) empty lines under each month to write on: a useful page in itself.

## Paper sizes

US Letter and A4, portrait; A4 gets narrower cells, taller rows and a fourth list line. The dates read at about half a metre; across a room needs tabloid or A3.

## Fonts and scripts

Inter and Inter Display (SIL OFL 1.1), static instances from the Inter release; confirm `tnum`. Latin, Greek and Cyrillic. Month and weekday names are CLDR data (Unicode License v3), held as tables in the plate and recorded in `provenance.yaml`; the key's 28 words (four kinds, seven languages) are the gallery's own.

## To settle at build

- **Word.** Grids become tables; the drawn marks expect `docx::rasterized` or loss.
- **Clicks.** The year label, month names and weekday rows claim `year`, `first_month`, `week_starts` and `language`.
- **Editor.** Do `kind`'s variants read well in a `ui.layout: table` row? If not, fall back to flat `through` and `show_years`, ignored with a warning on the wrong kind.
- **Risk.** The reversed numeral on a grey laser print; the holiday span's foot rule beside an event's bar in mono; Letter's 6 pt of spare height.

## Example

The Okafor-Lind household's 2027, Sunday first, in English. Twelve holidays, each on the day off: the eleven US federal holidays, with Juneteenth (18 June), Independence Day (5 July) and Christmas Day (24 December) labelled "observed", plus New Year's Day 2028 observed on 31 December. Three birthdays (one with `show_years` off), a wedding anniversary, a spring break from 29 March to 2 April, a camp week and a block party: nineteen marks, at most three in a month.

## Open questions for the gallery's owner

1. **A month per page.** Twelve pages with room to write: a `layout` choice here, a planner quill, or neither?
2. **Computed holidays.** Computed sets (US federal, UK bank, Easter-based) suit a few countries and fail the rest by omission, so holidays are the writer's here. Offer them later?
3. **Wall sizes.** Extend `paper` to 11 x 17 in and A3, or leave it to the print shop's scaling?
4. **The key's words.** No process step reviews the 28 translated words. Ship 0.1 with `en` and the languages the owner can have checked, adding the rest as enum values later?
5. **A shared kit for Home and hobby.** `menu` would use this quill's CLDR tables for its date; `recipe_card` and `menu` print English only in 0.1. One small kit for the tables and `language`, or each quill its own?

## Sources

- https://en.wikipedia.org/wiki/ISO_week_date
- https://www.timeanddate.com/calendar/days/first-day-of-the-week.html
- https://www.unicode.org/reports/tr35/tr35-69/tr35-info.html
- https://github.com/unicode-org/cldr-json (cldr-dates-full, ca-gregorian.json)
- https://www.fedtools.com/holidays/2027
- https://www.core77.com/blog/consumer_product/organizing_the_year_designing_calendars_and_planners_27713.asp
- https://forum.typst.app/t/can-i-display-the-long-form-of-a-month-in-datetime-display-in-a-language-other-than-english/1070/2
- https://knightadrc.wustl.edu/professionals-clinicians/poster-printing/fonts-posters/
