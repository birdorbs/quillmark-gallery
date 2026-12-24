# design_doc, round 1

**Verdict.** The structure is right and a model fills it correctly first time: from the schema alone I wrote a six-page design with no schema error and no wrong field, and the page's numbering, "Why not" blocks and G/N marks served it well. It is not ready to ship. The approval count can be false, and the part engineers care about most, the diagrams and code in the design, is mangled or cut off with no warning. The first page tells a busy reviewer the state of the decision at once, but makes them read a table of names before it tells them what is being decided.

## Must fix

1. **A reviewer without a name vanishes, and the count then lies.** `plate.typ:32` drops rows with a blank `name`. With one approved person and a row `{role: Security team, state: changes_requested}`, the page prints "1 of 1 approved", the objection is nowhere, the "accepted but not every reviewer approved" warning (line 66) stays silent, and `render` reports nothing. Naming a team by role is an ordinary thing to do. Keep every row that holds a name or a role (print the role in the name column if the name is blank), count those, and warn at the row for the missing name. Repro: `scratch/design_doc/critic/host.md`.

2. **Diagrams and wide code break silently.** A code block holds about 70 characters. Three results, none with a warning:
   - An ASCII architecture diagram 85 columns wide, which is what an agent draws when asked for a design, wraps line by line into nonsense (`naive-2.png`, §3.1).
   - Wrapped code restarts at column 0 with no continuation mark. The quill's own `maximal` fixture shows it in Python (p. 5, `term=lease.term …`), where indentation is meaning; SQL does the same in `naive-3.png`.
   - A line with no space in it, such as a token, a hash or a long URL, runs out of the grey box and off the paper, where it is lost (`host-1.png`, 100 characters). An 80-character unbroken word in prose runs into the margin too.

   The kit is frozen, but tables already have "shrinks, then warns", and code needs the same behind a new parameter: shrink to about 7 pt, then wrap with a hanging indent, break unbroken runs, and `qm.warn` at `$body`. At the least, warn from the plate, and say in the body description: "Keep code and text diagrams to 70 characters a line."

## Should fix

1. **The summary comes too late on page 1.** `plate.typ:79-87`: title, authors, fact strip, reviewer table, then summary. With 4 reviewers the summary starts about 45% down; with a three-line title and 3 reviewers, 55%; in `maximal` it is on page 2 behind twelve names. The strip already says "2 of 4 approved / Answer by Dec 18". The brief says the reader's first question is "what am I being asked to accept". Print the summary straight under the strip and the reviewer table after it, and update the description of `summary` ("Printed under the reviewers").

2. **"Changes requested" does not say what.** Wen's amber pill on page 1 of the example is the one thing blocking the decision, and nothing in the document says what she asked for. Add an optional `note` to a reviewer, printed under the name or role, and fill it in the example. If the owner rejects the field, the example should at least tie her to the retention question in §7.

3. **Only the heading "Design" is caught in the body.** (`plate.typ:109`) A body with "## Alternatives considered" prints it as 2.2 and again as section 3, with no warning (`host-1/2.png`). An agent converting an existing document will do exactly that with Context, Goals, Risks, Rollout and Open questions. Warn for each heading the plate owns, naming the field it belongs in.

4. **Rollback parts from its table.** In my document "To roll back" opens page 6 alone while the stages it undoes are on page 5 (`naive-5/6.png`). Keep the last rollout row with it, or keep the callout with a short table.

5. **One stranded risk row on A4.** The shipped `a4` fixture, the example itself, puts a single row under a repeated heading at the top of page 4. Keep a table of up to four or five rows whole; the space exists on page 4.

6. **No word about figures or Mermaid.** A ```` ```mermaid ```` block prints as its source, in silence. Agents write Mermaid by default. Say in the body description that Mermaid is not drawn and that a diagram is an image file or a text diagram; a warning for the `mermaid` language would be better still.

## Polish

1. **Due dates in two figure styles.** On page 4 "Starts" uses proportional figures and "Due" uses tabular, which opens visible gaps ("Dec 18, 2026"). The page-1 Date column has it too. Use left-aligned dates in both tables.
2. **An alternative without `why_not` passes in silence**, though the brief calls it the thing most documents lack (`maximal` 4.4, "Let the consoles decide"). Warn at the field.
3. **An unowned question prints a blank.** The schema says the blank means nobody has it; the reader cannot tell that from an omission. Print "Unassigned" in the muted colour where the column shows.
4. **`updated` before `issued` prints as typed** ("Created Dec 30, Updated Dec 1"). Warn.
5. **The Severity column of Risks stays when no row fills it,** as does Mitigation, while other tables drop empty columns (`plate.typ:124-126`). Use the same rule.
6. **G4 in running text is not a link**, and prints with an old-style figure where the mark has a lining one. A link would repay the numbering. If it is not possible, record it in the brief.
7. **The example shows no figure** and only one alternative. The second is an engine limit, as the brief says. The gallery page would sell the quill better with a small diagram in the design, once Must fix 2 is settled.

## What holds

Approval count, G/N numbering, risk order, stage numbers, equation, table and listing references are right on the example. The example's figures agree with each other (6.6% − 5.8% = 0.8 points; January 11 start, January 18 stage). Blank, minimal and superseded pages are sound. Word keeps the page breaks and structure; LibreOffice drops the equations, as the brief says. The form reads in a sensible order with clear labels. Provenance is complete and the math font's licence is there. The gate passes with the one documented note.

## Renders looked at

At 110 ppi, every page: example (4), blank, `minimal`, `maximal` (9), `a4` (4), `superseded` (2), my schema-only document `naive` (6), hostile `host` (2) and `rej` (1). At 200 ppi: example, 4 pages. Word through LibreOffice (4). Form, full length. All in `/home/user/scratch/design_doc/critic/`.
