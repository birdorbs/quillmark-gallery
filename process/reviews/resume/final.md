# resume, final review

Ready to try. Must fix 0, Should fix 0, Polish 4. My documents are in `/home/user/scratch/final/resume/`: `ord.md` (a chemistry teacher), `awk.md` (long name, Greek, Cyrillic, Vietnamese, impossible and backwards dates, missing parts) and `jobs/js.md` (JSON Resume habits). The schema alone was enough to write all three; no description misled me.

## Must fix

None.

## Should fix

None in this quill. One fault in the kit's `header` shows only in the cover letter: `cover_letter/final.md`, Should fix 1.

## Polish

1. **The sample summary counts two years that are not there.** "Twelve years in logistics and health data", but the work list gives Lakehead (freight) from 2019 and Tamarack (health) from 2016, ten years; 2014 to 2016 was an insurer. "Twelve years in insurance, health and freight data" is true. The same words are in `resume_two_column`, in its `resume_example.md` and in the cast line of `kits/resume/kit.yaml`.
2. **An impossible day is dropped in silence.** `release_date: 2020-02-30` prints "Feb 2020" with no warning, while `2017-13` warns. The day never prints, so little is lost.
3. **A numeric grade that is not a GPA is called one.** `score: 1`, the best Czech or German mark, prints "GPA 1" (`awk`). The help says so and gives the way round it, so this only catches imported data.
4. **A lone project address or place on the second line and a two-line certificate in a close list** (`maximal` page 3, "Certified Information Systems Auditor … America") run at almost the same pitch as the next row. Readable, since the names are bold.

## Checked and sound

- Pages: example, blank, `minimal`, `maximal` (4), `a4`, `short_bullets`, my documents (3), at 110 ppi. No overlap, clipping, stranded heading or split entry. "(continued)" prints where a run crosses the page.
- Text: `pdftotext -raw` of `ord` gives back every word typed, in order. The Chinese characters of `awk` draw boxes and the engine's warning, as the brief says.
- JSON Resume: I fetched `schema.json` today. All twelve sections, every key and the date pattern are as the brief states; `image`, `type` and `meta` each draw a warning and print nothing.
- Warnings: month 13, end before start, and a second description for one employer each name the right field and give advice that works.
- Plate: no dead code, no history. Provenance, licences and versions are complete; the fonts are static. I did not open `ttq-classic-resume` to compare the look it is said to derive from.
- Word through LibreOffice: the same page, on one sheet. Form: labels and order as the brief describes.
- `npm run check -- resume`: pass, with the known regions note. `npm run references -- resume`: same.
- Nothing in `round-1.md` has come back.

## For the page-design review

- The form opens on Experience and ends with the writer's name. The brief gives the reason.
