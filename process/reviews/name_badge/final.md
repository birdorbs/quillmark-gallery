# name_badge: final review

Must fix 1, should fix 1, polish 3. Gate: `check` passes, `references` same. My documents are in `/home/user/scratch/final/name_badge/` (`ordinary.md`, `awkward.md`, `t.md`). There was no earlier review folder for this quill to compare against.

## Must fix

1. **A badge can read "Dr", "Mrs", "Hart," or "de" in 54 to 72 pt, with no warning.** `t.md`: `Dr Anjali Rao` prints **Dr**, `Mrs Joan Hart` prints **Mrs**, `Hart, Joan` prints **Hart,** with its comma. `awkward.md`: `de la Cruz, María` prints **de**. `called()` skips a leading word only where it ends in a full stop. British usage writes Dr and Mrs without one, and "Last, First" is how many registration exports come. The help promises that "the large name skips" a title. In a pasted list of hundreds nobody sees it until the badges are cut. Skip the common titles with or without the stop (Dr, Mr, Mrs, Ms, Mx, Miss, Prof, Rev, Sir). Where the name holds a comma, warn at `name` and ask for Known as; do not guess, since "Ana Ruiz, PhD" has one too.

## Should fix

1. **Nothing tells the writer that the Word file is not for printing.** The site and the editor offer Word beside PDF. In `ordinary.docx` through LibreOffice the three rows close up: each badge's last line touches the next badge's event line, and the badges no longer meet the ticks or perforated stock. Only the brief says so. Add to `print_on`: "Print from the PDF; a Word file does not keep the sheet."

## Polish

1. **The PDF's author is the event** ("Author: Two Rivers Watershed Forum 2027"). An event is not an author, and the title already carries it. The quill has no field for who made the badges, so leave the author unset. The blank writes an empty Author; `event_ticket` passes `()` instead, which is the pattern to copy.
2. The `known_as` help says "smaller the longer it is" but gives no length. "Up to about 14 letters stays readable across a room" would help someone deciding on a short form.
3. The brief gives reasons by history in places ("before, Ωριγένης took…"). State the present.

## Open points judged

- **A long hyphenated first name shrinks instead of wrapping: acceptable on 4 x 3.** Measured there: Jean-Christophe 33 pt, Mary-Catherine 36 pt by the brief, both at or above the 30 pt floor. Alexandrina-Konstantina falls to 22.5 pt beside neighbours at 54, but it warns, at the right field, and the advice (write a shorter Known as) works. Wrapping would move the shared baseline of every badge on the run. The tall sizes are a different case; see the last section.
- **PDF author:** polish 1.
- **Word sheets:** should fix 1.

## Checked

- **Sizes, from the ticks in the PDF.** 4 x 3 on Letter: cuts at x 0.25, 4.25 and 8.25 in, y 1, 4, 7 and 10 in, as the brief's table says. A4: x 3.4 mm in from each side. 4 x 6 on Letter: x 0.25, 4.25, 8.25, y 2.5 and 8.5 in. One per page: 4 x 3 in exactly.
- **Stock.** Avery's page confirms 3 x 4 in, six to a sheet (template 5392). It does not give the sheet's margins, so the match to 0.25 and 1 in is not confirmed from the source; the brief states it as fact.
- **Backs.** `repeat_front` and `message` backs are mirrored left to right, on part sheets too.
- **Pages.** I looked at the example, the blank and every page of every fixture. No overlap or clipping.
- **Text** copies out as typed, quotes curled. Double spaces close up. Greek prints in Noto Sans; Arabic prints boxes and warns at its row. A row with no name prints a blank badge and warns.
- **Form.** Order and labels read well. The table shows six of seven columns, and "Ask me about" needs a scroll to the right.
- Provenance and fonts: every shipped face is used and licensed.

## Not checked

Word itself, a print, duplex drift, colours across a room.

## For the page-design review

- On the tall sizes a long hyphenated name could take two lines. In `awkward.md` on A6, "Alexandrina-Konstantina" prints at 23.3 pt and warns, beside badges at 72 pt and above half a badge of empty paper.
