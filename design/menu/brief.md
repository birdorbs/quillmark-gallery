# Menu

## The document's job

A menu tells a guest what there is to eat and drink. A cafe or restaurant owner fills it and reprints it as dishes change; the guest reads it to choose. At a dinner party or wedding the host fills it once, and the guest reads it to know what is coming. Both carry a name and the dishes in the order eaten, under headings, each with a short description. A restaurant's adds prices, often diet and allergy marks with a key, and in the US a consumer advisory for raw or undercooked food.

## Convention

**Order.** Sections follow the meal. An event menu names its courses or rules them apart, and lists an alternative under the dish it replaces, joined by "or".

**Prices.** Menu designers agree: no dot leaders to a price column, which makes a menu read as a price list. The price is *nested* after the description in the same size, without the symbol, a round price without decimals.

**Dietary marks.** The UK Food Standards Agency's best practice allows symbols only with a legend in words, lists peanuts and tree nuts separately, asks that a mark be clearly "contains" or "free from", and recommends an allergy prompt at the top. "Gluten-free" is a defined claim: under 20 ppm for the US FDA, and under Regulation (EU) 828/2014 in the UK and EU, food sold loose included.

**Consumer advisory.** Under FDA Food Code §3-603.11, which US states adopt into their own rules, a menu serving raw or undercooked animal food (oysters, tartare, an egg to order) discloses it, here by an asterisk to a footnote, and adds a reminder of the risk in set words. The plate prints the footnote of ¶ (B)(2) and the reminder of ¶ (C)(2):

> \* These items are served raw or undercooked, or contain (or may contain) raw or undercooked ingredients. Consuming raw or undercooked meats, poultry, seafood, shellfish, or eggs may increase your risk of foodborne illness.

The Code writes its defined terms in capitals (MEATS, POULTRY, EGGS, RISK); a menu sets them in ordinary case, as the states' own sample advisories do. The wording was read in the FDA's 2022 PDF, printed page "Chapter 3 - 38", and matches word for word; `provenance.yaml` records the file.

**Type size.** One menu-planning text gives minimums of 18 pt for headings, 12 for item names and 10 for descriptions.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `title`, `subtitle` | text, max 60 and 80 | The restaurant's or event's name; "Dinner", "Supper for Ama and Theo", or a set price: "Three courses, 45". |
| `held_on` | date, titled Date | An event's day, printed with its weekday: "Saturday, June 12, 2027". Blank for a standing menu. |
| body | richtext | A welcome, or the allergy prompt ("Please tell us about any allergy before you order."). |
| `sections` | rows, max 12 | The courses, each with its dishes (below). |
| `note` | richtext, lines, max 300 | Service charge, tax, "The menu changes with the season". Declared after `sections`, so a writer fills every word before any setting. |
| `format` | enum `page`, `card_5x7`, default `page` | A page for a restaurant; a flat portrait card for a place setting. `page` carries a variant `layout` (`one_column`, `two_columns`, default `one_column`): chosen, not computed, so one more dish never reshapes the page. |
| `currency` | enum of the gallery's 19 ISO 4217 codes, default `USD` | AUTHORING's money rule: the decimal places (JPY has none) and, with the symbol, the symbol. The enum, its order and default are the invoice's, as the `money` kit asks. |
| `price_style` | enum `plain`, `with_symbol`, default `plain` | "14", "9.50", or "$14". |
| `decimal_mark` | enum `point`, `comma`, default `point` | "9.50" and "$1,200", or "9,50", "1.200" and "16 €" (the money kit's `continental` style). Chosen, not derived from the currency: an Irish menu in euros writes €9.50. Added at the critic's first round, since a Lyon bistro printing "€9.50" reads as a tourist menu. |
| `raw_food_advisory` | enum `us_food_code`, `none`, default `us_food_code` | The gallery owner's change: a Lyon bistro's tartare is not given the FDA's words. With `none` the key reads "\* served raw or undercooked". |
| `paper` | enum `us_letter`, `a4`, default `us_letter` | Shared vocabulary, declared last of the ungrouped fields; ignored by the card. |
| `venue` | object: `name`, `logo` (image), `address`, `phone`, `website`, `hours` | The shared party shape plus `hours` (text, max 60), printed in a short line or two at the foot, its parts joined by middle dots, address lines joined by commas; `name` only for a venue other than the title. |

**`sections`**, rows of `title` (text, max 40; blank for a course only ruled apart), `note` (richtext, max 120: a set price, "All served with grilled bread"), `choose_one` (boolean: alternatives, an italic "or" between them), `sizes` (text, max 4: "Glass", "Bottle") and `dishes` (rows, max 20).

The reviewed brief made a section a card kind. It became a row because a quill's example document holds one card of each kind (the CHANGELOG's "the example document is derived": the seeded document, one empty card per kind, with the examples committed), so the example, which is the gallery's preview and the page most people judge the quill by, could show only one section and never two columns. A section is also more a record than a written part: a heading, a line and rows, with no prose. As rows, a developer sends `sections: [{title, dishes: [...]}]`, a model fills a plain nested array, and the editor shows each section collapsed under its title. The section's note, a card body in the brief, is a `note` field.

