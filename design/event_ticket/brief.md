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
| `print_shop` | One ticket a page, 0.125 in bleed, solid red stub, trim box on the ticket, no crop marks | 5.5 × 2 in, 2 in stub | 0.125 in, the shops' safe area | 234 / 126 pt | 126 pt |

The kit measured both sheet grids in the rendered PDF: no margin, cards edge to edge. The 5 mm clear zone, shared with `name_badge` and `business_cards`, keeps ink off a home printer's unprintable edge and clear of its drift; a shop trims to the file, so its safe area suffices. The `print_shop` description says most shops take one ticket and number the run themselves, should perforate 2 in from the right, and may flag the 7 to 7.5 pt type in preflight.

Whether a commercial perforated stock matches the Letter grid was not measured (no sheet to hand); the description says only that the sheet is to cut apart.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `event` | text, max 48 | Two lines at 18 pt, in the fullest ticket. |
| `starts` | datetime | A named date, with the time a ticket needs. A start at 00:00 prints as midnight on the day before (2027-12-25T00:00 is "Friday, December 24, 2027 · midnight"), the way a Midnight Mass or a New Year's Eve concert is billed; the help text says so. |
| `doors_open` | integer?, 0 to 240 | Minutes before the start. Optional: 0 (printed "doors at the start") differs from not saying. |
| `tickets` | enum `numbered_run`, `seat_list`; default `numbered_run` | `numbered_run` carries `count` (1 to 400, default 8, one sheet) and `tier` (text, max 20, default "General admission"). `seat_list` carries nothing and reads `seats`. |
| `seats` | rows, max 400, `ui.layout: table`: `section` (max 16, for Dress Circle, Upper Grand Tier, Lower Balcony), `row` (max 3), `seat` (max 4), `price` (number?, 0 to 100,000) | One ticket each under `seat_list`; a row's price overrides the event's. Under a numbered run, rows warn and do not print; a seat list with no rows warns and prints the blank run of eight. A line with no section, row or seat warns at the line, since it still prints and numbers a ticket, and so does a line that repeats an earlier seat (compared without case or surrounding spaces). `example: []`, so the example document is a numbered run. |
| `first_number` | integer, 1 to 99,000, default 1 | So a second run continues at 401. The empty document's blank 0 reads as 1. A list numbers in row order. |
| `number_prefix` | text, max 4 | Printed before every number, such as "WW-". |
| `price` | number?, 0 to 100,000 | Unanswered prints none; 0 prints "Free". |
| `currency` | enum, the gallery's 19 ISO 4217 codes, default `USD` | The `money` kit's vocabulary and symbols. |
| `terms` | text, max 64 | One line of small print. 64 characters is what one 7 pt line of the narrowest body holds, the size it falls to. |
| `qr_text` | text, max 80 | An address or number for the stub's code; `{number}` is the printed number. Blank draws no code. The description says a sequential code speeds check-in but does not stop copying. |
| `print_on` | enum, above | Declared last among ungrouped fields. |
| `venue` | object: `name` (max 32), `address` (lines, max 32 in all, as the help text says) | The shared party shape: name and address lines joined by commas, with the address on a second line where one line cannot hold both. |
| `organizer` | object: `name` (max 40), `logo` (image), `website` (max 32), `phone` (max 20, so "+1 (360) 555-0187 x9" fits; the shared `phone` is 32 to 40 elsewhere, and a longer one warns as over-length) | The name prints above the event, the logo at the event's right; website and phone close the foot. |

`seats` sits at the top level, not inside the `seat_list` variant: the reference documents only scalar variant fields, and a model fills a flat array more reliably than one nested in a `oneOf`.

Left out: a subtitle and a holder's name (the height is spent); a tier on a seat row (the section is the tier); a back; a stored number, weekday or door time; other barcodes; a locale.

## What the plate computes

Each number, `first_number` plus its index, zero-padded to the run's widest and at least three digits ("WW-101"), nine characters at most; the weekday; the door time; each price in its currency, through `money-kit`'s `money(.., whole: true)` ("$8", "€12.50", "SEK 1,500"), with 0 as "Free"; the QR payload; the sheets. A blank `tickets` reads as a run of 8 with no tier.

