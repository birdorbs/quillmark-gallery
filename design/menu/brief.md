# Menu

## The document's job

A menu tells a guest what there is to eat and drink. A cafe or restaurant owner fills it and reprints it as dishes change; the guest reads it to choose. At a dinner party or wedding the host fills it once, and the guest reads it to know what is coming. Both carry a name and the dishes in the order eaten, under headings, each with a short description. A restaurant's adds prices, often diet and allergy marks with a key, and in the US a consumer advisory for raw or undercooked food.

## Convention

**Order.** Sections follow the meal. An event menu names its courses or rules them apart, and lists an alternative under the dish it replaces, joined by "or".

**Prices.** Menu designers agree: no dot leaders to a price column, which makes a menu read as a price list. The price is *nested* after the description in the same type, without the symbol, a round price without decimals.

**Dietary marks.** The UK Food Standards Agency's best practice allows symbols only with a legend in words, lists peanuts and tree nuts separately, asks that a mark be clearly "contains" or "free from", and recommends an allergy prompt at the top. "Gluten-free" is a defined claim: under 20 ppm for the US FDA, and under Regulation (EU) 828/2014 in the UK and EU, food sold loose included.

**Consumer advisory.** Under FDA Food Code §3-603.11, adopted by nearly every US state, a menu serving raw or undercooked animal food (oysters, tartare, a burger to order) discloses it, commonly by an asterisk to a footnote, and states the risk in set words.

**Type size.** One menu-planning text gives minimums of 18 pt for headings, 12 for item names and 10 for descriptions.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `title`, `subtitle` | text, max 60 and 80 | The restaurant's or event's name; "Dinner", "Supper for Ama and Theo", or a set price: "Three courses, 45". |
| `held_on` | date | An event's day: "Saturday, June 12, 2027". Blank for a standing menu. |
| body | richtext | A welcome, or the allergy prompt ("Please tell us about any allergy before you order."). |
| `price_style` | enum `plain`, `with_symbol`, default `plain` | "14", "9.50", or "$14". |
| `currency` | enum of `invoice`'s 19 ISO 4217 codes, default `USD` | AUTHORING's money rule: the symbol and decimal places (JPY has none), even when `plain`. |
| `note` | richtext, lines, max 300 | Service charge, tax, "Menu changes with the season". |
| `format` | enum `page`, `card_5x7`, default `page` | A page for a restaurant; a flat portrait card for a place setting. `page` carries a variant `layout` (`one_column`, `two_columns`, default `one_column`): chosen, not computed, so one more dish never reshapes the page. |
| `paper` | enum `us_letter`, `a4`, default `us_letter` | Shared vocabulary, so top level; declared last of the ungrouped fields; ignored by the card. |
| `venue` | object: `name`, `address`, `phone`, `website`, `hours` | The shared party shape plus `hours` (text, max 60), printed as one foot line, address lines joined by commas; `name` for a venue other than the title. |

**Card kind `section`**: `title` (text, max 40; blank for a course only ruled apart), `choose_one` (boolean, default false: alternatives, an italic "or" between them), `dishes` (rows, max 20), and a body for the section's note or its set price ("Two courses 32 · three 40"). A card, not a row: a written part with its own note and rows, reordered whole.

**`dishes`**, rows of `name` (text, max 60); `description` (text, max 120, not richtext, since a writer copying an old menu may type "*" for a raw dish, which Markdown would turn into italic; "market price" goes here; the help says two lines read best); `price` (`number?` ≥ 0; blank for a set menu); `marks`.

