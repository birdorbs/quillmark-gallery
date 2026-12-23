# Recipe card

## The document's job

A recipe card tells a cook what to gather and what to do, propped on the counter while their hands are busy. A home cook fills it, often copying a family recipe; a model fills it from a recipe it was handed. The cook glances from arm's length for how much of what, what next, how hot and how long. A real one carries the name, ingredients with amounts and the method; nearly always yield, times and oven; often its source.

## Convention

Style guides agree: ingredients in order of use, as amount, unit, ingredient, then preparation after a comma ("1 cup walnuts, chopped"); US amounts as fractions, metric as decimals; numbered steps; groups for a recipe in parts ("For the syrup"); temperatures with their scale. The card is the recipe box's landscape index card: 3 x 5 or 4 x 6 in in North America, 5 x 7 in for a large one; in Europe A6, 105 x 148 mm (Karteikarte, fiche bristol).

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `title`, `source` | text, max 60 and 80 | Source as a name or title only ("The Fernhill Kitchen, p. 42"); the plate adds "From" and prints it under the title at label size, where box cards credit it. The `title` help: about 40 characters keeps one line on 4 x 6. |
| `makes`, `makes_to` | `number?`, ≥ 0 | The yield and the top of a range: "SERVES 4–6". Blank prints no yield, not "Serves 0". |
| `makes_unit` | text, max 24, default `servings` | "servings", "people" or "portions" prints SERVES 10; anything else MAKES 12 muffins. |
| `prep_minutes`, `cook_minutes`, `rest_minutes` | integer ≥ 0, default 0 | So the plate can add them. 0 prints nothing. |
| `oven` | `number?`, ≥ 0 | Conventional, not fan; the help sends a fan temperature to the note. |
| `temperature_unit` | enum `fahrenheit`, `celsius`, default `fahrenheit` | The scale `oven` is typed in. |
| `also_show` | enum `other_scale`, `gas_mark`, `neither`, default `other_scale` | What prints beside it: a US cook can drop the °C, a British one ask for a gas mark. |
| `ingredients` | rows, max 30 | `item` (text, max 60, first so a row reads as its ingredient); `quantity` and `quantity_to` (`number?` ≥ 0; the second for "2–3 cloves"; both blank for "to taste"); `unit` (text, max 16, typed as it prints, "cups" for 2; open, since a list would refuse "sprig"); `note` (text, max 40, after a comma); `group` (text, max 32: the heading, typed on at least its first row; it prints wherever it changes, and a blank continues the group above). |
| `steps` | array of richtext, max 16, each max 300 | A paragraph a step: the plate numbers them, a click opens one. |
| `category` | text, max 24 | "Cakes", small in the top corner like a divider tab. Last of the content, since most cards leave it. |
| body | richtext | A note or story after the method. |
| `format` | enum `card_3x5`, `card_4x6`, `card_a6`, `card_5x7`, `page`, default `card_4x6` | Cards by size, then a full page. |
| `paper` | enum `us_letter`, `a4`, default `us_letter` | Declared last; used by `page`, ignored by a card. Top level rather than a variant, so a stored `paper` means the same in every quill. |

**Why `quantity` is a number.** A type cannot change after release (AUTHORING Schema 12). A number is an amount's meaning (Schema 6): every card prints and aligns its fractions one way, whatever the source wrote ("1 1/2", "1½", "1.5"), and scaling or conversion stays open as a later field. Text would close both for good. Its costs are met: a range has `quantity_to`, a model turns "1½" into 1.5 readily, the description lists the decimals (0.125, 0.25, 0.33, 0.5, 0.67, 0.75), and the plate reads common slips.

Left out: scaling, nutrition and a photo.

## What the plate computes

- **Quantities.** With a metric unit (g, kg, mg, ml, cl, dl, l, or spelled out in either spelling, singular or plural, any case), a decimal with trailing zeros dropped: "1.5 kg". Otherwise a fractional part within 0.02 of a half, third, quarter or eighth prints as its precomposed fraction (1.5 "1½", 2.67 "2⅔"); with cups, spoons or no unit a one-decimal .3 or .7 also reads as a third, since no cook means 0.3 cup; anything else, at most two decimals. A range takes an en dash: "2–3".
- **Total time**, "1 hr 35 min", when two or more parts are given.
- **Beside the oven**: the other scale, rounded as recipes do (Celsius to 10, Fahrenheit to 25: 350 °F, 180 °C), or the nearest of the eleven gas marks, ¼ at 225 °F to 9 at 475 °F; more than 12 °F outside that range, nothing.
- **Group headings, step numbers**, and the card's split (below).

`qm.warn` fires when a card runs past its back, a page past two pages, or a range's top is not above its bottom (the top is ignored).

## Design

**The idea: the counter glance.** Everything serves a reader two steps away. After the title, amounts are strongest: semibold tabular figures right-aligned in their own column, unit and item beside them in regular. Accent numerals hang in an indent, so a cook who looked away finds their step. Under the title and source, a facts strip sets tracked-caps labels (SERVES, PREP, COOK, REST, TOTAL, OVEN) over values at working size, the oven in semibold; a full strip wraps between whole facts, never inside one. One accent, terracotta #A8432A (6.0:1 on white), for numerals and group headings only. A narrow no-break space joins a figure to its degree sign.

**Type.** Source Serif 4 for the title (Subhead) and steps (SmText, sturdier when small); Source Sans 3 for what is scanned: ingredients, facts and labels.