Dates print in one US pattern on every output, as the invoice's do: "Friday, March 12, 2027 · 7:00 pm · doors 6:30 pm" on the body (12-hour clock, lowercase "pm") and "Fri, Mar 12, 2027 · 7:00 pm" on the stub. 12:00 prints as "noon" and 00:00 as "midnight", since "12:00 am" is the ambiguous form. A start at midnight is dated the day before, so the ticket names the evening the audience arrives. Where the doors open on an earlier day than the ticket names, the door time takes its weekday: a 1:00 am start with doors 240 is "Friday, January 1, 2027 · 1:00 am · doors Thu 9:00 pm". A door time at midnight is dated the day before by the same rule, so a 12:30 am New Year dance with doors 30 is "Friday, January 1, 2027 · 12:30 am · doors Thu at midnight"; "doors at midnight" alone would read as the end of the Friday. Doors at 0 print "doors at the start" rather than the start time twice. Day-first order needs a locale field, which waits for a later version.

## The QR code

The `cards` kit's `qr`, over the vendored `qrypst` 0.1.1, at error correction M. The code sits at the foot of the stub, the part the door handles: 0.75 to 1 in square, as large as the run's tallest stub leaves room for, its four-module quiet zone inside that square. At the least size, measured with `cards.qr-modules`: byte mode at M holds 84 bytes in version 5, 37 modules plus 8 of quiet zone, so a module is 54 pt / 45 = 0.42 mm, above the kit's 0.4 mm floor. A full `qr_text` (80 characters, `{number}` replaced by up to 9) is at most 81 bytes of ASCII, so it never leaves version 5; the example's 40 bytes is version 3, 0.52 mm a module. A payload of other scripts counts its UTF-8 bytes; past 84 it reaches version 6 (0.39 mm) and the kit warns at `qr_text`. Every code of a run is the same version, since every number in it has the same width.

The code's black squares, not its white margin, meet the stub's left text edge and the small print's baseline: the quiet zone runs into the clear space beside and below, which is white either way. On the shop's solid stub the quiet zone is a white panel, and the panel meets them instead; it is part of the code's picture (the kit's `ground`), so Word keeps it.

## Design

The convention is the theatre ticket with its numbered stub. The one idea is **the numbering machine**: the number in a monospaced face in one accent, ticket red `#A6192E`, printed twice and mirrored either side of the division, top right of the body and top left of the stub, with "Admit one" to its right. All else is black on white, but for the shop's stub. The red is 7.5:1 on white and prints dark grey (L* about 36), the strongest mark after the event name.

**The shop's stub is solid red**, its type white (7.5:1), running into the bleed on three sides. It says at once which part the door keeps, and it draws the division without a rule. The sheets leave the stub white: eight red panels would flood a home printer and stop short of the paper's edge.

On the shop's page the division is not drawn, since the shop perforates there and a printed line beside a real perforation reads as a misprint. The sheets print on plain paper, so there the division is a fine dashed rule (0.3 pt, 40 % grey, 1.5 pt dashes) to tear along, with a solid 2 mm tick at each end that meets a cut inside the sheet. The sheets run edge to edge and the `cards` kit draws cut ticks only in margins of 6 mm or more, so the plate marks the cuts itself: where four tickets meet, each draws its corner of a small cross (2 mm arms, 0.3 pt grey) along the two cuts, inside its own edges, so a lone ticket on a part sheet still shows its corner. Nothing is drawn at the paper's edge, which a home printer clips. The `print_on` help says to cut down the middle and across into four at the marks, then tear along the dashed line.

The `cards` kit's `inner-ticks` is left off. On these sheets the block of cards is the whole paper, so its ticks start at the paper's edge and run in over the ticket's 5 mm clear zone, which bounds them at about 14 pt; at the 10–12 pt the kit suggests, a printer that loses 4.2 mm at the edge (common on Letter lasers) prints nothing of them, and one that loses 3 mm prints a 1–2 mm stub that reads as a stray mark. The plate's corner crosses sit where four tickets meet, well inside any printable area, on the same cut lines, so a trimmer's blade is lined up on them.