**`marks`**, a matrix with no columns: `vegetarian` (V), `vegan` (VG), `gluten_free` (GF), `dairy_free` (DF), `contains_tree_nuts` (N), `contains_peanuts` (P), `spicy`, and `raw_or_undercooked` (an asterisk after the dish name; its help says it adds the US Food Code's advisory, in English). A matrix, not an array of enums: a checkbox each, named booleans for a model, no mark twice. The key says each mark in words ("N contains tree nuts"), so none reads the wrong way round. The `contains_tree_nuts` help asks for the nut to be named in the description; the `gluten_free` and `dairy_free` help says to tick only what the kitchen can stand behind, shared fryer included, and otherwise to write "GF on request" or "made without gluten".

Left out: a second price ("glass 12 · bottle 48" goes in the description); a price column; a 4 x 9 in card (a later enum value).

## What the plate computes

- **Marks and key**: each ticked mark in the roster's order, except V when VG is ticked (the help says so); each side's key names the marks used there, but for the asterisk, which the advisory explains.
- **The advisory**: on each side with a `raw_or_undercooked` dish, the foot prints "* Served raw or undercooked, or contains raw or undercooked ingredients. Consuming raw or undercooked meats, poultry, seafood, shellfish, or eggs may increase your risk of foodborne illness." (Disclosure and reminder (b) of §3-603.11.)
- **Prices**: whole prices without decimals, others with the currency's places.
- **The date** with its weekday, and **the foot line** from the venue's filled parts, joined by middle dots.
- **Columns**: whole sections balanced into two (below).

`qm.warn` fires when a page menu runs past its second page (the back), or the card past one side.

## Design

**The idea: the carte, on one axis.** Everything is centred, as on the restaurant carte. One family, Alegreya, in three voices: small capitals (Alegreya SC) for the name, section heads and marks; roman for dish names; italic for descriptions, the price nested after the last word by a no-break en space, in old-style figures. With no description the line is name, marks, en space, price, so the price still ends it. One accent, claret #7A2335 (9.9:1 on white), for the section heads and the one device, a centred 36 pt hairline under the head and between sections; it reads the same in black and white.

**Type scale**, page (card): name 32 pt (22); section heads 18 pt (15); dish names 13 pt (12); descriptions, prices and marks 11 pt (10.5); note, foot line, key and advisory 9 pt on both. Marks are safety information, so they take the description size, after a thin space, in lower case so Alegreya SC draws small caps ("vg"). The page meets the cited minimums; the card's heads fall below 18 pt, since a place card is held close and its heads are a word or two. Name and description stay together; space between dishes exceeds leading within one, and between sections more again.

**Grid.** Page: three-quarter-inch margins, a 504 pt measure on Letter; one centred column of 324 pt (about 70 characters of the italic) or two of 234 pt (about 50) with a 36 pt gutter. Card: portrait, half-inch margins, 288 pt (about 65). Head and foot span the page. The note and foot line print at the foot of the last side; the key, and the advisory where that side carries an asterisk, at the foot of every side with marks, so a guest never turns over to read them.

**Two columns.** Typst's `columns` does not balance, so the plate measures sections in `context`, splitting at the boundary nearest half the height. A section taller than a column falls back to Typst's flow; a menu longer than a page fills page 1 section by section and balances only the last page.

**The budget**, on Letter (A4 adds 50 pt of height). A dish is its name line, 14 pt a description line and a 6 pt gap: 37, 51 or 65 pt for one, two or three lines (card: 35, 48). The 120-character cap holds a description to two lines in one column or on the card, three in two columns.

| | One column | Two columns | 5 x 7 card |
| --- | --- | --- | --- |
| Height inside margins | 684 pt | 684 pt | 432 pt |
| Head and foot | 100 + 65 pt | 100 + 65 pt | 86 + 36 pt |
| Room for sections | 519 pt | 2 × 519 pt | 310 pt |
| Section head; gap between sections | 30; 21 pt | 30; 21 pt | 26; 21 pt |
| Holds, descriptions at the cap | 6 dishes in 4 sections | 12 in 4 | 3 titled one-dish courses, or 5 dishes in 4 untitled |
| Holds, shorter descriptions | 9 in 4 (one line) | 16 in 4 (two lines) | 4 titled one-dish courses, or 6 dishes in 4 untitled (one line) |

The advisory adds two 9 pt lines, 23 pt, to the foot. A longer page runs onto the back, and its front then gives up 11 pt to the key, 34 with the advisory; a fuller card warns.

## The blank

A **document**. Blank, it prints an empty page; an empty section card prints nothing.

## Paper sizes

`page`: Letter or A4 portrait, running onto the back. `card_5x7`: the common place-setting size, portrait, one side on card stock.

## Fonts and scripts

Alegreya and Alegreya SC (SIL OFL 1.1), static TTF instances from the Huerta Tipográfica repository; confirm old-style figures by default. Latin, Greek and Cyrillic, accented dish names (crème brûlée, smørrebrød) and the common currency symbols; a missing symbol prints the code. The date and advisory are English in 0.1.

## To settle at build

- **Word.** Centring and small caps should hold; hairlines may become borders, two columns a section, the spicy mark a picture.
- **Clicks.** The key claims its marks, each price its row's `price`.
- **Editor.** Does a matrix read well in a `dishes` row? If not, an array of the same eight enum ids, max 8, the plate dropping repeats.
- **Risk.** `spicy` has no conventional letter: a small chilli drawn in Typst at mark size, or "hot" in small caps if it does not read.

## Example

Fernhill Supper Room (41 Mill Pond Road, (518) 555-0137, fernhill.example, "Wed–Sun, 5–10 pm"), two columns on Letter, with a welcome and the allergy prompt. Left: To start (4, one a beef tartare marked raw, so the advisory prints) and Mains (4), descriptions of two lines in the column but one of one line: 475 of 496 pt. Right: Sides (3, one-line) and Sweet (3): 345 pt. Plain dollar prices (14, 9.50, 28); the key shows six of its seven marks. Second, a wedding dinner on the card: four untitled courses, no prices, `choose_one` on the main with its vegetarian alternative: 252 of 310 pt.

## Open questions for the gallery's owner

1. **Folded menus.** A Letter sheet folded to a 5.5 x 8.5 in booklet needs its pages imposed. A later format, or out of scope?
2. **A full allergen list and a region.** A `contains` list of the UK and EU's 14 allergens (covering the US's 9), perhaps as a grid key; and a region switch, so a Lyon bistro's tartare is not given the FDA's English advisory. Add them?
3. **A shared kit for Home and hobby.** This quill needs the billing kit's currency table, shares `recipe_card`'s `format` and `paper` pattern and would take `year_calendar`'s language tables. Copy each in, or one kit for all three?

## Sources

- https://news.cornell.edu/node/273666
- https://restaurantbusinessonline.com/impact-menu-design
- https://aaronallen.com/blog/menu-design-nested-pricing
- https://nicoletcollege.pressbooks.pub/menuplanning/?p=68
- https://www.gov.uk/government/publications/allergen-information-for-non-prepacked-foods-best-practice/allergen-information-for-non-prepacked-foods-best-practice
- https://www.fda.gov/food/food-allergies/faster-act-sesame-ninth-major-food-allergen
- https://www.fda.gov/food/allergens/questions-and-answers-gluten-free-food-labeling-final-rule
- https://www.oregon.gov/oha/PH/HEALTHYENVIRONMENTS/FOODSAFETY/Documents/FactSheet6ConsumerAdvisory.pdf
- https://paperlust.co/blog/wedding-menu-cards/
