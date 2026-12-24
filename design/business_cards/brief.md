# Business cards

## The document's job

A business card hands someone the means to reach you after the conversation ends. A freelancer, a shop owner or a small team's office manager fills it in once; the person handed it reads it at once and days later. The quill prints cards for each person in a small team over one shared organisation, and with nobody listed it prints the organisation's own card.

## Convention

No standard governs what a card says; custom fixes its size. It carries the name, most prominent; the job title; the organisation's name or logo; email, phone, website and, for a business people visit, the address. The back is blank, a logo or a QR code. Print shops ask for text of 8 pt or more (MOO for all text, Vistaprint for contact details "where possible"), lines of 0.5 pt or more, and bleed without crop marks. Bleed and safe area vary: Printing for Less wants 1/8 in of each (a 3.75 x 2.25 in file), MOO 0.08 in, Vistaprint about 0.055 in bleed and 0.07 in safe area. The contact code follows vCard 3.0 (RFC 2426), the version every phone camera's reader takes.

## Size and output

A card's size is its format, so there is no `paper` field. `size` and `print_on` set the page; both follow the people, with `back` and `accent` between them and `print_on` last. Every card is horizontal.

| `size` | Card | Measure inside the 5 mm clear zone | Usable height |
| --- | --- | --- | --- |
| `north_america` (default) | 3.5 x 2 in, United States and Canada | 223.6 pt | 115.6 pt |
| `europe` | 85 x 55 mm, United Kingdom and most of Europe | 212.6 pt | 127.6 pt |

The ids are `north_america` and `europe` rather than `us` and `europe`, because the form humanizes an id and `us` reads as the pronoun "Us". The Japanese meishi (91 x 55 mm) is left out of 0.1, by the gallery owner's decision: a meishi size that cannot set Japanese is half a promise. It can return as a PATCH with a Japanese face and the vertical card.

| `print_on` | Page |
| --- | --- |
| `print_shop` (default) | One card a page plus white bleed (1/8 in for North America, 3 mm for Europe), the trim box on the card, no crop marks; each back follows its front |
| `letter_sheet` | US Letter, 10 cards (2 x 5) of one person a sheet, edge to edge, centred, for microperforated sheets |
| `a4_sheet` | A4, the same |

The `print_shop` description says that a team's file is ordered one person at a time (pages 1 and 2, then 3 and 4), since a shop reads one file as one design; and that a shop asking for less bleed crops it and loses nothing, since nothing prints within 5 mm of the trim.

