# syllabus: final review

Counts: Must fix 1, Should fix 1, Polish 2. No earlier review of this quill exists under `/home/user/reviews/` or `process/reviews/`, so nothing could be checked for coming back.

My documents are in `/home/user/scratch/final/syllabus/`.

## Must fix

1. **The running header drops characters from the course code and title when it has to be shortened.** The fault is in `kits/school`, so it reaches `lesson_plan` too.
   - `code.md`: code `BIO-210` with a long title prints "**BIO210** · INTRODUCTION TO CELL AND MOLECULAR BIOLOGY FOR NON-MAJORS…" at the head of page 2. The title on page 1 is right. With a shorter title (`code2.md`) the header prints "BIO-210".
   - `mine2.md`: "KOMP-LIT 40217/B-2 (WS)" becomes "40217/B2 (WS)".
   - `probe/ch.md`: a title "C++ & C#: it's 50% * [x] _a_ ~ 3-2 a@b $5…" loses `#`, `*`, `[`, `]`, `_`, `~`, `@`, `$`, the backquotes, `<`, `>` and the hyphen before a digit.
   - `probe/lp.md`: a lesson plan titled "Lesson 7-3: …" heads page 2 "LESSON 73: …" (that title was over its limit).
   - Cause: `_plain` in `kits/school/package/lib.typ` returns "" for any element it does not know. A probe shows `qm.ink` returns "BIO-210" as `sequence([BIO], [-], [210])`, with the hyphen an element of its own, probably a `symbol`. Handle that element, or cut from the typed string.
   - Codes with a hyphen before the number are ordinary, so a real syllabus will show a wrong code on every page after the first. No fixture covers it: `maximal`'s hyphen stands before a letter ("120-HYB").

## Should fix

1. **A blank number in a grading or grade-scale row prints as a fact.** `blankw.md`:
   - A component with no `weight` prints "0%". The others add to 100, so the total reads "100%" and nothing warns.
   - A grade with no `minimum` between A and C prints "B, below 90%", and the warning lands on the next row ("row 3 starts at 70%, row 2 at 0%") rather than on the blank.
   - AUTHORING's Schema rule 8 asks for `number?` where a written zero differs from no answer. Make both optional, print nothing for a blank and warn on that field.

## Polish

1. The help of `minimum` says "Write 0 for the lowest grade", but not what a blank does.
2. The `a4` fixture keeps month-first dates in its typed text ("collected twice: Apr 27 and Jun 1") beside the plate's "27 Apr".

## The open point: the hidden word joiner

It does not reach a copy-out. I read the addresses back in the example, `hort120`, `maximal`, two documents of mine and every `lesson_plan` reference with `pdftotext` and `pypdf`, and searched the PDFs' character maps: no U+2060, U+200B, U+00AD or U+2011. The Word files of the example, `maximal` and `mine1` hold none either. Addresses copy as typed, apart from the line break where one wraps. AUTHORING's Plate rule 7 permits `hide(sym.wj)`, so nothing needs changing. The one U+00A0 is in the term's dates ("Mar 30 – Jun 1"), which the plate writes.

## What I checked

- **Looked at**: the example, the blank, every fixture (of `hort120`, page 3 only; its first two pages were read as text in part), the form, the example's Word file, and both pages each of `mine1` and `mine2`.
- **Sums**: the example's weights add to 100; `weights_off` to 95; `mine2` to 87; 3 × 33.3 and 66.67 + 33.3 print 100% as designed.
- **Dates**: Mar 30 and Jun 1, 2027 are Tuesdays, Dec 30, 2027 a Thursday. The ten weekly rows end on Jun 1 with nine numbered weeks. The journal checks in Grading (Apr 27, Jun 1) match the schedule rows, and there are four quizzes as stated.
- **Papers**: the kit copy is identical to `kits/school/package`; provenance and the catalogue line are true. The Word limits in the brief are as I saw them, including the split Week 5 row.
- **Gate**: `npm run check -- syllabus` passes with the one expected note on `weights_off`; references `same`.
- **Unchecked**: the teaching-centre and accessibility guidance the brief cites.

## For the page-design review

- "About this course" takes two lines in the rail, so a one-line description leaves an uneven gap under it (`mine1`).
