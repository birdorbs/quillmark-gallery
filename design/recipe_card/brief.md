# Recipe card

## The document's job

A recipe card tells a cook what to gather and what to do, propped on the counter while their hands are busy. A home cook fills it, often copying a family recipe; a model fills it from a recipe it was handed. The cook glances from arm's length for how much of what, what next, how hot and how long. A real one carries the name, ingredients with amounts and the method; nearly always yield, times and oven; often its source.

## Convention

Style guides agree: ingredients in order of use, as amount, unit, ingredient, then preparation after a comma ("1 cup walnuts, chopped"); US amounts as fractions, metric as decimals; numbered steps; groups for a recipe in parts ("For the syrup"); temperatures with their scale. The card is the recipe box's landscape index card: 3 x 5 or 4 x 6 in in North America, 5 x 7 in for a large one; in Europe A6, 105 x 148 mm (Karteikarte, fiche bristol).

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `title`, `source` | text, max 60 and 80 | Source as a name or title only ("The Supper Room Kitchen, p. 42"); the plate adds "From" and prints it under the title in small italic, where box cards credit it. The `title` help: about 40 characters keeps one line on 4 x 6. |
| `makes`, `makes_to` | `number?`, ≥ 0 | The yield and the top of a range: "SERVES 4–6". Blank or 0 prints no yield, not "Serves 0". |
| `makes_unit` | text, max 24, default `servings`, titled Yield unit (not Unit, beside Temperature unit) | "servings", "serves", "people", "person", "persons" or "portions", singular or plural, prints SERVES 10; anything else MAKES 12 muffins; blank prints MAKES 12. |
| `prep_minutes`, `cook_minutes`, `rest_minutes` | integer 0 to 10080 (a week), default 0 | So the plate can add them. 0 prints nothing. |
| `oven` | `number?`, 0 to 1000 | Conventional, not fan; the help sends a fan temperature to the note. Blank or 0 prints no oven, as with the yield, since a writer types 0 for "none" by analogy with the times. |
| `temperature_unit` | enum `fahrenheit`, `celsius`, default `fahrenheit` | The scale `oven` is typed in. |
| `also_show` | enum `other_scale`, `gas_mark`, `neither`, default `other_scale` | What prints beside it: a US cook can drop the °C, a British one ask for a gas mark. |
| `ingredients` | rows, max 30 | `item` (text, max 60, first so a row reads as its ingredient); `quantity` and `quantity_to` (`number?` ≥ 0; the second for "2–3 cloves"; both blank for "to taste"; 0 prints as a blank does, since an amount of 0 is never meant); `unit` (text, max 16, typed as it prints, "cups" for 2; open, since a list would refuse "sprig"); `note` (text, max 40, after a comma); `group` (text, max 32: the heading, typed on at least its first row; it prints wherever it changes, and a blank continues the group above). |
| `steps` | array of richtext, max 16, each max 300, titled Method | A paragraph a step: the plate numbers them, a click opens one. The help says to type no step numbers, since "1. Heat…" would parse as a list inside the step. |
| `category` | text, max 24 | "Cakes", small in the top corner like a divider tab. Last of the content, since most cards leave it. |
| body | richtext | A note or story after the method. |
| `format` | enum `card_3x5`, `card_4x6`, `card_a6`, `card_5x7`, `page`, default `card_4x6` | Cards by size, then a full page. The help gives each front's rough capacity (from the table below), so a model can pick a size. |
| `paper` | enum `us_letter`, `a4`, default `us_letter` | Declared last; used by `page`, ignored by a card. Top level rather than a variant, so a stored `paper` means the same in every quill. |

**Why `quantity` is a number.** A type cannot change after release (AUTHORING Schema 12). A number is an amount's meaning (Schema 6): every card prints and aligns its fractions one way, whatever the source wrote ("1 1/2", "1½", "1.5"), and scaling or conversion stays open as a later field. Text would close both for good. Its costs are met: a range has `quantity_to`, a model turns "1½" into 1.5 readily, the description lists the decimals (0.125, 0.25, 0.33, 0.5, 0.67, 0.75), and the plate reads common slips.

Left out: scaling, nutrition and a photo.

## What the plate computes

