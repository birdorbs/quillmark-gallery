# Year calendar

## The document's job

A whole year on one sheet, for the fridge, the wall or a binder cover. One person fills it once a year; the household reads it to answer "what day is the 14th?" and "how far off is the break?". A real one carries the year, twelve months in order, weekday headings and every date in its column; the good ones mark the household's days and say what each mark means.

## Convention

Twelve 7-column month grids under weekday names, read left to right and down. The week starts on Sunday in the US, Canada, Japan and most of the Americas; on Monday in most of Europe and Oceania and in ISO 8601, whose week 1 holds the year's first Thursday; on Saturday in parts of the Middle East and North Africa. The marking follows the almanac's red-letter day: the day of rest (Sunday, or Friday on a Saturday week) and the holidays in red, each red mark backed by a shape so it survives a black-and-white printer.

## Fields

In the form's order: what everyone sets, then the days, then what most leave alone.

| Field | Type | Why |
| --- | --- | --- |
| `year` | `integer?`, 1583 to 9998 | The year the calendar starts in; blank prints the calendar in use two months after the render date, so a calendar printed in November or December shows the coming year (and a September school year printed in November stays the current one). 1583 is the first full Gregorian year; 9998 is the last whose following year a calendar starting after January can still reach. |
| `title` | text, max 40 | "The Okafor-Lind household". |
| `week_starts` | enum `sunday`, `monday`, `saturday`, default `sunday` | `monday` carries a variant `week_numbers` (boolean, default false), since ISO weeks exist only for a Monday week. Apart from `language`, since a Spanish-speaking family in Texas starts on Sunday. |
| `marked_days` | rows, max 60, `ui.layout: table` | `label` (text, max 30, first so a collapsed row reads as its name); `day`, a date; `kind`, enum `holiday`, `event`, `birthday`, `anniversary`, default `event`; `through`, an optional last day for a break or event that spans days (a public holiday of two days, such as Christmas and Boxing Day, is two rows, so each prints as a red-letter day); `show_years`, boolean, default true, for a birthday or anniversary whose year is known. |
| `language` | enum `en`, `es`, `fr`, `de`, `it`, `pt`, `nl`, default `en` | Month, weekday and key words, and `text(lang:)`; Typst's date display is English only. |
| `first_month` | enum `january` … `december`, default `january` | A school or fiscal year; the plate then prints "2027–28". |
| `paper` | enum `us_letter`, `a4`, default `us_letter` | Office paper, declared last. |

`day`, not `on`, which YAML 1.1 reads as `true`. No body. Left out: anything computed, a "today" marker, a picture band, moon phases and computed holidays.

**Flat `through` and `show_years`.** The brief first had them as variants of `kind`, so the form would offer each only for the kinds that use it. Quillmark refuses variants on an enum inside an array row (`quill::variant_placement`), so both are plain row fields, the fallback the brief named. The plate warns when `through` is given on a birthday or anniversary and ignores it there; `show_years` on a holiday or event is ignored silently, since its default is true and a warning would fire on every such row. Their descriptions say which kinds read them.

**Recurring days** keep their real date, so next year reuses the rows; the plate places each in the month shown that holds it and prints the count ("Ama (9)"; below 1, none; 29 February on the 28th in a common year). A birthday whose date falls after the months shown, such as an expected baby's, prints nothing and warns.

## What the plate computes

Every date's column and, with week numbers on, each row's ISO week, week 53 and the neighbouring year's included. Six week rows a month, so the blocks line up. Also the year label, and the year after the January month name ("Enero 2028") when `first_month` is not January; recurring days placed and counted; spans clipped to the months shown and cut at month edges, each month listing its part ("20–31 Vacaciones de invierno", then "1–7 Vacaciones de invierno"); lists sorted by day, a single day before a span that starts on it, so the red-letter day leads; and the key, naming only the kinds used.

