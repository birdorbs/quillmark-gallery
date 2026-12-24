# resume_two_column, round 1

**Verdict.** The page is good: the name, the pine rules and the level tops of the two columns give it a character the classic look does not have, dates stay beside their roles, and four extractors read every section whole on the example and on my own documents. The hard claims in the brief mostly hold. It is not ready to ship. The form help describes the other quill: at least eight field descriptions say something this page does not do, and `verify.mjs` enforces the error. An email address a little longer than the narrow column is split over two lines, on paper and in the extracted text, on the document whose job is to get a reply. A skills group called "Languages", in the quill's own example, extracts as a second section heading. The narrow column looks composed when it is a third to two thirds as long as the wide one; at either extreme it does not, and the quill neither adapts nor tells the writer. `kits/columns` deserves to be a shared package, and is the right place for this code; it is described as more of a kit than it is (see the end).

## Must fix

1. **The schema tells the writer what the classic page prints, not this one.** `quills/resume_two_column/0.1.0/Quill.yaml`, copied from `resume`. Checked against the renders:

   | Field | The help says | This page does |
   | --- | --- | --- |
   | `skills` | "one line each"; "Rows with a name and no keywords run together on one line" | Label on its own line, keywords under it; bare rows stand one to a line |
   | `skills.level` | "printed in brackets after the name" | After a comma, in grey, no brackets (`h/skl.png`: "Excel, expert") |
   | `languages` | "printed on one line" | One line per language |
   | `languages.fluency` | "It prints in brackets" | "Irish, native" |
   | `interests` | "run together on one line" | One to a line |
   | `basics.label` | "printed beside your name" | Under it |
   | `basics.summary` | "printed under your contact line" | Under the headline; there is no contact line |
   | `basics.profiles` | "in the contact line" | One line each |

   AUTHORING, Schema 3 makes the description the instruction a person and a model follow. The two quills need one set of *fields*, not one set of sentences, or the sentences must be true of both. Reword both to what is common ("Your level, printed after the name"), or let `verify.mjs` compare keys, types, enums and examples and leave descriptions free. The first keeps one block to copy.

2. **An email address breaks across two lines, in print and in the extracted text.** `kits/columns/package/lib.typ:90-101`. `priya.raghunathan@northernlakes.example` prints as `priya.raghunathan@northernlakes.` / `example` (`h/big-grad.png`, top right), and `pdftotext`, `-raw` and `pypdf` all return the two pieces on separate lines; the quill's `maximal` does the same. A parser that matches an address by line stores a wrong one or none. The brief's "Addresses break after their punctuation with no character added" reads as a virtue; for an email it is the failure. The items have also already shrunk to 7.4 pt to save the LinkedIn address, so the page pays both ways. An email must never break: size it by itself, or let the contact block grow leftward into the gutter and the free space beside the name, or set the email across the wide column when it does not fit. Breaking a URL after a slash is tolerable. Add the case to `verify.mjs`: the email is one line of the extracted text.

## Should fix

3. **Skill labels extract as headings.** `lib.typ:204-219`. A label stands alone on its line with no colon, so the text reads `Skills / Languages / Rust, Go, …`, and in my graduate document `Languages` appears twice, once as a skills group and once as the section. A parser that finds sections by heading words files Rust and Go under spoken languages; "Education", "Projects" or "Certifications" as a group name would do the same. The classic look prints `Languages: Rust, Go…`. Run the label in with its colon here too. It also fixes item 4 and saves a line per group.

4. **The narrow column has no visible grouping.** Page 1, right (200 ppi). A label sits 5.3 pt over its keywords and the next group starts 7.5 pt below: two points decide what belongs together, and Skills reads as eleven even lines. Heading, label and school are all 9.5 to 9.9 pt semibold. The README explains that `pdftotext`'s table detection sets the limit; that is honest, but the reader pays for it. Run-in labels keep the constraint and give the eye an indentless first word to find.

5. **The columns do not balance, at either end.**
   - *Long history, little else* (`h/longwork-1..2.png`: eight jobs, one degree). Page 1's narrow column ends at about 20% of the page and page 2's holds only "Page 2 of 2". Every line of work is set to 339 pt beside 172 pt of nothing, so the resume takes more pages than it need.
   - *Many certificates* (`h/sideheavy-1..2.png`: one job, fourteen certificates). The second page is three certificates in the narrow column and a blank wide one: a page for nine short lines, while page 1's wide column is 75% empty.
   - *Graduate* (`h/big-grad.png`: a degree, a project, no job). The degree, the first thing such a reader looks for, sits at 9.5 pt at the side, while a one-line hobby project has the large type. `split` rescues education only when the wide column is wholly empty.
   - *Very short* (`minimal.png`) is composed, if sparse: two level heads and a clean page.
   
   Suggest: move education (and certificates) to the wide column whenever there is no `work`, not only when nothing at all is wide; and say in the quill's description who should choose `resume` instead ("a long history with few skills or credentials looks better in resume"). At present no text the writer sees warns them.

6. **`section_order` silently ignores half of what it is asked.** A physicist who puts `[education, work]` gets education in the narrow column regardless (`h/order.png`), with no notice. The sentence about columns is in the description of the whole document, which the form does not put beside the field. Say it in the field's own description. This is the second reason to free the descriptions from item 1's lock.

