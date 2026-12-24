# newsletter: final review

Must fix 0, Should fix 5, Polish 5. No earlier review file exists for this quill, so nothing could be checked for coming back.
Test documents in `/home/user/scratch/final/newsletter/`: `ord.md` (a rowing club, A4), `awk.md` (long names, missing parts, a tall photo, a table, a footnote), `c1` to `c8.md` (`ord.md` with its cards or photo varied), `t-*.md`.

## Must fix

None.

## Should fix

1. **An ordinary one-page issue can fail to settle.** `c6.md`, a notice, then one article with a landscape photo and a pull quote, warns "document did not converge within five attempts" with plate line numbers (478, 141). The page came out right, but the writer gets compiler messages they cannot act on. `awk.md` (tall photo) also fails, and there the unsettled layout raises a false warning: "The contact box ... prints alone on a page of its own", while it prints under the last article on page 1. It goes away when the photo, the table or the long headline is removed. The loop is between `balanced-columns` (the height it takes from the last layout) and `room-at`, which reads that height to place the photo. 2 of my 10 full documents hit it. The brief's "the layout settles: every fixture and the example converge" holds only for the fixtures. Add `c6` as a fixture.
2. **A contact with only an email or a phone vanishes with no warning.** `t-short.md`: rows `{ email: b@x.example }` and `{ phone: "555-0101" }` print nothing, because `contact-box` filters on name or role. "Front office, phone only" is typed as a role, so most writers escape, but a row a writer filled must print or warn. `entry` also needs to drop the line break when there is no first line.
3. **The notice's action runs straight on from its text.** Example, `ord.md`, every fixture with an action: "Briefing and pizza at 5:30 pm." and the bold "Sign up with Ms. Okafor at" are one line pitch apart (about 14.5 pt, baseline to baseline, against 15 within the paragraph). The plate's `block(above: half-line)` is measured from a baseline to a cap height, so the half line it means to add never shows. `half-line + sans-cap`, as the lists use, gives it.
4. **Dates are American on A4.** `ord.md`, `paper: a4`: "Saturday to Sunday, Oct 4". `lesson_plan` prints day first on A4 ("Tue 14 Apr 2026"), and the quill's own A4 fixture is a British association. Follow `paper` for the range's end, or say in the help that dates read month first on both.
5. **A table or a quotation in an article is unstyled.** `awk.md`: the table prints in Typst's default full black grid, the heaviest thing on the page after the nameplate rule, and a `>` quotation is only a small indent with a double-size gap above and below. An article of fees or results will have a table.

## Polish

1. `ord.md`: the left column ends on "We need:" and its list opens the right column. A line that ends in a colon should stay with the list after it.
2. The note on which scripts print sits in the `contacts` description, where a writer typing a Vietnamese headline will not look. `lesson_plan` puts it in the document's own description; do the same here.
3. A section label stands 5 pt over a lead headline's capitals (example, "FROM THE PRINCIPAL" over "A month of saying yes") while the byline has a clear 11 pt under it, so the label reads as touching.
4. A date row with a day and no event leaves an empty line where the event would be (`awk.md`, 5 Jan).
5. A footnote's number has no space before its text (`awk.md`).

## Checked and sound

- All seven fixtures, example and blank looked at, every page. Nothing overlaps or is clipped. `maximal-a4`'s lone contact box and the short last columns are as the brief admits, and the plate warns where it says it does (`c7.md` shows it on a plain three-story issue: the box alone on page 2, with a true warning).
- Every weekday and range in the example, `minimal`, `maximal` and `full-calendar` recomputed: right. Presidents' Day 2027 is 15 February.
- PDF text copies out as typed; only `ơ ư ị` draw boxes, as the help says. No em dash or invisible character is added; the no-break space before "am" and "pm" is the one the brief records.
- A long web address in a notice breaks at its own hyphens and stays inside the box. An `until` before its `date` and a row with no day both warn at the right field with advice that works.
- Word: example and `ord.md` read as the same issue. It loses the band's closing hairline and row height, as the brief says.
- Schema: I filled `ord.md` from the schema alone with no wrong guess once I read that an image is `src` and `alt`.
- Provenance true, every shipped face used. `npm run check` passes with two expected plate notes; `npm run references` says same.

## For the page-design review

- `minimal` and `a4` fill the top half of the sheet and leave the rest blank; correct, but it does not look like a finished newsletter.
- Seven or ten date tiles outweigh the lead headline on page 1.
