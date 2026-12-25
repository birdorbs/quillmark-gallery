# Design document

## The document's job

A design document asks a few busy engineers for a decision before the code exists. Its writer is the engineer who will build the thing, or an AI agent that has read the code and been asked to propose a change. Its reader has ten minutes and three questions: what am I being asked to accept, what else was considered, and what is not settled yet. After the decision the document has a second reader, someone who meets the system two years later and wants to know why it is the way it is. For them the status, the alternatives and a pointer to whatever replaced it matter most.

## Convention

No standard governs it. The parts follow what engineering teams' public RFC and design-document processes have in common, as the Fuchsia project's published RFC template and *The Pragmatic Engineer*'s collection of companies' RFC and design-document templates show them. The template is one small table of facts over a single column of headed text, with no decoration. Taken from it: the status, the reviewers and the dates in a table at the head, and nothing on the page but headings, text and tables. The parts are: a header with authors, status, dates and reviewers; summary; context; goals and non-goals; the design; alternatives considered; risks; rollout; open questions. No organisation's template was used.

The order on the page is fixed by the plate, and the plate writes and numbers the section headings. So every document from one team has its alternatives in the same place, a model cannot forget what a section is called, and a reviewer can cite "section 3.2".

## What is typed and what is prose

The rule: a part is typed where the page does something with the structure, and Markdown where it would only sit in a box.

| Part | Form | Why |
| --- | --- | --- |
| Reviewers | rows of `name`, `role`, `state`, `reviewed`, `note` | The plate counts the approvals, and the state is an enum, so a script can fill it from a pull request. `note` is what a reviewer wants changed, since "Changes requested" alone does not say what blocks the decision. |
| Status | enum, with `review_by` and `superseded_by` beside it | The page changes with it: a deadline while in review, a notice when superseded. |
| Summary, context | `richtext` of blocks | Prose, but each has a fixed place before the goals, so it cannot be part of the body. |
| Goals, non-goals | arrays of `richtext` | Numbered G1 and N1 by the plate, so that the rest of the text can say "this fails G2". That is the one thing structure adds here. |
| The design | the body | Every design has its own shape. Nothing about it is typed. |
| Alternatives | cards of `title`, `why_not` and a body | Each has a title and prose, which makes it a card. The reason it lost is a field of its own, because that is what is missing from most design documents and what readers look for later. |
| Risks | rows of `risk`, `severity`, `mitigation` | A table, sorted by the plate. |
| Rollout | rows of `stage`, `starts`, `done_when`; `rollback` beside them | Stages have an order, a date and a gate. Rollback is a field so that a writer is asked for it. |
| Open questions | rows of `question`, `owner`, `due` | A question without an owner and a date stays open. |
| Security, privacy, observability, cost | headings in the body | Relevant to some designs only. A field for each would be blank in most documents. |

## Other decisions

- **`status` is a plain enum, not one with variants.** Variants would tie `review_by` and `superseded_by` to their choice, at the cost of a nested `status.value` and a `oneOf` in the JSON Schema. The kit's other quills hold `status` as a string, and a script that accepts a document should write one word. The plate prints each companion field only where it applies and warns where they disagree.
- **`review_by`, not `due`.** `due` in this kit is an action's date.
- **`issued` is titled Created.** It is the kit's key for a document's own date. A design document is revised for weeks, so `updated` stands beside it.
- **A reviewer may be a role.** A team is often asked before a person is named. The page prints the role where the name would stand, counts the row and warns. A row that says nothing but an answer is counted too, so an objection is never lost from the tally.
- **An author may be a role too**, in the same way.
- **No `email` for a reviewer.** Reviewers need no contact line, and the table has no room for one. The other two keys agree with the kit.
- **`severity` for a risk is one judgement**, high, medium or low, not a likelihood and an impact. Two scales invite false precision, and the table has room for one.
- **No `numbered_sections` or `cover_page`.** Reviewers cite sections by number, and a cover on a document written to be decided puts the decision on page 2.
- **No `references`.** Design documents link. Footnotes and links in the body do the work.
- **No decision field.** Whoever accepts or rejects a document says why in the summary, where the next reader looks first.

