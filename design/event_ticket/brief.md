# Event ticket

## The document's job

An admission ticket lets one person into one event. A volunteer for a school drama club, a church fundraiser or a community concert fills it in. The patron reads it for the event, day, time and seat; the door reads the event, day and number in three seconds, then keeps the stub as the count. The quill prints a numbered run, or one ticket for each seat on a list: the category's "one card for each name on a list".

## Convention

No standard governs a printed admission ticket. Stock and print shops agree on what one carries: the event name as the largest line, the weekday, date and time, the venue, the seat or a tier, the price, a sequential number in the same place on every ticket, a short terms line, the organiser's website or phone, and a stub across a perforation repeating the number, event, date and seat.

## Size and output

A ticket's size is its format, so there is no `paper` field; `print_on` says how tickets reach paper. Every output puts the stub at the right-hand end.

| `print_on` | Page | Ticket, stub | Clear zone | Body / stub measure | Usable height |
| --- | --- | --- | --- | --- | --- |
| `letter_sheet` (default) | US Letter landscape, 8 (2 x 4) edge to edge | 5.5 x 2.125 in, 2 in stub | 5 mm at cut edges, 0.125 in either side of the division | 228.8 / 120.8 pt | 124.6 pt |
| `a4_sheet` | A4 landscape, 8 (2 x 4) edge to edge | 148.5 x 52.5 mm, 52.5 mm stub | as above | 248.9 / 125.6 pt | 120.4 pt |
| `print_shop` | One ticket a page, 0.125 in white bleed, no crop marks | 5.5 x 2 in, 2 in stub | 0.125 in, the shops' safe area | 234 / 126 pt | 126 pt |

The Letter sheet matches the common perforated ticket stock; plain card cuts by measurement. The 5 mm clear zone, shared with `name_badge` and `business_cards`, keeps ink off a home printer's unprintable edge and clear of its drift; a shop trims to the file, so its safe area suffices. The `print_shop` description says most shops want one page and number the run themselves, should perforate 2 in from the right, and may flag the 7 pt type in preflight.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `event` | text, max 48 | Two lines at 18 pt. |
| `starts` | datetime | A named date, with the time a ticket needs. |
| `doors_open` | integer?, 0 to 240 | Minutes before the start. Optional: 0 ("doors at the start") differs from not saying. |
| `tickets` | enum `numbered_run`, `seat_list`; default `numbered_run` | `numbered_run` carries `count` (1 to 400, default 8, one Letter sheet) and `tier` (text, max 20, default "General admission"). `seat_list` carries nothing and reads `seats`. |
| `seats` | rows, max 400, `ui.layout: table`: `section` (max 10), `row` (max 3), `seat` (max 4), `price` (number?, min 0) | One ticket each under `seat_list`; a row's price overrides the event's. Under `numbered_run` rows are ignored with a `qm.warn`; `seat_list` with no rows warns and prints the blank run of eight. |
| `first_number` | integer, 0 to 99,000, default 1 | So a second run continues at 401. 0, the empty document's blank, reads as 1. A list numbers in row order. |
| `number_prefix` | text, max 4 | Printed before every number, such as "WW-". |
| `price` | number?, min 0 | Unanswered prints none; 0 prints "Free". |
| `currency` | enum, the billing quills' 19 ISO 4217 codes, default `USD` | Shared money vocabulary. |
| `terms` | text, max 80 | "All sales final. No late seating." |
| `qr_text` | text, max 90 | An ASCII link or number for the code; `{number}` is the printed number, as in `https://maplewooddrama.example/in/{number}`. Blank draws no code. The description says a sequential code speeds check-in but does not stop copying. |
| `print_on` | enum, above | Declared last among ungrouped fields. |
| `venue` | object: `name` (max 32), `address` (lines, max 32) | The shared party shape, printed as one line: name and address lines joined by commas. |
| `organizer` | object: `name` (max 32), `website` (max 32), `phone` (max 16) | The name prints above the event; website and phone close the foot. |

`seats` sits at the top level, not inside the `seat_list` variant: the reference documents only scalar variant fields, and a model fills a flat array more reliably than one nested in a `oneOf`.

Left out: a subtitle and a holder's name (the height is spent); a tier on a seat row (the section is the tier); a back; a stored number, weekday or door time; other barcodes; a locale.

## What the plate computes

Each number, `first_number` plus its index, zero-padded to the run's widest and at least three digits ("WW-101"), nine characters at most; the weekday; the door time; each price in its currency; the QR payload; the sheets. A blank `tickets` reads as `numbered_run` with 8 tickets and no tier.

Dates print in one US pattern on every output, as the invoice's do: "Friday, March 12, 2027 · 7:00 pm · doors 6:30 pm" on the body (12-hour clock, lowercase "pm") and "Fri, Mar 12, 2027 · 7:00 pm" on the stub. Day-first order needs a locale field, which waits for a later version.

## The QR code

No encoder ships with the engine. The build uses `zebra` 0.1.0 (MIT, a WebAssembly plugin) if the engine loads plugins, else `codetastic` 0.2.2 (MIT, pure Typst, likely needing a patch for Typst 0.15) recorded as a modified file; failing both, `qr_text` waits for a later version.

