# Timesheet

## The document's job

A timesheet says who worked how long on what in one week. The person who worked fills it in; the client or a manager checks it and signs; whoever bills or pays works from the total. It is approved more often than it is read, so the totals and the two signatures matter most.

## Convention

The weekly grid: a row for each job, a column for each day, totals along both edges, and a signature each for the worker and the approver. Many are still filled in by hand.

## Fields

Shared with the invoice, key for key: `number`, `reference`, `currency`, `paper`, `bill_to` (titled "Client"), `from`, and in each row `description`. `bill_to` is a name and `from` a name and a logo, which is what the page prints.

| Field | Type | Why |
| --- | --- | --- |
| `week_starting` | date, no default | The first day of the week. The columns start on it, so weeks from Sunday or Saturday need no setting; a form with no date runs from Monday. No default, because `today` is seldom the first day of the week being written up. |
| `jobs` | rows of `description`, `mon` to `sun` | The grid as it looks. The day keys are names and not positions, so Friday's hours stay Friday's whatever day the week starts. Each is optional: blank prints nothing and a written 0 prints. At most 24 hours a cell; a day adding up to more warns, and so do hours in no week. No second line under a job, as an invoice line has: a manager approves hours by the job's name, and anything unusual goes in the note. |
| `rate` | number? | An hourly price, for a timesheet that goes out with an invoice. Blank prints hours alone. |
| `worker`, `approval` | objects: `name`, `title` | The two who sign. `approval` is the same key and shape as on the purchase order. |

Left out on purpose: totals (computed); start and end times (a time clock's record, a different document); overtime (what counts as overtime differs by state, contract and day; a second row, "Press checks, overtime", says it plainly); a rate for each job (two rates are two timesheets, or lines on the invoice); tax (the invoice's).

## What the plate computes

The date of each column, the hours of each job, each day and the week, and the week's price.

## Design

**A record kept inside, so it looks like one.** The kit's other pages go to a client or a supplier and open on a letterhead over a band of color. This one is filled in by a worker and signed by a manager, so it has neither: a small heading, the business's name with its logo beside it, and one line that says who worked, which week, for which client and under which reference. No address prints, since nobody posts it. The only tint is the plain grey behind Saturday and Sunday, which finds the weekend at a glance.

**The week is the page.** The paper lies sideways, which gives each day a cell 0.72 inch wide, wide enough for a pen. The seven days are equal columns with their dates under their names, so a gap or a long day shows as a shape; only a longer decimal than a quarter hour widens them. Totals close both edges, so the week's hours stand in the corner of the grid, where a payroll clerk reads them. Rows are up to half an inch high and share what the page has left. The grid is drawn in the muted grey at 0.5 pt, darker than the kit's hairline, since here the lines are the content.

**The price is a remark.** With an hourly rate, one small grey line under the grid says the hours, the rate and what they come to. Without one there is no line. An amount to pay belongs to the invoice.

Two agencies' sheets, read as text, have the same parts in the same order: the New York City Comptroller's [weekly timesheet](https://comptroller.nyc.gov/wp-content/uploads/2024/10/Weekly-Timesheet.pdf) and the State of Arkansas's [weekly time sheet](https://sas.arkansas.gov/wp-content/uploads/Weekly-Timesheet-7.01.2025.pdf) put the week and the person first, the grid with its totals next, and the worker's and the supervisor's signatures, each with a date, last. Both give a row to each day; the rows here are jobs, since the hours are billed by job.

The blank is a **paper form**, the one member of the kit whose blank is. It is the same page: while no hours are typed it prints eight rows and a total with a cell for every day, rules under "Worked by", "Week", "Client" and "Reference", lines for notes, and two lines to sign. Whatever is filled in at the head prints in place of its rule, so a business can fill in its own name, the week's jobs and a manager's title once and print a stack; an hourly rate waits until there are hours. Named jobs leave two rows empty for the one nobody foresaw.

Capacity: thirteen jobs with a note on one page, or fourteen on a form, on Letter and A4 alike; a long name or note takes from that. Where a page is full, the lines for notes give way first, then a form's empty rows. Past that, the last jobs and the total go over with the signatures under a repeated heading, so nobody signs a sheet without hours on it. A little of the page is left free, so that Word, which sets a line slightly taller, keeps the signatures on it. A timesheet with no number carries the worker and the week in its running title.

## Fonts and scripts

The kit's Figtree covers the Latin of western, central and northern Europe; "Łukasz Żółć & Ærøskøbing Straße" sets whole. Tested in a name and an address: Greek prints in part: the engine falls back to Noto Sans Math, so it looks foreign beside Figtree and takes no semibold, and a word that begins with an accented letter (Άννα, Έλλη) draws empty boxes. Cyrillic and Japanese draw empty boxes throughout. The render warns of every empty box with `typst::missing_glyph`. English only for now, as for every quill but the calendar.

## What Word cannot hold

- `docx::font_weight_flattened`: medium weight becomes regular.
- The two rules of a signature meet in one line.
- Rows. The PDF never splits a row; through LibreOffice a long document can split a job whose name wraps.

Everything else, the head, the table with its repeating header, the totals, the foot under them and the page count, is Word's own. Looked at through LibreOffice, not Word itself.

## Fields no click reaches

In the example, `paper` (it sets the page).

## Showcase

`showcase.md` is the example with its organisation's logo, which an example document cannot hold.

## Fixtures

`minimal` (no business, no client); `maximal` (30 jobs, three pages); `a4` (GBP); `sunday` (a week from Sunday, a written 0); `by_hand` (a business's own blank form); `by_hand_full` (the same with long names and two jobs named); `by_hand_long` (twenty jobs named, two pages); `unbroken` (long tokens, long decimals, a day of 26 hours, which warns on purpose).
