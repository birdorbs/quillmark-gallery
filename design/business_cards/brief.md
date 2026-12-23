# Business cards

## The document's job

A business card hands someone the means to reach you after the conversation ends. A freelancer, a shop owner or a small team's office manager fills it in once; the person handed it reads it at once and days later. The quill prints cards for each person in a small team over one shared organisation.

## Convention

No standard governs what a card says; custom fixes its size. It carries the name, most prominent; the job title; the organisation's name or logo; email, phone, website and, for a business people visit, the address. The back is blank, a logo or a QR code. Print shops ask for text of 8 pt or more (MOO for all text, Vistaprint for contact details "where possible"), lines of 0.5 pt or more, and bleed without crop marks. Bleed and safe area vary: Printing for Less wants 1/8 in of each (a 3.75 x 2.25 in file), MOO 0.08 in, Vistaprint about 0.055 in bleed and 0.07 in safe area.

## Size and output

A card's size is its format, so there is no `paper` field. `size` and `print_on` set the page; both follow the people, with `back` between them and `print_on` last. Every card is horizontal; the vertical card, common for meishi, is not in this version.

| `size` | Card | Measure inside the 5 mm clear zone | Usable height |
| --- | --- | --- | --- |
| `us` (default) | 3.5 x 2 in, US and Canada | 223.6 pt | 115.6 pt |
| `europe` | 85 x 55 mm, UK and Europe | 212.6 pt | 127.6 pt |
| `japan` | 91 x 55 mm, the meishi | 229.6 pt | 127.6 pt |

| `print_on` | Page |
| --- | --- |
| `print_shop` (default) | One card a page plus white bleed (1/8 in for `us`, 3 mm otherwise), no crop marks; each back follows its front |
| `letter_sheet` | US Letter, 10 cards (2 x 5) of one person a sheet, edge to edge, centred, for microperforated sheets |
| `a4_sheet` | A4, the same |

The `print_shop` description says that a team's file is ordered one person at a time (pages 1 and 2, then 3 and 4), since a shop reads one file as one design; and that a shop asking for less bleed may warn and crop it, losing nothing, since nothing prints within 5 mm of the trim.

The sheets match common gapless 10-up stock: a US card on Letter with 0.75 in side and 0.5 in top margins; 85 x 55 mm on A4 with 20 and 11 mm; a meishi on A4 with 14 and 11 mm. The descriptions say gapped "clean edge" sheets and 85 x 54 mm A4 sheets do not register; other pairs print on plain card. In each sheet margin 6 mm or wider, hairline ticks mark the cut lines that cross it, outside every card.

Every card keeps 5 mm clear inside its edge, as in `event_ticket` and `name_badge`, wider than any shop's safe area and a home printer's drift. A back sheet follows its front with each row reversed, to register on a long-edge duplex. `back: blank` writes no back pages or sheets in any output: a single-sided order.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `people` | rows, max 12, `ui.layout: table` | One set of cards each. |
| `people.name` | text, max 40 | The shared person key, first so a collapsed row reads as the person. Credentials follow a comma ("Dana Whitcombe, PE"). 40 characters is what the narrowest card holds at the name's 9.5 pt floor. |
| `people.family_name` | text, max 40 | Only for the contact card's `N`, for a name whose family name is not its last word ("Lucía García Márquez", "Kobayashi Hana"), typed as it appears in the name. Blank: the last word before any comma. Never printed. |
| `people.job_title` | text, max 60 | Wraps to two lines. Not `title`, which a model could misread. |
| `people.pronouns` | text, max 20 | On the title's last line when it fits, otherwise on its own line. |
| `people.email` | text, max 50 | About 172 pt at 8 pt, on one line. |
| `people.phone` | text, max 20 | Blank prints the organisation's phone; the description says to clear that too for a card with no number. |
| `size` | enum, above | |
| `back` | enum `blank` (default), `logo`, `contact_qr` | `logo` centres the organisation's logo, or a monogram of its initials. `contact_qr` prints a QR code of the person's contact card, the website beneath. |
| `print_on` | enum, above | Declared last among the ungrouped fields. |
| `organization` | object: `name` (max 40), `logo` (image), `website` (max 32), `phone` (max 20), `address` (lines, max 56) | The shared organisation shape, on every card; a group, so declared after the ungrouped fields. |

Left out: a second phone (a card with three numbers says none is the one to use); social handles; a colour choice (see open questions); a photo; a fax.

## What the plate computes

Which phone prints; the monogram; the contact card as vCard 3.0 (RFC 2426). `FN` is the name as typed. `N` is the family name; the given names (the name before any comma, with the family name taken out, trimmed); and the text after the first comma as the suffix. So "Dana Whitcombe, PE" files as `Whitcombe;Dana;;;PE`, "Lucía García Márquez" as `García Márquez;Lucía`, and "Kobayashi Hana" as `Kobayashi;Hana`. A `family_name` not found in the name leaves the whole name before the comma as the given names, with a `qm.warn` on that row. Then `ORG`, `TITLE`, `TEL`, `EMAIL`, `URL` (with `https://` added when the website has no scheme; the card prints it as typed), and `ADR` with the address lines in its street part, escaping backslashes, commas, semicolons and newlines as `\\`, `\,`, `\;` and `\n`. Also the sheets, mirrored backs and ticks, and a `qm.warn` on any line that will not fit after the name has shrunk to its floor.

