# zine: final review

Must fix 2, Should fix 1, Polish 4. No earlier review file exists for this quill, so nothing could be checked for coming back.
Test documents in `/home/user/scratch/final/zine/`: `ord.md` (a soup mini on A4), `awk.md` and `awkp.md` (Cyrillic title, long author, table, footnote, inline image, an overlong page; as a booklet sheet and as `pages`), `acc.md` (accented capitals), `foot.md` (one footnote), `eight.md` (too many pages).

## Must fix

1. **The first line of every text box has its tops cut off, and accents vanish.** `acc.md`: the title "Édith Żółć Ångström" prints "Edith", the page "Étienne hkl" prints "Etienne" with h, k and l trimmed, "Ångström fjord" prints "Angström", and the back cover's "État: Île" prints "Etat: Ile". The example does it too: at 300 ppi, page 2's "most days, all spring" has flat-topped d and l and no dot on the i, and so does the back cover's "Thanks to the 14 bus for". Every fixture with words shows it. Cause: `framed` clips, its `outset` opens only the foot (`bottom: descent`), and the first line's top edge is the cap height, below ascenders and accents. Give the outset a `top` as well. The text layer is whole, so no text check sees it; the references hold the fault, so `npm run references` says same, and they and the preview need remaking.
2. **A footnote on a page breaks the zine.** In `output: pages` (`awkp.md`) it adds a blank PDF page after page 2 holding only the note, off its foot, so eight pages become nine and every later page is one out: a copy shop's imposition fails. On the print sheet (`foot.md`) the note prints in the bottom left corner of the paper, inside the margin printers leave bare, under page 6, for a note on page 2. No warning in either case. Set notes at the foot of their own zine page, or refuse them with a warning on the page's body and say so in its help.

## Should fix

1. **A picture narrower than the page is not centred.** `awk.md` page 4, `maximal` pages 3 and 5: the bird stands at the left edge of the box. The comment on `picture` ("centred across") and the brief ("scaled whole and centred in it") both say otherwise. `place(dy:, shown)` gives the `align(center)` no width to centre in; wrap it in a block of `box-width`. The cover's picture takes the same path.

## Polish

1. The help for `by` and `heading` does not say that a page's own `#` heading prints small; a writer who types both gets two headings in one face (`awk.md`, page 2: "A", then "Big heading").
2. The description's script limit is missing from the form. The brief records that Greek looks broken and Cyrillic prints empty boxes; no field says it, where `lesson_plan`, `newsletter` and `year_calendar` do.
3. `all_rights_reserved` with a long author repeats the whole name in the notice, two or three lines on a mini (`maximal`); correct, but it crowds the back cover's words.
4. A table prints Typst's default grid; on this page it suits the photocopier look, though a quotation is only a small indent.

## Checked and sound

- **The fold.** I worked the mini's order through by hand: 5 4 3 2 upside down over 6 7 8 1, cut through the middle two panels; 1 and 2 back to back over the centre line, 8 and 1 sharing a spine, 2|3, 4|5 and 6|7 facing. Right. In `booklet-full`, all twenty sides pair to 41. `impose-check.py`: 14 cases, 0 failures. No sheet was printed or folded; the brief says so.
- Example, blank and eleven fixtures looked at, every page, both papers. Apart from the points above nothing overlaps, crosses a fold or leaves its panel; long addresses break before their marks; the overlong page stops at a whole line and warns at its body.
- `eight.md` warns at the seventh page's card and names the booklet as the way out.
- Licence words and the deed addresses are in the form Creative Commons uses, from my own knowledge; the pages were not fetched.
- Schema: filled right first time from the help; an empty Page card does leave its page.
- Word: the example and `ord.md` hold to one sheet, turned panels as pictures, as the brief says.
- Provenance and fonts right, every face used. `npm run check` passes with the two notes the brief lists; `npm run references` says same (see Must fix 1).

## For the page-design review

- The example shows one written page and five dotted boxes, so the preview reads as a half-finished sheet; `pictures` is the page that sells the quill.
- Cover line and title stand close (3.5 mm) against the wide open room under them.
