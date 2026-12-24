# Name badge

## The document's job

A name badge lets two strangers at an event use each other's name. An organiser or registration volunteer fills it in, usually by pasting the attendee list; everyone else reads it from two or three metres, in a glance. The quill prints one badge per row: the category's "one card for each name on a list". It is built on the shared `cards` kit, which lays the sheets, draws the cut ticks and mirrors the backs; the design is the quill's own.

## Convention

No standard governs a name badge; practice is consistent. The name a person goes by is the largest thing, in mixed case and a plain sans serif, readable at 2 to 3 m. The full name, pronouns and organisation follow, smaller; the role is a coloured bar carrying the word; the event is small; date and venue are left off. Lanyard badges flip, so a good one repeats the front on the back. A long name shrinks on its own badge, not across the run.

## Size and output

A badge's size is its format, so there is no `paper` field. `size` and `print_on` set the page; both follow the list, with `back` between them and `print_on` last. `size` (titled "Badge size") is the insert size holders are sold for, and its top clear zone replaces the 5 mm there:

| `size` | Badge | Clear zone |
| --- | --- | --- |
| `insert_4x3` (default) | 4 x 3 in, landscape | top 0.25 in (the holder's opening and clip); sides and bottom 5 mm |
| `insert_4x6` | 4 x 6 in, portrait | top 0.5 in (the pouch's slot and seal); sides and bottom 5 mm |
| `a6` | 105 x 148 mm, portrait | top 12 mm; sides and bottom 5 mm |

The 5 mm keeps ink off a printer's edge and a holder's lip; nothing needs bleed. `print_on` is `letter_sheet` (default), `a4_sheet`, or `one_per_page` at the badge's size, for a badge printer or a print shop. The `cards` kit centres the grid and lays the badges edge to edge, with these margins:

| Badge | US Letter | A4 | Matches |
| --- | --- | --- | --- |
| 4 x 3 in | 2 x 3; sides 6.35 mm, top and bottom 25.4 mm | 2 x 3; sides 3.4 mm, top and bottom 34.2 mm | Letter: the 6-up microperforated insert sheet, such as Avery 5392 (its page confirms the size and the count, not the margins). A4: plain card |
| 4 x 6 in | 2 x 1; sides 6.35 mm, top and bottom 63.5 mm | 2 x 1; sides 3.4 mm, top and bottom 72.3 mm | Plain card. The 2-up sheets found are 4.25 x 6 in and do not register |
| A6 | 2 x 1; sides 2.95 mm, top and bottom 65.7 mm | 2 x 2; no side margin, a 0.5 mm strip top and bottom | A4: cut in quarters. Letter: plain card |

In each margin 6 mm or wider the kit draws hairline ticks on the cut lines that cross it, outside every badge, so perforated stock is untouched. A6 on A4 has no such margin and so no ticks: it is cut in half each way.

## Fields

In the order of the form:

| Field | Type | Why |
| --- | --- | --- |
| `event` | text, max 32 | Small at the top of every badge. |
| `attendees` | rows, max 500, `ui.layout: table` | One badge each. Second, since it is what every document fills. |
| `attendees.name` | text, max 42 | The full name, its help saying a title such as Dr or initials may lead, since the large line skips them; the gallery's shared person key; first so a collapsed row reads as the person. A registration export's first and last name columns join into it in one step; the owner kept this key over `first_name` and `last_name`, since it also suits names that do not split. |
| `attendees.known_as` | text, max 14 | What prints large, such as "Bea" or "Dr. Ruiz". Blank prints the name's first word after any leading titles (Dr, Mr, Mrs, Ms, Mx, Miss, Prof, Rev, Sir, Dame, with a full stop or without) and words that end in a full stop ("Dr Ana Ruiz" prints "Ana", "J. R. R. Tolkien" prints "Tolkien"); a name that is only such words prints its last. A name with a comma warns at `name` and asks for this field, since "Hart, Joan" and "Ana Ruiz, PhD" cannot be told apart by rule; the first word prints, without its comma. The description asks for it where the family name comes first. |
| `attendees.pronouns` | text, max 20 | "she/her". Blank prints none. |
| `attendees.organization` | text, max 42 | The company, school or group. |
| `attendees.role` | enum `attendee`, `speaker`, `staff`, `volunteer`, `organizer`, `sponsor`, `exhibitor`, `press`, `guest`; default `attendee` | Drives the bar (its help says "a bar", not "a coloured bar", since press and guest print ink). A closed set, so every badge of one role matches; a blank reads as `attendee`. |
| `attendees.role_label` | text, max 20, titled "Bar words" | Words for the bar instead of the role's own, such as "Keynote"; the colour stays the role's. On an attendee it draws an outlined bar ("First-timer"). |
| `attendees.ask_me_about` | text, max 28 | A conversation starter, printed after a grey "Ask me about". |
| `logo` | image | Fitted 14 pt tall, or a third of the measure (86.6 pt on the 4 in badges) wide where it is wider than that, so a 6:1 wordmark still reads, before the event's name, which takes what width is left. After the list, since most leave it alone. |
| `size` | enum, above | |
| `back` | enum `none` (default), `repeat_front`, `message` | For lanyards that turn. `message` is a variant carrying `back.message` (richtext, lines, max 300), the same on every back, such as the Wi-Fi name and a help number. `none` writes no back sheets. |
| `print_on` | enum, above | Declared last. |

Left out: date and venue; a QR code (it draws the eye from the name); colours as fields; a photo; the CR80 ID card, whose 2.125 in width holds a name at only 16 pt.

## What the plate computes

Each typed value cleaned as it prints: trimmed, each run of spaces one space (a no-break space too, which Quillmark already hands the plate as a plain one), and its straight quotes and apostrophes curled as markup curls them, so a pasted "   Ana   Ruiz  " prints "Ana Ruiz" and a large line taken from "D'Arcy O'Brien" prints "D’Arcy" like the full name. No character is ever inserted, in the PDF or the Word file, so an email address, a web address or a hyphenated name copies out of either whole and can be searched for. The plate boxes no text to get there: the Word export freezes a fixed-width box's text by turning each space into U+00A0 and each hyphen into U+2011, so a single line is set in a block as wide as it is, a line that wraps gets a `linebreak()` where the plate has measured the break, and the event line places its words beside the logo rather than in a box. Checked with `pdftotext`, `pypdf` and the `w:t` text of `word/document.xml` for the example, every fixture and three hostile documents: no U+2011, U+00A0, U+00AD, U+200B, U+2060 or other invisible character. The back's message is ordinary wrapped text, so a long address there can break after one of its own hyphens. The large line, from `known_as` or the name's first word, and the full name beneath it, left out where the two are the same ("Cher"); each line's size and whether it wraps (below), with `qm.warn` on that field where it cannot fit; the baseline every name on the run shares, and the distance from it to the first line under it, which the run's ink sets; a warning at `name` for a row with no name, which prints a blank badge; the bar's colour and word; the PDF's title, "Name badges: " and the event (it names no author, since no field says who made the badges). The `cards` kit computes the sheets, the ticks and, for two-sided runs, a sheet of backs after each sheet of fronts with each row's order reversed, so backs register on a long-edge duplex.

## Design

The one idea is **the name is the badge**: one typeface, Atkinson Hyperlegible Next, drawn for the Braille Institute so that confusable letters (I, l, 1; O, 0) stay distinct, the name as large as the badge allows, and everything else quiet. What makes a sheet read as one event, though each name is sized alone, is that everything else is fixed: one left edge, one event line, one name baseline, one bar.

- **Typeface.** Bold for the large line and the bar, Regular for the rest, the full name included. Italic and Bold Italic are carried for the back's message, which is richtext.
- **Sizes come in steps**, not as whatever fits, so that neighbouring badges share sizes. The large line on a 4 x 3 badge takes 54, 48, 42, 36, 33 or 30 pt; on the tall sizes it starts at 72 and 64. On the sheet of names from 3 to 14 characters (`fixtures/lengths.md`), Bea to Cristóbal print at 54, Marguerite at 48, Maximiliane and Christabella at 42, and Mary-Margaret and Mary-Catherine at 36: four sizes across twelve badges, and a 14-character mixed-case name keeps 36 pt, the size sources give for 2 to 3 m. Below 30 pt the name shrinks to fit and warns; in practice only all-capital input gets there (`fixtures/all-caps.md`).
- **A hyphenated name takes two lines on the tall sizes** where one line would print it under 54 pt and two print it larger: "Mary-Catherine" is 54 pt on two lines rather than 36 on one, and "Alexandrina-Konstantina" 42 rather than 23 with a warning. It breaks after a hyphen of its own, its lines 0.95 em apart, each hung by its own first letter; the last line keeps the run's baseline, so the first rises into spare height. The 4 x 3 badge has no such height and keeps one line. The PDF's bookmark keeps the name whole; copied from the page, a reader may join the large line without its hyphen, as at any line's end, and the full name under it copies as typed.
- **The rest of the scale.** The full name 16 pt, stepping to 13 (20 pt stepping to 16 on the tall sizes), so that at its least it is still a step above the lines under it and every badge keeps three levels; pronouns, organisation and "Ask me about" 12 pt, stepping to 10 (14 pt on the tall sizes, where 12 looked lost); the bar's word 12 pt bold capitals, tracked; the event 9 pt tracked capitals in grey, dropping its tracking before it shrinks and warns, measured in the width the logo leaves it and centred on the logo's height, so it sits where it does on a badge with no logo.
- **A long full name wraps before it shrinks.** It never sets smaller than its least size, a step above the details (13 pt on 4 x 3, 16 on the tall sizes). Where that does not fit one line, it takes a second at that size, broken only between words ("Maximilian Wolfgang / Hohenwarter-Mendelsohn"): the first line takes as many words as fit, and the plate sets a line break there itself, 16.5 pt below the first (20 pt on the tall sizes); it warns only where two lines do not hold it, or one word is wider than the measure. The fixtures' names at the 42-character bound wrap on every size (`fixtures/maximal.md`, `maximal-tall.md`, `maximal-a6.md`).
- **The lines under it share one size, and a long one wraps.** All of one badge's details set at the same size, so a sheet does not show the same field at two sizes. They set at the first size (12 pt, 14 on the tall sizes), a long organisation or topic taking a second line broken between words, as the full name does; a single word wider than the measure (a long email address) cannot wrap. Where the wrapped lines would not fit above the bar, or a line cannot wrap, every detail line steps down together to the largest size at which each fits one line, and comes closer by as much (a 16 pt step becomes 14.7 at 11 pt); below 10 pt a line shrinks to fit and warns. A wrapped line, the full name's too, has a quarter step (4 pt, 4.75 on the tall sizes) after it, so its second line reads as part of it and not as the next item; that space goes first where room is short. On the tall sizes the details of `fixtures/maximal-tall.md` wrap at 14 pt; on 4 x 3 the all-capital row of `fixtures/all-caps.md` sets all three of its details at 10 pt, 13.3 pt apart, its last baseline about 8 pt above the bar.
- **Measure.** Every line is bound by width, and only the full name and the details wrap: 259.7 pt on the 4 in badges, 269.3 pt on A6.
- **Optical edge.** Letters with a stem stand about 6% of the size in from where they are set (measured in the Bold's side bearings: H, B, M, n), rounds about 3% (O, C, S and the lowercase rounds a, c, e, o, s, z) and diagonals about 1% (A, V, W, Ł, and f, j, t, v, w, y). Digits and other letters take the stem's; the Regular's bearings are about a third wider, 0.2 pt at the details' sizes, so one table serves both. Noto Sans has its own shares (9%, 5% and 0.5%), taken for a line set in it. Each line moves left by its first letter's bearing and gains it in measure, so the 54 pt B of "Bea" and the 12 pt s of "she/her" share one edge, and "Mary-Catherine" (260.4 pt at 36 pt) fits.
- **One baseline for the run.** Lines are placed by their baselines. The first sits 28 pt below the name's (36 on the tall sizes), each after it 16 pt below the last (19 on the tall sizes), plus half of what the full name above it is larger than the details: so 28, 46, 62 and 78 pt on 4 x 3 with a 16 pt full name. The 28 pt holds Atkinson's descenders over an accented full name ("Peggy" over "Ágnes Ólafsdóttir" keeps about 6 pt), but not Noto Sans's deeper ones or its stacked Vietnamese accents, so the plate measures each badge's ink, the large name's lowest point and the highest of the line under it, and where any badge on the run would keep less than 3 pt between them, the first line moves down by the shortfall on every badge of the run, so baselines stay shared. In `fixtures/scripts.md` that is 2.3 pt, and "Ngọc" over "Nguyễn Thị Bích Ngọc" keeps 3.1 pt. The name's baseline is where the deepest badge on the run sits midway between the event line and the bars on 4 x 3, and with a third of the spare height above it and two thirds below on the tall sizes, where a centred block left about 1.5 in of air above a short name and the eye reads a hanging badge's upper part; so a badge with only a name has its name where its neighbour's is. It never rises so far that an accented capital (0.27 em above the cap height, the wide face's É included) on the run's largest name meets the event line; only the deepest runs, with wrapped lines, reach that floor. Where no badge on the run has a bar, the bar's band joins the space. The tall sizes keep 72 pt as the first step rather than adding 84 or 96: 72 is already twice the 36 pt that reads at 3 m, and a larger first step would put a fifth size on the lengths sheet's run.
- **The bar** runs the measure at the foot, 0.3 in tall (0.4 in on the tall sizes), its word centred.
- **Colour**: four colours from the Okabe and Ito palette, which stay distinct for colour-blind readers, shared by roles of one function. The word says which role; the colour finds it across a room. Orange is kept for the people to ask: staff, organisers and volunteers. Everything else is ink and one grey.

| Roles | Bar | Word | Contrast | Grey (L*) |
| --- | --- | --- | --- | --- |
| speaker | blue `#0072B2` | white | 5.2:1 | 46 |
| staff, organizer, volunteer | orange `#E69F00` | ink | 7.7:1 | 71 |
| sponsor, exhibitor | bluish green `#009E73` | ink | 5.1:1 | 58 |
| press, guest | ink `#1A1A1A` | white | 17.4:1 | 9 |
| attendee | none; with `role_label`, a 0.75 pt ink outline | ink | 17.4:1 | |

Contrast is WCAG 2 against the ink `#1A1A1A` the plate uses (black would give orange 9.3:1 and green 6.1:1); every bar passes the 4.5:1 that normal text needs. In greyscale, L* 46, 58 and 71 are close across a room, but the word still reads.

- **The message back** prints the event line and, 12 pt below it, the message: 12 pt (14 pt on the tall sizes), stepping down to 10 pt, centred in the space between that gap and the 5 mm bottom clear zone, which is the space its size is fitted to. A line that wraps hangs 1 em in, so its continuation cannot be taken for a line of its own; each typed line is set as a paragraph of its own, 0.35 em from the next, so the hang survives into Word. Too long for 10 pt, it warns and shrinks, a point at a time, to 6 pt; past that it sets from the top of the space and is cut at the clear zone, so only its end is lost. With `message` chosen and nothing written, the backs print the event line alone and warn at `back.message`.

## The blank

A **paper form**: walk-ins get badges written by hand. With no attendees, one sheet of badges, each with the event line, a rule where a name's baseline would be and a small "Name" caption under it, and no bar. With nothing typed, the same sheet without the event line. A blank run writes no back sheets. A row with neither a name nor a "known as" prints the same blank badge in its place, without its bar, and warns at its `name`, since in a pasted list it is more likely a slipped column.

## Fonts and scripts

Atkinson Hyperlegible Next 2.001 is OFL, with no Reserved Font Name. Google Fonts carries only its variable font; the project's repository publishes static TTFs, of which the quill carries Regular, Italic, Bold and Bold Italic, pinned to a commit. Its cmap covers Latin and most of Latin Extended-A, but not Greek (only the math letters Δ, Ω, μ and π), Cyrillic, Vietnamese's dot below (ọ, ị) and horn (ơ, ư), or the macron of Ō and ō.

So the quill also carries Noto Sans 2.015 Regular and Bold (OFL, no Reserved Font Name, unhinted static TTFs from the Noto project's site repository, pinned to a commit), which has Greek, Cyrillic and all of Latin. A value with any character Atkinson lacks is set whole in Noto Sans, so no word mixes two faces. Text runs with `fallback: false`, so nothing falls silently to an engine font. Tested in `fixtures/scripts.md`:

| Script | Name | Result |
| --- | --- | --- |
| Greek | Αλέξανδρος Παπαδόπουλος | Prints, in Noto Sans, at the same steps and baseline as its neighbours |
| Cyrillic | Анастасия Кузнецова | Prints, in Noto Sans |
| Vietnamese | Nguyễn Thị Bích Ngọc | Prints, in Noto Sans; "Bích" alone would be Atkinson, but the whole value goes to Noto. Under the large "Ngọc" the run's first line moves down 2.3 pt, so the g keeps 3.1 pt above the ễ |
| Latin with macrons | Tōru Ōta | Prints, in Noto Sans |
| Polish | Łukasz Żółkiewski | Prints, in Atkinson |
| Japanese | 山田 花子 | Empty boxes, with `typst::missing_glyph` and a warning at each field that holds it, asking for Latin letters; a romanised `known_as` ("Hanako") prints large. Neither face has CJK, and Noto Sans JP would add several megabytes for each weight |

Chinese, Korean, Arabic, Hebrew, Devanagari and Thai behave as Japanese does. The back's message, the one richtext field, sets an italic Greek or Cyrillic word upright, since only Noto's Regular and Bold are carried.

## Example content

`event` "Two Rivers Watershed Forum 2027", six attendees on one Letter sheet of 4 x 3 in badges, one of each of the six kinds of bar (blue, orange, green, ink, outlined, none): Beatriz Okafor-Lindqvist known as "Bea" (speaker, "Keynote", she/her, Alder Creek Conservancy); Tomás Herrera (staff, he/him, "rooms, directions, Wi-Fi"); Priya Raman (attendee with the outlined bar "First-timer", they/them, Riverbend Community College); Wendell Achterberg (sponsor, Northfork Pumps & Filters); Hana Kobayashi (press, The Valley Ledger); and Marguerite Oyelaran-Whitfield (attendee, Fernwood Water District, "beaver dams"), whose name steps down to 48 pt. Backs `repeat_front`, so the example is two pages.

No showcase: the example's first page is a full sheet, six people and every kind of bar.

## Fixtures

`minimal` (three names, nothing else); `maximal` (every field at its bound, capital-heavy, speakers' bars, a wordmark wider than its box and a 298-character message on the back, seven badges so the second sheet is part full); `given-names` (titles with a full stop and without, and names with a comma, which warn); `lengths` (the sheet to judge: a name at every length from 3 to 14 characters and every role, two-sided); `all-caps` (an all-capital row, which warns); `a4`; `tall` and `maximal-tall` (4 x 6 on Letter and A4); `a6`, `a6-a4` (five badges, so a part sheet of backs) and `maximal-a6` (one per page, message backs); `one-per-page`; `logo` (a square logo and a message back); `blank-event` (no attendees, with the event and a wordmark); `scripts` (a name in Greek, Cyrillic, Japanese, Vietnamese, Latin with macrons and Polish, which warns for the Japanese).

## What Word cannot hold

The export raises no `docx::` warning, message backs included. A sheet becomes a table with the badges in their places and the bars as filled frames, but its rows come out "at least" 2.51 in rather than 3 in, because each badge is drawn from placed lines; in LibreOffice the rows then close up and each bar touches the next badge's event line. The PDF is the file to print, and the `print_on` help says so.

## Fields no click reaches

`size`, `back` and `print_on` set the page and print nothing of their own. `role` is claimed by the bar; an attendee with no bar words prints nothing for it, so no click reaches it on that badge (`check --regions` lists the sixth example row's role for this reason).

## Still to settle

- Print a sheet in colour and in greyscale and read the bars across a room; the blue, green and orange greys are the risk. Not done: there is no printer here.
- Duplex: print a two-sided sheet and measure the back's drift; the 5 mm zone assumes 2 mm at most. Not done, for the same reason.

## Sources

- https://www.namebadge.com/learn/design-artwork/badge-text-size-readability
- https://www.converia.de/en/blog/the-perfect-name-badge
- https://www.avery.com/help/article/avery-name-badge-inserts-3-inch-x-4-inch
- https://www.pcnametag.com/name-badge-insert-agenda-4x6-blank.html
- https://raw.githubusercontent.com/googlefonts/atkinson-hyperlegible-next/main/README.md
- https://jfly.uni-koeln.de/color
