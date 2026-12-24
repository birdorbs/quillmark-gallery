# Award

## The document's job

An award says that somebody did something well enough to be named for it in front of others. A school, a club or a company gives it at an evening, often several at once: first, second, highly commended. The winner frames it. So the page has to feel like the occasion, and a list of winners has to print as finished pages with nothing left to lay out.

## Convention

No standard governs it. A real one carries who gives it, the name of the award, the winner as the largest thing on the page, the reason (the citation), the date and one or two signatures. It is landscape, centred and bordered. It makes no claim an employer might check, so it has no number, no verification address and no hours, and that is the difference in kind from `certificate`.

There is no crest and no word in the medallion that claims an authority; the year is all it holds.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `title` | text, no default | What the award is called. It is different every time, so nothing stands in for it; blank prints a rule. First, since it is the document's subject. |
| `recipients` | rows of `name`, `result`, `citation` | One page each. `result` is `certificate`'s word for what sets one person apart and is labelled "Place", since `place` is where it was given. It is free text: "First place", "Reserve", "Best newcomer" are not a closed set. The rows are drawn collapsed and not as a grid, because a citation is a sentence. |
| `citation` | richtext, max 220 | Printed for every row without its own, so a team award is written once. Three lines at the page's measure. |
| `awarded` | date, no default | The day of the ceremony, seldom the day the form is filled in. Its year is computed for the medallion. |
| `place` | text | Beside the date. |
| `signatories` | rows of `name`, `title`, `image`, max 3 | As in `certificate`. |
| `before_name` | text, default "is awarded to" | The one fixed phrase. Not in a `wording` group as in `certificate`: a group of one is an extra click, and the phrases of the two documents are not interchangeable. |
| `accent` | enum, default `bronze` | The kit's five inks. |
| `paper` | enum `us_letter`, `a4` | Also decides how the date is written. |
| `from` | object: `name`, `logo` | The gallery's shared party, titled "Given by". |

Left out: a numeric rank (it would say again what `result` says), an amount of prize money (the citation can), and a different ink for each place (the second prize should not look like a lesser printing).

## What the plate computes

A page per row, the citation each prints, the year, the size and line breaks of the name, and the spacing. It warns at the row for a missing name and for letters the typefaces lack, and at the citation where a page is too full and is scaled down.

## The blank

A **paper form**: one page with rules for the giver, the award, the name, a signature and the date. The medallion is left open, for a year written by hand or a foil seal. A school that fills in all but the name gets a sheet to photocopy (`fixtures/stack.md`).

## Design

**One idea: a medal on a chain.** The border is a beaded chain that runs in under a medallion at its head, and everything hangs centred beneath it.

- Beside a certificate it differs in every first impression: centred and not hung from a left line, a medallion at the head and not a seal at the foot, bronze and not indigo, no rules under the name or the date, and an award's title at 38 pt.
- It reads as one sentence from the top: the giver, the prize, the place, "is awarded to", the winner, the reason.
- **The page composes itself.** Height left over opens each space by up to 15 pt, and what remains is halved above and below the lines, so with a three-line citation, one line or none the group sits in the middle of the page and is never strung out. Each page is balanced alone; the pages of one evening hang on different walls.
- The citation breaks into lines of about one length, since a centred paragraph with a word left over looks like a mistake.
- Scale: 38 award, 66 name, 19 place, 14 citation, 13 phrase, 26 year; 21, 10 and 8 are the kit's.

## What Word cannot hold

`docx::rasterized`: the border arrives as a picture. Through LibreOffice the file is otherwise the same page, text live. Word itself has not been tried.

## Fields no click reaches

`accent` and `paper` set the page and print nothing.

## Fixtures

`minimal` (no citation, no signatory); `maximal` and `maximal-a4` (every field at its cap, three signatories); `a4` (one signatory, one row with a citation and one without, `forest`); `stack` (no names, `graphite`); `signed` (signature scans and a square logo, `indigo`); `wordmark` (a wide logo, a team).

## Check notes

`npm run check -- award_certificate` prints the Word note and the click note above and nothing else.