**`dishes`**, rows of `name` (text, max 60); `description` (text, max 120, not richtext, since a writer copying an old menu may type "*" for a raw dish, which Markdown would turn into italic; "market price" goes here; the help says two lines read best); `price` (`number?`, 0 to 100,000; blank for a set menu); `other_prices` (`number?`, max 3: the prices of the section's second size and on); `marks`. The rows are not a table: a `matrix` cannot be a table column (`quill::table_column_not_leaf`), and a description of 120 characters reads badly in a cell anyway, so each dish opens on its own.

**`marks`**, a matrix with no columns, set side by side: `vegetarian` (V), `vegan` (VG), `gluten_free` (GF), `dairy_free` (DF), `contains_tree_nuts` (N), `contains_peanuts` (P), `spicy` (a drawn chilli), and `raw_or_undercooked` (an asterisk after the dish name). A matrix, not an array of enums: a checkbox each, named booleans for a model, no mark twice. The key says each mark in words ("n contains tree nuts"), so none reads the wrong way round. The field's help asks for the nut to be named in the description, and says to tick gluten-free and dairy-free only where the kitchen stands behind them, shared fryer included.

**Sizes** belong to the section, so a wine list or a pizza list names them once. `price` stays a single number and holds the first size, so a dish with one price is typed as before. Left out: a price column; a 4 x 9 in card and a folded booklet (out of scope for 0.1); the 14 UK and EU allergens (the owner: eight marks a kitchen will keep beat fourteen it will not).

## What the plate computes

- **Marks and key**: each ticked mark in the roster's order, except V when VG is ticked; each side's key names only the marks used on that side, found by querying the dishes laid out there.
- **The advisory**: on each side with a raw or undercooked dish, under `us_food_code`, the footnote above; under `none`, a plain key entry.
- **Prices**: through the `money` kit, `money(price, currency:, style:, whole: true, symbol:)`: whole prices without decimals, others with the currency's places; `decimal_mark: comma` passes the kit's `continental` style. An enum written blank (`""`) falls back to its default, as the engine lets a document write it.
- **Sizes**: the section's sizes print once under its heading, in claret and joined by middle dots, and each dish's prices follow in that order, "12 · 46", kept on one line. An en dash stands for a size the dish does not come in, as in "– · 78". The plate warns where a dish has more prices than its section has sizes.
- **The date** with its weekday, and **the foot line** from the venue's filled parts, joined by middle dots. The phone, and the website wherever it fits the measure, are parts of the foot's lines (below), so each stays on one line and the line never breaks at a hyphen of the number or the address, which a reader would take for hyphenation. A website longer than the measure (the card's 288 pt holds about 60 characters at 9 pt) is packed, piece by piece, into lines that fit, joined by explicit line breaks, so it breaks only before a dot or a single slash, the Chicago rule: `the-old-mill-house-and-gardens-on-long-hill.example/weddings` / `/okafor-lindqvist`. A piece wider than the measure by itself, which no real domain label reaches, falls back to the line's own breaking. No text is boxed and no character is inserted, so the phone, the website and the key copy out of the PDF and the Word file exactly as typed, except that a website too long for one line copies out with a line break before its dot or slash, which the reader removes as from any wrapped address. A box would reach Word with its hyphens and spaces turned into U+2011 and U+00A0 (`process/feedback/mutual_nda--docx-box-turns-hyphens-non-breaking.md`); the boxes of the second round did, and were removed at the third.
- **The foot's lines**: the key's entries and the venue's parts are packed whole into centred lines of near equal length, as the dishes are balanced, with the dots only between parts on one line, so a line never starts or ends on a dot and a mark never ends a line apart from its word ("p" / "contains peanuts"). Every line is set at least 2 pt (`slack`) short of the measure, so Typst never breaks inside a part that fits, with no box. A part wider than the measure, a long address or website, takes lines of its own. Added at the critic's second round.
- **Columns**: whole sections balanced into two (below).
- **Balanced lines**: each centred line group (the title, subtitle, section heads and notes, dish names and descriptions, the welcome and the advisory) is set at the narrowest measure that keeps its line count, so a two-line heading or description never strands one word on its second line. The headings are balanced in their show rule, so the PDF outline keeps their text.

`qm.warn` fires when a page menu runs past its back, the card past one side, the note and venue line would stand on a side of their own, or a section taller than a column sends two columns to Typst's unbalanced flow.

## Design

**The idea: the carte, on one axis.** Everything is centred, as on the restaurant carte. One family, Alegreya, in three voices: small capitals (Alegreya SC) for the name, section heads and marks; roman medium for dish names; italic for descriptions, the price nested after the last word by a joined half-em space, in old-style figures. With no description the line is name, marks, price, so the price still ends it. One accent, claret #7A2335 (9.9:1 on white), for the section heads, the "or" and the hairlines: a centred 36 pt one under the masthead and between untitled courses, and one across the measure that parts the restaurant's own words from the key and advisory. A titled section has no rule, since its head parts it. It reads the same in black and white. The price stands in the medium weight, so a guest finds it at the end of the italic without a column of figures.

**Optical axis.** A dish name is centred on its own, and its asterisk and marks hang to its right, so names and descriptions share one axis. A name too long for room on both sides is centred together with its marks.

**The logo.** A restaurant's mark stands over its name, centred on the page's axis, at most 144 by 44 pt (100 by 30 on the card) and 12 pt above the title. It is small beside the name, which stays the page's one loud thing. The showcase takes the round mark, since the full sign would say the name twice. A menu without one starts with its title.

**Type scale**, page (card): name as large as one line holds up to 46 pt (34), wrapping only at 30 pt (22), so the name is the page's one loud thing; section heads 21 pt (16), all at 18 pt (15) where any would wrap; dish names and subtitle 13 pt (12); descriptions, prices and the welcome 11 pt (10.5); section notes, the closing note and the venue line 10 pt; marks 9.5 pt; key and advisory 9 pt. Marks are lower case so Alegreya SC draws small caps ("vg"); a little under the description's size, they hang beside the name without pulling it off its axis. The page meets the cited minimums; the card's heads fall below 18 pt, since a place card is held close and its heads are a word or two. Name and description stay together, and so do the dishes of a `choose_one` section of up to six, which turn to the next side as one; a longer choice may part between two dishes, with its "or" at the foot of the first side; the space between dishes exceeds the leading within one, and the space between sections more again.

**Grid.** Page: three-quarter-inch margins, a 504 pt measure on Letter (487 on A4); one centred column of 324 pt (about 70 characters of the italic) or two of 234 pt with a 36 pt gutter. Card: portrait, half-inch margins, 288 pt. The masthead spans the page. The key, and the advisory where that side carries an asterisk, sit at the foot of every side with marks, so a guest never turns over to read them; the note and the venue line close the last side, just above the key. On the card, and on a page menu that fits on one side, the masthead and the courses are set together as one carte in the room above the closing note, at the optical centre (2 parts of the slack above, 3 below), so a short menu neither leaves a blank band above its foot nor leaves its name alone at the head of the sheet; a menu that runs onto the back starts each side at the head. Changed at the critic's second round, when centring the courses alone left three pastries 280 pt below their bakery's name. The card's welcome is balanced on a 216 pt measure, within the courses' width; the page's on 324 pt.

**The foot.** The key and the advisory print in the page footer, recomputed for each side. The bottom margin is sized once for the key of every mark the menu uses, so every side keeps the same height and nothing can collide; a side with fewer marks leaves that room blank.

**Air.** The spacing in the budget is the least. Where a side has room to spare, the gaps between dishes and between sections open together, up to 1.7 times, until the taller column fills the side; what is still left goes to the optical centre. A one-column menu that runs onto its back keeps the least gaps, since Typst breaks it.

**Two columns.** Typst's `columns` does not balance, so the plate measures each section in `context`. Each side fills its left column, then its right, section by section, until the rest fits on one side above the closing note; that side is split where the taller column is shortest. A menu that needs two sides is shared evenly between them, so its back never holds one or two stray sections. A side whose rest is a single section prints it as one centred column. A section taller than a column falls back to Typst's own two-column flow, which does not balance, and the plate warns on `sections` to split it. Sections are never split between sides, so on a long two-sided menu a side can end short by up to one section, less what its opened gaps take up; a split at a dish boundary was weighed at the critic's third round and left out of 0.1, since a guest reading one course should not have to turn the sheet mid-course.

**The budget**, measured on Letter (A4 adds 50 pt of height). A dish with a one-line description is 20 pt and one of two lines 34 pt, with 11 pt between dishes (the card's are about the same); a section head takes 25 pt, and 24 pt parts sections. The foot takes 51 pt with all seven marks and the advisory, 30 pt for one line of key; the masthead 80 to 160 pt; the note and venue line 25 to 35 pt.

| | One column | Two columns | 5 x 7 card |
| --- | --- | --- | --- |
| Height inside margins | 684 pt | 684 pt | 432 pt |
| Room for sections on a one-sided menu, with a full masthead, note and foot | about 420 pt | about 2 × 420 pt | about 280 pt |
| Holds, descriptions of two lines | 8 dishes in 2 sections | 16 in 4 | 4 untitled courses, one with an alternative, and room for one more |
| Holds, descriptions of one line | 9 in 3 | 18 in 6 | 6 untitled courses |

A longer page runs onto the back, whose room is the full 643 pt less the closing note.

## The blank

A **document**. Blank, it prints an empty page: the masthead's rule prints only under a masthead, and a section with no title, note or dish prints nothing.

## Paper sizes

`page`: Letter or A4 portrait, running onto the back. `card_5x7`: the common place-setting size, portrait, one side on card stock.

## Fonts and scripts

Alegreya 2.008 (Regular, Italic, Medium) and Alegreya SC (Regular), SIL OFL 1.1, static TTF instances from the Huerta Tipográfica repository at tag v2.008 (Google Fonts carries only the variable Alegreya). Old-style proportional figures are the face's default. Latin, Greek and Cyrillic, accented dish names (crème brûlée, smørrebrød, œufs) and the common currency symbols; a code the kit has no symbol for prints itself. The date, key and advisory are English in 0.1.

Tested at the critic's first round, with a title, a section head and dish names in each script, in all three voices:

- **Greek**, monotonic and polytonic ("Ταβέρνα Ἀθηνᾶ", "Χωριάτικη σαλάτα"), and **Cyrillic** ("Трактир", "Пельмени сибирские") render well, Alegreya SC included. One flaw: Greek convention drops the tonos in capitals and small capitals, and Typst keeps it, so "Πρῶτα" in the section head keeps its accents. No change for 0.1.
- **Japanese**, and CJK generally, is not covered. "居酒屋さくら", "前菜" and "鶏の唐揚げ" print as empty boxes, and the engine warns `typst::missing_glyph` ("no loaded font has a glyph for `く` …; the page draws an empty box in its place"). The help of `title` and of a dish's `name` says so. Bundling a CJK face is out of scope for 0.1.

## What Word cannot hold

- The chilli is drawn, so Word gets it as a picture (`docx::rasterized`). The writer anchors each of its three shapes to the column at the PDF's offset, so in Word it stands about an em off its marks; its box is already its drawn width, so no plate change helps (`process/feedback/menu--docx-drawn-glyph-anchored-to-column.md`).
- Word has no medium weight for Alegreya and shows dish names in the regular (`docx::font_weight_flattened`).
- The push that sets the closing note at the foot of the last side has no Word equivalent, so the note follows the last section (`docx::spacing_dropped`). The writer drops the 21 pt gap beside the push as well, so in Word the note sits close under the last dish. Four arrangements of that gap were tried and all lost it (`process/feedback/menu--docx-fixed-gap-beside-fr-dropped.md`). The same holds for the push that centres a one-sided menu: in Word the masthead starts at the head of the page.
- Word's footer is one for the document: it holds the key of the first side.
- The balanced line widths become fixed paragraph widths; 2 pt of slack keeps Word's own metrics from wrapping a price onto a line of its own.
- The foot's lines reach Word as plain text joined by explicit line breaks. No text in the plate is boxed (the chilli's box holds only its curves), because the writer turns a box's hyphens and spaces into U+2011 and U+00A0, so a phone or website copied out of the `.docx` would not be the one typed. The only U+00A0 in either file is the `money` kit's, between a continental price and its trailing sign ("9,50 €"), which is not a typed value.

## Fields no click reaches

`quillmark check --regions` over the example lists these, each for a reason:

- `format`, `format.layout`, `paper`, `currency`, `price_style` and `decimal_mark` shape the whole page and print nothing of their own; a click on a price opens that row's `price`.
- An unticked `choose_one`, and the marks of a dish with none ticked, print nothing to click. A ticked mark or the asterisk opens the dish's whole `marks` matrix, so the other boxes are one click away.

## Settled at build

- **Word**: as above; it reads as the same menu.
- **Clicks**: the advisory claims `raw_food_advisory`; each price its row's `price`; the "or" its section's `choose_one`; marks and the asterisk their dish's `marks`.
- **Editor**: the matrix cannot sit in a table row, so dishes open one at a time (above). The editor-form screenshot could not be taken in this workspace; the form was read from `quillmark schema`. The editor humanizes enum ids, and its humanizer capitalises a leading `us`, so `us_food_code` reads "US food code" and `us_letter` "US letter"; `card_5x7` reads "Card 5x7", which the owner's form check should confirm.
- **Spicy**: a small chilli drawn in Typst at 0.8 em, filled in ink; it reads at 11 pt and in the 9 pt key, where it is named in words.

## Example

Chez Birdorbs (41 Mill Pond Road, (518) 555-0137, chez.birdorbs.example, "Wed–Sun, 5–10 pm"), two columns on Letter, with a welcome and the allergy prompt. Left: To start (4, one a beef tartare marked raw, so the advisory prints) and Mains (4), most descriptions of two lines: 378 pt. Right: Sides (4, one-line) and Sweet (4, with a note): 326 pt. Plain dollar prices (8, 9.50, 31); the key shows all seven marks. The fixtures add a wedding supper on the card (four untitled courses, no prices, `choose_one` on the main), a Lyon bistro on A4 in one column with euro prices written the French way (`decimal_mark: comma`: "9,50 €") and `raw_food_advisory: none`, a brunch menu in one column with symbol prices, a three-dish minimal menu, a one-column menu whose second choice turns whole to the back (`two_sides`), a pizzeria with three sizes and wine by the glass and bottle (`sizes`), and a maximal two-column dinner, with the restaurant's wide sign as its logo, that runs onto its back. The example shows no date and no "or": a restaurant's standing menu has neither, and `choose_one` puts "or" between every dish of a section, which would misstate how an à la carte section is ordered. The card fixture shows both.

## Showcase

`showcase.md` is the example with the restaurant's round mark, which an example document cannot hold.

## The owner's answers

1. Folded menus: out of scope for 0.1.
2. A full allergen list and a region: not in 0.1, beyond `raw_food_advisory`.
3. A shared kit: only `money`, used as published. English only in 0.1.

## Sources

- https://news.cornell.edu/node/273666
- https://restaurantbusinessonline.com/impact-menu-design
- https://aaronallen.com/blog/menu-design-nested-pricing
- https://nicoletcollege.pressbooks.pub/menuplanning/?p=68
- https://www.gov.uk/government/publications/allergen-information-for-non-prepacked-foods-best-practice/allergen-information-for-non-prepacked-foods-best-practice
- https://www.fda.gov/food/food-allergies/faster-act-sesame-ninth-major-food-allergen
- https://www.fda.gov/food/allergens/questions-and-answers-gluten-free-food-labeling-final-rule
- https://www.fda.gov/food/fda-food-code/food-code-2022
- https://www.fda.gov/media/164194/download (the 2022 PDF, §3-603.11 on PDF page 103)
- https://www.fda.gov/food/fda-food-code/summary-changes-2026-fda-food-code
- https://docs.legis.wisconsin.gov/code/admin_code/atcp/055/75_/_950
- https://www.law.cornell.edu/regulations/minnesota/Minn-R-4626-0442
- https://www.oregon.gov/oha/PH/HEALTHYENVIRONMENTS/FOODSAFETY/Documents/FactSheet6ConsumerAdvisory.pdf
- https://paperlust.co/blog/wedding-menu-cards/
