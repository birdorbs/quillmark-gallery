# event_ticket: final review

Must fix 0, should fix 3, polish 2. Gate: `check` passes, `references` same. My documents are in `/home/user/scratch/final/event_ticket/` (`ordinary.md`, `awkward.md`, `q.md`). There was no earlier review folder for this quill to compare against.

## Must fix

None.

## Should fix

1. **An event name with a subtitle prints typewriter quotes.** `awkward.md`: `D'Arcy & O'Neill's "Winter's Tale" – Đêm Nhạc` prints with straight `'` and `"` at 18 pt on the body and again on the stub. A name with no subtitle (`q.md`: `The Smith's "Live" Show`) curls them. The likely cause is `in-halves`, which rebuilds the text in a `show regex` rule. The brief says the event's quotes curl.
2. **The venue's address prints straight quotes beside a venue name that curls them.** `q.md` prints `St Mary’s Hall, 1 King's Rd` on one line. `venue-parts` hands `address.join(", ")` to the page as a string. The brief says the venue curls.
3. **Nothing tells the writer that the Word file is not for printing.** The site and the editor offer Word beside PDF. The brief says no sheet or shop page survives in Word, but no field's help does. `ordinary.md` (60 tickets, 8 PDF pages) becomes 15 pages through LibreOffice, six tickets to a page, with the dashed line lying across the tickets. One sentence in `print_on` would do: "Print from the PDF; a Word file does not keep the sheet."

## Polish

1. The brief says the form screenshot could not be taken; one now exists (`/home/user/scratch/forms/event_ticket-full.png`). It also calls `business_cards` "in progress".
2. The help and labels say Organizer, while the warnings say "organiser's name". Use the field's own spelling in its warnings.

## Open points judged

- **The ticket draws its own cut crosses: right as it is.** They are centred on the cut lines: x 5.5 in and y 2.125, 4.25 and 6.375 in on Letter; 148.5 mm and 52.5, 105 and 157.5 mm on A4. Each arm is within 0.003 in of its line. The kit's ticks need a margin this sheet does not have, and the help text says how to cut by the crosses.

## Checked

- **Sizes, from the PDF.** Letter 11 x 8.5 in with the stub line 2 in from the right of each ticket; A4 297 x 210 mm. Print shop: page 5.75 x 2.25 in, trim box 5.5 x 2 in. The brief names no ticket stock and claims no match.
- **QR.** Every code in `example`, `maximal`, `seat_list` and `a4_sheet` decodes with ZXing from 300 ppi renders and holds its own ticket's number. So do the codes on the four pages I decoded of my two documents, including the prefix `Đ-`.
- **Dates.** The weekdays of all five dated fixtures, the example and my documents are right. A start of 2028-01-01T00:00 prints Friday, December 31, 2027, midnight, doors 10:30 pm, as the help says.
- **Prices.** 0, 0.5, 1250 and 99999.5 print as Free, INR 0.50, INR 1,250 and INR 99,999.50; an empty row price takes the event's.
- **Rows with parts missing** (section only, seat only, no section) print cleanly.
- **Pages.** I looked at the example, the blank and every page of every fixture. No overlap, clipping or stranded line.
- Provenance and fonts: every shipped face is used and licensed.

## Not checked

Word itself (LibreOffice only), a scan from paper, a print shop's preflight.

## For the page-design review

- An event name broken before its dash starts its second line with "–" ("– Đêm Nhạc"). Dropping the dash to the end of the first line may read better.
