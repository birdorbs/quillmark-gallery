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
| `recipients` | rows of `name`, `result`, `citation` | One page each. `result` is `certificate`'s word for what sets one person apart, here "First place", "Reserve" or "Best newcomer", which are not a closed set. It has no title of its own, so key and label agree. The rows are drawn collapsed and not as a grid, because a citation is a sentence. |
| `citation` | richtext, max 220 | Printed for every row without its own, so a team award is written once. Three lines at the page's measure. |
| `awarded` | date, no default | The day of the ceremony, seldom the day the form is filled in. Its year is computed for the medallion. |
| `location` | text | The town or venue, beside the date. The gallery's word for it, in `certificate` too, and never "place", which in an award is what somebody took. |
| `signatories` | rows of `name`, `title`, `image`, max 3 | As in `certificate`. |
| `before_name` | text, default "presented to" | The one fixed phrase. "Is awarded to" after "The Founders' Prize, Highly commended" would say that a commended person won the prize; "presented to" is true of the page whatever the result. Not in a `wording` group as in `certificate`: a group of one is an extra click. |
| `accent` | enum, default `bronze` | The kit's five inks. |
| `paper` | enum `us_letter`, `a4` | Also decides how the date is written. |
| `from` | object: `name`, `logo` | The gallery's shared party, titled "Given by". |

Left out: a numeric rank (it would say again what `result` says), an amount of prize money (the citation can), and a different ink for each place (the second prize should not look like a lesser printing).

## What the plate computes

A page per row, the citation each prints, the year, the size and line breaks of the name, the spacing, and one height for the award's name through a set. It warns at the row for a missing name and for letters the typefaces lack, and where a page is too full and is scaled down: at the citation it prints, or at the award's name where it prints none.

## The blank

A **paper form**: one page with rules for the giver, the award, the name, the reason (two rules over "For"), a signature and the date. A page with no name and no citation has the rules for the reason too; a page with a name and none has nothing, since the writer left it out. The medallion is left open, for a year written by hand or a foil seal. A school that fills in all but the name gets a sheet to photocopy (`fixtures/stack.md`).

## Design

**One idea: a medal on a chain.** The border is a beaded chain that runs in under a medallion at its head, and everything hangs centred beneath it.

- Beside a certificate it differs in every first impression: centred and not hung from a left line, a medallion at the head and not a seal at the foot, bronze and not indigo, no rules under the name or the date, and an award's title at 38 pt, on two lines of about 30 where it is long.
- It reads from the top: the giver, the prize, what this winner took, "presented to", the winner, the reason.
- **The result is what a page confers.** It stands at 26 pt between two short runs of the border's chain, as the medallion stands in the chain at the head, so the pages of one evening tell apart and nobody commended reads as the winner. It is a full step smaller than the award's name, since two lines of nearly one size over the winner read as one crowded block; the chain gives it its rank.
- **The page composes itself.** Height left over opens each space by up to 21 pt, and what remains is halved above and below the lines, so the group sits in the middle of the page and is never strung out. In a set the name of the award stands at one height, the highest that any winner's page needs, and only what is below it breathes.
- The citation breaks into lines of about one length, since a centred paragraph with a word left over looks like a mistake.
- With three signatories and no date, the rule for the date stands under the citation, since a fourth column would be too narrow to sign in. A signer's position stands directly under the name.
- Scale: 72 name, 38 award, 26 result, 23 year, 21 giver, 14 citation, 13 phrase, 10 venue, date and signers, 8 positions. A name on two lines is held to about 37, so that it does not crowd the citation.

## What Word cannot hold

`docx::rasterized`: the border and the runs of chain arrive as pictures. Through LibreOffice the example, `signed` and the blank are otherwise the same page, text live; a name on two lines may break at another word. A rule there needs a no-break space over it, and two like rules that touch would become one, so the first of the two for the reason is a row of a table. Word itself has not been tried.

## Fields no click reaches

`accent` and `paper` set the page and print nothing.

## Fixtures

`minimal` (no citation, no signatory); `maximal` and `maximal-a4` (every field at its cap, three signatories); `a4` (one signatory, one row with a citation and one without, `forest`); `stack` (no names, `graphite`); `signed` (signature scans and a square logo, `indigo`); `wordmark` (a wide logo, a team).

## Showcase

`showcase.md` is one evening's four winners, signed: the example's rules are empty, and an award is seen signed. Its signatures are the certificate's, drawn for the gallery from Herr Von Muellerhoff and Mr De Haviland (both OFL).

## Check notes

`npm run check -- award_certificate` prints the Word note and the click note above and nothing else.
