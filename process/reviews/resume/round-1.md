# resume, round 1

**Verdict.** This is a handsome, disciplined page and a well-judged schema: the example would hold its own beside the best LaTeX resumes, JSON Resume data maps onto it with nothing but renames, two-page breaks are sound in every case I swept, and I built a two-column sibling and a cover letter on the kit in one attempt each. It is not finished. A blank row, which is what "+ Add" makes in the editor, prints a section heading over nothing or a naked bullet. The brief's claim that plain text extraction always reads in order is false for ordinary resumes with short bullets: a nurse's four jobs lose their dates to a pile at the end of the section. A phone extension is dialled as part of the number. And the kit's README tells the author of `cover_letter` to ignore the letter kit that quill is meant to stand on. The largest design fault is that dates jump between the first and second line of an entry depending on whether a place was typed, which the owner's own template never does. **The kit is not ready to freeze**; the short list of what must change first is at the end.

## The quill

### Must fix

1. **A section of blank rows prints its heading over nothing; a blank highlight prints a naked bullet.** `kits/resume/package/data.typ:36` (`sections` tests `d.at(id).len() > 0`) and the `points:` lines of `readers`. `awards: [{}]` prints "Awards" and a rule, `interests: [{name: ""}]` prints "Interests" and a rule, and `highlights: ["", ""]` prints two bullets (`out/misc.png`, `out/hostile-1.png`, `out/hostile-3.png`). AUTHORING, Plate 2: a label appears only with content under it. One click on "+ Add" gives this. *Fix in the data half, not the look:* `sections`, `entries` and `terms` skip rows with nothing printable, and `points`, `roles`, `courses` and `keywords` skip blank items. Add a fixture row for it.

2. **Plain extraction separates dates from jobs on ordinary resumes, and the brief says it never does.** Brief, "Applicant tracking systems": "every line extracts in reading order… One case is left". The example and `maximal` pass only because their bullets are long enough to run under the right-hand column. With short bullets, `pdftotext` (no flags) reads the right edge as a second column:

   ```
   Desert Valley Medical Center, Level I trauma, 28-bed ICU
   Charge Nurse, Medical ICU
   • Charge for 28 beds.  …
   Staff Nurse, Medical ICU  …
   Nurse Resident
   Rio Nuevo Clinic
   Aide
   • Took vitals.

   Tucson, AZ
   Apr 2021 – Present
   Jan 2018 – Apr 2021
   Jul 2017 – Jan 2018
   2015 – 2017
   ```

   Four jobs and four detached spans. The graduate's two degrees do the same ("May 2027 / 2023" after both schools), and JSON Resume's own sample puts a project's address and date after its bullets. pdfminer scatters dates even on the example: "Jun 2019 – Mar 2022" lands inside the first bullet. `pdftotext -raw`, which follows content order, is right on the example, the nurse, the graduate and both JSON Resume documents, and `-layout` is right on each document I ran it on (example, `maximal`, nurse, graduate, career changer, full-schema) but for the wrapped employer the brief admits. So the content order is sound and the geometry is the cause. In a scratch copy, neither `h(1fr)` in place of the grid nor filling the gap with real spaces helped; running place and dates in after the title and role ("Staff Nurse, Medical ICU, Jan 2018 – Apr 2021") extracts perfectly. Flush-right dates are the convention and the owner's look, so I would keep them, but then the brief must say plainly what fails and with which tools, the quill's description should not promise more, and `cover_letter`/`resume_two_column` should not inherit the claim. If the promise matters more than the convention, run them in. That is a decision for the supervisor, not one to leave undocumented. Either way, add a short-bullet fixture.

3. **A phone extension becomes part of the dialled number.** `data.typ:90`. The quill's own `maximal` value, `+1 (612) 555-0119 ext. 4402`, links to `tel:+161255501194402`. A recruiter who taps it reaches a wrong number. Take digits only up to the first letter, or write `;ext=4402`. The same stripping turns `+44 (0)20…` into `+44020…`; drop a parenthesised zero after a country code.

### Should fix

4. **Dates change line from entry to entry.** `classic.typ`, `entry`, `beside-role`. With a place, the place is on line 1 and the dates on line 2; without one, the dates move to line 1. In the example Experience has dates low and Education has them high; in the nurse's and the career changer's documents both occur inside one section, so the eye has no column to run down (`out/nurse.png`, "Rio Nuevo Clinic"; `out/changer.png`). The owner's template (`out/src-1.png`) always sets the dates on line 1, bold, with the place under them in italic, as do most LaTeX resumes. *Fix:* dates on the title line and place on the role line for any single role; for a run of roles, place on the employer line and dates on each role line. That is one rule with one exception, restores the source's character and gives a skimmer the date first.

5. **Role runs are hard to see.** At 110 ppi, "Senior Software Engineer" sits almost as close to the bullet above it as the bullets do to each other (8 pt against 6.4), while the first bullet is tight against its role line. The recruiter's key fact, a promotion, is the least visible thing in the section. Take `gap.role` to about 9–9.5 pt, `gap.entry` to 12, and let the role line and first bullet keep the `item` gap. The example has over an inch free at the foot to pay for it.