- **Quantities.** With a metric unit (g, kg, mg, ml, cl, dl, l, or spelled out in either spelling, singular or plural, any case), a decimal with trailing zeros dropped: "1.5 kg". Otherwise a fractional part within 0.02 of a half, third, quarter or eighth prints as its precomposed fraction (1.5 "1½", 2.67 "2⅔"); with cups, spoons or no unit a one-decimal .3 or .7 also reads as a third, since no cook means 0.3 cup; anything else, at most two decimals. A range takes an en dash: "2–3". A whole part of 10 000 or more is grouped in threes by a narrow no-break space ("10 000 dumplings"); below that it is not ("2500 g").
- **Total time**, "1 hr 35 min", when two or more parts are given. From two days up, a time counts in days: "3 days", "3 days 5 hr 30 min".
- **Beside the oven**: the other scale or a gas mark, from the one conventional table British and American books share: 110 °C 225 °F ¼, 120 and 130 °C 250 °F ½, 140/275/1, 150/300/2, 170/325/3, 180/350/4, 190/375/5, 200/400/6, 220/425/7, 230/450/8, 240/475/9. A temperature inside the table takes the row nearest it in its own scale, and of two rows as near, the one nearer its exact conversion: 170 °C prints 325 °F or Gas 3 (an exact conversion gave Gas 4 and 350 °F, which contradicts the books), 160 °C prints 325 °F and Gas 3, 325 °F prints 170 °C. Outside the table, the exact conversion rounded (Celsius to 10, Fahrenheit to 25), and a gas mark only within 12 °F of the table's ends.
- **Group headings, step numbers**, and the card's split (below).

`qm.warn` fires when a card runs past its back, a page past two pages, a range's top is not above its bottom (the top is ignored), or a top is typed with no bottom (it prints alone).

## Design

**The idea: the counter glance.** Everything serves a reader two steps away, so every figure on the card, the method's times and temperatures included, is lining: old-style figures would shrink exactly what the cook looks for. After the title, amounts are strongest: semibold tabular figures right-aligned in their own column, unit and item beside them in regular. Accent numerals hang in an indent, so a cook who looked away finds their step. Under the title and source, a facts strip sets tracked-caps labels (SERVES, PREP, COOK, REST, TOTAL, OVEN) over values at working size, the oven in semibold; a full strip wraps between whole facts, never inside one. One accent, terracotta #A8432A (6.0:1 on white), for numerals and group headings only. A narrow no-break space joins a figure to its degree sign.

**Type.** Source Serif 4 for the title and steps; Source Sans 3 for what is scanned: ingredients, facts and labels. Below about 30 pt a display cut's hairlines break up in print, so the card titles (14 to 20 pt) and the running title over a back or page 2 are SmText Semibold, the sturdy small-text cut the steps use; Subhead Semibold sets only the page's 28 pt title. The title keeps no block spacing of its own, so with or without a category the source sits half a title size under it, clear of the title's descenders.

| Job | 3 x 5 | 4 x 6, A6 | 5 x 7 | Page |
| --- | --- | --- | --- | --- |
| Title | 14 pt | 18 pt | 20 pt | 28 pt |
| Step numerals | 12 pt | 14 pt | 14 pt | 20 pt |
| Ingredients, steps, fact values; group headings in semibold | 8.5 pt | 10 pt | 11 pt | 13 pt |
| Labels and category, in tracked semibold caps | 7.5 pt | 7.5 pt | 7.5 pt | 9 pt |
| Source and "Continued on the back", in SmText italic | 8 pt | 8 pt | 8 pt | 11 pt |

The numeral indent is "16" at the numeral size plus 4 pt. The `format` help says the 3 x 5 card is for the box more than the counter.

**Grid.** Cards: landscape, quarter-inch margins; title and category, source, facts strip, then ingredients in the left third and steps in the right two, a 12 pt gutter. A6 takes the 4 x 6 grid: landscape, it is 4 mm narrower and 3 mm taller. A page is portrait, three-quarter-inch margins, ingredients in the left 38%. Hairlines separate groups. The air is one of three settings (`airs`), from open to close, that move the leading, the rows, the steps, the parts and the head together: a step's gap is 1.15, 0.95 or 0.75 body sizes. A recipe takes the most open setting at which its front holds it whole, so a short card breathes and a full one closes up rather than send one step to the back; the two open settings also keep a line and a half free, since LibreOffice runs a card filled to its foot onto a second page. A recipe that continues anyway takes the middle setting, or the closest where its back would overflow. The close setting is the floor: a cook loses the step below it. Steps are a Typst `enum` with a styled `numbering`, so the PDF tags a list and Word gets one; the back continues with `start`. The note follows the method in the muted ink #6B625B (6.0:1), under a hairline; its paragraphs, lists, tables and quotations stand a step's gap apart. It must not read as more method: its numbered lists count in plain figures of its own ink and size, and its headings are its own size in semibold. A table is ruled as the card is, a hairline under each row and none between columns, its head in semibold and its figures tabular, no wider than its words need; it is set in the serif, whose italic the quill carries. Footnotes print after the note's last line, inside what the split measures, since Typst's own would land at the card's foot or on a back of their own.

