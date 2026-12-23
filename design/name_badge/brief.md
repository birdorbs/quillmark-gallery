# Name badge

## The document's job

A name badge lets two strangers at an event use each other's name. An organiser or registration volunteer fills it in, usually by pasting the attendee list; everyone else reads it from two or three metres, in a glance. The quill prints one badge per row: the category's "one card for each name on a list".

## Convention

No standard governs a name badge; practice is consistent. The name a person goes by is the largest thing, in mixed case and a plain sans serif, readable at 2 to 3 m. The full name, pronouns and organisation follow, smaller; the role is a coloured bar carrying the word; the event is small; date and venue are left off. Lanyard badges flip, so a good one repeats the front on the back. A long name shrinks on its own badge, not across the run.

## Size and output

A badge's size is its format, so there is no `paper` field. `size` and `print_on` set the page; both follow the list, with `back` between them and `print_on` last. `size` (titled "Badge size") is the insert size holders are sold for, and its top clear zone replaces the 5 mm there:

| `size` | Badge | Clear zone |
| --- | --- | --- |
| `insert_4x3` (default) | 4 x 3 in, landscape | top 0.25 in (the holder's opening and clip); sides and bottom 5 mm |
| `insert_4x6` | 4 x 6 in, portrait | top 0.5 in (the pouch's slot and seal); sides and bottom 5 mm |
| `a6` | 105 x 148 mm, portrait | top 12 mm; sides and bottom 5 mm |

The 5 mm, as in `event_ticket` and `business_cards`, keeps ink off a printer's edge and a holder's lip; nothing needs bleed. `print_on` is `letter_sheet` (default), `a4_sheet`, or `one_per_page` at the badge's size for a badge printer. Grids are centred, badges edge to edge:

| Badge | US Letter | A4 | Matches |
| --- | --- | --- | --- |
| 4 x 3 in | 2 x 3; sides 0.25 in, top and bottom 1 in | 2 x 3; sides 3.4 mm, top and bottom 34.2 mm | Letter: the common 6-up microperforated insert sheet. A4: plain card |
| 4 x 6 in | 2 x 1; sides 0.25 in, top and bottom 2.5 in | 2 x 1; sides 3.4 mm, top and bottom 72.3 mm | Plain card. The 2-up sheets found are 4.25 x 6 in and do not register |
| A6 | 2 x 1; sides 2.9 mm, top and bottom 2.59 in | 2 x 2, no margin, A4 in quarters | A4: cut in quarters. Letter: plain card |

In each margin 6 mm or wider, hairline ticks mark the cut lines that cross it, outside every badge, so perforated stock is untouched.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `event` | text, max 32 | Small at the top, beside the logo. |
| `logo` | image | Fitted in a box 14 pt tall and at most 0.5 in wide, before the event. Blank for none. |
| `attendees` | rows, max 500, `ui.layout: table` | One badge each. |
| `attendees.name` | text, max 42 | The full name, the shared person key, first so a collapsed row reads as the person. 42 capital-heavy characters fit the measure at 12 pt. |
| `attendees.known_as` | text, max 14 | What to print large, such as "Bea"; 14 characters is what the floor holds. Blank prints the name's first word, skipping a title that ends in a full stop ("Dr."). The description says to fill it for a name that puts the family name first, and to put any title here ("Dr. Ruiz"), not in `name`. |
| `attendees.pronouns` | text, max 20 | "she/her". Blank prints none, and nothing asks. |
| `attendees.organization` | text, max 42 | The company, school or group. |
| `attendees.role` | enum `attendee`, `speaker`, `staff`, `volunteer`, `organizer`, `sponsor`, `exhibitor`, `press`, `guest`; default `attendee` | Drives the bar. A closed set, so every badge of one role matches. |
| `attendees.role_label` | text, max 20 | Words for the bar instead of the role's own, such as "Keynote"; the colour stays the role's. On an attendee it draws an outlined bar ("First-timer"), as the description says. |
| `attendees.ask_me_about` | text, max 28 | A conversation starter, printed "Ask me about …". |
| `size` | enum, above | |
| `back` | enum `none` (default), `repeat_front`, `message` | For lanyards that flip. `message` carries `back_text` (richtext, lines, max 300), the same on every back, such as the Wi-Fi name and a help number. `none` writes no back sheets. |
| `print_on` | enum, above | Declared last. |

Left out: date and venue; a QR code (it draws the eye from the name); colours as fields; a photo; separate first and last names (see open questions); the CR80 ID card, whose 2.125 in width holds a name at only 16 pt.

## What the plate computes

The large line, from `known_as` or the name's first word, and the full name beneath it; each line's size, the largest between ceiling and floor that fits the measure, with `qm.warn` on that row when the floor does not; the bar's colour and word, a blank role reading as `attendee`; the sheets, ticks and, for two-sided runs, a back sheet after each sheet with each row's order reversed, so backs register on a long-edge duplex.

## Design

The one idea is **the name is the badge**: one typeface, Atkinson Hyperlegible Next, drawn for the Braille Institute so confusable letters (I, l, 1; O, 0) stay distinct, the name as large as the badge allows, and everything else quiet.

- Typeface: Atkinson Hyperlegible Next Bold for the large line and the bar, Regular for the rest, the full name included.
- Type scale, four sizes, on every size of badge: the large line from a 54 pt ceiling to a 30 pt floor (72 pt ceiling on the tall sizes, for short names only), where a mixed-case 14-character name stays at 36 pt or more, the size sources give for 2 to 3 m, and only capital-heavy names reach 30 pt; 16 pt the full name (20 pt on tall sizes), shrinking to 12 pt; 12 pt pronouns, the bar's word in bold capitals and the back text, with organisation and "Ask me about" shrinking to 10 pt; 9 pt tracked capitals for the event. Nothing is under 9 pt.
- Measure: every line is width-bound, and all three sizes are about one width: 260 pt on the 4 in badges, 269 pt on A6. Measured in the face: "Mary-Catherine" is 260 pt at 36 pt; "Bartholomew Montgomery-Featherstonehaugh W" (42) is 260 pt at 12 pt; "Alder Creek Conservancy and Watershed Trust" is 246 pt; "Ask me about" with 28 characters is about 235 pt. The event line beside the logo has 218 pt; 32 typical capitals, tracked, take under 200 pt, and a wider line drops its tracking, then warns.
- Grid: every line hangs from one left edge at the 5 mm zone; the event line sits under the top clearance, the name block is centred between it and the bar, and the bar runs the measure, 0.3 in tall (0.4 in on tall sizes).

Vertical budget on a 4 x 3 badge, 216 pt: top clearance 18; event line 14; space 10; large name 59; full name 19; pronouns, organisation and "Ask me about" 14.5 each; space 8; bar 21.6; bottom 14.2. Total 207.3 pt. The tall sizes have 370 to 380 pt for it.

- Colour: four colours from the Okabe and Ito palette, which stay distinct for colour-blind readers, shared by roles of one function. The word says which role; the colour finds it across a room. Orange is kept for the people to ask: staff, organisers and volunteers.

| Roles | Bar | Text | Contrast | Grey (L*) |
| --- | --- | --- | --- | --- |
| speaker | blue `#0072B2` | white | 5.2:1 | 46 |
| staff, organizer, volunteer | orange `#E69F00` | black | 9.3:1 | 71 |
| sponsor, exhibitor | bluish green `#009E73` | black | 6.1:1 | 58 |
| press, guest | ink `#1A1A1A` | white | 17.4:1 | 9 |
| attendee | none; with a `role_label`, a 0.75 pt ink outline | ink | 17.4:1 | |

In greyscale, L* 46, 58 and 71 are close across a room, but the word still reads.

- The maximal fixture sets every attendee field at its bound, capital-heavy, with a speaker's bar, on every size and output.

## The blank

A **paper form**: walk-ins get badges written by hand. With no attendees, one sheet of badges, each with the event line, a small "Name" label over a rule to write on, and no role bar. With nothing typed, the same sheet without the event line. A blank run writes no back sheets.

## Fonts and scripts

Atkinson Hyperlegible Next is OFL, with no Reserved Font Name. Google Fonts carries only its variable font; the project's repository publishes static TTFs (`fonts/ttf/`), which the quill carries. It covers Latin and most of Latin Extended, but not Vietnamese. A name in another script draws `typst::missing_glyph`; a later version could add Noto Sans (OFL) as a fallback.

## Example content

`event` "Two Rivers Watershed Forum 2027", six attendees on one Letter sheet of 4 x 3 in badges: Beatriz Okafor-Lindqvist known as "Bea" (speaker, "Keynote", she/her, Alder Creek Conservancy); Tomás Herrera (staff); Priya Raman (volunteer, they/them, Riverbend Community College); Wendell Achterberg (sponsor, Northfork Pumps & Filters); Hana Kobayashi (press, The Valley Ledger); and Marguerite Oyelaran-Whitfield (attendee, Fernwood Water District, "beaver dams"), whose name shrinks. Backs `repeat_front`.

## To settle at build

- Print a sheet in colour and in greyscale and read the bars across a room; the blue, green and orange greys are the risk.
- Duplex: print a two-sided sheet and measure the back's drift; the 5 mm zone assumes 2 mm at most.
- What Word cannot hold: custom page sizes and the imposed grid; record the `docx::` warnings.
- Fields no click reaches: `size`, `back` and `print_on` set the page; `role` reaches the bar through `qm.region`.

## Open questions for the gallery's owner

1. `name` plus `known_as` keeps the shared person key; registration exports usually carry first and last names. Keep the shared key, or take `first_name` and `last_name` here?
2. A shared kit with `event_ticket` and `business_cards` (see `event_ticket`, question 1).

## Sources

- https://www.namebadge.com/learn/design-artwork/badge-text-size-readability
- https://www.converia.de/en/blog/the-perfect-name-badge
- https://www.avery.com/help/article/avery-name-badge-inserts-3-inch-x-4-inch
- https://www.pcnametag.com/name-badge-insert-agenda-4x6-blank.html
- https://raw.githubusercontent.com/googlefonts/atkinson-hyperlegible-next/main/README.md
- https://jfly.uni-koeln.de/color
