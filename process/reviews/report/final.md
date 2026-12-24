# report: final review

Sound, except that turning off section numbers breaks the heading scale. Must fix 1, Should fix 2, Polish 2. Own documents: `/home/user/scratch/final/report/ord.md` (a barn survey, A4, author-date) and `awk.md` (four scripts, unnumbered, wide table, 60 rows, an appendix with no heading).

## Must fix

1. **Kit: headings without a number lose their size.** `kits/report/package/kit.typ:794`, in `sheet`'s heading rule, returns early, and the `return` discards the `set text(size: spec.size)` above it. The heading falls back to Typst's own size. Measured in `references/report/plain.pdf`: sections 13.2 pt, not 16; subsections 11 pt, not 12.5, so a subsection looks the same as the level below it. "References" is 13.2 pt in every report, beside 16 pt sections. Seen in my `awk.md`, and in a `{.unnumbered}` heading next to a numbered one. In a scratch copy, `return text(size: spec.size, block(..))` gave 16 and 12.5. Any kit member with an unnumbered heading is affected: `status_report`'s body headings are, and `security_report` uses the same path. The kit is frozen and this changes existing pages, so it is the supervisor's call; references need updating after it.

## Should fix

1. **Kit: a long captioned table can leave one row at the foot of a page.** `awk.md` page 2: the appendix heading, caption, table head and row 1 of 60, with rows 2 to 36 on the next page. Keep the first two or three rows with the head.
2. **The brief implies unnumbered reports look like numbered ones.** `plain` is the fixture for that layout and its reference records the wrong sizes, so `references` says `same`. Re-look at it after the kit fix.

## Polish

1. `version`'s help says "Quote it in YAML, or 1.10 is read as 1.1". A person filling the form sees that sentence and has no YAML. It does help a model.
2. Task-list items print a dash and a checkbox. The brief discloses it and the cause is the engine's.

## Checked and right

- Facts: the results table's total and three weighted means recompute (61,699; 14.30%, 5.95%, 36.6 s); equation 1 gives 36.4 rider-minutes; the appendix is in the order it says. All 18 routes of `long` agree with their tables on transfer points, transfers and range of benefit.
- Text read out of both my PDFs was as typed, including Greek, Cyrillic, Vietnamese and Icelandic. The unknown citation and the headless appendix warned at the right field. The over-wide table and long code warned with advice that applies.
- Schema: I filled it from the schema alone, with no wrong guess.
- Papers: provenance, licence files and the one extra font (STIX Two Math, used for equations) agree. The brief says it follows ISO 5966 and ANSI/NISO Z39.18 "without claiming either"; I did not check those texts.
- Word, through LibreOffice: four pages. Equations are missing there, as the brief says, for want of its Math component.
- Gate: `check` passes with the notes the brief lists; `references` says `same`.

## Looked at

My two documents, one probe read as text only (a 13-column table and an unnumbered heading), the example, blank and all seven fixtures. `a4`, `cover-a4` and six pages of `long` were viewed reduced. The form's first screen, not the rest of it.

## For the page-design review

- A short page 2 in the example, where the results table moves whole to page 3.

## Against round 1 (read after the findings above)

Nothing it lists as Must or Should has come back in what I rendered. It does not mention the heading sizes.

## The family side by side

The four examples share one masthead, strip of facts, labels and table style, and the same keys, types and order for `organization`, `prepared_for`, `issued`, `number`, `marking`, `authors` and `paper` where they have them. Left edges differ by design: the report's text block is 5.2 in, the meeting papers' 6.3 in, the status report's 6.8 in. Differences worth settling are listed in each quill's file: the header's distance from the edge, a long title in the header, and a time after midnight.
