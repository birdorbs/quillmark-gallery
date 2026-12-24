# memo 0.1.0, round 1

**Verdict: close, not ready.** On the example and every fixture this is a handsome, disciplined memo: one hanging edge from the names to the attachments, a heading that reads in a second, restraint in the accent, and a clean three-page maximal. The schema is short and a stranger would fill it correctly. One thing is broken: a recipient list the schema permits runs off the foot of the page and loses names, after leaving the first page empty, and the brief describes that case as sound. The other findings are a heading level that inverts the hierarchy, a Word running head that is visibly damaged, and small inconsistencies.

The gate passes, with one note (no click reaches `paper`). Dates checked by hand: March 23, 2026 is a Monday; May 15 a Friday; July 3 a Friday; May 26 the Tuesday after Memorial Day. All right.

## Must fix

1. **Recipients are cut off the page, inside the schema's bounds.** `to` allows 40 rows of a 60-character name and a 60-character title. With 40 entries of about 30 + 53 characters, page 1 holds only "Memorandum", page 2 prints To down through the bottom margin and off the sheet, and the last three or so names of each column print nowhere. No warning. With 30 recipients and a title of about 50 characters nothing is lost, but page 1 is still bare and the heading block starts on page 2.
   - *Where:* `plate.typ` 16–21 and 52 put the whole roll in one ledger cell; the kit's `ledger` makes that cell `breakable: false` (`kits/letter/package/lib.typ` 546–553). `cc` (40 × 90) has the same exposure.
   - *Why:* a recipient silently missing from a memo is the worst thing this document can do. The brief's "Limits" says forty two-line entries fill the first page; that is true, and three-line entries were not tried.
   - *Suggestion:* let a long roll break. An additive kit option does it (`entry(.., breakable: true)`, default false), used by the memo for rolls of `columns-from` or more, ideally laying the roll as pairs of rows so both columns break together. Alternatively drop titles to a lower bound and `max` to what always fits. Add a fixture at the real bound.

## Should fix

1. **`###` outranks `##`.** `plate.typ` 64 makes level 3 italic and leaves levels 4 and below to the kit's semibold, so on the page `#` is bold, `##` italic, `###` bold again, `####` bold. A pasted Markdown memo with three levels reads upside down. Style every level from 3 down in italic, and say in the body description that two levels are enough.
2. **The Word running head is broken on every page after the first.** In LibreOffice, "Page 2 of / 3" wraps and the second line is struck through by the header rule, and the date is thrown far from its dot, because `#h(0.5em)·#h(0.5em)` (`plate.typ` 33) does not survive as a space. The page number is recorded in the brief; the displaced date is not. Join with no-break or en spaces instead of `h()`, which is the plate's to fix. For the number, an additive `sheet` option or no-break spaces passed through `page-label` ("Page~2~of~3") would stop the wrap.
3. **The Word example opens with a justified paragraph.** The first paragraph is stretched while every other is ragged; it is what a Word user sees first. The brief shrugs it off as an exporter fault. Changing the example's first paragraph so its lines are plainly uneven costs one sentence.
4. **`marking` is bounded at 48 here and 60 in `report`, `meeting_agenda` and `status_report`.** The brief says it is the report kit's key for the same thing, so the same value should be accepted by all. There is room for 60 small capitals across the 354 pt column.
5. **`to` and `cc` hold the same thing in two shapes.** `to` and `from` are rows of `name` and `title`; `cc` is a string "Jonah Wynn, Principal". A developer moving a colleague from To to Cc has to join fields, and a model given only the schema will be tempted to send objects. The reason given (the letter's key) is the weaker claim: within one form the three lists sit under each other. Either make `cc` rows like the others, or say in its description that it takes "Name, Title" as one text, with an example that shows it.

## Polish

1. **Running head break.** When marking, subject and date do not fit, the line ends in a dangling "·" and the date drops alone (hostile page 2). Keep the dot with the item that follows it.
2. **A wrapped organization's comma hangs outside the right rule.** `maximal` page 1, top right: "Architects LLC," pokes about 3 pt past the ledger's edge, in the one place where the right edge is drawn. `set text(overhang: false)` on that block.
3. **Air under the title.** On the example the gap from "Internal use only" to the first rule (about 40 pt) is larger than any other space on the page, larger than that between heading and text. Bringing the ledger up by about a line would bind title and heading together.
4. **Numerals in the attachments.** With items 1 to 3 the "1." sits about 1.5 pt right of the hanging edge because the numbers align right. It is a kit default, but in the one row whose job is that edge it shows; aligning them left would be cleaner.
5. **Attachments with no text** leave an empty band between two rules (seven-recipient test). Harmless in a finished memo, odd while it is being filled.
6. **Read order.** Nothing tells the writer that a list of seven or more reads down, then across, which matters where the order is rank. Six words in the `to` description would do.

## The kit's new parts

`entry` and `ledger` are good: labels and values share a baseline at one and many lines, blanks take their row with them, hairlines close at top and bottom on both sides of a page break. Two weaknesses: the unbreakable row above, which is safe for a term and not for a list; and the README says "a row stays whole across a page break" without saying what happens to a row taller than a page.

## Renders looked at

`example` (110 and 200 ppi), `blank`, `minimal`, `a4`, `maximal` 1–3; Word through LibreOffice: example, maximal 1–3; form screenshot, whole. Hostile: 40 long recipients with a long marking, a one-word 46-letter organization, Greek and Polish and Turkish names, Markdown characters in the subject (3 pages); 40 and 34 two-line recipients, 40 one-line, 30 three-line; seven recipients and no text; seven lengths of text around the page break with attachments; a seven-column table, four heading levels, code, a rule and a task list.