| Job | 3 x 5 | 4 x 6, A6 | 5 x 7 | Page |
| --- | --- | --- | --- | --- |
| Title | 13 pt | 16 pt | 16 pt | 28 pt |
| Step numerals | 12 pt | 14 pt | 14 pt | 20 pt |
| Ingredients, steps, fact values; group headings in semibold | 8.5 pt | 10 pt | 11 pt | 13 pt |
| Labels, category, source | 7.5 pt | 7.5 pt | 7.5 pt | 9 pt |

The numeral indent is "16" at the numeral size plus 4 pt. The `format` help says the 3 x 5 card is for the box more than the counter.

**Grid.** Cards: landscape, quarter-inch margins; title and category, source, facts strip, then ingredients in the left third and steps in the right two, a 12 pt gutter. A6 takes the 4 x 6 grid: landscape, it is 4 mm narrower and 3 mm taller. A page is portrait, three-quarter-inch margins, ingredients in the left 38%. Hairlines separate groups; space between steps exceeds leading within one. Steps are a Typst `enum` with a styled `numbering`, so the PDF tags a list and Word gets a numbered one; the back continues with `start`.

**Front and back.** So the back's left third is not left empty, the plate splits a card itself: in `context` it fits ingredient rows, then steps, each whole, into the front's columns. The rest runs full width on the back under a small repeat of the title: "Ingredients, continued" in two columns, the remaining steps, then the note. The back is upright for a card turned top over bottom, as in a box. A page's columns flow onto page 2 under a running title.

**Capacity**, on typical content (one line each of title, source and facts, an ingredient of about 24 characters, a step of about 150, a two-line note):

| Format | Ingredient lines, front | Steps, front + back |
| --- | --- | --- |
| 3 x 5 | 12 (about 9 ingredients) | 2 + 5 |
| 4 x 6, A6 | 15 (about 12; A6 11) | 4 + 6 |
| 5 x 7 | 19 (about 15) | 5 + 7 |
| Letter or A4 | 37 or 40 (30, the `max`) | 8 on page 1, 16 in two (the `max`) |

The caps follow the page; a fuller card warns.

## The blank

A **paper form**, ruled part by part. An empty title prints a rule with "From the kitchen of" and a short rule under it; empty ingredients, a ruled "Ingredients" column; empty steps, "Method" over unnumbered rules, since a written step takes two or three lines. While ingredients or steps are empty, empty facts print labelled rules for Serves, Prep, Cook and Oven. Rules are ¼ in apart on cards, 20 pt on a page: 6, 10, 10 and 14 a column on 3 x 5, 4 x 6, A6 and 5 x 7, about 29 on a page. A fully typed card prints only what was typed.

## Paper sizes

The PDF page is the card, printed on loose index or postcard stock through the manual feed, page 2 on the back, or at a print shop. No imposition in 0.1: Avery 5388 (three 3 x 5 to a Letter sheet) or 5389 and 8386 (two 4 x 6) need cards placed and backs mirrored, which a printer's n-up does not do.

## Fonts and scripts

Source Serif 4 and Source Sans 3 (SIL OFL 1.1), static instances from Adobe's releases; confirm static Subhead and SmText, and Source Sans 3's fractions, degree sign and U+202F. Latin, Greek and Cyrillic; another script warns `typst::missing_glyph`.

## To settle at build

- **Word.** Columns become a table and the split is lost; steps arrive as a numbered list; the blank's rules may become borders.
- **Clicks.** Each amount claims its `quantity`, the total `prep_minutes`, the computed temperature `oven`.
- **Two-sided printing.** Drivers name the top-over flip differently (mostly short-edge for a landscape page): print a test card and word the `format` help, manual-feed reinsertion included, from it.
- **Risk.** Fractions at 8.5 pt; a model's 0.4 or 0.6, which print as decimals.

## Example

Aunt Odile Marchetti's lemon olive-oil cake (source "Aunt Odile Marchetti"), under Cakes: serves 10, prep 20, cook 45, rest 30 minutes, 350 °F. Ten ingredients in two groups: fractions (1⅔ cups flour, ¾ cup sugar, ⅓ cup lemon juice), a range ("2–3 lemons, zested"), three eggs with no unit, "flaky salt, to taste" with no quantity; about 14 lines, inside the 4 x 6 front's 15. Six steps under 150 characters: four on the front, two on the back with the note (it keeps three days).

## Open questions for the gallery's owner

1. **Scaling.** A `scale` field multiplying amounts and yield ("Doubled") meets unscaled times and "½ egg". The number types leave it open: later, or never?
2. **A photo** for the page format only?
3. **A shared kit.** The plate prints English; `year_calendar` carries seven languages, and `menu` shares this `format` and `paper` pattern. One small Home and hobby kit, or each quill its own?

## Sources

- https://thecookscook.com/article/how-to-list-recipe-ingredients/
- https://extension.missouri.edu/media/wysiwyg/Extensiondata/ExtensionWay/Docs/recipe-style-guide-hhs.pdf
- https://www.avery.com/blog/how-to-make-recipe-cards-and-recipe-card-templates/
- https://www.avery.com/products/cards/5388
- https://www.avery.com/products/cards/5389
- https://www.avery.com/help/article/avery-postcards-4-x-6-inch
- https://www.digitec.ch/en/s1/product/exacompta-index-card-format-of-card-din-a6-design-of-ruling-ruled-105-x-148-mm-100x-205-gm-index-car-22152436
- https://www.techfinitive.com/explainers/flip-on-long-edge-vs-flip-on-short-edge/
- https://community.adobe.com/questions-438/optical-size-range-for-source-serif-4-738848
- https://github.com/adobe-fonts/source-serif/releases/tag/4.004R
