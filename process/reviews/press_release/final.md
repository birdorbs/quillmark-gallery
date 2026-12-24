# press_release 0.1.0, final review

Counts: **Must fix 1, Should fix 1, Polish 2.** The example, blank, five fixtures and two new releases were looked at.

## Must fix

1. **An ordinary press address breaks in the middle of a word.** `lgrant@eastdaytonlibrary.example` prints as "lgrant@eastdaytonlibrary.exam / ple", though "eastdaytonlibrary.example" fits a line by itself and the code means to break after the `@`. It is the line a reporter copies. Cause: in `held` (`plate.typ`), `measure(word)` uses the styles at the start of the `context`, 11 pt Newsreader, and not the 7.8 to 9 pt Hanken Grotesk set below it, so a domain of about 24 characters or more counts as too wide and may break anywhere. Tried in a copy: `measure(text(font: kit.sans, size: reach, word)).width` gives "lgrant@ / eastdaytonlibrary.example", and `maximal` keeps its breaks. Titles go through the same code ("Unternehmenskommun / ikation"); they are set at `kit.size.small`, so they need that size. The brief's Limits blames only addresses "too long for the narrow column". Shown by `/home/user/scratch/final/press_release/ordinary.md` and `awkward.md`.

## Should fix

1. **The rule over "About" stands as close as a paragraph.** The plate asks for `above: 2 * kit.pitch.body`, 29 pt; the page gives about 14 pt from the last baseline to the rule, in the example and every fixture with an About. Cause: `kit.body` puts the ending in a block of its own, which drops the first part's `above`. The plate already works round this for ###, by putting the space inside. The boilerplate therefore crowds the news it should stand apart from. Moving it changes the references.

## Polish

1. **The head stands 5 pt higher than in the other three quills.** Tops of the capitals: 39.5 pt here, 44.2 in letter and memo, 44.5 in resignation_letter; the logo starts at 39.8. Changing the head's grid from `left + bottom` to `left + top` in a copy put it at 44.5, so the bottom alignment is what lifts it. The brief gives no reason for it.
2. **`from.website` prints "https://" where it is typed.** The help asks for it without, so this is the writer's slip; the plate could drop it.

## The embargo

Read in `embargoed`, `a4`, `maximal` and three new documents. The band names hour, zone, weekday and day; the slim band heads page 2; the PDF's title opens with "EMBARGOED until". No time, midnight and no contact each warn on the right field. 1 January 2027 is a Friday, as printed, and a dateline one day earlier with an embargo at 00:30 stays silent, as the brief says.

## What holds

Facts: June 23, 2026 is a Tuesday and June 27 a Saturday; March 17, September 1 and October 13, 2026 are Tuesdays; October 4 is a Sunday. `maximal` adds up (22 + 30 + 12 = 64 homes; 14 + 8.2 + 6 + 3.2 = 31.4 million). A 69-letter headline word is set smaller and fits. The AP advice in the help (sentence case, states, cities that stand alone) agrees with what I know of the style; the stylebook was not at hand, so it is unchecked. `check` passes and references say `same`. Provenance and the catalogue line are true. The form's words led me right.

Earlier review: the long headline word, the band on later pages, the PDF's title, the missing-contact warning, the name beside the logo, the links and the balanced headline are all in place. Nothing has come back. In Word, a long picture address still breaks inside a word (`maximal`), as the brief records.

## For the page-design review

- "News release" starts at the narrow column's left edge while the rules and the band run to the right margin, so the top right corner looks unfinished.
- A one-line or three-paragraph release leaves two thirds of the page empty, as short news does.
