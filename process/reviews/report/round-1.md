# report, round 1

## Verdict

Not good enough yet, but close, and the distance is specific. The page is handsome and restrained. The type scale, the figure styles, the numbering and cross-references, the contents and the running lines are all better than most published reports, and the arithmetic in the example is right. The Word file is the strongest part: real headings, footnotes, captions, repeating headers and page fields, with the same page breaks as the PDF on the example. Three faults rule out shipping. A captioned table longer than a page prints its last rows on top of each other and into the footer. The committed `maximal` reference has this baked in, and `check` passes it. A wide pipe table overprints its cells silently. The confidentiality marking is missing from the cover, although its help text says "every page". The kit is a good size and mostly obvious. A sibling written from the README alone compiled and passed `--strict` first time, but it had overprinted text and two unrelated headings numbered as peers, because the kit has no answer for a card with a title and a body. That card is the shape of at least three of the eight siblings.

Counts, quill and kit together: **Must fix 6, Should fix 18, Polish 11.**

**Is the kit ready to freeze? No.** The exact list is at the end.

---

# The quill

## Must fix

**M1. A captioned table longer than a page overprints its last rows and is not broken across pages.**
Where: `maximal` page 8 (Table 3). Valencia, Vienna and Zaragoza are printed at the same y (720.6 pt) on top of one another, touching the footer. Page 7 above it is 40% empty because the table was pushed whole. `references/report/maximal.pdf` holds the same page, and the brief claims "a 38-row table across pages".
Cause: `kits/report/package/kit.typ`, `row-count`. The engine hands the figure's body as a sequence `([ ], table(..))`, not a `table`, so `body.func() != table` returns 0 and `breakable` is always false. An uncaptioned table of the same length breaks correctly.
Tested on a scratch copy: when `row-count` looks inside a sequence for its table, a 45-row captioned table splits over two pages with its headings repeated.
Suggestion: fix that, and replace the 12-row threshold with a measured height (whole only if it is under about half the text block). Twelve rows of wrapped text can also exceed a page and would fail the same way. Regenerate the reference. Add an assertion to the fixtures or `check` that no two words share a position; the gate saw this page and passed it.

**M2. A wide pipe table overprints its cells, with no warning.**
Where: my hostile document, eight ordinary columns (identifier, description, owner, severity, status, quarter, budget, comment). "2026 Q4" and "−1,250,000.00" print through each other, and "Infrastructure" runs into "Critical".
The owner lists this as a known limit. I weigh it higher: writers and models produce seven- and eight-column pipe tables all the time, the result is illegible, and nothing says so. The 5.2 in measure makes it likelier here than in most designs. Six columns already fill the page in `long`.
Suggestion, in order: (a) let a table that does not fit the measure grow symmetrically into the 1.65 in side margins, up to about 6.9 in; (b) if it still does not fit, set it at 7.5 pt with hyphenation on and a smaller inset; (c) if it still does not fit, `qm.warn` on the body, naming HTML `widths`. At the very least do (c).

**M3. The distribution marking is not on the cover, and its description says it is.**
Where: `cover`, `cover-a4`, `long` and `maximal`, page 1. `Quill.yaml`, `marking`: "Printed at the foot of every page"; `number` makes the same claim. `kit.typ`, `sheet`, drops the whole footer on a covered page.
The cover is the page such a marking matters most on: it is what lies face up on a desk.
Suggestion: `cover` keeps the footer's marking and drops only the folio.

**M4. "References" prints as a heading over nothing when a bibliography is supplied but nothing is cited.**
Where: `plate.typ`, `if d.references != none`. Rendered and confirmed.
A model that writes the BibTeX and forgets the `[@key]` gets a stranded heading and no hint.
Suggestion: print the heading only if something is cited (`query(cite)` in a context), and `qm.warn("references", ..)` otherwise.

## Should fix

**S1. In Word, the authors on a cover touch the subtitle.**
Where: `cover.docx` page 1, "11 and 27" directly over "Priya Raman"; worse in `maximal.docx`. The kit's only space there is `v(4fr)`, which Word drops, and the byline block is `above: 0pt`.
Suggestion: give the byline (or the facts, if there is no byline) a real `above` of 4 units on top of the `fr`. Word keeps a block's spacing, and the PDF will not move visibly. A cover that is all at the top of the page is then acceptable.