**Front and back.** So the back's left third is not left empty, the plate splits a card itself: in `context` it measures the head, then fits whole ingredient rows into the left column and whole steps, then the note, into the right. A column that does not fit whole gives up the room of an italic "Continued on the back" at its foot, and each column that continues prints its own marker, since a cook gathering from the ingredients would otherwise miss a group on the back; when both continue, the two markers share a row under the columns and sit level. The last step never goes to the back alone where the front keeps two others: the step before it goes too, so the card is turned for more than one line of work. A group heading never stays on the front with fewer than two of its rows, and a part never leaves one row alone to start the back. A note with no method, as on a card whose method is to be handwritten, sits under the ruled Method column, which gives up rules for it; a note too tall for that goes to the back, and the column says it continues. A step too long for the whole front column (only past the 300-character cap) goes to the back with every later step, and the front's column says "Method on the back". The rest runs on the back under a small repeat of the title and CONTINUED: "Ingredients, continued" across the full width in two columns balanced by height, preferring a split between groups (a split inside one costs three body sizes of balance, unless the best split between groups leaves one column under a third of the other's height; a split inside a group leaves at least two of its rows on each side), with a group's heading repeated at the top of a column it continues into, followed by CONTINUED so it reads as the same part and not a second one (CONTINUED holds to the heading's last word, so a long heading wraps before it); then the remaining steps; then the note, hairlines between, each across the card's full width as the one under the running title is. The back's steps and note keep a measure of 34 body sizes, about 70 characters, where the full card width would run 90 to 100, so a cook who looks away finds their step. Fewer than four continued rows take one column. The back is upright in the PDF, as a card turned top over bottom needs. A page is laid out the same way, front and continuation: page 1's columns fit whole rows and steps and say "Continued on page 2"; page 2 sets "Ingredients, continued" and "Method, continued" over its two columns, so they start level under the running title, with a continued group's heading repeated as on a card's back. Page 1 leaves two body lines unfilled, and a card's front that continues leaves one, so Word, whose lines break a little earlier, still ends the front where the PDF does. A card that fits whole leaves none, since nothing follows it to push onto a new page.

**Capacity**, measured on renders with one line each of title, source and facts, one-line ingredients and steps of about 140 characters:

| Format | Ingredient lines, front | Steps, front + back (ingredients all on the front) |
| --- | --- | --- |
| 3 x 5 | 11 | 3 + 7 |
| 4 x 6 | 15 | 4 + 9 |
| A6 | 16 | 5 + 9 |
| 5 x 7 | 20 | 6 + 10 |
| Letter | 30, the `max`, in one column | 8 on page 1, 16 in two (the `max`) |

The caps follow the page; a fuller card warns. The table is at the close setting. The example fits its front whole.

## The blank

A **paper form**, ruled part by part. An empty title prints a small RECIPE label over a rule a full ruling below it, room for the card's largest hand, with "From the kitchen of" and a short rule under it; empty ingredients, a ruled "Ingredients" column; empty steps, "Method" over unnumbered rules, since a written step takes two or three lines. While ingredients or steps are empty, the facts print as one row: Serves, Prep, Cook and Oven each get a labelled rule when empty, and a typed fact prints its value beside its label in their place (Rest also, when typed), since the hand that writes the method fills the other facts too. The total waits until Prep and Cook are both typed, since a hand fills the rest. On a card, a typed column beside a ruled one is labelled too (INGREDIENTS, METHOD), so its first row sits on the ruled column's first rule. The rules fill the column to its foot, ¼ in apart on cards and 20 pt on a page: 6, 9, 10 and 12 a column on 3 x 5, 4 x 6, A6 and 5 x 7, 29 on Letter and 32 on A4. Every ruled part is a click region for its field (title, source, makes, prep, cook, oven, ingredients, steps), so the empty form is also a way into the editor's form. A typed column prints only what was typed, so a card with ingredients and no method (`partial.md`) prints its ingredients beside a ruled method.

## Paper sizes

The PDF page is the card, printed on loose index or postcard stock through the manual feed, page 2 on the back, or at a print shop. No imposition in 0.1: Avery 5388 (three 3 x 5 to a Letter sheet) or 5389 and 8386 (two 4 x 6) need cards placed and backs mirrored, which a printer's n-up does not do.

## Fonts and scripts

Source Serif 4 4.005 (Subhead Semibold for the page's title; SmText Regular, Italic, Semibold and Semibold Italic for the card titles, running titles, method, source and note) and Source Sans 3 3.052 (Regular and Semibold for ingredients, facts and labels; nothing sets the sans in italic, so its italic is not shipped), SIL OFL 1.1 with the Reserved Font Name "Source", static TTFs from Adobe's release tags. Source Sans 3 carries every vulgar fraction (U+2150 to U+215E), the degree sign and U+202F. Latin, Greek and Cyrillic render (checked with a Greek title and category and a Cyrillic source). A label's capitals drop the Greek tonos, as Greek all-caps do: a category "Πίτες" prints ΠΙΤΕΣ. Japanese is not covered: a Japanese title prints empty boxes and warns `typst::missing_glyph`, as any other uncovered script does; English only in 0.1.

## What Word cannot hold

The plate's split survives: Word gets the front and the back as two card-sized pages, the columns as a two-cell table, a one-row facts strip as a table row. Steps arrive as a numbered list whose numbers are fixed text (`docx::list_marker_replaced`: Word cannot count a numbering the plate draws as accent numerals), so renumbering in Word means retyping them. LibreOffice shows the front fitting; Word itself has not been tried, and its line breaks may push a step onto the next page. A strip too wide for one row wraps in the PDF and arrives in Word as stacked facts. The blank's ruled columns are drawn as a grid's row borders, so Word keeps them as a bordered table on one page. The page format arrives as two pages, each a two-cell table, with page 1's slack absorbing LibreOffice's earlier line breaks (`maximal` and `page-continued` hold two pages there). A card's front that continues keeps one body line of slack for the same reason, which costs 3 x 5 one ingredient line of its front (11, not 12) and leaves the other sizes' capacity as measured: without it, `split-ingredients` ran its front's row of markers onto a page of its own in LibreOffice, so a two-sided print put the back on the wrong card. Every fixture, the example and the blank keep their PDF page count in LibreOffice but `note-parts`, where Word's own footnote rule and numbers push the note's last lines onto a second page. A footnote in the note prints under it as in the PDF, and Word also draws a footnote rule at the page's foot with its number and no text.

## Clicks

Each amount claims its `quantity`, and the top of a range its `quantity_to`; the yield claims `makes`, `makes_to` and, by its label, `makes_unit`; each time and the total claim their field (the total `prep_minutes`); the oven claims `oven`, its scale `temperature_unit` and what prints beside it `also_show`. The card's empty ground claims `format`, and a page's margin `paper`. On a card `paper` does nothing, so no click reaches it there; `check --regions` notes it for the example, a 4 x 6 card. The blank's rules claim their fields (The blank, above). The PDF's author is left empty: `source` is often a book and page, not a person.

## Gate notes

`npm run check` prints `docx::list_marker_replaced` (above) and `split-long-step`'s `validation::over_length`: that fixture holds a 665-character step on purpose, on a 3 x 5 card, to guard the branch where a step is too tall for the front column and the method goes to the back.

## Still open

- **Two-sided printing.** No test card was printed. The `format` help says to flip on the short edge, the setting most drivers give a landscape page for a top-over turn; manual-feed reinsertion is not described.
- **Risk.** Fractions at 8.5 pt on 3 x 5 read at 200 ppi but are small at arm's length; a model's 0.4 or 0.6 print as decimals, as designed.

## Example

Aunt Odile Marchetti's lemon olive-oil cake (source "Aunt Odile Marchetti"), under Cakes: serves 10, prep 20, cook 45, rest 30 minutes, 350 °F. Ten ingredients in two groups: fractions (1⅔ cups flour, ¾ cup sugar, ⅓ cup lemon juice), a range ("2–3 lemons, zested"), three eggs with no unit, "flaky salt, to taste" with no quantity; 13 lines, inside the 4 x 6 front's 15. Five steps of two lines each and a one-line note, so the card is finished on one side; `split-overflow` and `split-ingredients` show a back.

## Fixtures

`minimal` (a title, four ingredients, two steps); `maximal` (the page format at every cap: 30 ingredients in four groups, 16 steps, a two-page Letter recipe); `a4` (a page on A4, Celsius with a gas mark); `card-3x5`, `card-a6`, `card-5x7` (each card size; 5 x 7 with `also_show: neither`, MAKES 12 muffins and no category, guarding the head most cards print); `split-fits` (a 4 x 6 card filled to its last line, one-sided), `split-overflow` (the same card with a longer note, which moves alone to the back), `split-long-step` (3 x 5, one 665-character step, too tall for the front: the front says "Method on the back"), `split-ingredients` (23 ingredients, which continue on the back in two columns, a marker under each column of the front); `page-continued` (a Letter page whose third group breaks across the pages, repeated on page 2 with CONTINUED, with times in days and 140 °C as Gas 1); `partial` (ingredients typed, method and facts ruled); `note-parts` (a note of a numbered list, a heading, a table and two footnotes, one marked twice, on a 5 x 7 card).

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
- https://github.com/adobe-fonts/source-serif/releases/tag/4.005R
