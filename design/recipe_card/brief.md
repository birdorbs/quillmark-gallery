# Recipe card

## The document's job

A recipe card tells a cook what to gather and what to do, propped on the counter while their hands are busy. A home cook fills it, often copying a family recipe; a model fills it from a recipe it was handed. The cook glances from arm's length for how much of what, what next, how hot and how long. A real one carries the name, ingredients with amounts and the method; nearly always yield, times and oven; often its source.

## Convention

Style guides agree: ingredients in order of use, as amount, unit, ingredient, then preparation after a comma ("1 cup walnuts, chopped"); US amounts as fractions, metric as decimals; numbered steps; groups for a recipe in parts ("For the syrup"); temperatures with their scale. The card is the recipe box's landscape index card: 3 x 5 or 4 x 6 in in North America, 5 x 7 in for a large one; in Europe A6, 105 x 148 mm (Karteikarte, fiche bristol).

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `title`, `source` | text, max 60 and 80 | Source as a name or title only ("The Fernhill Kitchen, p. 42"); the plate adds "From" and prints it under the title in small italic, where box cards credit it. The `title` help: about 40 characters keeps one line on 4 x 6. |
| `makes`, `makes_to` | `number?`, ≥ 0 | The yield and the top of a range: "SERVES 4–6". Blank prints no yield, not "Serves 0". |
| `makes_unit` | text, max 24, default `servings`, titled Unit | "servings", "people" or "portions" prints SERVES 10; anything else MAKES 12 muffins; blank prints MAKES 12. |
| `prep_minutes`, `cook_minutes`, `rest_minutes` | integer 0 to 10080 (a week), default 0 | So the plate can add them. 0 prints nothing. |
| `oven` | `number?`, 0 to 1000 | Conventional, not fan; the help sends a fan temperature to the note. |
| `temperature_unit` | enum `fahrenheit`, `celsius`, default `fahrenheit` | The scale `oven` is typed in. |
| `also_show` | enum `other_scale`, `gas_mark`, `neither`, default `other_scale` | What prints beside it: a US cook can drop the °C, a British one ask for a gas mark. |
| `ingredients` | rows, max 30 | `item` (text, max 60, first so a row reads as its ingredient); `quantity` and `quantity_to` (`number?` ≥ 0; the second for "2–3 cloves"; both blank for "to taste"); `unit` (text, max 16, typed as it prints, "cups" for 2; open, since a list would refuse "sprig"); `note` (text, max 40, after a comma); `group` (text, max 32: the heading, typed on at least its first row; it prints wherever it changes, and a blank continues the group above). |
| `steps` | array of richtext, max 16, each max 300, titled Method | A paragraph a step: the plate numbers them, a click opens one. |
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

`qm.warn` fires when a card runs past its back, a page past two pages, a range's top is not above its bottom (the top is ignored), or a top is typed with no bottom (it prints alone).

## Design

**The idea: the counter glance.** Everything serves a reader two steps away, so every figure on the card, the method's times and temperatures included, is lining: old-style figures would shrink exactly what the cook looks for. After the title, amounts are strongest: semibold tabular figures right-aligned in their own column, unit and item beside them in regular. Accent numerals hang in an indent, so a cook who looked away finds their step. Under the title and source, a facts strip sets tracked-caps labels (SERVES, PREP, COOK, REST, TOTAL, OVEN) over values at working size, the oven in semibold; a full strip wraps between whole facts, never inside one. One accent, terracotta #A8432A (6.0:1 on white), for numerals and group headings only. A narrow no-break space joins a figure to its degree sign.

**Type.** Source Serif 4 for the title (Subhead) and steps (SmText, sturdier when small); Source Sans 3 for what is scanned: ingredients, facts and labels.