- Typefaces: Barlow Condensed SemiBold for the event, Barlow Regular and Medium for the facts, IBM Plex Mono Medium for numbers. All OFL, static TTFs from Google Fonts' `ofl/`. No other quill or kit uses Barlow or Plex Mono; `business_cards` takes IBM Plex Serif and Plex Sans Condensed, so the pairings differ. Barlow Condensed is a width of Barlow to the engine, so the plate sets it as Barlow at 75 % stretch.
- Type scale: the event on one line at 40 down to 22 pt, or else on two at 40 down to 18 pt, the largest that leaves 12 pt between the body's halves (a full ticket takes 18 down to 15 pt, then warns); 16 pt reserved seat, or 13; 13 pt number and price; 11 pt date, stepping to 10 and 9; 9 pt venue and a tier; 7.5 pt organiser and "Admit one" in capitals tracked 0.08 em and set without kerning (Barlow kerns R before A open, which with the tracking pdftotext and pypdf read as a space: "DR AMA CLUB"), terms and contacts, the stub's event and date. Business-card shops ask for 8 pt; 7.5 pt is normal on tickets, a full ticket's small print falls to 7, and both read cleanly in Barlow, a text face with no hairlines. Lines are measured from cap height to baseline, so each gap below is the white between them.
- Body, top down: organiser and number on one baseline (a long organiser takes two lines beside the number, the first on its baseline); 10 pt; the event (leading 0.35 em; a name of a title and a subtitle breaks between them, after its first ": ", " – " or " — ", where each half fits a line at the size chosen, so "Swing Into Spring: / The Music of Duke Ellington"; any other two-line name is set to the narrowest measure that keeps its line count, so its lines come out near equal); 4 pt and a fifth of the event's size (8 pt at the least), clear of its descenders; date line; 5 pt; venue. Bottom up: small print on its last baseline at the clear zone; 6 pt; seat or tier left, price right at 13 pt. The space left falls between the two groups, so tickets of one run register and a long event takes the slack.
- What a run shares is settled once, before the first ticket: the event's size and measure, the venue's form, the seat line's form and the stub's. So every ticket of a run sets its seat at the same size and its stub's seat on as many lines, whatever its own seat holds.
- Stub, top down: number and "Admit one"; 7 pt; event at 7.5 pt, broken or balanced as the body's; 4.5 pt; short date; 6.5 pt; seat or tier at 9 pt. The code sits at the foot.
- A tier ("General admission") prints at 9 pt: on a run it says the least of any line, and at 13 pt it was the third-loudest. The price stays at 13 pt, so the line's weight sits at its right.

Measured at the narrowest body (Letter, 228.8 pt) and in the maximal fixture on both papers (the plate measures the two groups itself):