`qm.warn` fires when a one-off day or a whole span falls outside the months shown (nothing prints), when a recurring day begins after them, when `through` is before `day` (the first day prints alone), when `through` is set on a birthday or anniversary, when a row has a label but no day (it does not print) or a day but no label (the grid marks it and the list leaves it out), when a list outgrows its lines (naming the first entry left out and how many follow), when a label holds one word wider than the list (it keeps one line, date and shape first, and is cut at the block's edge), and when the title cannot sit on one line beside the year (it then wraps, or is cut at the measure if it is one long word).

## Design

**The idea: red-letter days.** One accent, vermilion #C23B22 (5.3:1 on white), for the day-of-rest column and the holidays, and every mark a shape:

- **holiday**: a filled vermilion pill, 17 × 11 pt, the numeral reversed out in semibold;
- **birthday** or **anniversary**: the same pill as a 0.75 pt black outline;
- **event**: a black bar, 11 × 1.2 pt, under the numeral, its foot on the pill's foot;
- **span**: a 15% grey band behind its days, every numeral on it black, the day of rest included (vermilion on that grey is 3.8:1). A holiday span adds a 1.5 pt vermilion rule along the band's foot; an event span is the band alone. A band is one shape per week row and per span, so no seam shows between days; where one span gives way to the next, even of the same kind (camp week 1, then week 2), each gets its own round end and a gap of twice the inset shows where one ends and the next begins. Its ends are round where the span starts or ends, inset to the pill's edge, so a one-day band is a pill in grey; they are square where it runs on into the next row, the next month or a year outside the calendar, so "continues" reads at a glance (31 December of a break that ends in January is square).

**A span is a break, not a red-letter day.** Every numeral on a band is black, so a holiday span reads as time off rather than as a day of rest; the `through` description therefore says that a public holiday of two days is two rows (and that a school break is a holiday, a week of camp an event), and the fixtures that had Natale, Weihnachten and Carnaval as spans now give each day its own row; the fixtures' school breaks are holiday spans too, and the event spans left are a camp, a trip and a move. Setting the numerals on a holiday span in vermilion semibold was rejected: on the 15% band it is 3.8:1, under the 4.5:1 the brief holds text to.

Where marks share a day, the band sits behind and the cell draws only the strongest shape (holiday, then birthday or anniversary, then event); the month's list names every mark, led by its kind's shape, a span's too. On a holiday span an event's bar would lie on the vermilion foot rule, at the same height and nearly the same grey in mono, so the span counts as the stronger holiday mark and the bar is left off; the list still names the event. A birthday's outline on a holiday span keeps the rule visible inside its foot. The key draws each kind used with its shape, and beside it the band (with its foot rule for a holiday) when that kind has a span, under the same word. Birthday and anniversary share a shape, so they share one entry, "○ Birthday, anniversary", or the one word where the language has one for both. In the list and the key each mark is drawn at half the grid's size (`glyph-scale`), its hairlines held at 0.6 pt; the event bar there is as wide as the small pill and 1.2 pt thick, standing on the baseline, so it reads as a glyph in line with the pills rather than as a blank to write on. Nothing else is coloured; the week numbers are grey #767676 (4.5:1).

**Overlapping spans.** The grid draws one band a day: a holiday span over an event span, and of two of one kind the earlier row in the form, so the other shows only from where the first ends. Two bands in one cell would need a second grey or half-height bands behind the numerals. The list gives both dates, and the `through` description says so.

**The kinds in text.** The list's shapes have no text behind them, so a screen reader or the copied text gives "4 Block party" without its kind. The shapes are drawn boxes set in a line, which Typst gives no alternative text; the kind's word in every entry would cost the lists a third of their room.

**Greyscale.** Checked with the example and the `spans` fixture converted to grey: the holiday pill prints as a mid-dark grey pill with a white numeral, the event bar as a black line, the day-of-rest numerals as a mid grey. The pill beside the bar (Independence Day observed on Monday 5 July beside the Sunday block party) reads as two different marks by shape alone. The holiday span's foot rule beside an event's bar is told apart by the band under it and by running unbroken across days, which a bar never does, with 10 pt of white between a bar and the round end of a band in the next cell; the one place they would coincide is handled above.

**Type.** Inter, with Inter Display for the year: tabular figures on the dates and week numbers only (Inter's `tnum` also widens the hyphen, which spoilt "Okafor-Lind"), and open forms that tell 1 from 7 when small. Five sizes: the year, 54 pt Display semibold, since it is what the sheet is from across the room; month names and the title, 13 pt semibold; dates, 9.5 pt; lists and key, 8.5 pt medium, read from a fridge door; weekday names and week numbers, 7.5 pt. The weekday names are the week numbers' grey, but for the red day of rest: looked up, not read, so the dates stand forward. Weekday names are CLDR's stand-alone short forms without periods, in tracked caps (SU MO; LU MA; SEG TER QUA); the three-letter Italian and Portuguese names lose most of their tracking in the 21 and 22 pt cells of a week-numbered month, where "MER" would otherwise nearly touch "GIO". Month names are CLDR's stand-alone wide forms, capitalised, since es, fr, it, pt and nl give them in lower case.

**Grid.** Half-inch margins; three by four months, portrait; 18 pt between columns and 15 pt between rows, more than any space inside a month. Each month is a table with its weekday row as header, under its name as a level-2 heading, so the PDF reads month by month; the year is the level-1 heading. A 0.5 pt rule 8 pt above each month's name spans its block, so the twelve blocks have an edge the centred date columns do not give them, and a full list ends clear of the next month. Year and title share one baseline on the top line; the key sits at the foot.

**Width.** Three blocks and two gutters fill the measure, 540 pt on Letter and 523 pt on A4, so a block is 168 or 162 pt and a date cell 24 or 23.2 pt. Week numbers come out of the date cells: 7 × 22 + 14 pt on Letter, 7 × 21 + 15.4 pt on A4.

**Height.** Header 68 pt, key 22 pt, three row gutters 45 pt:

| | Letter | A4 |
| --- | --- | --- |
| Height inside margins | 720 pt | 770 pt |
| Room per month | 146.25 pt | 158.7 pt |
| Month name and weekday row, with gaps | 29.5 pt | 29.5 pt |
| Six date rows | 6 × 13 = 78 pt | 6 × 13.5 = 81 pt |
| Gap and list lines at 10.5 pt leading | 5.5 + 3 lines = 37 pt | 5.5 + 4 lines = 47.5 pt |
| Block | 144.5 pt | 158 pt |
| Spare | 1.75 pt | 0.7 pt |

**Letter's spare height.** The plate does not trust the sum. Each month is a box of exactly the room above, laid from its top, and the number of list lines is computed from that room (`floor((room − 113 pt) / 10.5 pt)` on Letter: 3 on Letter, 4 on A4), so a list can never push a row down; what does not fit warns instead. The key is placed at the foot outside the flow, and a title within its 40 characters cannot grow the header past its 68 pt. The 1.75 pt left over sits under each list, so a full list stands about 17 pt clear of the next month's name, with that month's rule between, three times the 5.5 pt between grid and list. The `maximal` fixture, every list full, prints on one page, and the Word file holds to one sheet in LibreOffice.

**The month list.** Entries run in, sorted by day (on a shared day, single days before spans) and separated by a middle dot, and no entry breaks across a line: the plate packs the lines itself, so a dot never starts or ends a line. An entry is day, shape, label ("21 ▬ Block party"). A line holds about 35 characters, so most entries at the 30-character cap fit on one, and a span at the cap can take two; an over-long label wraps onto lines of its own, and one whose single word is wider than the list (30 wide capitals, say) keeps one line and is cut at the block's edge, with a warning, as the title is. Letter's three lines hold three long entries or six short ones; A4's four hold four or eight. When the lines run out, the strongest kinds keep their place first (holiday, then birthday or anniversary, then event), each in date order; what is kept still prints in date order, and a later entry takes any line an earlier, longer one could not use, so no line is left blank while an entry waits. What does not fit warns, naming the first left out and how many follow; its mark stays on the grid. `marked_days`' description gives the rough capacity, three lines on Letter and four on A4, each with one long name or two short ones. Every block keeps its full height, marked or not, so date rows never change size and lists line up across a row of months: unused list lines are writing room, and with nothing marked the key's 22 pt is left as foot margin.

## The blank

A **document**. Blank, it prints twelve months of the calendar in use two months after the render date (2027 when printed on 23 December 2026), Sunday first, in English, with three (A4: four) empty lines under each month to write on: a useful page in itself. No title, list or key prints until something is typed.

## Paper sizes

US Letter and A4, portrait; A4 gets narrower cells, taller rows and a fourth list line. The dates read at about half a metre; across a room needs tabloid or A3, which the owner leaves to the print shop's scaling for 0.1.

## Fonts and scripts

Inter and Inter Display 4.1 (SIL OFL 1.1, no Reserved Font Name), four static instances from the release's `extras/ttf`: Inter Regular, Medium and SemiBold, and Inter Display SemiBold. `tnum` confirmed. Latin, Greek and Cyrillic: a Greek title (Οικογένεια Παπαδοπούλου) and a Cyrillic label (Наташа Иванова) print correctly; a Japanese label (山田花子) prints empty boxes with the engine's `typst::missing_glyph` warning, as does an emoji. The `title` and `label` descriptions say so. Month and weekday names are CLDR 49 data (Unicode License v3), held as tables in the plate and recorded in `provenance.yaml`; the licence's copyright and permission notice, as it ships with cldr-dates-full 49.0.0, travels with the quill as `assets/LICENSE-Unicode.txt`.

## The key's words

The owner asked for all seven languages in 0.1, with the 28 words listed for checking. They are the gallery's own.

| | holiday | birthday | anniversary | event |
| --- | --- | --- | --- | --- |
| en | Holiday | Birthday | Anniversary | Event |
| es | Festivo | Cumpleaños | Aniversario | Evento |
| fr | Jour férié | Anniversaire | Anniversaire | Événement |
| de | Feiertag | Geburtstag | Jahrestag | Termin |
| it | Festività | Compleanno | Anniversario | Evento |
| pt | Feriado | Aniversário | Aniversário | Evento |
| nl | Feestdag | Verjaardag | Verjaardag | Evenement |

French, Portuguese and Dutch use one word for both a birthday and an anniversary (*anniversaire*, *aniversário*, and *verjaardag* in its second sense, the yearly return of the day something happened), and since the two kinds share one key entry, each language prints that word once. The first build gave anniversary *commémoration*, *comemoração* and *jubileum*; the critic pointed out that *commémoration* reads as a solemn remembrance, often of the dead, beside a wedding, and that *jubileum* is a milestone (12½ or 25 years) rather than every year's wedding day. The words most worth a native speaker's look are now Dutch *verjaardag* for an anniversary, French *Événement* and German *Termin* (an appointment, the word German calendars use for an entry) for an event.

## Word

`npm run check` reports one Word note: Word shows Inter's regular weight as medium (`docx::font_weight_flattened`), since a Word family holds only a regular and a bold, so the dates print a shade heavier. The grids become Word tables; the pills, bars, bands and foot rules come through as drawn shapes, and the page holds to one sheet in LibreOffice. Row heights are minimums in Word, so a month's list may sit a little higher or lower than in the PDF. Word's export counted a date row with no day in it twice, once as the row and again in the space above the list, so a five-row month's list sat a line below a six-row neighbour's; each such row now holds a no-break space at the date's size, and in LibreOffice the lists of a row of months line up.

## Fields no click reaches

In the example only `paper` (it sets the page) prints nothing to click. The key opens `marked_days`, the whole table, which `check --regions` counts as reaching every row's fields, so the `show_years` of holiday and event rows (ignored there) and of Grandma Adaeze's row (off, so no count prints) no longer show in its list; elsewhere `show_years` is reached through the count wherever one prints. The rest: the year label opens `year`, the first month's name `first_month` and every other month name `language` (the words it most visibly changes), a weekday heading `week_starts`, a week number `week_starts.week_numbers`; on the grid a pill or bar opens its row's `day` and a band its row's `through`; in a list the date opens `day`, the shape `kind`, the label `label` and the count `show_years`.

## Fixtures

`minimal` (two birthdays), `maximal` (Letter, a 40-character title, 60 rows with labels to the 30-character cap, so every month's list overflows and warns), `a4` (pt, A4, the two days of Carnaval as two rows), `week-numbers` (de, A4, Monday with ISO weeks, week 53 in January, the two Christmas days as two rows), `monday-letter` (it, Letter, Monday with weeks in the narrow 22 pt cells, a leap 29 February, Natale and Santo Stefano as two rows), `saturday` (fr, A4, a Saturday week with Friday as the day of rest, a break running into the next year), `school-year` (es, September to August, "2027–28" and "Enero 2028", a winter break across the year end, a 29 February birthday) and `spans` (nl, Monday, holiday spans before the window, across months and across the year end, overlapping holiday and event spans, a birthday and an event on a holiday span, a reversed span, a day outside the window and a birthday after it).

## Check notes

`npm run check -- year_calendar` prints the warnings the `maximal` and `spans` fixtures exist to raise, the Word note and the regions note above, and nothing else.

## Example

The Okafor-Lind household's 2027, Sunday first, in English. Twelve holidays, each on the day off: the eleven US federal holidays, with Juneteenth (18 June), Independence Day (5 July) and Christmas Day (24 December) labelled "observed", plus New Year's Day 2028 observed on 31 December. Five birthdays (Grandma Adaeze's with `show_years` off), a wedding anniversary, spring break from 29 March to 2 April as a holiday span (school is out), Camp Tamarack from 19 to 23 July and a week at the lake cabin as event spans, school's last and first days, a concert, a recital and a run, and a block party on Sunday 4 July beside the observed holiday: twenty-seven marks, at most three in a month.

## The owner's answers

1. **A month per page:** neither, in 0.1; a planner is its own quill.
2. **Computed holidays:** no; a set right for three countries is wrong by omission for the rest.
3. **Wall sizes:** left to scaling; a new `paper` value is a PATCH.
4. **The key's words:** all seven languages ship, listed above for checking.
5. **A Home and hobby kit:** no; the language tables stay in this quill.

## Sources

- https://en.wikipedia.org/wiki/ISO_week_date
- https://www.timeanddate.com/calendar/days/first-day-of-the-week.html
- https://www.unicode.org/reports/tr35/tr35-69/tr35-info.html
- https://github.com/unicode-org/cldr-json (cldr-dates-full 49.0.0, ca-gregorian.json)
- https://www.fedtools.com/holidays/2027
- https://www.core77.com/blog/consumer_product/organizing_the_year_designing_calendars_and_planners_27713.asp
- https://forum.typst.app/t/can-i-display-the-long-form-of-a-month-in-datetime-display-in-a-language-other-than-english/1070/2
- https://knightadrc.wustl.edu/professionals-clinicians/poster-printing/fonts-posters/
- https://github.com/rsms/inter/releases/tag/v4.1
