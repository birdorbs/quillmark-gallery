# security_report 0.1.0, round 1

**Verdict.** The page is handsome and the finding layout is right: severity in words, squares and colour, facts always in the same place, remediation set apart. It is not good enough yet as a security report, because its numbers cannot be trusted. The score is typed, never computed and never compared, so a vector that scores 9.8 prints beside "2.0" or "3.7" with no warning, and the quill's own `maximal` fixture does this. The brief's reason for not computing no longer stands: a version 3.1 score takes about twenty lines and I checked mine against every base vector there is. Next to that, long affected addresses leave the paper silently, and the "open" counts on page 1 let an executive take accepted risks for fixed ones. Nothing looks abandoned: brief, fixtures, references and preview exist, `npm run check` passes, `verify.mjs` reads 20 of 20, and the references say `same`.

## The CVSS check

There is no computation to verify; `cvss.typ` checks only the vector's form. I wrote the published 3.1 base equations independently (`critic/cvss31.py`: both impact forms, the changed-scope privilege weights and factor 1.08, the integer Roundup) and ran them on the published test vectors of Red Hat's `cvss` library, already in `/home/user/scratch/cvss/vectors_simple31`. The file holds all 2,592 base vectors, half with changed scope: **0 differ**. first.org itself was not consulted.

| Vector | Printed | Computed |
| --- | --- | --- |
| Example, 3.1 `…PR:L/UI:N/S:U/C:N/I:H/A:L` | 7.1 | 7.1 |
| `retest` F-03, version 4.0 | 6.9 | 6.9, from FIRST's lookup table (macro vector 002201) |
| `maximal` F-01 and F-09, 3.1 `…S:U/C:H/I:H/A:H` | 9.8 | 9.8 |
| `maximal` F-03 and F-07, the same vector | **3.7** | **9.8** |

`maximal` also gives one version 4.0 vector two scores, 5.3 (F-02, F-06) and 8.1 (F-04, F-08), so at least one is wrong; I did not work out which.

Malformed vectors: a lower-case one, one without its prefix and one of version 2 all warn, with a clear sentence. They still print as typed.

## Must fix

1. **A score that contradicts its vector prints without a word.** `plate.typ:64-68` never compares them. `critic/hv.md` prints 2.0 beside a 9.8 vector; `maximal` prints 3.7 beside the same one, and the gate notes nothing. This is the number clients act on, and AUTHORING, Schema 5 says to compute what another field determines. *Suggestion:* compute 3.0 and 3.1 base scores in `cvss.typ`; print the computed score where `cvss_score` is blank and warn where a typed one differs. Take care that 3.0 rounds up by its own simpler rule, and that a vector with temporal or environmental metrics may carry a score other than the base one: compute those too, or say that only the base score was compared. Leave 4.0 typed, and say so in the description. Extend `verify.mjs` with the published scores, and correct the fixture and the brief.
2. **A long affected address runs off the paper, silently.** Finding table, "Affected" (line 222). `https://pay.harbour.example/reset?token=…`, a 100-character reset link of the kind these reports are full of, is cut at the page edge with no warning (`critic/hx.md`, `critic/hv.md`). An engineer loses the evidence of where. *Suggestion:* pass each line through `breaking`. The same holds for an unbroken token in the prose of `evidence` (`hv`, page 6). A long `scope` target pushes its table into the right margin.

## Should fix