**S2. The cover's subtitle is crammed under the title.**
Where: `cover` and `long` page 1. The gap is a fixed 12 pt at every title size, so at 34 pt the descender of "Route by Route" meets the italic, while the same 12 pt under the 26 pt title looks right.
Suggestion: scale it, about 0.6 of the title size. While there, stop "Routes 4, / 11 and 27" breaking badly by setting the cover subtitle a step smaller (0.45).

**S3. The label REPORT stands over "Version 1.0" when there is no report number.**
Where: `plate.typ`, `kit.fact[Report][..]`. Suggestion: label it Version when `number` is blank.

**S4. Uncaptioned tables have only paragraph spacing.**
Where: hostile page 2; the table's top rule sits a few points under the line above, and the text after it is just as close. A captioned table gets 21 pt either side.
Suggestion: `show table: set block(above:, below:)` for a table outside a figure. `data-table` has the same fault (see K6).

**S5. The body table's rules overhang the last column by 6 pt.**
Where: Table 1 and Table 2 of the example, right edge. The first column's left inset is 0 but the last column's right inset is `unit`, so numbers do not reach the end of the rule. `data-table` sets it to 0, so the two kinds of table differ although the README says they match.
Suggestion: a zero right inset on the last column in `sheet` too.

**S6. Two-tier table headers lose the header rule.**
Where: `maximal` page 9, Table 4. "Likelihood" and "Impact" print in regular weight over a hairline, while "Risk" and "What we will do" are semibold. The style is keyed on `y == 0` and `y == 1`, so only a one-row header gets it.
Suggestion: style `table.header`'s cells and rule below the header, however many rows it has.

**S7. A numbered heading that wraps does not hang.**
Where: `maximal` page 3, "1 Background and the question we were asked to / answer"; hostile 1.1. The second line falls under the number.
Suggestion: a hanging indent of the number's width plus the gap. Check that Word follows.

**S8. A heading can be stranded when its paragraph carries a footnote.**
Where: hostile document on A4, page 1. "Fourth" and "Fifth level" end the page and their text opens page 2. With the two footnotes removed the paragraph stays with its headings. `sticky` does not see the note's height.
Suggestion: probably the layout engine's; try a small `breakable: false` or a minimum-space guard on headings. If it cannot be prevented, record it in the brief and report it upstream.

**S9. Inline code is too small for the text around it.**
Where: `maximal` pages 4 and 9 (`seen`, `ledgerctl status`). It is 8.5 pt inside 11 pt serif, so it reads as a different voice speaking quietly.
Suggestion: 0.86 em inline (about 9.5 pt) and keep 8.5 pt for blocks.

**S10. Justification is a little coarse at this measure.**
Where: example page 1, first line of the summary ("For eight weeks in autumn 2026, buses…"); page 2, "Each pilot bus compares its own…"; `maximal` page 9, "where it can:". There are no true rivers. Hyphenation is rare and good, and page widows and orphans are controlled.
Suggestion: `par(justification-limits: ..)` with a small tracking allowance (±0.01 to 0.02 em) evens these lines at no cost. Raise the runt cost so that "held." (page 1, last line of the paragraph) does not stand alone.

**S11. Over-wide display equations run into the margin and the number.**
Known limit, and correctly recorded. My eight-term equation just fits at 5.2 in, so an ordinary one is safe and this is not a blocker.
Suggestion: in a `layout`, measure the equation and scale it to fit down to about 80%, then `qm.warn`.

**S12. `affiliation` holds job titles.**
Where: `Quill.yaml`, `authors`. Every example is a role ("Director of Engineering"), while the key says organisation, so a model filling from the schema will differ from the example.
Suggestion: name it `role` ("Their role, team or organisation") and use `role` across the kit's bylines and attendees, or make the examples affiliations.

## Polish

