# statement_of_work, round 1

**Verdict: not ready.** The example is sober, exact and handsome, and the milestone check is the right idea: 26,880 + 25,500 + 23,500 + 28,000 + 12,000 = 115,880, and the dates follow from the ten-day periods. But the fixed sentences were tested mostly in combinations that flatter them. Ordinary choices print contradictions: "subject to" an agreement that this document overrides, "Accepted when" above "acceptance is not required", a paragraph on deliverables under "Not included", and "Total, equal to the fee: $0" against a fee of $9,000. In a document whose only job is to be exact, each of these is a dispute. `npm run check` passes; its four notes are the ones `unsettled` is meant to show.

Line numbers are in `quills/statement_of_work/0.1.0/`. I read as a careful layman for each side, not as counsel.

## Must fix (6)

1. **"Subject to the terms of" contradicts "this Statement of Work prevails".** `plate.typ` 126, `h-nodeliv` and `maximal` page 1. "Subject to" already means the agreement wins; the next sentence says the opposite when `prevails` is `statement_of_work`. Either side can quote its half. Print "made under the X" with no "subject to", and let the `prevails` sentence alone set the order. With `prevails` blank, "subject to" also settles silently the question the form is warning is open.
2. **"Total, equal to the fee" is printed when it is false.** `plate.typ` 22, 188, `h-contra`. Fixed fee $9,000, two milestones with no amounts: the foot reads "Total, equal to the fee $0". `gap` is 0 whenever there are no sums. It also says "equal" where the priced milestones reach the fee but another milestone still shows a dash. Claim equality only when every milestone has an amount; otherwise show the shortfall or "2 milestones have no amount yet".
3. **Following the help text puts a stray clause under the wrong heading.** `plate.typ` 164, `Quill.yaml` 120. The help says: if nothing is handed over, leave deliverables empty and choose not required. The page then prints "Deliverables are complete when Provider delivers them..." with no Deliverables section, so it lands as the closing paragraph of "3 Not included" (`h-nodeliv`), or of Services. Print it only when there are deliverables.
4. **"Accepted when" beside "Customer's acceptance is not required".** `plate.typ` 156, 164, `h-contra`. Fill the tests and choose `not_required` and the table says the app is accepted when it runs thirty days without a fault, while the sentence below says it is complete on delivery. Customer relies on the first, Provider on the second. Head the column "Requirements" (the shared key's own word) under `not_required`, and say what happens if a deliverable does not meet them.
5. **Hourly or monthly fees with milestones state two prices.** `plate.typ` 175-191; the owner's own `standalone` page 2. "Customer pays Provider £72.50 an hour, up to £9,000.00" is followed by £4,500 due at the end of April and of May, "Total £9,000.00". If Provider works 60 hours, is £4,350 owed or £9,000? With monthly fees, `h-nodeliv` prints "$6,000 a month" over a milestone of $4,000 with no warning at all. The sentence never says what the table is. Either allow milestones only with `fixed` and `other`, warning elsewhere, or print what they are ("The milestones are payments on account of the hours worked"), and fix the fixture.
6. **The hourly rate is silently rounded in the contract.** `plate.typ` 25, 27-33. 72.505 prints "$72.51 an hour" (`h-notest`), and JPY 8,500.5 prints "¥8,501". The money kit has `exact: true` for unit rates and `project_proposal` uses it. Use it for `rate`, and keep whole amounts whole: one fractional rate also turns the limit into "$5,000.00".

## Should fix (12)

1. **An unsettled contract still offers lines to sign.** `plate.typ` 137, 233-247. "Settle that before signing" is on page 1 and a complete signature block on page 2, with nothing beside it (`unsettled`, `h-nofee`). Repeat the notice above the signatures, or withhold them until `governed_by` is chosen.
2. **"Which test above it fails" when there is no test.** `plate.typ` 162. In `h-notest` there is no such column; in `unsettled`, D1 has none. Read by Provider, a deliverable with no test can never be rejected. Read by Customer, the right to reject is empty. Vary the sentence: "saying what is wrong with it".
3. **The currency code disappears for `other` fees and for no fee.** `plate.typ` 114. `h-other` (CAD) and `h-nofee` (SGD) print "$3,000" and never name the currency. The `currency` help promises its code "beside the fee". Print it in the Amount heading or in the total row whenever milestones print.
4. **"Days" are undefined, and the example mixes kinds.** The acceptance and payment sentences say "days"; the example's Changes say "five working days". A lawyer will ask at once. Print "calendar days", or define it once.
5. **The resubmission period has no start on the page.** `Quill.yaml`'s help says it counts from the customer's notice; the sentence says only "has 10 days to correct it". Add "from that notice". Nor is there any end: rejection and correction can repeat for ever. Say so in the help so a writer can add a limit in Other terms.
6. **Assumptions have no effect on the page.** The help says a wrong assumption "is a reason to use the change procedure", but the document never does. A bare list leaves both sides arguing about its force. Print one lead sentence ("The fee and the dates rest on these. If one proves wrong, either side may ask for a change under Section 8."), with the reference only where Changes prints.
7. **A document that stands alone is not warned about change control.** The checks at `plate.typ` 44-49 cover the body and the governing law. With no master agreement and `change_control` blank, nothing says how to change it. Warn as well. The body warning is also met by any single word (`h-other`, "Text."); that is a fair limit, but the brief should admit it.
8. **"Print Name" no longer matches `services_agreement`.** `Quill.yaml` 363, 398 against "Signer's Name" there; the brief claims the same key, title and type. "Signer's Name" is better. Other differences to align or explain: `currency` defaults to USD here and has no default there, which matters in a contract; `services` takes 6,000 characters against 3,000 and `deliverables` 30 rows against 20, so a long one here will not move there. `effective`, `sow_term`, `fees`, `acceptance`, `payment_days` and the parties' keys do match.
9. **Moved data prints badly in Responsibilities.** `services_agreement` tells its writer to write whole sentences or "None". Here they become "Customer will: 1. None" and "Customer will: 1. Customer will lend..." (`h-other`). The brief promises that a first statement of work "moves here". Drop a lone "None", and either head the lists "Customer" and "Provider" so both forms read, or state in the brief that these fields need rewriting.
10. **`acceptance` left blank is silent.** With tests filled in and no choice made, the table says "Accepted when" and nothing says who decides, by when, or whether silence counts. `governed_by` gets a notice and a warning; this deserves at least the warning. The same goes for `fees` left blank under a table of milestones (`h-nofee`).
11. **The example is loose where it should teach precision.** "Monthly results reports after the one listed as D4": D4 is one report on two weeks, not a monthly one. "Replace failed consoles for two years" beside "Replacement of a console damaged after Customer has accepted it" invites the question of who decides failed or damaged; say "that fail in normal use". D1's "42 buses each show and clear a test hold" is a good test, D2's "eight sessions held" is another; bring the rest up to them.
12. **An invisible character on the page.** `plate.typ` 26: the rule to complete by hand holds a `sym.zws`. AUTHORING Plate 7 forbids any zero-width space from a plate, since it copies out with the sentence. Give the box a height instead.

## Polish (6)

1. The signature columns do not say which party is Customer and which Provider; the reader must go back to page 1. "Customer: Lakeshore Transit Authority" would settle it, and helps when signatures land alone on the last page (`standalone`, `maximal`, and all six of my documents).
2. "Before taxes" never says who pays them. "Customer also pays any sales tax or VAT due" is what most writers mean; at least the `expenses` help could prompt for it.
3. "Where it and this Statement of Work disagree" has an awkward "it". "Where the two disagree" is shorter.
4. No warning when `effective` is after the work starts (`h-yen`: effective June 1, work from February 1), though dates outside the term are warned about elsewhere.
5. A limit on hourly fees says "up to $5,000" but not what follows when it is reached: does Provider finish the work or stop? Prompt for it in the `limit` help.
6. Two-line names and titles crowd the caption above them in the signature block (`maximal` page 19, `h-yen` page 2). That is the frozen kit's `signatures`; report it there.

## What holds up

"Stands alone ... replaces anything they said or wrote about it before" sits correctly with the example's wording on the proposal and with the governing law strip. "Effective when the last of them signs" is right. Reversed term dates print in order and warn. The mismatch rows in `unsettled` (1,750 against 2,000, "Not yet in any milestone $250") are exemplary. Milestones, tables and lists break cleanly over the 19 pages of `maximal`.

## Form

Clear: `governed_by`, `acceptance` and `fees` open their own fields, and milestones are a proper table. The parties and the SOW Term are collapsed chips at the end, and Other terms is an unlabelled block beneath them; both follow from the engine's order. "Contract" as the label of `governed_by` over "Master agreement / Standalone" is understandable.

## Provenance

Complete and true as far as I can see. "Not legal advice" is in the description and the form, as the brief promises, but not on the page; that is a fair choice.

## Renders looked at

Example (3 pages at 200 ppi; the 110 ppi set was rendered but not separately opened), blank, `minimal`, `maximal` (19, as reduced contact sheets), `a4` (3), `standalone` (3), `unsettled` (2); my own `h-nodeliv`, `h-contra`, `h-notest`, `h-other`, `h-nofee`, `h-yen` (sources in `/home/user/scratch/statement_of_work/critic/src/`); Word through LibreOffice (3); `form-full.png`.
