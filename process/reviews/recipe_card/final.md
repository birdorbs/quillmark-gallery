# recipe_card: final review

Must fix 1, Should fix 2, Polish 5. No earlier review file exists for this quill, so nothing could be checked for coming back.
Test documents in `/home/user/scratch/final/recipe_card/`: `ord.md` (dal, A6, metric), `awk.md` (long German title, Greek source, odd amounts, a note with a list and a table), `w1.md` (long facts and a long group on 3 x 5), `n1` to `n5.md` (one small card, five kinds of note).

## Must fix

1. **A list or a table in the note prints on top of the line above it.** `n4.md`: "Keeps:" with `1. a week` under it, the 14 pt numeral is struck across the word "Keeps". `awk.md`: a bullet touches the text above and the table covers the last bullet's descenders. The plate sets `#set block(spacing: 0pt)` for the whole document, and `note` puts back only `par(spacing:)`, so any list, table, quotation or heading in the body gets no space above. Give `note` its own `block` spacing (`step-gap`). The body's help invites "how long it keeps", which a writer will type as a list.

## Should fix

1. **A numbered list in the note prints as method steps**: the same terracotta 14 pt numerals, starting again at 1 under the method (`n4.md`). A cook reads two method lists. Set the note's `enum` in plain body numbering.
2. **A title with descenders all but touches its source.** `split-long-step` ("Overnight" over "From Fernhill"), `maximal` ("polenta", "gremolata" over the source) and any two-line title: the g, y and p reach the top of the italic line. At 3 x 5 it is less than 1 pt. `source-gap` is 0.3 of the title's size from the baseline and the face's descender is about 0.25. The example's title, "Lemon olive-oil cake", has no descender, so the preview hides it.

## Polish

1. `sym.zws` joins the wrapped facts strip and `sym.wj` holds CONTINUED to its heading. AUTHORING Plate 7 refuses both and names the replacements (an empty `box()`, `hide(sym.wj)`). Neither reached the text I copied out of any PDF, so it is a rule broken, not a fault seen.
2. A table in the note is Typst's full black grid on a card of hairlines (`awk.md`).
3. An ingredient of 1/16 tsp (0.0625) prints 0.06, and 0.01 prints 0.01; nobody measures those. The help could say the smallest fraction is ⅛.
4. The method's space between steps (about 20 px at 110 ppi) is barely more than its line pitch (17 px), so on a full front the numerals do most of the separating.
5. `brief.md`, "Still open" and "What Word cannot hold": both still true, but no card has been printed two-sided or opened in Word itself; worth doing before the format help's flip advice is trusted.

## Checked and sound

- Example, blank and twelve fixtures looked at, every page. No fixture shows a clipped or stranded line; groups split with two rows on each side and the heading repeats with CONTINUED; the two markers sit level.
- Totals recomputed for every fixture and mine: 1 hr 35 min, 1 hr 37 min, 16 hr 25 min, 16 hr 45 min, 3 days 5 hr 30 min, 4 days 2 hr 45 min. All right.
- Oven: 350 °F 180 °C, 425 °F 220 °C, 375 °F 190 °C, 300 °F 150 °C, 160 °C 325 °F, 200 °C Gas 6, 140 °C Gas 1, 163 °C Gas 3, 250 °C Gas 9, all as the common British and American tables give them (from my own knowledge; no source page was fetched).
- Amounts: 1.67, 0.67, 0.33, 0.3 and 2.375 print as fractions; 1.2 litres and 1.5 L as decimals; 12500 g as 12 500; a range upside down and a top with no bottom both warn at `quantity_to` with advice that works.
- PDF text copies out in reading order; fractions stay single characters.
- Word: example (two pages), `ord.md`, `awk.md` and the blank keep their page count and read the same; step numerals turn black and small there, as the note says.
- Schema: filled right first time. The help stopped me typing 1/3 and told me where a fan temperature goes.
- Provenance, licences and Reserved Font Name right; every shipped face is used. `npm run check` passes with the notes the brief lists; `npm run references` says same.

## For the page-design review

- The example leaves one step and a two-line note on an otherwise empty back; one step shorter and it would be a finished single card in the preview.