- **P1.** The example mixes conventions: "November 20, 2026" and "Harbor" beside "8 September to 31 October" and "4 November". Choose the American form throughout; the paper is US Letter.
- **P2.** The example's listing uses `timedelta.seconds`, which is never negative: a bus ten seconds early has `delay.seconds == 86390` and so never holds. Readers of an engineering exemplar will notice. Use `.total_seconds()`.
- **P3.** Table 1's caption wraps to leave "October." alone on a line. Shorten it, and balance caption lines.
- **P4.** Items in a list of multi-line entries run together (example pages 3 and 4), since item spacing equals leading. Add about 3 pt.
- **P5.** `[@..]` in the sentence with the numeric style gives "R. Hadley and K. Osei [2]". IEEE prose uses surnames; if the style cannot be changed, tell the writer to use `[@key]` after the name.
- **P6.** The middle dot in an author's detail strands at a line end or start (`maximal` page 1, "· dimitra.papadopoulou@…"). When role and email do not fit on one line, break between them and drop the dot.
- **P7.** `quote.attribution` is styled in `sheet`, but nothing in Markdown produces one, so "— Operator, Route 11…" prints as body text. Style a last paragraph that opens with an em dash, or remove the branch.
- **P8.** A single unbroken title word longer than the measure runs off the page. Contrived in English, less so in German: allow hyphenation in the title only when it does not fit. Have `cover`'s `fits` test width as well as height.
- **P9.** The maximal fixture's Figure 1 is captioned "Share of order lines by depot" over a chart of transit stops. The brief points at `/home/user/feedback/..`, a path nobody else has.
- **P10.** The task-list dash beside the box is minor in print and is the engine's. The upstream report is enough; do not work around it.
- **P11.** A lead-in is parted from what it introduces. On `cover-a4`, page 3 ends "net of the rider-time it costs:" with the equation at the top of page 4, and page 4 ends "Three limits on these results should be kept in view:" with the list on page 5. Try making the last line of a paragraph sticky when a display equation or a list follows; if that costs too much, accept it.

## What was checked and is sound

Arithmetic: Table 1's total and both weighted shares, the 36 rider-minutes, and the maximal costs. Blank form: "Report" and the issue date only. Minimal: one page, no page number. A4 and US Letter hold the same measure. Contents numbers and page numbers are right. Tables under a page stay whole, and the white space that leaves in `long` is an acceptable price. The form is well ordered, its labels and help are clear, and the authors table is usable. Provenance and font licences are complete. The plate reads top to bottom with no dead code.

---

# The kit

The API is about the right size and the names are obvious: 18 functions, of which a sibling needs a dozen. `sheet`, `title-block`/`cover`, `facts` and `data-table` are well factored. `lib.typ` as an explicit list is good practice. The README's own plate, pasted verbatim beside a schema I wrote from its field list, passes `--strict` and looks finished. `data-table` breaks and repeats its headings correctly over 28 rows.

I then wrote meeting minutes from the README alone (`/home/user/scratch/report/critic/sib/minutes`): attendees, a computed summary table with severity pills, and agenda-item cards each with facts, a body, a decision callout and an action table. It passed `--strict` first time and was wrong on the page in the ways below.

## Must fix

**K1. There is no part for a card with a title and a body, and the obvious composition is wrong.**
The natural code is `heading(level: 2, qm.ink(card, "topic"))` followed by `kit.sections(card body)`. `sections` always promotes the body's highest heading to level 2, so a sub-heading inside agenda item 1 prints as section 2, a peer of the item ("1 Pilot results", then "2 Concerns raised"). The README does not say how to write a numbered heading from a field at all: `plain-heading` is unnumbered.
Needed by: meeting_minutes, meeting_agenda, security_report, incident_postmortem, and probably statement_of_work.
Suggestion: `sections(body, under: 1)`, where `under` is the level the body sits beneath (2 makes its headings level 3), and `section(title, body, facts: none, numbered: auto)`, which prints the heading, an optional facts strip kept with it, and the body beneath. Then show a card loop in the README.

**K2. `fact` and `byline` overprint their neighbours when used on their own.**
`#kit.fact[Apologies][..]` after a `byline` prints its label over the last name, and the next paragraph over its value. Both parts are bare blocks with 0 pt above and below and no enclosing block. The README offers `fact` as "a label over its value" with no hint that it only works inside `facts`, and the only sign is in the render.
Suggestion: wrap each in one block with the kit's normal spacing, and let `facts` and the openings zero it. Do the same for any other part that relies on its caller for space.

**K3. The long-table fault (M1) and the wide-table fault (M2) are the kit's**, so every sibling with a Markdown body inherits them. They are counted once, above.

## Should fix

**K4. Money.** It belongs in the report kit as a formatter only, with the billing kit's signature and behaviour exactly: `money(x, currency: "USD", style: "en", exact: false, symbol: true)`, `round-money`, and the `currencies` table. Copy them as their own file, `package/money.typ`, byte-identical to a file the billing kit is split to use, and let the kits script or `check` fail when the two differ. Two hand-written versions would drift on rounding and on minus signs. Do not bring over `sums`, `sum-rows` or `totals`: `data-table`'s `foot` already draws a total. Allow `foot` to take several rows, because a proposal needs subtotal, tax and total. Without this, a number prints as `1284500.5`.