7. **Zilla Slab's figures are old-style, in the one place a resume has codes.** `slab` is set without `number-type`. "AWS D1.1" prints with x-height ones (`h/skl.png`), "ISO 20022" sinks in `maximal` page 3, and a lone 0 reads as the letter o ("Certificate number 0", `h/big-hostile-1.png`). Fira beside it uses lining figures. The face has `lnum`: set `number-type: "lining"` wherever `slab` is used. `cover_letter`'s subject gains too.

8. **A Vietnamese name breaks its own typeface.** "Nguyễn" at 33 pt prints ễ in Fira Sans, sans and heavier, inside a slab word (`h/big-hostile-1.png`, line 2 of the name). Zilla has no ơ, ư, ạ, ễ or ộ. Nguyen is among the commonest surnames in the United States. No warning is raised, since the fallback has the glyph. Where the name holds a character the slab lacks, set the whole name in Fira semibold; and correct the README, which says Zilla Slab "covers Latin alone" without saying Vietnamese is out.

9. **Ten seconds as a recruiter.** I get the name, title, current employer and stack at once. I do not get the shape of the career: dates are grey, unaligned and mid-line, at a different x in every entry, so reading "2014, 2016, 2019, 2022" means finding four places. That trade was made for extraction and is defensible, but dates need not be the quietest thing on the line. Print them in `ink`, keep the place in `muted`. The three lines "Experience / Lakehead Freight Systems / Staff Software Engineer" are also three semibolds in two faces within 45 pt; the employer and the role compete. Open the gap under the section heading (now 9 pt, against 18 above) and set the role in regular or medium weight, or reverse the two.

10. **In Word, a section that opened a PDF page has its rule jammed against the text above.** `docx/max-1..3.png`: "Education" under "Public speaking", "Projects" and "Languages" on page 2, "References" on page 3, whose rule touches the bullet over it. The brief records it, but it reads as a defect to someone who opens the file. If the space is carried as the previous block's `below` as well as the heading's `above`, Word would keep one of them.

## Polish

11. The contact block shrinks too far: at 7.4 pt (`maximal`, `h/big-grad.png`) its lines are the smallest type in any resume I would hand to a printer. 8 pt would be a better floor once item 2 gives the block more room.
12. "Mentored four engineers to senior, two of whom now lead teams of their / own." leaves one word on a line in the preview image (page 1, fourth bullet). A few words' edit in the shared example, or a slightly different measure.
13. "Publications" gives the date a line to itself under a title line that has just run full. With a venue that short, "Midwest Systems Conference · Sep 2024" under the title would match how roles are set.
14. The example's narrow column stops at 60% of the page. One certification or spoken language would show a visitor more of the quill and balance the page; the classic example has room for it as well.
15. `verify.mjs` skips documents longer than a page without saying so in its output. Print "skipped, 4 pages". The claim for longer documents rests on reading alone.
16. In the form, the collapsed Experience rows read "Lakehead Freight Systems" twice. An engine limit, already in feedback.

## What holds up

`npm run check` passes with the expected regions note; `verify.mjs` passes. Dates, grouped roles and "(continued)" are right on every render. The blank is empty, as stated. No overlap, clipping or stranded heading in any fixture or hostile document, including a 70-letter job title and a 40-letter name. `provenance.yaml` is true and complete, licences are beside the fonts, sample data is fictional. The plate is 26 lines and reads top to bottom.

Extraction, tool by tool: `pdftotext` with no flags, `-raw`, `pypdf` and `pdfminer` all keep every section whole on the example, and dates stay with their roles in all of them, which the classic look cannot say. With no flags, `maximal`'s contact block lands inside the summary, as the brief admits, and in `sideheavy` between the name and the summary.

## Does `kits/columns` deserve to be a kit?

**As a package, yes. As a kit in AUTHORING's sense, only just.** Two quills draw from it, the header must be identical in both, and it is 230 lines and four measured spacings nobody should hold twice. Folding it into the resume kit would put 2.4 MB of Zilla Slab and Fira Sans into `resume`, which prints none of it, and would reopen a frozen kit. So the split is right. But AUTHORING says a kit is "a family of quills over one design and one vocabulary", and this has no vocabulary, no cast and no life without `resume-kit`: it is that kit's second look. Three things would make it honest:

- Title it as one: "The two-column look" of the job-search kit, in `kit.yaml` and the README's first line, so no one browsing takes it for a third way into a resume.
- Fix items 2, 3, 7 and 8 before freezing it. All four are in `lib.typ`, and three of them change what an existing call draws, which a frozen kit may not do.
- `sheet`'s document-wide rule that breaks any run of 24 letters is a surprise in a package. It is in the README's prose; put it in the entry for `sheet`.

## Renders looked at

Under `/home/user/scratch/resume_two_column/critic/`: `example.png`, `example200.png`, `crop.png`, `blank.png`, `minimal.png`, `a4.png`, `short_bullets.png`, `resume_example.png`, `maximal-1..4.png`, `maximal_a4-1..3.png`, `docx/ex-1.png`, `docx/max-1..3.png`, `form.png`, `form-full.png`, `classic.png` (the classic resume, for comparison). Hostile documents under `h/`: `longwork-1..2`, `grad`, `nowide`, `termsonly`, `order`, `sideheavy-1..2`, `hostile-1..3`, `skl`. Extracted text read for the example, `minimal`, `a4`, `short_bullets`, `maximal` (first pages), `grad`, `order`, `sideheavy`, `longwork`.
