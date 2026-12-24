# award_certificate 0.1.0, final review

Counts: **Must fix 0, Should fix 1, Polish 3.** Scratch documents: `/home/user/scratch/final/award_certificate/` (`a` ordinary, `b`, `c`, `e` awkward).

## Must fix

None.

## Should fix

1. **The "too much text" warning can point at an empty field.** `b.md`, page 4: a row with no name and no citation, and no shared citation. The page is scaled down, and the warning lands on `main.citation`, which is blank, with "Shorten it." Nothing there can be shortened: the height comes from the award's long name, the three signers' rules and the blank rules. In the same set the award's name goes from two lines to one on that page, so the sheet no longer matches the rest. The plate names `citation` whenever the row has none of its own (line 164). Name `citation` only where one prints, otherwise `title`.

## Polish

1. **With `before_name` blank the winner sits tight under the award's name.** `c.md` page 1: "Employee of the Month" and "Ana Souza" at almost touching distance, with a third of the page empty below. The help invites the blank ("Leave blank for none"). The name's own space (9 pt) assumes a phrase above it; give it the phrase's space where there is none.
2. **One row with blank rules drags up the whole set.** Same page: the award's name stands at the top because page 2 of the set is a fill-in page. Registering a set is the design, but a nameless row is already warned about as a mistake and need not set the height of the others.
3. **A signer's name can break inside a double surname where a better break exists.** `maximal` pages 1 to 3: "Prof. Anneliese Oberhuber- / Castellanos, PhD".

## Checked and sound

- **Pages looked at:** example (3), blank, every fixture (12 pages), my 11 pages. No overlap and nothing clipped. A 74-character team name, a two-letter name, 40-character results, one to three signers with and without a date, both papers.
- **The sentence reads right** for a winner, a runner-up, a commended person and a team; "presented to" holds in every case.
- **Year** in the medallion follows `awarded`; both date styles are right. 5 December 2026 and 15 August 2026 are Saturdays, plausible for the occasions.
- **Own citation over the shared one**, blank for neither: as the help says.
- **A leading space in a name** shifts it by a few points off centre; barely seen here, but it goes with the kit fix noted in `certificate`.
- **Warnings** for a missing name and for Greek letters name the right row.
- **Schema:** names, order and help led me right the first time. `location` against `result` is now plain in both descriptions. Shared words with `certificate` (`recipients`, `result`, `citation`, `location`, `signatories`, `accent`, `paper`, `from`) mean the same thing.
- **Papers:** provenance complete; `cards-kit` is needed through the recognition kit though the award prints no code. `description` is true.
- **Word** through LibreOffice, page 1: the same page. The blank's Word file, broken in round 1, now has every caption under its own rule.
- **Gate:** `check` passes; `references` same.
- **Earlier findings:** the blank has its "For" rules, the award's name keeps its rank on two lines, the result is the second headline, three signers leave the date to the body, sets register. On the page nothing has come back.

## For the page-design review

- The space above "First place" is smaller than the space below it, so it belongs to the prize, which is right; on crowded pages (`maximal-a4`) all five spaces become equal and the page reads as one column of text.
- On the blank, "presented to" stands nearer the "AWARD" caption than the name's rule it introduces.