## What the plate computes

A row that is empty prints nothing, and one that has an owner, a date or a severity but not its main text is left out with a warning. An alternative with no title prints as "Untitled alternative", so that it does not run into the one before. The dates of the reviews and the day to answer by take their year where one falls outside the year of issue.

The approval count; section, table, listing, figure and equation numbers; the G and N numbers; the risks in order of severity; the stage numbers. A table column that no row fills in is left out, except the owner of a question, which prints "Unassigned".

"G4" or "N1" in the text after the goals is a link to that goal, where the document has one of that number; in code it stays as typed. A design that names something else G1, such as the Java collector, and also has goals gets a link it did not ask for, which is the price. A writer's own link whose words are a goal's number leads to the goal, and its address is lost.

It warns when a document is accepted while a reviewer has not approved, when a superseded one names no replacement, when a replacement is named for one that is not superseded, when a review has no name, when an alternative has no title or does not say why it lost, when the document was updated before it was created, when a block is written in Mermaid, which is not drawn, and when a top heading of the body is one the page prints itself, such as "Alternatives considered" or "Risks", naming the field its text belongs in.

## Design

The kit's sans face throughout, as an engineering team's own documents are set, in black, with navy for links and references alone.

The decision stands at the head and the argument under it. The first page answers the reviewer's questions in reading order: a table of status, dates, how many have approved and by when to answer; the summary, which says what is being decided; who said what. The facts already carry the tally, so the table of names loses nothing by standing after the summary, and twelve names do not push the summary off the page. More than three authors are named on a line under the title and listed with their roles and addresses at the end, for the same reason.

Goals and non-goals are lists numbered G1 to G4 and N1, N2 in bold. The reason against each alternative opens with **Why not.** in bold, and the way back with **To roll back.**, so a reader who skims finds both. A short table keeps to one page, and the way back stays with the stages it undoes. A superseded document says so in a sentence between the facts and the summary.

Status, review and severity are words. "Changes requested" is bold and a dark brown and a high risk bold and a dark red, since those are what the author must act on; the rest are in the ink.

The blank is a **document**: the words "Design document" and today's date.

## The example

A design for the project the kit's cast is working on: ten transfer points make chains of holds possible, which the pilot could not show, and a budget limits them. It is in review with one reviewer asking for changes, since that is the state in which most people read a design document. It holds a diagram drawn in text, an equation, a table, a listing and the references to them. The diagram is text because an example cannot carry an image. An example holds one card of each kind, so it shows one alternative; `showcase.md` shows three and `maximal` five.

`showcase.md` is the same design as its author would send it out, with the publisher's logo and a drawn figure in the context: one late bus, and what it does to the next three with the budget and without. The figure stands on the first page because it makes the whole argument. `images/chain.png` was drawn for the gallery in the kit's sans, its navy and a grey, at the width of the text, and its 214 seconds are the longest chain of the replay in the design's own table.

## Fixtures

| Fixture | Shows |
| --- | --- |
| `minimal` | A title, one author, one goal and two paragraphs |
| `maximal` | Every field near its bound: eight authors, twelve reviewers, one with a long note, twelve goals, five alternatives, contents, code, a six-column table, a quotation, a footnote, four heading levels |
| `a4` | The example on A4 |
| `superseded` | The notice, non-goals without goals, a risk with no severity, a rollback without stages, an alternative without a body, no document number |
| `wide` | Diagrams of 85 and 117 characters, code and a log that wrap, a run with no space in it, a long name beside a long address, one too long to share a line with its address, whose apostrophe stays straight, a reviewer who is only a role |

`wide` prints its warnings on every run of the gate: they are what it shows.

## What Word cannot hold

Checked through LibreOffice. A drawing wider than the text block wraps, as Word holds it to the margins. The lists keep their G and N numbers, and the tables are Word tables. Semibold becomes bold. Equations are in the file as Word's own; LibreOffice without its Math component leaves them out.

## Fields no click reaches

`table_of_contents` and `paper` switch the layout and print nothing. This and the warnings of `wide` are all that `npm run check -- design_doc` prints.
