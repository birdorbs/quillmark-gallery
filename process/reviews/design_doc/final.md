# design_doc: final review

Must fix 2 (both in the kit), should fix 3, polish 6. Gate: `check` passes, `references` same. Documents named below are in `/home/user/scratch/final/design_doc/` (`ordinary.md`, `awkward.md`) and `/home/user/scratch/final/eng/run2/` or `eng/p/` (the rest).

## Must fix

1. **KIT. A long name beside a long address stops the render** with `unknown variable: unbroken` (`report-kit/kit.typ:366`; the name is defined at 621, below its use). `awkward.md`, and `Konstantina Papadopoulou-Anagnostopoulou` with a 72-character address. The `wide` fixture was meant to cover this and stops one step short: its names wrap, so the branch that fails never runs. Details and the fix tried: security_report/final.md, must fix 1.
2. **KIT. An address with an apostrophe prints changed.** `quot-design_doc.md`: `siobhan.o'brien@x.example` prints, and copies out, as `siobhan.o’brien@x.example`. Turn smart quotes off for the address in `byline`.

## Should fix

1. **An alternative without a title joins the one before it.** `alt.md`: under "3.1 Buy it" stand "A shop sells one", "Why not: Too dear", and then "Build it by hand", "Why not: Too slow", as though all four were about buying. No warning. In `awkward.md` the whole text of the second card stands under the title of the first. Print "Untitled alternative" and warn at `title`, as security_report does for a finding.
2. **Rows left empty print as empty rows.** `dd-empty.md`, what a pressed "+ Add" leaves: a blank row in Risks, a stage numbered 1 with nothing beside it, a question that says only "Unassigned", and G2 with no goal. A row with a severity, a date or an owner but no text prints the same way without a warning (`alt.md`). incident_postmortem already drops an action with no text and warns.
3. **An author without a name is dropped in silence** (`nameless-design_doc.md`: role and address given). The reviewers of this same quill print the role in the name's place and warn.

## Polish

1. The dates of the reviews never show a year. `alt.md`: created December 20, 2025, reviews "Jan 5" and "Dec 22". incident_postmortem adds the year to its due dates where one falls outside the year of issue; use the same rule, for "Answer by" too.
2. A writer's own link is replaced where its words are a goal's number: `[G2](https://x.example)` goes to the goal, and the address is lost from the PDF (`alt.md`). Rare. The brief owns up to stray links on "G1", but not to this.
3. KIT. A task list shows a dash and a box on each row (`awkward.md`, 2.1).
4. KIT. Contents that run over a page draw their closing rule at the foot of the first page too (`maximal`, page 2).
5. `maximal`: the strip of facts wraps and leaves Created alone on a second row. incident_postmortem gives its strip fixed columns.
6. The goals and the design of the example are seen from one alternative only. By AUTHORING, Showcase, a document with three would show the quill better.

## Where the form misled me

Nowhere. The ordinary document went in right the first time from the help alone.

## Checked

- **The example's figures.** 6.6 − 5.8 is 0.8 points; October 2026 has 22 weekdays; four and six transfer points are ten; work starts January 11, shadow mode January 18 (a Monday), March 14, 2027 is a Sunday; two of four approved. 14.3% and 6.0% agree with the kit's cast.
- **`maximal`.** 15 + 0.2 + 5 + 6 is 26.2 s; 52 minutes in three years is 99.997%; 4 of 12 approved.
- Order of the risks, the numbers of sections, tables, listings and equations, and the references to them: right in every render, twenty risks and twelve reviewers included.
- **Pages.** The example, the blank, all fixtures and my documents: no overlap; only the 117-character drawing goes past the margin, by design and with a warning. No invisible characters but the soft hyphen Typst puts where it hyphenates a word in a long German title.
- **Round 1.** Nothing it lists as must or should has come back.
- Provenance is complete. STIX Two Math is shipped and used. The catalogue's description is true.

## For the page-design review

**The three first pages side by side.** Title, byline, strip, summary and section headings share one place, size and spacing. They differ in:

- dates: "December 8, 2026" in security_report, "Dec 7, 2026" in the other two;
- severity: words and squares in security_report, a pill with a word under it in incident_postmortem, a pill alone here;
- the summary: under the counts, under the bars, straight under the strip. Each has its reason.
- the quotation's rule is a hairline so pale that it is lost in print.
