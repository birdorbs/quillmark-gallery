# cover_letter, final review

Must fix 1 (shared with `resume_two_column`), Should fix 3, Polish 3. My documents are in `/home/user/scratch/final/cover_letter/`: `ord` (a teacher, both looks), `awk` (long name, no address, both looks and papers) and `v1`, `v2`; also `../resume/jobs/a4l.md` and `a5l.md`.

## Must fix

1. **`two_column` cuts a long hyphenated surname in the middle of a word**: "Dr. Wilhelmina Konstantinop / oulou-Featherstonehaugh van" (`awk.png`). The cause and the fix are in `kits/columns`: `resume_two_column/final.md`, Must fix 1.

## Should fix

1. **In `classic`, a name of two lines collides with itself.** In `awk_c`, the p of "Konstantinopoulou-" runs into the B of "Bergh" under it (`../resume/jobs/z2-1.png`). The resume sets the same name with clear space between its lines (`../resume/awk-1.png`). The contact lines differ the other way, about 20 px apart here and 17 in the resume at 110 ppi (`maximal` in both), so the two heads that should match do not. Cause: `header` in `kits/resume/package/classic.typ` sets no leading and takes the page's, which is the letter kit's here. Setting `par(leading: ..)` inside `header`, at the values the resume gives it now, leaves the resume unchanged; the letter's references with wrapped contacts will change.
2. **The address warning counts lines the writer cannot see.** `a4l.md` has a name, a title, an organization and an address of three lines. The warning lands on `to.address` and says "This address is too tall for the envelope's window. Shorten it to 5 lines." The address already has three. Say that the name, title, organization and address together have five lines on US Letter (six on A4). The help for the field does say it. The words come from `kits/letter`'s `address`, whose `warning` is a parameter, so the plate can pass its own. Other letter quills that pass the name lines to `address` should be looked at.
3. **A subject in Vietnamese mixes two typefaces inside words.** `v1`: "Kỹ sư phần mềm cao cấp" in `two_column` prints most letters in Zilla Slab and ỹ, ư, ầ, ề, ấ, ộ in heavier Fira Sans. The name and headline above avoid this through `columns.slabbed`; the subject sets the font by itself in `plate.typ` (`show heading: set text(font: subject-face …)`). The kit's README says to set slab text with `slabbed`.

## Polish

1. **The letterhead warning speaks of a "letterhead"**, which no field here is called, and lands on `basics.name`; in `maximal_two_column` the headline and the name's three lines share the blame. "Your name and headline are so tall that …" would tell the writer what to shorten.
2. **The brief is wrong about one warning.** Under Fixtures it says `maximal_two_column` has "an address too tall for the window". The address there is five lines and fits; the warning is that the head pushes it out.
3. **With an address, the pine rule can stop short of the text's edge.** In `ord` it ends 20 px before the widest line under it, because the contact column has widened to the left. In the example the two agree.

## Checked and sound

- Pages: example, blank, `minimal`, `online`, `a4`, `two_column`, `two_column_a4`, `maximal` (2), `maximal_two_column` (2), and mine. Greeting mark, date form and close-up page follow paper and address as described. A blank enclosure row is neither printed nor counted.
- Text: `pdftotext -raw` of `ord` in both looks returns every word typed, in order.
- Dates: October 5 and October 19, 2026 are Mondays, so "the week of October 19" is right. The letter's facts agree with the resume: the routing team from 2022, the solver rewritten.
- Schema: `basics` has the resume's keys and types. I filled it right the first time from the descriptions.
- The window measures (No. 10, DIN 5008 form B) come from the letter kit; I did not check them against a source.
- The brief's 5.9 MB in three kits is right. Provenance and licences are complete.
- Word through LibreOffice, `classic` example only: the same page.
- `npm run check -- cover_letter`: pass, with the length and letterhead notes the fixtures are meant to draw. `npm run references -- cover_letter`: same.
- Nothing in `round-1.md` has come back; its item 11, a subject with no space in it, I did not test.

## For the page-design review

- The preview shows only `classic`. The two pairs side by side are this quill's best argument.
- With an address, `classic` leaves about an inch of white between head and address, the window's price.
