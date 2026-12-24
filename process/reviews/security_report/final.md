# security_report: final review

Must fix 3, should fix 5, polish 7. Gate: `check` passes, `references` same. Documents named below are in `/home/user/scratch/final/security_report/` (`ordinary.md`, `awkward.md`) and `/home/user/scratch/final/eng/run2/` (the rest).

## Must fix

1. **KIT. A long name beside a long address stops the render.** `error: unknown variable: unbroken`, `report-kit/kit.typ:366`; no page at all. `Hubert Blaine Wolfeschlegelsteinhausenbergerdorff` with a 67-character address does it (`awkward.md`), and so does `Konstantina Papadopoulou-Anagnostopoulou` with a 72-character one (tried in `design_doc`). All are inside the fields' bounds. `byline` uses `unbroken` at line 366, and it is defined at line 621, below it. Moving the definition above `byline` in a scratch copy made `awkward.md` render, with the details under the names. Seen in five quills: security_report, incident_postmortem, design_doc, report, project_proposal. status_report and meeting_minutes rendered the same author. Needs a fixture.
2. **Payloads and addresses print with curled quotes.** `quot.md`: `GET /items?id=1' OR '1'='1'` prints, and copies out, as `id=1′ OR ‘1’=‘1’`, in Affected and in the scope's Tested column. In this document that is evidence someone will paste. The testers' addresses change too: `siobhan.o'brien@x.example` becomes `o’brien`. Turn smart quotes off for `affected`, `scope.target` and the address. The address is KIT-wide (`byline`): the same in incident_postmortem and design_doc.
3. **A heading in the remediation prints a nonsense number, which runs on from finding to finding.** `rem.md`: "# Now" and "# Later" in the first finding print as **1.0.1** and **1.0.2**, and "# Now" in the second as **1.0.3**. Headings in the body are rightly unnumbered. The call to `kit.sections` for the remediation lacks `numbering: none`; `section(numbered: false)` sets it for body and evidence.

## Should fix

1. **A tester without a name is dropped in silence.** `nameless-security_report.md`: `{role: Platform team, email: ..}` prints nothing and warns of nothing. design_doc warns for a reviewer in the same state. Applies to `authors` in all three quills.
2. **A long list of affected hosts leaves a page nearly empty.** `awkward.md` page 4 holds one short finding and nothing else, because the next one, with 25 hosts, will not start there and break. Lists longer than a page do break (`af30.md`). Let a list of more than about ten rows break.
3. **The label "Version" stands over "Version 10.10"** where the report has no number (`awkward.md`, `sr-empty.md`, where it also wraps as "Version Draft / 2" in the narrow column). The two siblings print the bare version there.
4. **A report issued before its testing ended draws no warning.** `zerores.md`: tested December 1–4, issued December 3, finding checked again on February 1, 2027, status final. The plate checks its other pairs of dates.
5. **Eight testers fill the first page before any finding.** Both siblings put more than three names on one line and list them at the end (`auth-*.md`). The first page here is the one an executive stops at.

## Polish

1. `cwe: "79"` prints as "79", with no link and no word. The help asks for the "number"; accept a bare one or warn.
2. `status: ""` prints an empty Status row and pill, and page 1 counts it as open (`sr-empty.md`). Print Open.
3. Dead parameter: `severity(finding, word: true)`; `word` is never read.
4. The plate's comment "Severity has the page's only colours" is not true: Fixed and Final are green, Draft is amber. The brief says the same.
5. The example's third page holds a reference and two bullets, on both papers. Two lines less in the method or the evidence would bring the reference back to page 2 on Letter.
6. The example shows one finding, so nothing in the gallery shows the counting, the order or the statuses. By AUTHORING, Showcase, this quill wants a `showcase.md`.
7. KIT. `kits/report/kit.yaml` lists the kit's members and leaves out security_report. No script reads the list, but the README points to it.

## Word

- **A title of two lines can be justified, with a gap between its words.** "Birchwood Veterinary Booking Site" is written with `w:jc="both"` (`ordinary.docx`); "Moving the Parish Library to One Catalogue" is not. The kit sets headings ragged, and the page is right, so the exporter seems to guess from how full the line is. All the kit's quills tried do it. Feedback filed; not a fault of the quill.
- The severity squares draw as empty boxes through LibreOffice. The file embeds a JetBrains Mono that does hold them, so this may be LibreOffice alone. Not checked in Word. The severity's word stands beside them.

## Checked

- **CVSS.** `verify.mjs`: 22 of 22 forms, 200 of 200 scores. My own equations, written apart from the quill's, over 40 random 3.1 vectors with and without temporal metrics: 40 of 40. The example's 7.1 by hand.
- **CWE** names 639, 613, 521, 862, 1392 and 308 agree with what I know; cwe.mitre.org was not reachable. The OWASP API1:2023 page exists in OWASP's repository; its owasp.org address was not tried.
- **Pages.** The example, the blank, all fixtures and my documents: no overlap or clipping, continued headers right, page numbers in the list right. No invisible characters in the text.
- **Round 1.** Nothing it lists as must or should has come back.
- Provenance and licences are complete, every shipped face used but Public Sans Italic and Bold and Source Serif Semibold Italic, which writers' emphasis may call for.

## For the page-design review

- Partly fixed and Accepted are both grey pills, told apart only by reading.
- Counts of 0 carry the filled squares in grey, so "0 High" shows three filled squares.
- Links (CWE, references) are graphite on black and hardly read as links.