The code sits on the stub, the part the door handles: 0.75 in square with its four-module quiet zone, error correction M. A full `qr_text` is at most 91 bytes, version 6 (41 modules), so a module is 0.39 mm. `codetastic` encodes ISO-8859-1; a character outside it warns and draws no code.

## Design

The convention is the theatre ticket with its numbered stub. The one idea is **the numbering machine**: the number in a monospaced face in one accent, ticket red `#A6192E`, printed twice and mirrored either side of the division, top right of the body and top left of the stub, with "Admit one" to its right. All else is black on white. The red is 7.5:1 on white and prints dark grey (L* about 36), the strongest mark after the event name.

The division is not drawn, since a printed line beside a real perforation reads as a misprint; on the sheets a 2 mm hairline tick marks each end that meets an interior cut, inside the clear zone. Ends at the paper edge get none, since a home printer clips them.

- Typefaces: Barlow Condensed SemiBold for the event, Barlow Regular and Medium for the facts, IBM Plex Mono Medium for numbers. All OFL, static TTFs in Google Fonts' `ofl/`.
- Type scale, four sizes: 18 pt event (shrinks to 15 pt, then `qm.warn`); 13 pt number and seat or tier; 9 pt facts; 7 pt organiser and "Admit one" in tracked capitals, and terms and the stub's event and date. Business-card shops ask for 8 pt; 7 pt is normal on tickets and reads cleanly in Barlow.

Vertical budget in points, against A4's 120.4, the smallest height:

| Body | pt | Stub | pt |
| --- | --- | --- | --- |
| Organiser (7 pt caps) left, number (13 pt) right | 15 | Number left, "Admit one" right | 15 |
| space | 2 | space | 2 |
| Event, two lines at 18 pt | 38 | Event, two lines at 7 pt | 17 |
| space | 4 | Date and time, 7 pt | 8.5 |
| Date, time, doors; then venue (9 pt) | 22 | Seat or tier, 9 pt | 11 |
| space | 2 | space | 4 |
| Seat or tier (13 pt) left, price (9 pt) right | 15 | QR code | 54 |
| space | 2 | | |
| Terms, website, phone (7 pt, two lines) | 17 | | |
| **Total** | **117** | **Total** | **111.5** |

Widths, measured in these faces against the narrowest body, Letter's 228.8 pt: organiser and number about 215 pt; the example date line 184 pt. The worst date line, "Wednesday, September 29, 2027 · 10:30 pm · doors 10:00 pm", is 233 pt, so an overrunning line shortens weekday and month to three letters, as the stub does (177 pt, which always fits). On the stub the worst date is 87 of 121 pt, and a nine-character number (about 70 pt) shares the top line with "Admit one". "Mezzanine · Row AA · Seat 112" at 13 pt is about 164 pt, beside the price. The foot holds 160 characters and needs 135. A long venue line drops to 7 pt, where it holds 66 characters, then warns.

Little content prints no empty label. The maximal fixture fills every field to its bound on `a4_sheet`, with the September date.

## The blank

A **document**. With nothing typed, eight tickets numbered 001 to 008 with stubs and "Admit one": plain numbered tickets, which people do print.

## Fonts and scripts

Barlow and IBM Plex Mono cover Latin, Latin Extended and Vietnamese. Plex's Reserved Font Name does not touch unmodified files. A currency whose symbol Barlow lacks (rupee, won) prints its code.

## Example content

The Maplewood Middle School Drama Club presents *The Wind in the Willows*, Friday, March 12, 2027 at 7 pm, doors 30 minutes before, at the school auditorium, 1420 Orchard Road. Eight general-admission tickets, WW-101 to WW-108, at $8; terms "All sales final. Proceeds fund the spring trip."; maplewooddrama.example, (503) 555-0142; `qr_text` is the URL above, about 40 bytes, version 3.

## To settle at build

- Which end the stock perforates, and whether its columns mirror. The plate sets the stub side per column in one constant, right by default; measure a sheet.
- Whether the engine loads WebAssembly plugins, and how long 400 codes take.
- What Word cannot hold: expect `docx::rasterized` for the code.
- Fields no click reaches: `print_on`; `first_number` and `number_prefix` reach the page only through the number, claimed with `qm.region`.

## Open questions for the gallery's owner

1. A shared kit. `event_ticket`, `name_badge` and `business_cards` impose cards by the same rules (edge-to-edge grids, the 5 mm clear zone, cut ticks, mirrored backs, bleed pages), and two draw QR codes. Each is self-contained for now; should a small kit carry that code once?
2. May the gallery vendor a patched third-party package (`codetastic`), recorded in `provenance.yaml`?

## Sources

- https://www.4over4.com/article/event-ticket-layout-ideas-that-read-fast-at-the-gate
- https://www.avery.com/products/cards/16431
- https://www.avery.com/help/article/formatting-ticket-stub
- https://scanova.io/blog/minimum-qr-code-size/
- https://typst.app/universe/package/codetastic
- https://typst.app/universe/package/zebra