The sheets, the ticks and the mirrored backs are the `cards` kit's (`each-card` with `copies: auto`), centred on the sheet without gaps: a North America card on Letter with 0.75 in side and 0.5 in top margins, 85 x 55 mm on A4 with 20 and 11 mm. The A4 sheet is for stock of 85 x 55 mm cards, ten to a sheet, such as Sigel DP830 (microperforated, 150 cards on 15 sheets). Avery's A4 cards (C32011 and its siblings) are 85 x 54 mm and do not line up: the cuts drift 1 mm a row, 2.5 mm at the head and foot. The `print_on` help names both sizes. No maker's page found gives its sheet's margins, so the help also asks for a trial on plain paper. Measured in the rendered PDFs, the cards' left edges on Letter are at 54 and 306 pt and their rows 144 pt apart, on A4 at 56.69 and 297.64 pt and 155.91 pt apart, as the kit's table says. The other pairs (North America on A4, Europe on Letter) print centred on plain card; the description says which pair matches which stock. Every card keeps 5 mm clear inside its edge, wider than any shop's safe area and a home printer's drift. `back: blank` writes no back pages or sheets: a single-sided order.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `people` | rows, max 12, `ui.layout: table` | One set of cards each. An empty list prints the organisation's own card. |
| `people.name` | text, max 40 | First so a collapsed row reads as the person. Credentials follow a comma ("Dana Whitcombe, PE"); a closing Jr., Sr., II, III or IV is a suffix with a comma or without. A row with no name warns. |
| `people.job_title` | text, max 60 | Wraps to two lines, balanced. Not `title`, which a model could read as the document's title. Its help text, like those of `pronouns` and the organisation's name, says that the sans prints Latin letters only. |
| `people.pronouns` | text, max 20 | After the title and a middle dot when they fit on its last line, otherwise on a line of their own. |
| `people.email` | text, max 50 | On one line, never broken. Blank prints the organisation's email. |
| `people.phone` | text, max 20 | Blank prints the organisation's phone. |
| `people.family_name` | text, max 40 | Only for the contact code's `N`, for a name whose family name is not its last word ("Lucía García Márquez", "Kobayashi Hana"), typed as it appears in the name. Never printed. Last in the row, since most rows leave it blank (AUTHORING schema rule 2). |
| `size` | enum, above | |
| `back` | enum `blank` (default), `logo`, `contact_qr` | `logo` centres the organisation's logo, or its initials over the accent rule. `contact_qr` prints a QR code of the person's contact card at the left edge, the person's name beside it under the rule. A back with nothing to print (`logo` with no logo and no letter in the organisation's name to make initials of; `contact_qr` with no name and no contact detail anywhere) warns at `back` and prints no backs. |
| `accent` | enum `teal` (default), `indigo`, `forest`, `oxblood`, `graphite` | The gallery owner's decision: a card is where people most want their own colour. The ids and inks of `indigo` (#2a3170), `forest` (#1d4d3c), `oxblood` (#6e1f30) and `graphite` (#2b2b30) are the certificate's first inks, so the same id means the same ink in both quills; `teal` (#1d5c63) is this quill's own. Each is 7.6:1 or more on white and prints as a dark grey in black and white. The recognition kit's `bronze`, which the certificate does not offer, is left out too: at 1 pt it reads as a brown smudge. |
| `print_on` | enum, above | Declared last among the ungrouped fields. |
| `organization` | object: `name` (max 40), `logo` (image), `address` (lines, max 56), `email` (max 50), `phone` (max 20), `website` (max 32) | The gallery's organisation shape, in the gallery's order (AUTHORING schema rule 10, as in the invoice, receipt, quote, packing slip, gift certificate and letter), on every card; a group, so declared after the ungrouped fields. Round 2 moved it from `name, logo, website, phone, address` to this order and added `email` (critic, round 2): the general address, such as hello@, that an organisation's own card most often carries. It prints on the organisation's card and on the card of anyone with no email of their own, as the phone does, and goes into the contact code the same way. |

Left out: a second phone (a card with three numbers says none is the one to use); social handles; a photo; a fax.

## What the plate computes

Which phone and email print; the monogram (the first letter or figure of each word of the organisation's name but "and", "of", "the", "for", "&" and "+", and but a closing word that says what kind of firm it is, such as Architects, Studio, Co., Inc. or Ltd., so "Saltmarsh & Reed Architects" is SR rather than SRA; at most three). The kind word goes only while a word that is not small is left, so "The Studio", "The Group" and "The Partners" are S, G and P rather than nothing (critic, round 2: they printed a lone rule on every back); a name of small words alone takes the first letter of each, and a letter is found past any quote or bracket, so "“Northwind” Studio" is N. `monogram-kind-word` carries "The Studio". Whether there is a back at all, where a logo back asks whether there is a logo or any initials, so a name with no letter in it ("&") warns at `back` and prints no backs; the organisation's card when nobody is listed; and the contact card.

### The contact card

The rules live in `vcard.typ`, one small file of string functions with no import, so they are tested on their own. `FN` is the name as typed, its spaces squashed. `N` is the family name; the given names (the name before the first comma, with the family name taken out); and the suffixes, one at each later comma. A generation, Jr, Jr., Sr, Sr., II, III or IV, that closes the name before the comma after at least two other words is the first suffix even without a comma, since Chicago and AP style now drop that comma and the maximal fixture's "Christopher Montgomery-Abernathy III" would otherwise file under "III". V is left out of the list, since a closing V is as often an initial ("Anand Kumar V"), and a two-word "Sammy Jr." keeps its last word as the family name. A `family_name` that ends with the generation ("Ford II") keeps it. Without `family_name`, the family name is the last word before the comma, so a hyphen keeps "Ndiaye-Brooks" whole. With it, it is found among the name's words whatever its case, as whole words, so "Berg" is not found in "Bergström". A `family_name` not found warns at that field, and the contact files under it as typed with the whole name before the comma as the given names.

| Name | `family_name` | `N` |
| --- | --- | --- |
| Rafael Ndiaye-Brooks | | `Ndiaye-Brooks;Rafael;;;` |
| Dana Whitcombe, PE | | `Whitcombe;Dana;;;PE` |
| Tomás Ruiz Jr. | | `Ruiz;Tomás;;;Jr.` |
| Martin Luther Okafor, Jr., PhD | | `Okafor;Martin Luther;;;Jr.,PhD` |
| Lucía García Márquez | García Márquez | `García Márquez;Lucía;;;` |
| Ludwig van der Berg, RA | van der Berg | `van der Berg;Ludwig;;;RA` |
| Kobayashi Hana | Kobayashi | `Kobayashi;Hana;;;` |
| Nguyễn Thị Minh Châu | Nguyễn | `Nguyễn;Thị Minh Châu;;;` |
| Lucía García | García Márquez | `García Márquez;Lucía García;;;`, and a warning |

Titles that open the name (Dr, Mr, Mrs, Ms, Mx, Miss, Prof, Rev, Sir, Dame, with a full stop or without) are the prefix, the fourth part of `N`: "Dr. Henry Louis Banks III, MD" is `Banks;Henry Louis;;Dr.;III,MD`.

Then `ORG`, `TITLE`, `TEL;TYPE=WORK,VOICE` (the person's phone or the organisation's), `EMAIL;TYPE=INTERNET`, `URL` (with `https://` added when the website does not open with a scheme and `//`; the card prints it as typed) and `ADR;TYPE=WORK` with the address lines in its street part. Text values escape `\`, `,`, `;` and line breaks as `\\`, `\,`, `\;` and `\n`. Lines end in CRLF and are not folded: RFC 2426 says lines SHOULD NOT exceed 75 octets, but a folded line costs bytes and some readers mishandle it, and a QR code has no line length. Pronouns are not in vCard 3.0 and are left out. The organisation's own card has an empty `N`, the organisation's name as `FN` and `ORG`, and `X-ABShowAs:COMPANY`, which iPhones read to file it as a company.

**Tests.** `python3 -I design/business_cards/tests/vcard_test.py` (it needs the `quillmark` CLI on `PATH`, numpy and Pillow) runs three checks. First, 111 cases against `vcard.typ` alone, compiled in a throwaway quill: every case in the table, the generations, escapes, URLs and whole cards, the address and title left out, and the organisation's card. Second, it renders the quill's example and reads both codes back whole, byte for byte, from the 300 ppi PNG with a small decoder of its own (`tests/qr_read.py`, which samples the modules and reads the codewords; no QR library is available here). Third, it renders every fixture whose rows carry `# N:` and `# FN:` comments, reads each code back, checks that it is a whole vCard and compares its `N` and `FN` with the comments; for `maximal` it also checks that every code keeps every property. One fixture covers each naming case: `naming-last-word`, `naming-suffix` (with a generation and no comma), `naming-compound`, `naming-family-first` and `naming-not-found`; `scripts.md` carries the same comments for Cyrillic, Greek and Japanese, and `maximal.md` for all twelve of its people. Each fixture's result is reported on its own line.

## The QR code

From the `cards` kit, `qr` and `qr-modules`, over `qrypst` 0.1.1, at error correction M with its four-module quiet zone, 96 pt (1.33 in) square. The example's codes are 305 and 314 bytes, version 13 (77 modules with the quiet zone), a 0.44 mm module. Every field at its bound (`maximal.md`) is 462 to 488 bytes, version 17, 0.36 mm, with every property kept. Where a module would print under 0.34 mm, above the 0.33 mm usually given as a phone camera's floor, the plate drops `ADR`, then `TITLE`, warning at the name what it left out (a Polish card with every field long and accented loses its address); past that the kit's own warning names the row, and nothing has reached it.

`qrypst` encodes UTF-8 in any script, so the earlier fallback to the logo back for a name outside ISO-8859-1 (a limit of `codetastic`) is gone. Retested: accented Latin (Lucía, Nguyễn, Żańeta Łęczyńska), Cyrillic, Greek and Japanese names are all read back intact from the rendered codes by the test's decoder. No code has been scanned from paper by a phone; that remains open.

## Design

The one idea is **one left edge and one short rule**: every line hangs from the same left margin, the organisation's name in tracked capitals at the top, the person's name and title as a block under it, then a 12 mm, 1 pt rule in the accent, then the contact lines at the foot, so the card reads as two calm blocks with air between. The same rule returns under the initials on a logo back, and over the name on a contact back. This quill is outside every design kit, so its pairing is its own: no other quill uses Plex.

- Typefaces: IBM Plex Serif Medium for the name and the monogram; IBM Plex Sans Condensed Regular, Medium and SemiBold for the rest, which keeps a long email on one line. Both are text cuts, so their strokes hold at 8 pt. Typst names the condensed face by its family, "IBM Plex Sans", at 75 % stretch.
- Type scale: 17 pt the name, twice what is around it, or 12.5 pt (below); 8 pt everything else, the title in Medium, the organisation in SemiBold capitals tracked 0.09 em, the contacts and pronouns in Regular; 28 pt the monogram. 8 pt is the shops' floor. The plate asks for no figure width: these Plex files carry neither `pnum` nor `tnum`, so their one set of figures prints either way (checked: `number-width: "proportional"` renders the contact lines identically).
- Lines carry no height of their own (`top-edge` and `bottom-edge` at the baseline), so every distance in the plate is from baseline to baseline: 8 pt lines 9.6 apart, a two-line name 14.4, the organisation to the name 24 (28 at 17 pt), the name to the title 12 (13.5), the rule to the first contact line 10.8. The first capitals stand on the clear zone's top edge and the last contact line sits on its bottom edge.
- Palette: one black (#1b1b1d) for every word and the monogram, and the accent for the rule alone. The 8 pt capitals stay black.
- The logo: a square or upright mark stands top right, its top level with the capitals, at most 8 x 25 mm, the organisation's name beside it; where it is taller than the line allows, the name drops to clear it. A wordmark (more than two and a half times as wide as tall) already says the name, so it stands top left at most 7 x 45 mm in place of the organisation's line, as in the billing kit. On a logo back the logo is at most 18 x 50 mm, centred.
- The organisation's line is the top line. Where it does not print (on the organisation's own card, or with no organisation name and no wordmark) the name takes that line instead, its capitals on the clear zone's top edge, beside a square logo as the capitals would be; the title below it keeps clear of the logo too.
- The contact back keeps the front's idea: the code stands on the foot with its modules on the left edge (its four quiet modules of white fall in the clear zone), and beside it, 4 mm to the right, the accent rule rides 10.8 pt over the person's name, in 8 pt Plex Sans Condensed Medium, standing on the same foot. Cyrillic, which the sans lacks, falls to Plex Serif Medium, the face that prints it on the front; the serif throughout would set "Bartholomew Featherstonehaugh-Wilkin, PE" on three lines beside a Europe code. The caption is the name, not the website: a URL under a QR code reads as where the code goes, and this code saves a contact. The name breaks like the front's, at spaces only. A word too wide for the column (a 40-letter one-word name) is set smaller to fit, as a long email is, and warns at the name. A logo keeps on this back the corner it has on the front, at the same size. No fixed words such as "Scan to save" are added, since a card prints nothing its writer did not type, in whatever language they write.
- Quotes and apostrophes curl in the names, titles and address. The email, website and phone print them straight, as typed: "o'brien@" with a curled apostrophe is another address (`naming-last-word`).
- Contacts in three lines: email (the person's, or the organisation's); phone and website joined by a middle dot, held to both by no-break spaces; the address, its lines joined with ", ". When the phone and website do not fit one line they take two, and when the joined address does not fit it prints as typed, on its own lines. Only where the card then holds more than fits, the typed lines are joined with ", " as far as each line allows ("Unit 4, 18 Tanner Street, Bermondsey" over "London SE1 3LE United Kingdom") before the card gives up; and where nothing fits even so, the name takes the setting that ends highest, so the rule crosses as little as it can, and the card warns. The contacts stand on the foot and the rule rides above them, so a card with fewer lines keeps the same foot.
- Two-line headings break balanced: the organisation, the name and the title take the narrowest width at which they still take their lines, so "Fernhollow Joinery / and Timber Framing Co" rather than a lone "Co".

**Long names** (the owner's lesson: wrap before shrinking). A team's names all print at 17 pt on one line where every card of the team holds its own so with 7.2 pt of air above the rule, and otherwise none does, so no one's name stands above a colleague's; the team then falls to the steps that follow. A name is tried at 12.5 pt on one line, or at 12 pt; then on two lines at 12.5 pt, breaking only at spaces, never at a hyphen in "Featherstonehaugh-Wilkin"; then on one line down to a 9.5 pt floor, still larger than the 8 pt lines around it. The first way that leaves 7.2 pt of air above the rule wins. So a team's names print at 12.5 or 12 pt, and a name that just misses one line wraps beside its neighbours rather than standing a point smaller (all twelve in `maximal` print at 12.5 pt). The plate breaks the name itself, since Typst breaks after any hyphen: it splits the name at its spaces, fills lines greedily, then takes the narrowest width that still needs as few lines (so the two lines come out about even), and sets the lines joined by `linebreak()` in a block at least as wide as the widest, so that none can wrap again. Each break keeps the typed space before it (`[ #linebreak()]`): Typst drops a space at a line's end, so the page is unchanged, but the heading's text, and so the PDF's bookmark, reads "Siobhán Ní Mhaoldomhnaigh-O’Shaughnessy" rather than "Siobhán NíMhaoldomhnaigh-O’Shaughnessy" (critic, round 3). Nothing is boxed and no character is added. Round 1 boxed each word instead; that held the break but sent every hyphen in a name to Word as U+2011, a non-breaking hyphen (critic, round 2), and AUTHORING plate rule 7 forbids it. A `hide(sym.wj)` after each hyphen was rejected unseen, since a word joiner is the invisible character the owner's first lesson forbids. Checked: the bookmarks, `pdftotext`, `pypdf` and `word/document.xml` of the example and every fixture hold every name as typed, with no U+2011, U+2060, U+200B, U+00AD or U+FEFF; the only characters the writer did not type are the plate's middle dot and its no-break spaces, between the phone and website and between the title and pronouns, and the ", " that joins the address's typed lines on one line ("41 Mill Race Lane, Hood River, OR 97031"). The Greek and Japanese names, which the faces cannot set, are the exception (see Fonts and scripts). In Word a two-line name is two runs and a `w:br` in a text box that does not wrap, so Word cannot break it at the hyphen either. `naming-compound` carries "Siobhán Ní Mhaoldomhnaigh-O’Shaughnessy" on a North America card to keep it so: it breaks after "Ní", front and back. Measured: the 40-character "Bartholomew Featherstonehaugh-Wilkin, PE" is 267.5 pt at 12.5 pt and 203.3 pt at 9.5 pt against Europe's 212.6 pt measure, so it wraps to two lines at 12.5 pt; a 60-character title is about 199 pt, a 50-character email 176 pt, the 40-character organisation in its tracked capitals 200 pt, a joined 56-character address 191 pt. The fullest North America card (organisation on two lines beside a logo, name and title on two lines each, pronouns on their own line, three contact lines) fits with its name on two lines; where nothing fits, the card warns at the name. A word too long even for two lines warns at the name, and an email wider than its line is scaled to fit and warns that it prints under 8 pt.

A name alone prints the name and the rule in their usual place. The maximal fixture sets every field at or near its bound on `europe`, the narrowest card, with twelve people.

## The blank

A **document**. With nothing typed, one blank card page at the default size: a card prints nothing its writer did not type. With the organisation filled and nobody listed, it prints the organisation's own card: its name in the serif on the top line, its phone, website and address, and its contact code on a `contact_qr` back.

## Fonts and scripts

The four static files come whole from Google Fonts' `ofl/ibmplexserif` and `ofl/ibmplexsanscondensed`, under OFL 1.1 with the Reserved Font Name "Plex", which does not touch unmodified files. Read from the files' character maps: Plex Serif Medium covers Latin, Latin Extended, Vietnamese and Cyrillic; these Plex Sans Condensed files cover Latin, Latin Extended and Vietnamese, not Cyrillic, though Google's metadata lists it. The owner's lesson, tested in `scripts.md`:

- **Cyrillic.** "Олена Коваленко" prints whole in Plex Serif. Its Cyrillic title falls to another face and warns at the field.
- **Greek.** "Ελένη Παπαδοπούλου" falls to the engine's built-in Noto Sans Math and warns at the name. Its π (U+03C0), which Plex Serif has, stays in Plex Serif, so the word mixes two faces. It copies out as "Ελέ νη Παπαδοπού λου" from `pdftotext`, and with spaces and U+0004 from `pypdf`; the Word file and the bookmark keep it as typed.
- **Japanese.** "小林 花" draws empty boxes (`typst::missing_glyph`) and warns at the name. With no glyph, it copies out of `pdftotext` as "林花" (the 小 and the space lost) and of `pypdf` as U+0000s; the Word file and the bookmark keep it as typed.

Each field is checked against the letters its own face holds (ranges read from the files' character maps, kept in `letters.typ`), and its warning names the missing letters. The ʻokina (U+02BB) is in both faces but drawn with wide side bearings, so "Kaʻaihue" read as "Ka ʻ aihue" (critic, round 3). The plate closes it by 0.14 em on each side (`okina-close`, judged by eye on both faces at 400 ppi: 0.16 em suits the serif but crowds the condensed sans against an i), in the names, titles, pronouns, contacts and the back's caption. Only spacing is added, so it copies out as typed; Word keeps the faces' own spacing. Not in the organisation's tracked capitals: a show rule splits the tracked run there, and `pypdf` then reads "HAWAI ʻI" with a space, so that line keeps the face's spacing. A writer should type the ʻokina, not an apostrophe, and the name's help text says it prints as a letter of its word. The monogram passes over it, as over a quote, so "ʻIolani" gives I.

## Word

The Word file keeps each card a page at its size and every line, through LibreOffice. It loses: the bleed (a print shop's file is the PDF); the weights of the condensed face, which Word shows in one weight (`docx::font_weight_flattened`); the extra space around the middle dot; and the QR codes, drawn as pictures (`docx::rasterized`). Each block's lines are line breaks in one paragraph rather than a stack, since Word runs a stack's children together.

**The sheets do not survive Word; the PDF is the file to print**, and the `print_on` help says so. With `letter_sheet` or `a4_sheet`, the export writes each line of cards as a table row whose `w:trHeight` is only the height of the card's text and drawings (2393 twips on a front, 253 on a back), with the rest put in the cell's top and bottom margins so that the three add up to the card's 2880. Word and LibreOffice count the margins inside the row height, so each row of fronts is 24.35 pt short of 144 pt and each row of backs 11.65 pt short, and the cards climb the sheet row by row: measured through LibreOffice, the fronts' rows are 119.65 pt apart and the backs' 132.35, against 144 in the PDF, so by the last row the text sits over the ticks of the row above. A flow element of the card's full height does not change it (tried: `v(100%)`, `box(height: 100%)`, an unstroked or white rectangle, white hairlines at the head and foot); only text at the card's top and foot does, which would put characters the writer did not type into every card. It is the export's to fix, and is in `process/feedback/business_cards--docx-sheet-rows-short.md`. The `print_shop` file, a card a page, is unaffected. Names copy out of the Word file as typed (see Long names).

## Fields no click reaches

`size` and `print_on` set the page and print nothing, and `npm run check` lists them. `back` is claimed by the whole back, `accent` by the rule, `organization.address` by the lines it composes, and the monogram by `organization.name`. `family_name` prints nothing and reaches only the code; a click on the code opens `back`.

## Example content

Fernhollow Joinery, a two-person furniture workshop, 41 Mill Race Lane, Hood River, OR 97031, fernhollow.example, (541) 555-0127. Ines Calloway, Founder and Lead Joiner, ines@fernhollow.example, (541) 555-0128; and Rafael Ndiaye-Brooks, Workshop Manager, he/him, rafael@fernhollow.example, with no direct line, so the workshop's number prints. North America size, `print_shop`, backs `contact_qr`: four pages. 
**Showcase.** `showcase.md` is the same firm with its mark, two boards joined by dovetails (`images/dovetail.png`, drawn for this gallery in the card's teal and black), since the example holds no picture and a card with a mark shows both sides at their best. It stays `print_shop`: one card fills the picture, where a sheet would show ten small ones.

The fixtures add Quist Bindery (`minimal`), Lindenhof Conservation on A4 sheets with its own indigo leaf on a logo back (`a4-sheet`), Saltmarsh & Reed Architects with a monogram back (`monogram`), The Studio, whose monogram is S (`monogram-kind-word`), Whitcombe & Ruiz Engineers (`naming-suffix`), a wordmark (`wordmark`), the organisation's own card with its general email (`organization`), and the naming cases. Telephone numbers are in the 555-01xx range, but for the London firm's, which is in Ofcom's range for drama (020 7946 0xxx). The fixtures' three logos were drawn for this gallery.

## Open

- Scan the `contact_qr` back with an iPhone and an Android phone, the maximal card included: that the contact imports whole, that `N` and the suffixes land right, that UTF-8 names read without a `CHARSET` parameter, and that a 0.36 mm module scans from paper. Not possible here; the codes are verified by decoding the renders.
- The form shows people, size, back, accent, print on, then the Organization group; every field has its help text and bound. The picker shows `contact_qr` as "Contact qr" and `north_america` as "North america", since an enum value takes no title.

## Sources

- https://www.vistaprint.com/hub/business-card-dimensions
- https://www.moo.com/us/design-guidelines/business-cards.html
- https://www.printingforless.com/resources/business-card-size-specifications/
- https://www.worldlabel.com/node/95845
- https://www.avery.co.uk/product/business-cards-c32011-10
- https://www.galaxus.ch/en/s12/product/sigel-mp-business-cards-185-gm-150-x-a4-printing-paper-8055629
- https://scanova.io/blog/minimum-qr-code-size/
- https://www.rfc-editor.org/rfc/rfc2426
