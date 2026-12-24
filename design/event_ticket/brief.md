# Event ticket

## The document's job

An admission ticket lets one person into one event. A volunteer for a school drama club, a church fundraiser or a community concert fills it in. The patron reads it for the event, day, time and seat; the door reads the event, day and number in three seconds, then keeps the stub as the count. The quill prints a numbered run, or one ticket for each seat on a list: the category's "one card for each name on a list".

## Convention

No standard governs a printed admission ticket. Stock and print shops agree on what one carries: the event name as the largest line, the weekday, date and time, the venue, the seat or a tier, the price, a sequential number in the same place on every ticket, a short terms line, the organiser's website or phone, and a stub across a perforation repeating the number, event, date and seat.

## Size and output

A ticket's size is its format, so there is no `paper` field; `print_on` says how tickets reach paper. Every output puts the stub at the right-hand end. The sheets and the print shop's page are the `cards` kit's (`each-card`, `card-grid`); the quill draws one ticket.

| `print_on` | Page | Ticket, stub | Clear zone | Body / stub measure | Usable height |
| --- | --- | --- | --- | --- | --- |
| `letter_sheet` (default) | US Letter landscape, 8 (2 × 4) edge to edge | 5.5 × 2.125 in, 2 in stub | 5 mm at every edge, 0.125 in either side of the division | 228.8 / 120.8 pt | 124.6 pt |
| `a4_sheet` | A4 landscape, 8 (2 × 4) edge to edge | 148.5 × 52.5 mm, 52.5 mm stub | as above | 248.9 / 125.6 pt | 120.4 pt |
| `print_shop` | One ticket a page, 0.125 in white bleed, trim box on the ticket, no crop marks | 5.5 × 2 in, 2 in stub | 0.125 in, the shops' safe area | 234 / 126 pt | 126 pt |

The kit measured both sheet grids in the rendered PDF: no margin, cards edge to edge. The 5 mm clear zone, shared with `name_badge` and `business_cards`, keeps ink off a home printer's unprintable edge and clear of its drift; a shop trims to the file, so its safe area suffices. The `print_shop` description says most shops take one ticket and number the run themselves, should perforate 2 in from the right, and may flag the 7 pt type in preflight.

Whether a commercial perforated stock matches the Letter grid was not measured (no sheet to hand); the description says only that the sheet is to cut apart.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `event` | text, max 48 | Two lines at 18 pt. |
| `starts` | datetime | A named date, with the time a ticket needs. |
| `doors_open` | integer?, 0 to 240 | Minutes before the start. Optional: 0 ("doors at the start", printed as the start time) differs from not saying. |
| `tickets` | enum `numbered_run`, `seat_list`; default `numbered_run` | `numbered_run` carries `count` (1 to 400, default 8, one sheet) and `tier` (text, max 20, default "General admission"). `seat_list` carries nothing and reads `seats`. |
| `seats` | rows, max 400, `ui.layout: table`: `section` (max 10), `row` (max 3), `seat` (max 4), `price` (number?, 0 to 100,000) | One ticket each under `seat_list`; a row's price overrides the event's. Under a numbered run, rows warn and do not print; a seat list with no rows warns and prints the blank run of eight. `example: []`, so the example document is a numbered run. |
| `first_number` | integer, 1 to 99,000, default 1 | So a second run continues at 401. The empty document's blank 0 reads as 1. A list numbers in row order. |
| `number_prefix` | text, max 4 | Printed before every number, such as "WW-". |
| `price` | number?, 0 to 100,000 | Unanswered prints none; 0 prints "Free". |
| `currency` | enum, the gallery's 19 ISO 4217 codes, default `USD` | The `money` kit's vocabulary and symbols. |
| `terms` | text, max 64 | One line of small print. 64 characters is what one 7 pt line of the narrowest body holds. |
| `qr_text` | text, max 80 | An address or number for the stub's code; `{number}` is the printed number. Blank draws no code. The description says a sequential code speeds check-in but does not stop copying. |
| `print_on` | enum, above | Declared last among ungrouped fields. |
| `venue` | object: `name` (max 32), `address` (lines, max 32) | The shared party shape, printed as one line: name and address lines joined by commas. |
| `organizer` | object: `name` (max 40), `website` (max 32), `phone` (max 16) | The name prints above the event; website and phone close the foot. |

`seats` sits at the top level, not inside the `seat_list` variant: the reference documents only scalar variant fields, and a model fills a flat array more reliably than one nested in a `oneOf`.

Left out: a subtitle and a holder's name (the height is spent); a tier on a seat row (the section is the tier); a back; a stored number, weekday or door time; other barcodes; a locale.

## What the plate computes