1. **The "open" counts mislead whoever reads only page 1.** "10 High, 4 open" (`critic/h40.md`) reads as six fixed, but five are merely accepted and one is fixed. "Medium 13, 9 open" has three Open pills in the list; the other six are Partly fixed. *Suggestion:* name what is counted, such as "4 to fix · 5 accepted", and use the pills' words.
2. **On paper, F-07 cannot be found.** Findings stand by severity, so F-07 may lie between F-12 and F-08 (`critic/h12.md`), and the list gives only a link. In the 16-page, 40-finding report one has to leaf through. A finding that runs on does not name itself either: `maximal` page 8 opens with a bare HTTP listing. *Suggestion:* add a page column to the list, and put the current finding's number in the running header.
3. **Several affected addresses cannot be told apart.** The comment at line 180 promises that the rest of a long one is "set in so that the next is seen to be another". It is not: in `maximal` pages 6, 14 and 17 twelve addresses make 24 flush lines. `par(hanging-indent)` in `apart` has no effect, since the line is not a paragraph. *Suggestion:* wrap it in `par`, and leave more space between entries than within them.
4. **A clean test does not say that it is clean.** With no findings (`critic/h0.md`) the counts and the list both vanish, although the code's own comment says a zero "is an answer too". The reader cannot tell a good result from an unfinished report. *Suggestion:* once the report has a scope, a summary or a test date, print the five zeros and "No findings". The blank form stays bare.
5. **A misordered 4.0 vector passes.** `CVSS:4.0/AC:L/AV:N/…` gives no warning. Version 4.0 fixes the order of metrics, and FIRST's calculator, whose code the brief cites, rejects this one ("missing mandatory metrics", `app.js`). Version 3.1 allows any order. *Suggestion:* check the order for 4.0 and add a case to `verify.mjs`.
6. **Blank rows print empty sections.** `strengths: [""]`, `out_of_scope: [""]` and `references: [""]` each print a heading over nothing (`critic/hx.md`), because lines 164, 227 and 232 test the length before filtering. An unfilled "+ Add" row does this. *Suggestion:* filter first, then test.
7. **"Fixed" is not held to its meaning.** The description says it is "for a fix the testers have checked", but a fixed finding with no `retested_on` draws no warning; nor does a check dated years before the testing. *Suggestion:* warn at `retested_on` in both cases.
8. **Provenance does not name the standards read.** The brief says the tables follow FIRST's `metrics.js` and were compared with Red Hat's library, while `provenance.yaml` names neither and says `recheck: none`. The quill also depends on CVSS and CWE, which are versioned. *Suggestion:* name both sources and set `recheck: quarterly`.

## Polish

1. The Final pill sits against the descenders of "December 8, 2026" and under the label Issued, where it does not belong. Give it its own fact or some space. The empty sixth cell has room.
2. The squares touch their word, tightest in "Medium■■□□" in the list. Use a slightly wider space.
3. "Findings" is both the label of the list on page 1 and section 3. Call the first "Findings at a glance".
4. On US Letter the example's remediation is parted from its evidence and opens page 3, two thirds of which is empty. On A4 it stays on page 2. Trimming the method by two lines may bring it back.
5. The example lists `PUT` and `DELETE` as affected and proves only `DELETE`. One sentence on the `PUT` would complete it.
6. A score of 7.25 prints as 7.3, though the description says "prints it as typed". CVSS has one decimal, so warn.
7. `sym.zws` at line 216 breaks the letter of AUTHORING, Plate 7. I found it in neither the PDF's text nor the Word file, so the harm is nil. A fixed-height box would do the same.
8. With a cover, page 1 says nothing of severity, so an executive who gets that page alone learns nothing. The `cover_page` description could say so.
9. Long organisation names leave a dangling "·" at the end of the kicker's first line (`maximal`, page 1), and the footer does the same.
10. `breaking` is copied from `meeting_minutes`. It belongs in the kit.
11. The finding's main text comes last on the form, after References, and without a label. That is the app's doing. Until it changes, the `evidence` help could say that the description goes in the box at the end.

## Two readers

**The executive with page 1** gets a clear answer from the example: one high, what it means for riders, fix it before the consoles go in. With twelve findings the list spills three rows onto page 2, which is acceptable since the worst come first. The counts are what misleads (Should 1).

**The engineer who must fix F-07** is well served once there. Getting there on paper is the trouble (Should 2), then the affected addresses (Must 2, Should 3).

## Other checks

One, twelve and forty findings paginate cleanly, with no stranded heading and no split row. A 78-line request with a 400-character header wraps and breaks across pages, with a warning. Ordering and automatic numbers were right in every render. Severity is never colour alone. The sample is fictional and defensive. Word reads as the same document, with the differences the brief lists.

## Renders looked at

In `/home/user/scratch/security_report/critic/`: example (3 pages at 110 ppi; all also at 200), blank, minimal, retest (5), a4 (3), maximal (19); my own h0, h1 (2), h12 (6), h40 (pages 1 to 5, 8, 11 and 14 to 16 of 16), hv (6), hx (2); the Word file of the example through LibreOffice (3); form-full.