6. **The headline collides with the name when it drops below.** `classic.typ`, `header`, `block(above: 8pt…)` under a heading with a baseline bottom edge. On `maximal` page 1 and my academic document, the descenders of "Montgomery" and "Jürgen" touch the italic line; on a two-line name it is worse. Use about 12 pt.

7. **A later row's `description` and `url` vanish in a run of roles.** Rows 2 and on at one employer print neither, with no warning (my `SECONDDESC` and `second.example` are absent from the page and the PDF's links). Take the first non-blank one of the run for the employer line, or say so in both field descriptions.

8. **One blank place splits a promotion in two.** `organisation` compares name and place exactly, so "Acme / Reno, NV" and "Acme / (blank)" print as two employers. Exported JSON Resume data often has the place on one row only. Treat a blank place as matching.

9. **A future start prints "Present".** "Jun 2027 – Present" for an internship not begun; "Jan 2027 – Present" for a degree. The plate should not guess at today, but the field help should say what to type: an end date such as `expected May 2028`, which prints as typed and works. Say it for `education.end_date` especially, since "Expected May 2027" is the commonest line on a graduate's resume.

10. **Near-miss dates print raw and silently.** `2023-13` prints "2023-13 – 2024-00", and a range that runs backwards (`2024-05` to `2023-01`) prints as is. Free text must stay free, but a value matching `\d{4}-\d{2}` with an impossible month, and an end before its start, deserve `qm.warn`.

11. **A bare score prints a bare number.** JSON Resume's own examples are `4.0` and `3.67/4.0`; the page reads "Bachelor in Information Technology, 4.0". Print "GPA" (from `words`) before a value made only of digits, dots and a slash.

12. **A project with no role prints its address in the wrong place.** `entry`, `if e.role == none { e.place }`: "**Waybill**, waybill.example" on the left, with dates on the right, while a project with a role has its address flush right. The kit README says "the place and the dates are flush right". Fixing item 4 fixes this.

13. **A web address with a port is not linked.** `href` takes `portfolio.example:8080/me` for a scheme, and the PDF carries no link at all. Require `://`, or a known scheme (`mailto:`, `tel:`).

14. **`fixtures/maximal.md` repeats the same five bullets for six jobs**, and no fixture is a career other than an analyst's or an engineer's. Add a nurse or a graduate with short bullets: that is where items 2 and 4 show.

### Polish

15. Space under a section rule differs: about 7 pt before a term list, 10 before an entry (compare Skills with Experience at 200 ppi). Make them equal.
16. The contact diamonds sit visibly below the middle of the letters. The brief explains why they are not raised. A mid-height glyph (`·` or `|`) in the accent would centre without a shift; try it before settling.
17. "B.Sc. (Hons)" with area "in Physics" prints "in in Physics". Rare; skip the join where `area` already starts with "in ".
18. An address of 100-odd unbroken characters runs off the paper (`out/hostile-1.png`). Allow breaks after `/`, `-`, `.` and `_` in contact items wider than the line.
19. In the form, `section_order` offers "Work" and "Certificates" where the page and the form say "Experience" and "Certifications". The engine has no labels for enum values, so give the two pairs in the description.
20. A row lands at the top of page 2 as "Staff Nurse" with no employer when a run of roles breaks across pages. Acceptable; a "(continued)" line would be better.
21. The form opens on Experience and ends with the writer's name. It is an engine limit, recorded in feedback, and the reasoning for keeping `basics` whole is right.

### JSON Resume, key by key

A document covering every key of the schema, and the project's own sample, were renamed mechanically (camelCase to snake_case) and rendered.

| Key | Result |
| --- | --- |
| `$schema` | **Refuses to render** ("Unknown `$schema` system-metadata key"). Say in the kit README and the brief that it must be dropped |
| `basics.image`, `projects[].type`, `meta` | Dropped with a warning; documented |
| `basics.location.address`, `postalCode` | Kept, not printed; documented |
| `basics.location.countryCode` | Printed only where region is blank; documented |
| `basics.profiles[].network`, `username` | Printed only where `url` is blank; documented |
| `url` of work, volunteer, education, certificates, publications | A link on the title, not printed; documented |
| `work[].description`, `url` on a continuing role | **Lost silently** (item 7) |
| `education[].score` | Printed without a label (item 11) |
| A highlight holding a paragraph break and a list | **Refuses to render** ("takes one line of text"). Reasonable, but worth a line in the README |
| Plain text read as Markdown | `__init__` prints "init", `~$2M~` loses its tildes, `<b>` is dropped with a warning. `*args`, `foo_bar_baz`, `C#`, `3 * 4 * 5`, leading `#`, `-` and `1.` are safe. Mention escaping in the README |
| All other keys | Printed whole |

### Dates tried

`2023`, `2023-06`, `2023-06-14`, `2023-6`, padded spaces, equal start and end, blank start, both blank, "Spring 2024", "Present" and "current" typed by hand, `06/2023`: all right. Not right or silent: future start, month 13, reversed range (items 9 and 10).

