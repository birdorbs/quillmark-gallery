# resume_two_column, final review

Must fix 1, Should fix 2, Polish 3. My documents are in `/home/user/scratch/final/resume_two_column/` (`ord.md`, `awk.md`, `n1` to `n3`), renders of the last three in `../resume/jobs/`.

## Must fix

1. **A double-barrelled surname is cut in the middle of a word, in the largest type on the page.** `n2.md`, "Anna Featherstonehaugh-Cholmondeley" with an email of 61 characters, prints "Anna Featherstone / haugh-Cholmondeley" (`jobs/n2-1.png`). `awk.md` prints "Konstantinop / oulou-Featherstonehaugh". No warning. The text extracts broken too.
   - Where: `kits/columns/package/lib.typ`, `nameplate`. `whole` splits the name at spaces only, so a hyphenated surname wider than the column counts as one word that does not fit, and `chopping(every: 12)` then cuts it at letters although its hyphen would have served.
   - Fix: split at spaces and hyphens when measuring, and chop only if a part between hyphens is still too wide. "Featherstonehaugh-" and "Konstantinopoulou-" both fit at 26 pt.
   - The same code draws the cover letter's `two_column` head, which shows the same cut (`../cover_letter/awk.png`).
   - It needs a surname wider than the room left beside the contacts. "Maria Papadimitriou-Christodoulopoulou" with a short email (`n1`) and "Sarah Fitzwilliam-Worthington" with a long one (`n3`) break at the hyphen.

## Should fix

1. **`pdftotext -raw` runs parts of the name together.** "Anna Vo" reads `AnnaVo`, "Dr. William Yates" `Dr.WilliamYates`, "John T. Walker" `John T.Walker`. With no flags, and in `pdfminer`, all are right, and `pypdf` is right on the one name I tried (Yates). The classic look is right in `-raw` for all five names I tried. The brief lists `-raw` as reading the name. Only the name suffers; the headline and titles beside it are whole. The name is the one text set with tracking of -0.01 em, over kerned pairs with V, W, T and Y, which is the likely cause; I did not test a fix. `verify.mjs` checks the email and the column order, not the name; add it.
2. **The gallery lists two quills called "Resume".** `schema.main.title` is "Resume" in both, and `README.md` lines 68 and 69 show it twice with only the id between them. "Two-column resume" would do; `verify.mjs` compares the fields, not the title.

## Polish

1. **A short word is left alone on a first line.** "Certified / Kubernetes Administrator" in the narrow column (`maximal` page 2, `n1`), where "Certified Kubernetes" fits. Probably the price of the `runt` cost in `sheet`, which guards last lines.
2. **EB Garamond, 2.5 MB, travels in this quill and is never used.** It comes with `resume-kit`. The cover letter's brief records the same cost; this one does not.
3. **The sample summary's "twelve years in logistics and health data"** is ten by its own work list: `resume/final.md`, Polish 1.

## Checked and sound

- Pages: example (identical to `resume_example`), blank, `minimal`, `maximal` (4), `maximal_a4` (4), `graduate`, `a4`, `short_bullets`, my five. Apart from the name, no overlap or clipping. The rules of the two columns start level on every first page.
- Text of `ord` and `awk` in `-raw`: wide column whole, then the narrow one, every word there.
- `verify.mjs`: all same; its skips on four-page documents are stated.
- The schema's fields are `resume`'s, by diff. The description says who should choose the other quill.
- Word through LibreOffice, example only: the same page on one sheet. The form reads well.
- Licences, font versions and `provenance.yaml` match the files.
- `npm run check -- resume_two_column`: pass. `npm run references -- resume_two_column`: same.
- Of `round-1.md`, nothing has come back. Its item 8, a slab name with a foreign letter, is fixed here but remains in the cover letter's subject.

## For the page-design review

- In the example the narrow column ends at 55% of the page. One certificate or spoken language would fill it and show more of the quill.
- A long contact address opens a gutter in the head that lines up with nothing below it (`maximal`, `maximal_a4`, `graduate`). The brief explains the trade.