- A4 maximal: a one-line organiser, two-line event, date, venue on one 9 pt line, the seat line and two lines of small print fill 104.6 pt of 120.5 pt. Letter maximal, whose organiser takes two lines: 113.0 of 124.6 pt.
- Organiser and number: a 40-character name in tracked capitals is about 168 pt; with a nine-character number (70 pt) it does not fit Letter. The tracking first closes to 0.02 em; where that is still too long, the name takes two lines at 0.08 em beside the number (about 8.4 pt more), and only past two lines is it cut and warned. Nothing cuts the maximal fixture's "Riverbend Community Choral Society, Inc." any more.
- Date: the worst line, "Wednesday, September 29, 2027 · 10:30 pm · doors 10:00 pm", is 232 pt, so on Letter it prints with weekday and month cut to three letters (it fits A4 in full).
- Venue, the first that fits: one 9 pt line; the name and the address on two 9 pt lines, where the body still keeps 8 pt between its two groups; one 7 pt line (about 68 characters); two 7 pt lines; else cut and warned, at `venue.address` where the name alone fits a line and at `venue.name` where it does not. A second 9 pt line costs 10.8 pt. The Paris church in the hostile document takes two 9 pt lines. The maximal fixture's venue (63 characters) would leave 5.1 pt on A4 and 0.9 pt on Letter, so on both it falls to one 7 pt line: there the ticket is full, and a 9 pt second line would run the groups together.
- Seat and price: the price at 13 pt; the seat at 16 pt, or 13 pt, where every seat of the run fits beside its price with 1 em between, else every seat at 9 pt, else every seat at 9 pt with its section on a line above, else the seat is cut before the price and the row warns at its section. "Dress Circle · Row AA · Seat 101" fits at 13 pt on Letter; "Upper Grand Tier · Row AAA · Seat 1124" beside "€99,999" puts the maximal run at 9 pt.
- The logo stands at the right of the event's name, in the column the number heads and the price closes, at most 56 by 28 pt: as tall as the capitals of a name at 40 pt. The name takes the line it leaves, by the same steps, so a long name goes on two lines a little sooner. It is on the body alone, since the stub's solid would swallow a mark drawn for white paper. A ticket without one keeps the whole line.
- Stub seat: one line where every seat of the run fits one, else the section above the row and seat on every ticket.
- Small print: terms and contacts on one line where they fit, else the contacts on a line of their own; more than two lines warns at `terms`. The website and phone fit that line within their bounds; where they do not, the line breaks between them and warns at `organizer.website`. Nothing is inserted to break or hold them.
- Long unbreakable words (60 W's in the hostile document) stay inside their half of the ticket: each half clips at the division and at the card's edge, and every field that overflows warns.
- Typed text is never set in a `box`, which Word turns into non-breaking spaces (U+00A0) and hyphens (U+2011). The organiser, venue and seat print as plain text wherever they fit, which the plate has measured; only a value already warned as too long is cut off at its edge in a clipped box, which Word draws as a picture. Checked with `pdftotext` and `pypdf` on the PDF and `word/document.xml` of the `.docx`, for the example, every fixture and the markup, other-scripts, Swedish-kronor and long-value hostile documents: no U+2011, U+2060, U+200B, U+00AD, U+FEFF, U+202F or U+200C/D, and every typed value is found whole. What the page changes of what was typed, each a typesetting convention and none inside an address or number: the plate's middle dots between parts; Typst's smart quotes, which curl straight apostrophes and double quotes in the event, venue, terms and seat (`"Live"` copies out as `“Live”`); the organiser and "Admit one" set in capitals by `upper()`; and the price, which `money` computes, with its currency sign, and, for a currency printed as its code, a no-break space (U+00A0) between the code and the amount (`SEK 25`; CHF and INR too). The website and phone print with smart quotes off, so they copy out exactly as typed.
- Ligatures are off throughout. Barlow's standard ligatures draw a typed `--` as one long dash, so `xn--bcher-kva.example`, the ASCII form of every internationalised domain, printed as an address no one could type back, though its text layer still read `--`. Barlow's fi and fl ligatures are its f and i, f and l side by side, so nothing else on the page changes: the fixtures render pixel for pixel as before. Checked at 400 ppi: the website, a phone's `-- ext. 4` and a venue's `--` print with two hyphens.

Little content prints no empty label. The maximal fixture fills every field to its bound on `a4_sheet`, with the September date.

## Showcase

A sheet of eight shows no one ticket, so `showcase.md` prints one to a page for a shop: Birdorbs Theatre's *The Tempest*, with the theatre's round mark, four reserved seats in two pairs at two prices. A short name shows the event at 40 pt, a seat list shows the seat at 16 pt, and the solid stub shows only there.

## The blank

A **document**. With nothing typed, eight tickets numbered 001 to 008 with stubs and "Admit one"; the blank form adds the default tier, "General admission", to both halves. Plain numbered tickets, which people do print.

## Fonts and scripts

Barlow covers Latin, Latin Extended and Vietnamese, and no Greek or Cyrillic; IBM Plex Mono covers Latin and Cyrillic. Plex's Reserved Font Name ("Plex") does not touch unmodified files.

Tested with a Greek venue (Θέατρο Ολύμπια), a Cyrillic address and tier (ул. Садовая, Партер) and a Japanese organiser (東京市民合唱団): Greek prints, in a fallback face (`pdffonts` lists NotoSansMath-Regular beside Barlow); Cyrillic is filled in from Plex Mono; Japanese prints as boxes. Each line then mixes faces or loses letters, so the plate checks every printed text field against Barlow's character set (as `fc-query` lists it, letters that decompose into covered letters and accents included) and warns at the field, naming it, so that two fields with the same letters both warn (the engine merges warnings of the same text): "The ticket's typefaces have only Latin letters and cannot print “Θέατρο” in the section on line 2 of Seats …". `number_prefix` prints in Plex Mono, so it is checked against Plex Mono's set, which has Cyrillic: "ДВ-" prints and does not warn. A QR payload in any script encodes and scans; it is not printed.

Currency symbols are the `money` kit's: CHF and INR print their codes, and every symbol it prints is in Barlow.

## Example content

Birdorbs Theatre presents *The Wind in the Willows*, Friday, March 12, 2027 at 7 pm, doors 30 minutes before, at Fenner Street Playhouse, 62 Fenner Street. Eight general-admission tickets, WW-101 to WW-108, at $8; terms "All sales final. Proceeds fund the youth troupe."; theatre.birdorbs.example, (401) 555-0136; `qr_text` is `https://theatre.birdorbs.example/in/{number}`.

## What Word cannot hold

The Word file is for editing the text. The PDF is the file to print, and the `print_on` help says so: through LibreOffice (Word itself was not tried) no sheet or shop page comes out as it prints.

- `docx::rasterized`: the QR codes become pictures, which scan the same.
- `docx::font_weight_flattened`: Word has no separate Medium, so Barlow's Regular and Medium print alike.
- Every sheet spills. The Letter example puts six tickets on its first page and two on a second; `a4_sheet.docx`, `seat_list.docx` and `maximal.docx` are three pages each. The sheet fills the page exactly and Word's rows are written "at least" their height, so any height LibreOffice adds to a cell pushes the fourth row over; the kit's bare grid of the same cards keeps its four rows. I could not find a ticket structure that avoids it (feedback filed).
- `print_shop.docx` has a blank page after every ticket: its page is the trim size (396 × 144 pt, the bleed dropped), the ticket fills it, and the 1-twip paragraph that must follow a Word table goes to the next page. The page and that paragraph are the `cards` kit's and the exporter's, and a plate cannot set a ticket shorter in Word alone (feedback filed).
- On A4 sheets LibreOffice draws every upright line, the dashed division and the 2 mm ticks, turned on its side: the division runs across the ticket under the venue and through the stub. Letter draws them upright. The shapes are written the same way on both papers (`cx="0"`, `cy` the line's length); editing the A4 file's division from 1890000 EMU (52.5 mm) to 1900000 turns it upright again, so it is LibreOffice's reading of one length, not the plate's drawing (feedback filed).
- The cut crosses come through, broken where LibreOffice's rows grow. A line cut off as too long (and warned) becomes a picture, and only that line: the organiser, event (on both halves), venue, seat and terms are each cut off at their own measure, so the rest of the ticket stays text. Each half also clips at its edges, and anything that overflowed it would take the whole half into one picture; with those five cut, nothing does (checked with 48 W's in the event and 64 in the terms).
- A ticket filled to the bottom of its body overflows in LibreOffice by a line, since its rows are written "at least" their height and come out a little taller there: the long-value hostile document, with a two-line venue and two lines of small print, puts its contacts on the next page.

## Fields no click reaches

- `print_on`: it chooses the page, not anything printed.
- `currency`: it reaches the page only inside the price, which `money` returns as one string, claimed for `price` (or the row's price).

`first_number` and `number_prefix` reach the page through the number (the prefix by `qm.ink`, the digits by `qm.region`). "Admit one" is claimed for `tickets`, and a click on a ticket's empty paper opens its seat row or the run's count.

## Fixtures

- `minimal.md`: a pancake breakfast with a name, a time, a price and a hall; no organiser, no code.
- `maximal.md`: every field at its bound on `a4_sheet`, a seat list of ten (two sheets) with prices of €99,999, €2,500.50, Free and the event's €1,250.75, numbers GALA99000 to GALA99009, a wide logo, an "Upper Grand Tier" section and a 20-character phone. Rendered on `letter_sheet` too, where the organiser takes two lines.
- `seat_list.md`: a band concert on Letter with reserved seats in four sections (one of them the Dress Circle), three prices and two comps; nine seats, so the second sheet holds one ticket.
- `a4_sheet.md`: a choir concert in euros, twelve unreserved tickets, two sheets.
- `print_shop.md`: a harvest supper, two tickets, one to a page with bleed, `doors_open: 0` ("doors at the start"), no marks.

## Speed

400 tickets render in about 7 s, and 12 to 17 s with 400 codes (17 s in round 2, on a busier machine) (the kit's codes take about 7 s of that); a list of 400 seats with codes takes about 18 s, as before this round, on a shared machine. What a run shares is measured once, before the first ticket; the measuring left on each ticket costs about 17 ms.

## Check notes

`npm run check -- event_ticket` passes. Its notes: the two Word warnings above, and `currency` and `print_on` unreached, as explained.

The form shows the fields in the order above, the run's count and tier under Tickets, seats as a table, venue and organiser as groups last.

## Sources

- https://www.4over4.com/article/event-ticket-layout-ideas-that-read-fast-at-the-gate
- https://www.avery.com/products/cards/16431
- https://www.avery.com/help/article/formatting-ticket-stub
- https://scanova.io/blog/minimum-qr-code-size/
- https://typst.app/universe/package/qrypst