Each number, `first_number` plus its index, zero-padded to the run's widest and at least three digits ("WW-101"), nine characters at most; the weekday; the door time; each price in its currency, through `money-kit`'s `money(.., whole: true)` ("$8", "€12.50", "SEK 1,500.00"), with 0 as "Free"; the QR payload; the sheets. A blank `tickets` reads as a run of 8 with no tier.

Dates print in one US pattern on every output, as the invoice's do: "Friday, March 12, 2027 · 7:00 pm · doors 6:30 pm" on the body (12-hour clock, lowercase "pm") and "Fri, Mar 12, 2027 · 7:00 pm" on the stub. Day-first order needs a locale field, which waits for a later version.

## The QR code

The `cards` kit's `qr`, over the vendored `qrypst` 0.1.1, at error correction M. The code sits at the foot of the stub, the part the door handles: 0.75 in square, its four-module quiet zone inside that square. Measured with `cards.qr-modules`: byte mode at M holds 84 bytes in version 5, 37 modules plus 8 of quiet zone, so a module is 54 pt / 45 = 0.42 mm, above the kit's 0.4 mm floor. A full `qr_text` (80 characters, `{number}` replaced by up to 9) is at most 81 bytes of ASCII, so it never leaves version 5; the example's 40 bytes is version 3, 0.52 mm a module. A payload of other scripts counts its UTF-8 bytes; past 84 it reaches version 6 (0.39 mm) and the kit warns at `qr_text`. Every code of a run is the same version, since every number in it has the same width.

The code's black squares, not its white margin, meet the stub's left text edge and the small print's baseline: the quiet zone runs into the clear space beside and below, which is white either way.

## Design

The convention is the theatre ticket with its numbered stub. The one idea is **the numbering machine**: the number in a monospaced face in one accent, ticket red `#A6192E`, printed twice and mirrored either side of the division, top right of the body and top left of the stub, with "Admit one" to its right. All else is black on white. The red is 7.5:1 on white and prints dark grey (L* about 36), the strongest mark after the event name.