**K5. Signatures.** A `signatures(..parties)` part belongs in the report kit: two signing columns, each with name, title, organisation, a rule to sign on and a rule for the date, kept whole and never alone on a page. It is not the letter kit's `sign-off`, which is one person closing a letter. Rules must print when the name is blank, so it is the kit's one deliberate exception to blank safety and must be documented as such. Build it now: `project_proposal` and `statement_of_work` would otherwise write two. The agreements can take the shape later, not the code.

**K6. `data-table` has no space around it** beyond a paragraph's, so it sits tight under the sentence before it. The same fix as S4.

**K7. No date patterns.** The README's sample prints "20 November 2026", `report` prints "November 20, 2026", and table dates are typed out as a raw pattern each time. Eight authors will produce several formats. Add `dates` (`long`, `short`, `row`), as the billing kit has.

**K8. "Every part is blank-safe" is not quite true, and the README should say where it stops.** A blank `number` is `0`, so `fact[Budget][#qm.ink(..)]` prints a budget of 0. The blank form carries one empty card, so a summary table computed over cards draws a row reading "1 … 0" and a total under it. Say that numbers need a guard or `number?`, and have `data-table` or a documented filter leave out empty cards.

**K9. The README does not tell a sibling how to start.** The billing README has "Starting a sibling", field keys to share, a full cast and a complete schema with its plate. This one has a plate without its `Quill.yaml`, and `kit.yaml` names two organisations and nothing else. The three people, their roles, the client's contact, the pilot's dates and results, and the `BW-TR-…` number series exist only inside the report. Eight authors who cannot ask will invent eight casts. Put the cast in `kit.yaml`, list the shared keys (`title`, `organization`, `prepared_for`, `issued`, `number`, `version`, `status`, `marking`, `authors`, `paper`) with their descriptions, and print the sample's schema.

**K10 (counted with S5).** The body-table and `data-table` right insets must agree before siblings mix the two on a page.

## Enough as it is

Severity needs no part: `pill` with a colour map, as the README shows, reads well and survives black and white. A computed summary table works through `column`. A timeline is a `data-table` with a time column. Reviewers are a `byline` whose detail holds a pill, or a `data-table`. Do not add components for these.

`appendices(numbered:)` repeats what `sheet(numbered:)` was already told; reading it from the theme state would remove one way to be inconsistent. Not worth holding a freeze.

---

# Freeze?

**No.** These must change first, because each alters what siblings call or what every sibling prints:

1. `row-count` fixed so that a captioned table breaks across pages, on a height threshold (M1).
2. Wide pipe tables: never a silent overprint (M2).
3. `sections(body, under:)` and a titled `section` part, with a card loop in the README (K1).
4. `fact` and `byline` safe standing alone (K2).
5. `cover` prints the marking (M3), and has real space above the byline for Word (S1).
6. `money`, `round-money` and `currencies` with the billing kit's signature; `foot` taking several rows (K4).
7. `signatures` (K5).
8. `dates` (K7), and the shared cast, the shared keys and the sample's schema in the README (K8, K9).
9. Table insets, header rule and spacing settled once for both kinds of table (S4, S5, S6, K6).

Everything else can change after the freeze without touching a sibling's plate. After these, the kit is ready; a second sibling written from the new README should be the test.

---

# Renders looked at

All under `/home/user/scratch/report/critic/`.

- Example at 200 ppi (4 pages); example Word through LibreOffice (4). Editor form, both screenshots.
- `cover` (6), `cover-a4` (6), `a4` (4), `long` (12), `maximal` (13; pages 1, 8 and 9 also full size), `minimal`, `plain` (5), blank.
- Word: `cover` (6), `long` (12), `maximal` (13). `document.xml` of the example, `cover` and `long` read for headings, breaks, table headers and fields. LibreOffice here draws no equations; they are present in the file.
- Hostile: `hostile.md` (5 pages, cover, US Letter), `h2.md` (2, A4, unnumbered, author-date), `h3.md` (2, footnotes removed), `rf.md` (uncited reference), `diag/cap.md` and `diag/nocap.md` (45-row table captioned and not, with and without the trial fix).
- Siblings from the README: `sib/readme` (its sample, example and blank), `sib/minutes` (example, blank, and `many.md`, 4 pages), and both in Word.