| Job | 3 x 5 | 4 x 6, A6 | 5 x 7 | Page |
| --- | --- | --- | --- | --- |
| Title | 13 pt | 16 pt | 16 pt | 28 pt |
| Step numerals | 12 pt | 14 pt | 14 pt | 20 pt |
| Ingredients, steps, fact values; group headings in semibold | 8.5 pt | 10 pt | 11 pt | 13 pt |
| Labels and category, in tracked semibold caps | 7.5 pt | 7.5 pt | 7.5 pt | 9 pt |
| Source and "Continued on the back", in SmText italic | 8 pt | 8 pt | 8 pt | 11 pt |

The numeral indent is "16" at the numeral size plus 4 pt. The `format` help says the 3 x 5 card is for the box more than the counter.

**Grid.** Cards: landscape, quarter-inch margins; title and category, source, facts strip, then ingredients in the left third and steps in the right two, a 12 pt gutter. A6 takes the 4 x 6 grid: landscape, it is 4 mm narrower and 3 mm taller. A page is portrait, three-quarter-inch margins, ingredients in the left 38%. Hairlines separate groups; space between steps exceeds leading within one. Steps are a Typst `enum` with a styled `numbering`, so the PDF tags a list and Word gets one; the back continues with `start`. The note follows the method in the muted ink #6B625B (6.0:1), under a hairline.

**Front and back.** So the back's left third is not left empty, the plate splits a card itself: in `context` it measures the head, then fits whole ingredient rows into the left column and whole steps, then the note, into the right. A column that does not fit whole gives up the room of an italic "Continued on the back" at its foot; one marker prints, under the steps where they continue, else under the ingredients. A group heading never stays on the front with fewer than two of its rows. A step too long for the whole front column (only past the 300-character cap) goes to the back with every later step, and the front's column says "Method on the back". The rest runs full width on the back under a small repeat of the title and CONTINUED: "Ingredients, continued" in two columns balanced by height, preferring a split between groups, with a group's heading repeated at the top of a column it continues into; then the remaining steps; then the note, hairlines between. Fewer than four continued rows take one column. The back is upright in the PDF, as a card turned top over bottom needs. A page's columns are one grid row, which breaks onto page 2 under a running title; hairlines and group headings are sticky, so neither strands at a page foot.

**Capacity**, measured on renders with one line each of title, source and facts, one-line ingredients and steps of about 140 characters:

| Format | Ingredient lines, front | Steps, front + back (ingredients all on the front) |
| --- | --- | --- |
| 3 x 5 | 12 | 3 + 7 |
| 4 x 6 | 15 | 4 + 9 |
| A6 | 16 | 5 + 9 |
| 5 x 7 | 20 | 6 + 10 |
| Letter | 30, the `max`, in one column | 9 on page 1, 16 in two (the `max`) |

The caps follow the page; a fuller card warns. The example fits five steps on its front and puts the sixth, with the note, on the back.

## The blank

A **paper form**, ruled part by part. An empty title prints a rule with "From the kitchen of" and a short rule under it; empty ingredients, a ruled "Ingredients" column; empty steps, "Method" over unnumbered rules, since a written step takes two or three lines. While ingredients or steps are empty, empty facts print one row of four equal labelled rules, Serves, Prep, Cook and Oven. The rules fill the column to its foot, ¼ in apart on cards and 20 pt on a page: 6, 10, 10 and 14 a column on 3 x 5, 4 x 6, A6 and 5 x 7, about 29 on Letter and 32 on A4. A typed column prints only what was typed, so a card with ingredients and no method (`partial.md`) prints its ingredients beside a ruled method.

## Paper sizes

The PDF page is the card, printed on loose index or postcard stock through the manual feed, page 2 on the back, or at a print shop. No imposition in 0.1: Avery 5388 (three 3 x 5 to a Letter sheet) or 5389 and 8386 (two 4 x 6) need cards placed and backs mirrored, which a printer's n-up does not do.

## Fonts and scripts