### Correctness, schema, provenance

The example's spans agree with one another, and "twelve years" matches 2014 to 2026. The blank form is empty, as the brief says. `npm run check -- resume` passes with the expected regions note only. Names, order inside rows and descriptions are clear enough for a model to fill first time. The origin, licence and font records match the files; the OFL text also carries a 2025 copyright line (Deborah Khodanovich) that `provenance.yaml` omits. The Word file opens on one page and matches.

## The kit

**Judgement.** The split into data and look is right, and it is why the siblings are easy. From the README alone I wrote a two-column resume in about 45 lines; it compiled first time and held for the example, the blank and the first page of `maximal` (`out/two.png`, `out/two-max-1.png`), and my hostile document rendered without error (not looked at). `kit.header` drops into the letter kit's `opening` as its `letterhead` and aligns with the column (`out/cover.png`). The README is accurate where I tested it, except as below.

### Must fix

K1. **The cover letter recipe is the wrong one.** README, "A sibling with another look", ends with a cover letter on `kit.sheet`, with no address, date, salutation or sign-off and no mention of the letter kit. `kits/letter/README.md` says a cover letter passes its header to `opening` and its faces to `sheet`. An author who follows this page builds the wrong quill. Replace it with the combination, which works as written:

```typst
#import "@local/resume-kit:0.1.0" as resume
#import "@local/letter-kit:0.1.0" as letter
#show: letter.sheet.with(paper: d.paper, title: "Cover letter", author: qm.str(d.basics.name),
  text-font: resume.serif, label-font: resume.serif)
#letter.opening(paper: d.paper, letterhead: resume.header(d.basics), address: .., aside: ..)
```

Say too that the letter keeps the letter kit's margins (1 in against 0.65 in), so the pair match in type and header, not in measure.

K2. **Blank rows** (item 1) belong in `sections`, `entries` and `terms`. Changing what they return after freezing would change every sibling.

K3. **The heading's claim is left to each plate.** `plate.typ` works out which `section_order` entry a heading answers to; the README's plates omit it "without the claims", so a sibling that copies them leaves `section_order` and its headings unclickable, against AUTHORING, Plate 1. Move it into the data half as, say, `kit.title(d, id, words: words)`, and use it in the plate and both README examples.

### Should fix

K4. **No full postal address.** `country_code`, `postal_code` and `address` are in the shared schema only because "a letter built on the same fields" prints them, yet the kit offers only `place` (city and region). Add `address(location)` returning the lines, or tell `cover_letter` not to print it and drop that promise from the help text.
K5. **`papers` is not exported.** A sibling drawing its own page must map `us_letter` to Typst's `us-letter` itself; the README example dodges this with a hard-coded `a4`. Export it and use it there.
K6. **`data.typ` "sets no type", but `publications.note` arrives wrapped in `emph`.** A modern look cannot undo it. Return plain content and let `entry` set the italic.
K7. **`place` means two things**: a job's town, and a project's web address. My two-column draft printed "waybill.example" where a town goes. Return a separate `address` or `site` key.
K8. **README's outline prints ", Resume" as the title of a blank document** (`title: name + ", Resume"`); the real plate guards it. Put the title in the kit or the guard in the outline.

### Polish

K9. `grouped` is needed only to place dates; after item 4 check whether it is still needed.
K10. `terms` leaves the brackets round `qualifier` to each look; say so in the README.

## Is the kit ready to freeze?

**No.** Before anyone builds on it, change exactly these:

1. `sections`, `entries` and `terms` drop blank rows and blank items (1, K2).
2. Replace the README's cover letter recipe with the letter kit combination (K1).
3. Add a claimed section title to the data half and use it in the README's plates (K3).
4. Settle the shape of an entry: plain `note`, an address apart from `place`, and the first non-blank `description` and `url` across a run, with a blank place matching (K6, K7, 7, 8).
5. Fix the `tel:` and port links in `contact` and `href` (3, 13).
6. Export `papers`, and add or disclaim the postal address (K5, K4).
7. Correct the extraction claim (2).

The rest, date placement and spacing included, lives inside `classic.typ` and can change without breaking `resume_two_column`. `cover_letter` uses only `header`, so also settle item 6 before that quill's reference renders are taken.

## Renders looked at

Under `/home/user/scratch/resume/critic/`: `example.png` (110 ppi), `example200.png`, `blank.png`, `minimal.png`, `a4.png`, `maximal-1..4.png`, `docx/ex-1.png` (Word through LibreOffice; `maximal.docx` read as text only), `form.png`, `form-full.png`. Under `out/`: `grad`, `nurse`, `academic-1..2`, `changer`, `dates`, `hostile-1..3`, `misc`, `sample-1..2` (JSON Resume's sample), `src-1` (the owner's template, with EB Garamond semibold and no ❖ glyph), `two`, `two-max-1`, `two-blank`, `cover`. Read as text only: `full.pdf` and the page-break sweep, twelve lengths of a two-page resume, with no stranded heading or title.
