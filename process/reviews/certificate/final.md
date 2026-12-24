# certificate 0.1.0, final review

Counts: **Must fix 0, Should fix 4, Polish 3.** Scratch documents: `/home/user/scratch/final/certificate/` (`a` ordinary, `b`, `c`, `e` awkward).

## Must fix

None.

## Should fix

1. **A wrong placeholder in `verify_at` prints on every certificate, with no warning.** `c.md` (`?n={Number}`), `e.md` (`{code}`, the word the sibling `gift_certificate` uses). The page says "Verify at firstaid.example/{code}" and the QR code decodes to `https://firstaid.example/{code}` on all three pages. The plate only looks for the exact `{number}`. Warn at `verify_at` when a brace is left in the address after the replacement: "Write {number} where the number belongs." The same gap is in `gift_certificate`.
2. **A space before a name moves the name.** `c.md` page 2 (`" Ana Souza"`), `b.md` page 6: the name starts 12 to 20 px (at 110 ppi) right of the line the whole page hangs from. The list is meant to be pasted from a spreadsheet, where such spaces are common. The number is trimmed for its address and for the duplicate check, the name is not. A kit fix (`recipient`/`fit`) serves all three quills; the gift card's "For" line shows it too.
3. **A long issuer takes three lines and crowds the title.** `b.md`, 58 characters, inside `max: 60`: "Institute for Continuing / Professional Education & / Research" overruns the 40 pt head and ends about 10 pt above the title. The `maximal` fixture's name happens to break in two. `award_certificate` and `gift_certificate` pass `fitted: true` to `kit.issuer` and fit the same name; this plate does not (plate line 28). Balance it on two lines or fit it.
4. **Letters the typefaces lack are not reported for `citation`.** `b.md` has 日本 in the citation: two boxes print on every page and no plate warning names the field, while every other text field has one. The list of `check-letters` (plate, lines 82 to 90) leaves `citation` out; `award_certificate` includes its own. Only the engine's general warnings remain.

## Polish

1. **A signer's name breaks badly where columns are narrow.** `b.md`: "Prof. / Dr. Anneliese Kowalczyk- / Lindenbergerstein", with "Prof." alone on a line. `maximal` page 1 leaves "PhD" alone. `award_certificate` balances the same lines ("Prof. Dr. Anneliese / Kowalczyk-Lindenbergerstein").
2. **The location changes its face with the date.** With a date it is 10 pt serif directly under the rule (`example`); with none it is 8 pt grey sans under "DATE" (`stack`, `b.md`). In `b.md` it is also pushed down level with the signers' positions, three lines below its label.
3. **`accent` offers four inks, its two siblings five.** A school that prints its awards in bronze cannot match its certificates. The brief gives no reason for leaving `bronze` out.

## Checked and sound

- **Pages looked at:** example (3), blank, all fixtures (12 pages), my 16 pages. No overlap, nothing clipped; 80-character name, one-letter name, 36-letter single surname in capitals, ʻokina, Vietnamese and Polish all set well. Title, name and foot stand level through a class.
- **Text** copies out as typed, the address included.
- **QR codes:** all from the example, `maximal`, `maximal-a4`, `signed`, `wordmark` and my documents decode at 150 ppi to the address printed beside them, with `/`, spaces and `&` in a number escaped. A row with no number falls back to the rosette and warns.
- **Warnings** for a missing name, missing number, repeated number (spaces aside) and non-Latin names name the right row.
- **Schema:** I filled it from the descriptions alone and was misled nowhere but by the placeholder.
- **Dates:** a row's own date overrides the shared one; both papers write dates as the help says. The brief's "no standard governs it" is a claim I did not check.
- **Papers:** provenance and licences present for both font families and both kits; every font file shipped is used by the kit. `description` is true.
- **Word** through LibreOffice, page 1: the same page. Word itself not tried.
- **Gate:** `check` passes for this quill with the notes the brief lists (the run also reported another quill's stale `columns-kit`, not this one's). `references`: same.
- **Earlier findings:** none of round 1's 21 or round 2's 6 has come back.

## For the page-design review

- With three signers, positions are set level, so a one-line name has a gap under it ("Rev. Dr. Martin Oduya", `c.md`); the award sets each position straight under its name. One rule for the family would be calmer.
- `minimal` and `c.md` leave the middle third of the page empty; it reads as calm, not as a fault.