The division is not drawn, since a printed line beside a real perforation reads as a misprint; on the sheets a 2 mm hairline tick (0.3 pt, 40 % grey, the kit's cut-tick stroke) marks each end that meets a cut inside the sheet. Ends at the paper edge get none, since a home printer clips them, and the shop's page gets none.

- Typefaces: Barlow Condensed SemiBold for the event, Barlow Regular and Medium for the facts, IBM Plex Mono Medium for numbers. All OFL, static TTFs from Google Fonts' `ofl/`. No other quill or kit uses Barlow or Plex Mono; `business_cards`, in progress, takes IBM Plex Serif and Plex Sans Condensed, so the pairings differ. Barlow Condensed is a width of Barlow to the engine, so the plate sets it as Barlow at 75 % stretch.
- Type scale, four sizes: 18 pt event (shrinks a point at a time to 15 pt, then warns); 13 pt number, seat or tier, and price; 9 pt facts; 7 pt organiser and "Admit one" in capitals tracked 0.08 em, terms and contacts, the stub's event and date. Business-card shops ask for 8 pt; 7 pt is normal on tickets and reads cleanly in Barlow, a text face with no hairlines. Lines are measured from cap height to baseline, so each gap below is the white between them.
- Body, top down: organiser and number on one baseline; 10 pt; the event (leading 0.35 em, balanced breaks); 8 pt; date line; 5 pt; venue line. Bottom up: small print on its last baseline at the clear zone; 6 pt; seat or tier left, price right. The space left falls between the two groups, so tickets of one run register and a long event takes the slack.
- Stub, top down: number and "Admit one"; 7 pt; event at 7 pt; 4 pt; short date; 6 pt; seat or tier at 9 pt. The code sits at the foot.

Measured at the narrowest body (Letter, 228.8 pt) and in the A4 maximal fixture:

- A two-line event, date, a 7 pt venue line, seat line and two lines of small print fill about 103 pt of A4's 120.4 pt, leaving 17 pt between the two groups.
- Organiser and number: a 40-character name in tracked capitals is about 168 pt; with a nine-character number (70 pt) it does not fit Letter, so the tracking closes to 0.02 em, and past that the name is cut at the number and warns. Six-character numbers leave room for any realistic 40-character name.
- Date: the worst line, "Wednesday, September 29, 2027 · 10:30 pm · doors 10:00 pm", is 232 pt, so on Letter it prints with weekday and month cut to three letters (it fits A4 in full).
- Venue: at 9 pt where it fits, else 7 pt (about 68 characters), else cut and warned.
- Seat and price: at 13 pt where both fit with 1 em between, else both at 9 pt, else the seat is cut before the price and warns at the row's section. "Grand Tier · Row AAA · Seat 1124" is 178 pt at 13 pt.
- Stub seat: one line where it fits, else the section above the row and seat.
- Small print: terms and contacts on one line where they fit, else the contacts on a line of their own; more than two lines warns at `terms`. Neither a website nor a phone breaks, and nothing is inserted to break them.
- Long unbreakable words (60 W's in the hostile document) stay inside their half of the ticket: each half clips at the division and at the card's edge, and every field that overflows warns.

Little content prints no empty label. The maximal fixture fills every field to its bound on `a4_sheet`, with the September date.

## The blank

A **document**. With nothing typed, eight tickets numbered 001 to 008 with stubs and "Admit one"; the blank form adds the default tier, "General admission", to both halves. Plain numbered tickets, which people do print.

## Fonts and scripts

Barlow covers Latin, Latin Extended and Vietnamese, and no Greek or Cyrillic; IBM Plex Mono covers Latin and Cyrillic. Plex's Reserved Font Name ("Plex") does not touch unmodified files.

Tested with a Greek venue (Θέατρο Ολύμπια), a Cyrillic address and tier (ул. Садовая, Партер) and a Japanese organiser (東京市民合唱団): Greek and Japanese print as boxes, and Cyrillic is filled in silently from Plex Mono, so the line mixes faces. The plate therefore checks every printed text field against Barlow's character set (as `fc-query` lists it, letters that decompose into covered letters and accents included) and warns at the field: "The ticket's typefaces have only Latin letters and cannot print …". A QR payload in any script encodes and scans; it is not printed.

Currency symbols are the `money` kit's: CHF and INR print their codes, and every symbol it prints is in Barlow.

## Example content

The Maplewood Middle School Drama Club presents *The Wind in the Willows*, Friday, March 12, 2027 at 7 pm, doors 30 minutes before, at Maplewood Middle School, 1420 Orchard Road. Eight general-admission tickets, WW-101 to WW-108, at $8; terms "All sales final. Proceeds fund the spring trip."; maplewooddrama.example, (503) 555-0142; `qr_text` is `https://maplewooddrama.example/in/{number}`.

## What Word cannot hold

- `docx::rasterized`: the QR codes become pictures, which scan the same.
- `docx::font_weight_flattened`: Word has no separate Medium, so Barlow's Regular and Medium print alike.
- Through LibreOffice, the Letter sheet puts six tickets on its first page and two on a second. The sheet fills the page exactly and Word's rows are written "at least" their height, so any height LibreOffice adds to a cell pushes the fourth row over; the kit's bare grid of the same cards keeps its four rows. I could not find a ticket structure that avoids it (feedback filed). A print shop's file is the PDF in any case.

## Fields no click reaches

- `print_on`: it chooses the page, not anything printed.
- `currency`: it reaches the page only inside the price, which `money` returns as one string, claimed for `price` (or the row's price).

`first_number` and `number_prefix` reach the page through the number (the prefix by `qm.ink`, the digits by `qm.region`). "Admit one" is claimed for `tickets`, and a click on a ticket's empty paper opens its seat row or the run's count.

## Fixtures

- `minimal.md`: a pancake breakfast with a name, a time, a price and a hall; no organiser, no code.
- `maximal.md`: every field at its bound on `a4_sheet`, a seat list of ten (two sheets) with prices of €99,999, €2,500.50, Free and the event's €1,250.75, numbers GALA99000 to GALA99009.
- `seat_list.md`: a band concert on Letter with reserved seats in four sections, three prices and two comps; nine seats, so the second sheet holds one ticket.
- `a4_sheet.md`: a choir concert in euros, twelve unreserved tickets, two sheets.
- `print_shop.md`: a harvest supper, two tickets, one to a page with bleed, `doors_open: 0`.

## Speed

400 tickets render in about 7 s, and 14 s with 400 codes (the kit's codes take about 7 s of that). The measuring that keeps each line on one line costs about 17 ms a ticket.

## Check notes

`npm run check -- event_ticket` passes. Its notes: the two Word warnings above, and `currency` and `print_on` unreached, as explained.

The editor-form screenshot could not be taken in this workspace (`form-shot.mjs` needs Playwright's Chromium). The form was read from `quillmark schema`: fields in the order above, the run's count and tier under Tickets, seats as a table, venue and organiser as groups last.

## Sources

- https://www.4over4.com/article/event-ticket-layout-ideas-that-read-fast-at-the-gate
- https://www.avery.com/products/cards/16431
- https://www.avery.com/help/article/formatting-ticket-stub
- https://scanova.io/blog/minimum-qr-code-size/
- https://typst.app/universe/package/qrypst
