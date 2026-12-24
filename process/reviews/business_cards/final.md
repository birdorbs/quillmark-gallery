# business_cards: final review

Must fix 1, should fix 3, polish 3. Gate: `check` passes, `references` same, `vcard_test.py` passes for every fixture it reads. My documents are in `/home/user/scratch/final/business_cards/` (`ordinary.md`, `awkward.md`, `q.md`). There was no earlier review folder for this quill to compare against.

## Must fix

1. **An email address with an apostrophe prints changed.** `q.md`: `o'brien@kit.example` prints, and copies out of the PDF, as `o’brien@kit.example`, which is a different address. The help promises "printed as typed". Such addresses are real for every O'Brien and D'Souza. Set the email and website with `smartquote(enabled: false)`, as `event_ticket` does for its contact line.

## Should fix

1. **The person's name prints a typewriter apostrophe.** `q.md`: `Siobhan O'Brien` prints with a straight `'` in the 12.5 pt serif, beside `MILLER’S BOOKS` and `Bookseller’s Assistant`, which curl. The address does the same (`2 King's Rd, St John's`). Both reach the page as strings (`set-lines`, `contacts-with`). The fixtures miss it because their O’Shaughnessy is typed with a curly quote. The contact back's caption is straight too (`q2.md`). With must fix 1, the quotes are the wrong way round: straight in the name, curled in the email.
2. **The A4 sheet is offered for card stock it may not fit.** The `print_on` help says Europe cards on A4 are "for microperforated card stock". The quill lays out 85 x 55 mm. The brief's own source, Avery C32011, is **85 x 54 mm** on the maker's page, so the cuts would drift 1 mm a row, 2.5 mm at the top and bottom of the sheet. Sigel does sell 85 x 55 mm cards; its sheet margins were not found. Say in the help "stock of 85 x 55 mm cards; 85 x 54 mm stock does not line up", and correct the brief's "match common gapless 10-up stock".
3. **Nothing tells the writer that the Word file is not for printing.** The site and the editor offer Word beside PDF. In `ordinary.docx` through LibreOffice the cards climb the sheet until each card's address touches the next card's heading. Only the brief says so. Add to `print_on`: "Print from the PDF; a Word file does not keep the sheet."

## Polish

1. **A title is filed as a given name.** `Dr. Henry Louis Banks III, MD, FACS` encodes `N:Banks;Dr. Henry Louis;;;III,MD,FACS`. vCard's `N` has a place for prefixes, the fourth part, and the quill always leaves it empty. `name_badge` already treats a leading "Dr." as a title.
2. The group is titled "Organisation" while `name_badge`'s column reads "Organization". The two forms sit side by side in the gallery.
3. The brief says the form screenshot was not taken; one now exists (`/home/user/scratch/forms/business_cards-full.png`). It confirms the labels "North america" and "Contact qr", which the engine makes from the ids.

## Open points judged

- **Word sheets:** should fix 3. The `print_shop` file is a card a page and keeps its four pages at 252 x 144 pt through LibreOffice.

## Checked

- **Sizes, from the ticks in the PDF.** Letter: cuts at x 0.75, 4.25 and 7.75 in, y 0.5 to 10.5 in every 2 in. A4: x 20, 105 and 190 mm, y 11 to 286 mm every 55 mm. Print shop: page 3.75 x 2.25 in, trim box 3.5 x 2 in. Avery's page confirms 2 x 3.5 in, ten to a sheet, but gives no margins.
- **QR.** Every contact code in `example`, `letter-sheet`, `maximal`, `organization`, `scripts` and the five `naming-*` fixtures decodes with ZXing from 300 ppi renders, whole. So do all the codes of my two documents, ten on the A4 sheet included. Commas, semicolons and line breaks are escaped rightly. `maximal`'s codes (462 to 488 bytes) keep the address and title.
- **Awkward input.** A one-word name, a 35-letter word, a 41-character name with a compound family name, a row with no name (warns) and a Greek name (warns) all print without overlap.
- **Pages.** I looked at the example, the blank and every fixture. No clipping or stranded line.
- Provenance and fonts: every shipped face is used and licensed.

## Not checked

A scan by a phone from paper, Word itself, Sigel's sheet margins, print shops' current bleed figures.

## For the page-design review

None.