## The QR code

The encoder plan is `event_ticket`'s: `zebra` 0.1.0 if the engine loads plugins, else a patched `codetastic` 0.2.2, both MIT, vendored here. The code is 1.25 in square with its four-module quiet zone, at error correction M, the website beneath (90 + 14 pt of the US back's 115.6). The example's vCards are about 300 bytes, version 13 (69 modules), a 0.41 mm module. Every field at its bound is about 470 bytes, version 17 (85 modules, 504 bytes), 0.34 mm: still above the 0.33 mm usually given as phone cameras' floor, which a 1 in code would miss even for the example. Past 504 bytes, the plate drops `ADR`, then `TITLE`, warning what it dropped, and failing that prints the logo back. `codetastic` encodes ISO-8859-1, so "Łucja" or "Nguyễn" warns and takes the logo back; if phones misread a Latin-1 name ("José") at build, every non-ASCII name does.

## Design

The one idea is **one left edge and one short rule**: every line hangs from the same left margin, the organisation's name in tracked capitals at the top, the person's name and title as a block, then a 12 mm, 1 pt rule in the accent, then the contact lines at the foot, so the card reads as two calm blocks with air between. The 8 pt lines sit on 9.6 pt and the name on 14.4 pt, so every step is a multiple of 4.8 pt.

- Typefaces: IBM Plex Serif Medium for the name; IBM Plex Sans Condensed (Regular, Medium, SemiBold) for the rest, which keeps a long email on one line. Both OFL, static TTFs in Google Fonts' `ofl/`.
- Type scale, two sizes: 12.5 pt the name (shrinks to a 9.5 pt floor); 8 pt everything else, the title in Medium, the organisation in SemiBold tracked capitals, the contacts in Regular with tabular figures. 8 pt is the shops' floor.
- Palette: ink, and one accent, deep teal `#1D5C63`, for the rule alone: 7.6:1 on white, dark grey in black and white. The 8 pt organisation capitals stay ink.
- Grid: the 5 mm zone on every side; a logo top right at the organisation line's cap height, at most 8 x 25 mm, the organisation line beside it.
- Contacts in three lines: email; phone and website joined by a middle dot (55 characters, about 194 pt); the address, its lines joined with ", " (56 characters, about 198 pt).

Vertical budget on the US card, 115.6 pt, at its fullest: organisation, two lines beside a logo, 19.2; space 9.6; name 14.4; title, two lines, 19.2; pronouns on their own line 9.6; rule with its space 9.6; contacts 28.8. Total 110.4 pt. Widths, measured in the faces against Europe's 212.6 pt measure: a capital-heavy 40-character name ("Bartholomew Featherstonehaugh-Wilkin, PE") is 215 pt at 10 pt and 204 pt at the 9.5 pt floor; a 60-character title about 196 pt at 8 pt; a 50-character email about 172 pt.

A name alone prints the name and rule in their usual place. The maximal fixture sets every field to its bound on `europe`, the narrowest card.

## The blank

A **document**. With nothing typed, one blank card page at the default size: a card prints nothing its writer did not type.

## Fonts and scripts

Plex Serif and Plex Sans Condensed cover Latin, Latin Extended and Vietnamese; Plex's Reserved Font Name does not touch unmodified files. Another script draws `typst::missing_glyph`. Japanese needs a CJK face (Noto Sans JP, OFL) not carried here, so `japan` is offered for its dimensions alone.

## Example content

Fernhollow Joinery, a two-person furniture workshop, 41 Mill Race Lane, Hood River, OR 97031, fernhollow.example, (541) 555-0127. Ines Calloway, Founder and Lead Joiner, ines@fernhollow.example, (541) 555-0128; and Rafael Ndiaye-Brooks, Workshop Manager, he/him, rafael@fernhollow.example, with no direct line, so the workshop's number prints. US size, `print_shop`, backs `contact_qr`: four pages.

## To settle at build

- Scan the `contact_qr` back with an iPhone and an Android phone, the maximal card included: the contact imports whole, `N` and the suffix land right, and an accented Latin-1 name reads (or falls back).
- Measure each matched sheet against the grid.
- What Word cannot hold: custom page sizes and the imposed sheet; expect `docx::rasterized` for the code.
- Fields no click reaches: `size`, `back` and `print_on` set the page; `family_name` reaches only the code.

## Open questions for the gallery's owner

1. Should a writer choose the accent from a short palette of named inks? A card is where people most want their own colour; the gallery's rule is one accent the design chooses.
2. Keep `japan` without a Japanese face, or carry Noto Sans JP (large) so a meishi can be set in Japanese, and the vertical card with it?
3. A shared kit with `event_ticket` and `name_badge` (see `event_ticket`, question 1).

## Sources

- https://www.vistaprint.com/hub/business-card-dimensions
- https://www.moo.com/us/design-guidelines/business-cards.html
- https://www.printingforless.com/resources/business-card-size-specifications/
- https://www.worldlabel.com/node/95845
- https://www.elecom.co.jp/products/MT-JMNE2WN.html
- https://www.avery.co.uk/product/business-cards-c32011-10
- https://scanova.io/blog/minimum-qr-code-size/
