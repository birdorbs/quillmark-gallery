# cover_letter, round 1

**Verdict.** The best idea here is the restraint: it is the letter kit's page under the resume's own header, and the classic pair, laid side by side, looks like one application by one person. The schema is short and well worded, "Dear Hiring Manager" and the closed-up page for a letter with no address are right, and the sample letter is better than nearly any a template ships with. The two-column look is not at the same level. Its contact column is only 112 pt wide on US Letter and 104 on A4, so ordinary email addresses break in half, including in the quill's own `two_column_a4` fixture. Its pair also lacks the thing that makes the resume recognisable, the pine rule. Fix the contact block, spend one more editorial pass on the letter, and this ships.

## Must fix

1. **In the two-column look an ordinary email address splits over two lines.** `two_column_a4.png`, top right: `siobhan@nibhraonain.` / `example`, 27 characters. On US Letter the limit is about 30: `jonathan.miller@mailbox.example` breaks as `jonathan.miller@mailbox.` / `example`, and `priya.raghunathan@mailbox.example` and her LinkedIn address both break in `h/big-none-two_column.png`. All of these stay whole in `resume_two_column`, whose column is 142 pt, so the pair disagree about the applicant's address. The text a system extracts from it is broken too. The cause is `columns.header(d.basics, side: page.aside, gutter: page.gutter)` in `plate.typ`: the resume's block put into a column a fifth to a quarter narrower. The letter has about 100 pt free between the name and that column. Give the header its own 142 pt column, right-aligned to the page's edge, at the cost of the contact block no longer sharing the date's left edge; or let the block widen leftward only when an item needs it. An email should never break; the same finding is made on the kit in `resume_two_column`, round 1, item 2. No fixture note or check caught this one: it is in the owner's own render.

## Should fix

2. **The two-column pair is matched by its type alone.** `side-two.png`. On the resume the eye takes in the pine rules before anything else; the letter has none, and the only pine on it is the headline. The classic pair does not suffer, because its identity is the name over the contact line, and the letter carries that whole. One rule in the wide column's width under the header, or over the subject, would tie the two together at a glance. The brief's "nothing is added" is a good principle, but the rule is a feature left out, not one added.

3. **The sample letter tells two stories where its own help asks for one.** Read as an editor:
   - Paragraph 1 gives the pipeline (55 minutes to 20 seconds) and the solver (14 minutes to 9 seconds), four figures in two sentences, all in the resume. The help says to give "the detail your resume has no room for". That detail is paragraph 2, and it is excellent. Cut the solver's figures and reach the dispatchers sooner.
   - "The solver was the easier half." Half of what? The other half, getting people to trust it, is never named. "Writing the solver was the easy part. The hard part was the dispatchers, who…" says it.
   - "About one time in ten the dispatcher was right" can mean a tenth of the disagreements or a tenth of loads. "In about one disagreement in ten".
   - "in 9 seconds, where it had taken 14 minutes" hangs on a colon after a simile and has to be read twice.
   - "I do not yet know what twenty minutes at a warm door costs you, and they do." "They" reaches back over a sentence to the dispatchers. "…costs you. Your night dispatchers do."
   - The last paragraph states a condition ("I would want a principal's job to include both") and then a date. It is the only place the letter could say why this company, and it does not; that question is the brief's own first line: "say why this job".
   - Not wrong but noticed: nothing in the text says she is applying. The subject line carries it, so a writer who blanks `subject` has a letter with no purpose stated.
   
   The figures all agree with the resume, October 19, 2026 is a Monday, and 223 words is inside the range.

4. **The help for `subject` and the greeting send the reader to the wrong field.** `salutation`: "Choose dear to greet by name, or by role where you have no name, with Hiring Manager typed in the greeting name." The page types that itself when both names are blank, which `greeted_as` says three fields later. The two descriptions disagree on whether the writer must do anything. Cut it to "Choose dear to greet by name or, with no name typed, as Hiring Manager."

5. **An organisation with no address leaves a hole.** `h/org-*.png`: with only `to.organization` filled, the common case for an online application, its one line sits in the envelope window with four blank lines under it and the text pushed down as if the letter were to be posted. The page already closes up when `to` is empty; it should do so whenever `to.address` is blank, with the date and the name lines above the greeting, since there is nothing to post to. The `addressed` test in `plate.typ` is where to change it.

6. **"To" is a closed chip under the paper size.** `form-full.png`: the reader of the letter, filled in, is hidden behind a grey pill after Look and Paper, while "About you" is open. The order is an engine limit, already in feedback under `letter`. `ui` offers no remedy I know of; put "who it is to" in the document's description as the first thing to fill, not the second.

7. **The quill carries two font families it can never print.** It ships three kits, 5.9 MB, and one look uses one of them. Newsreader and Hanken Grotesk come with `letter-kit` and are never named, because the plate overrides both. That is a cost of the kit mechanism and not of this quill, but say it in the brief under "What it costs", where a reader looks for it.

## Polish

8. The subject in the two-column look prints Zilla's old-style figures: "2026-ENG-00417-B" bobs in `maximal_two_column.png`. Lining figures belong in a reference number (`resume_two_column`, item 7).
9. `maximal`'s letter and resume disagree. "Eighteen years ago I learned payments from a grain elevator" puts it in 2008; the resume has Red Cedar in 2010 to 2012 and contract work in 2008. The letter spells "check", the resume "cheque". A fixture, but the brief sells consistency between the two.
10. The enclosure label, tracked at 6.6 pt in Fira, extracts from plain `pdftotext` as `E N C LO S U R E`. `-raw` reads it whole. Harmless in a letter; the fix is in the frozen letter kit.
11. A subject with no space in it runs off the right edge (`h/host-*.png`, 110 letters). Contrived; also the letter kit's.
12. In the classic look the address is set at 10 pt over 11 pt text, in the other both are 10. The first has a hierarchy the second lacks. Fira at 9.5 for address and date would restore it, and would match the resume's text size.
13. With US Letter and no address, date, greeting and subject follow at one even pitch (`minimal.png`). A little more space under the date would mark it as a separate thing.
14. The preview shows only the classic look. If the gallery page can hold a second image, the two pairs side by side are the best argument for this quill.

## The two looks against their resumes

**Classic**: matches. Name, headline, contact line and dots are the same size and in the same relation, and the name stands within 3 pt of the same height on the sheet. The left margin is 0.35 in further in, which one notices only when the sheets are stacked; the envelope is a fair reason. **Two columns**: name, headline and contact order match; the contact block is narrower, breaks where the resume's does not (item 1), and the rules are missing (item 2). It reads as the same typeface more than as the same stationery.

## What holds up

`npm run check` passes; the two warnings it notes are the ones the brief announces, and both are worded for the writer. The blank prints the date alone, as stated. The letter kit is used throughout and nothing of it is copied into the plate. Greeting and closing by paper are right in every render. The Word file is one page and the same letter in both looks. Two pages, headings, a quotation and a table in the body all hold, and a sign-off never stands alone. Provenance is complete; names, addresses and telephone numbers are fictional.

## Renders looked at

Under `/home/user/scratch/cover_letter/critic/`: `example200.png`, `two_column.png`, `two_column_a4.png`, `a4.png`, `minimal.png`, `maximal-1..2.png`, `maximal_two_column-1..2.png`, `blank.png`, `docx/ex-1.png`, the two-column letter through Word, `form-full.png`, and `side-classic.png` and `side-two.png` (each letter beside its resume; these hold the 110 ppi example). Hostile documents under `h/`: `org-*`, `none-*`, `full-*-1..2`, `host-*` in both looks, and `noname`.