Source Serif 4 4.005 (Subhead Semibold for the title; SmText Regular, Italic, Semibold and Semibold Italic for the method, source and note) and Source Sans 3 3.052 (Regular, Italic, Semibold for ingredients, facts and labels), SIL OFL 1.1 with the Reserved Font Name "Source", static TTFs from Adobe's release tags. Source Sans 3 carries every vulgar fraction (U+2150 to U+215E), the degree sign and U+202F. Latin, Greek and Cyrillic render (checked with a Greek title and a Cyrillic source); another script warns `typst::missing_glyph`.

## What Word cannot hold

The plate's split survives: Word gets the front and the back as two card-sized pages, the columns as a two-cell table, a one-row facts strip as a table row. Steps arrive as a numbered list whose numbers are fixed text (`docx::list_marker_replaced`: Word cannot count a numbering the plate draws as accent numerals), so renumbering in Word means retyping them. LibreOffice shows the front fitting; Word itself has not been tried, and its line breaks may push a step onto the next page. A strip too wide for one row wraps in the PDF and arrives in Word as stacked facts. The blank's ruled columns are drawn as a grid's row borders, so Word keeps them as a bordered table on one page. Word ignores sticky blocks, so on the `maximal` page a group heading can end page 1 with its rows on page 2; the split card `split-ingredients` runs its front's last lines onto a second Word page in LibreOffice, whose line breaks fall earlier.

## Clicks

Each amount claims its `quantity`, and the top of a range its `quantity_to`; the yield claims `makes`, `makes_to` and, by its label, `makes_unit`; each time and the total claim their field (the total `prep_minutes`); the oven claims `oven`, its scale `temperature_unit` and what prints beside it `also_show`. The card's empty ground claims `format`, and a page's margin `paper`. On a card `paper` does nothing, so no click reaches it there; `check --regions` notes it for the example, a 4 x 6 card.

## Gate notes

`npm run check` prints `docx::list_marker_replaced` (above) and `split-long-step`'s `validation::over_length`: that fixture holds a 665-character step on purpose, to show a step over the cap kept whole on the front.

## Still open

- **Two-sided printing.** No test card was printed. The `format` help says to flip on the short edge, the setting most drivers give a landscape page for a top-over turn; manual-feed reinsertion is not described.
- **Risk.** Fractions at 8.5 pt on 3 x 5 read at 200 ppi but are small at arm's length; a model's 0.4 or 0.6 print as decimals, as designed.

## Example

Aunt Odile Marchetti's lemon olive-oil cake (source "Aunt Odile Marchetti"), under Cakes: serves 10, prep 20, cook 45, rest 30 minutes, 350 °F. Ten ingredients in two groups: fractions (1⅔ cups flour, ¾ cup sugar, ⅓ cup lemon juice), a range ("2–3 lemons, zested"), three eggs with no unit, "flaky salt, to taste" with no quantity; 13 lines, inside the 4 x 6 front's 15. Six steps under 150 characters: five on the front, the sixth on the back with the note (it keeps three days).

## Fixtures

`minimal` (a title, four ingredients, two steps); `maximal` (the page format at every cap: 30 ingredients in four groups, 16 steps, a two-page Letter recipe); `a4` (a page on A4, Celsius with a gas mark); `card-3x5`, `card-a6`, `card-5x7` (each card size; 5 x 7 with `also_show: neither` and MAKES 12 muffins); `split-fits` (a 4 x 6 card filled to its last line, one-sided), `split-overflow` (the same card with a longer note, which moves alone to the back), `split-long-step` (one 665-character step, kept whole on the front, the rest on the back), `split-ingredients` (23 ingredients, which continue on the back in two columns); `partial` (ingredients typed, method and facts ruled).

## Settled with the gallery's owner

1. **Scaling:** not in 0.1. Keeping `quantity` a number leaves it open.
2. **A photo:** no; an image field carries no example, so it would demo as an empty space.
3. **A shared kit:** no. `format` plus `paper` is a pattern to follow, not code to share. English only in 0.1; a `language` field later is a PATCH.
4. **Source Serif 4** is also the report kit's text face. It stays here for its small optical sizes and its fractions.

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
