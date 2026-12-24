# services_agreement, round 1

I am not a lawyer. The legal points below come from reading the cover page against the standard terms, and a lawyer should still read the cover page.

## Verdict

The structure is right. Working from the terms alone, I found the same list of blanks as the brief: nothing the standard terms need is missing, every section reference is correct, and the terms are byte for byte the source. The page is clear, calm and honest about whose words are whose. The cover page's own wording is not ready to sign. "When Customer has paid the Fees due for the Deliverable" has no answer when fees are not priced per deliverable, and that is so in the example itself. The example's higher cap covers a section that places no duty on either party. The cap formula can be read several ways. A signed page can also list Increased Claims beside a tick for "there are no Increased Claims", with no warning. All of these are short edits to wording, help and checks; the layout can stay.

Counts: **Must fix 4, Should fix 8, Polish 7**.

## The terms, read first and alone

What the text leaves to the parties, and where the cover page answers it:

| Left open by | Cover page |
| --- | --- |
| Customer, Provider (1.1), Notice Address (12.8) | present |
| Effective Date (5.1, 13.5, 13.14) | present |
| SOW: Services (1.1, 13.17), SOW Term (5.1, 6.4) | present; an open-ended term cannot be stated (finding 5) |
| Deliverables and their requirements (1.4, 6.3) | present |
| Whether 1.4 applies, Rejection and Resubmission Periods | present |
| Time of Assignment (2.1) | present; wording faulty (finding 1) |
| Third-Party Materials allowed or not (2.4a) | present |
| Fees, currency, invoicing (4.1, 4.2), Payment Period (4.2, 4.4) | present |
| Customer Obligations (1.6), Insurance Minimums (10.1) | present |
| Governing Law, Chosen Courts (12.3) | present |
| General Cap, Increased Claims, Increased Cap, Unlimited Claims (8.1, 8.3) | present; findings 2, 3, 4, 6 |
| Provider and Customer Covered Claims (9.1, 9.2) | present |
| Additional Warranties (6.1d), Customer Policies (1.1), Security Policy (3.2), DPA (3.1) | present |
| Termination under the Key Terms (5.3a) | present |

Nothing is invented as a term. Each section reference points at a section that uses the row's subject.

## Must fix

**1. "When Customer has paid the Fees due for the Deliverable" often has no meaning.** `plate.typ`, Time of Assignment, first option; example page 1.
- The Fees field offers a fixed total, an hourly rate or a monthly fee. None sets a price for a deliverable.
- In the example, $48,000 is invoiced in thirds: at the start, on approval of the calibration report, and on approval of the season report. No fee is "due for" the sensor driver, so the page does not say when Halden owns the code. Section 2.1 makes ownership turn on this answer.
- *Suggestion:* tie it to something every fee type has, such as "When Customer has paid every invoice for Services performed up to the Deliverable's delivery", or the simpler "When Customer has paid all Fees under this SOW". Have the lawyer choose. Match the help text.

**2. The example's Increased Claims are empty.** `Quill.yaml`, `increased_claims.example`; example page 2.
- The claim is "A breach of Section 3 (Privacy & Security)". Section 3.1 applies only "if the parties have a DPA", and 3.2 only to a Security Policy "if any". The example writes None for both on the next page.
- There is nothing in Section 3 to breach, so the 3× cap protects nobody. People and models copy the example.
- *Suggestion:* use "A breach of Section 11 (Confidentiality)", or give the example a real Security Policy. Say in the help that Section 3 matters only with a DPA or a Security Policy.

**3. Increased Claims and the Increased Cap Amount can contradict each other in silence.** My `h-contra` and `h-contra2`.
- Increased Claims "A breach of Section 11" prints above a ticked "None, as there are no Increased Claims". Section 8.1 then refers to an amount that does not exist.
- The reverse also renders without comment: Increased Claims "None" with a cap of ¥10.
- *Suggestion:* warn on `key_terms.increased_cap.value` in both directions, treating a claims field that reads "None", in any case and with or without a full stop, as none. This is the likeliest mistake in the form, since the same fact is asked for twice. Better still, make one enum of it, `none` or `listed`, with the claims and the cap inside it.

**4. The multiple-of-fees cap is ambiguous on a figure that decides a lawsuit.** `plate.typ`, `cap`: "1× the Fees paid or owed under this Agreement for the 12 months before the claim arose."
- *Which claim?* Section 8.1 caps "total cumulative liability", one figure over all claims. "The claim" gives a different figure for each.
- *For, or in?* Fees "for the 12 months" may mean fees for work done then, or fees paid then.
- *Early claims.* A claim in the first weeks gives a cap near zero where little has been invoiced; in the example it is one third of the $48,000 at most. A customer would not expect that from "1×".
- *Which agreement?* Section 1.1 makes each SOW, with the Key Terms, a separate agreement, while the form says the cap is "for all claims under the agreement" and that Key Terms hold for later SOWs. A reader cannot tell whether fees and caps pool across SOWs. The definition of "Agreement" (13.2) does not mention the SOW either.
- *Suggestion:* have the lawyer settle a sentence on these lines: "[1]× the total Fees paid or payable by Customer to Provider in the 12 months before the first event giving rise to liability". Warn in the help that a claim early in the work meets a small cap, and that a fixed amount avoids that. State the per-SOW effect in the `key_terms` description.

## Should fix

**5. Work with no end date cannot be stated.** `sow_term.ends`. A monthly retainer is offered as a fee type, and it commonly runs until ended. Left blank, `Ends:` prints a rule on a page about to be signed (`h-contra`), and Section 5.1 counts the agreement's own life from that date. Either offer "Until either party ends it", with a note that a termination right is then needed under Other Termination Rights, or say in the help that an end date is required and a later one can be agreed by Change Order.

**6. The help for Unlimited Claims leaves out half the effect.** Section 8.3 lifts the caps for Unlimited Claims, but the waiver of lost profits and indirect damages in 8.2 is lifted only for Increased Claims and breaches of Section 11. A customer who moves a claim from Increased up to Unlimited, expecting more, loses the waiver exception. The help for Increased Claims says this about 8.2; the help for Unlimited Claims must say the opposite: "The waiver in Section 8.2 still applies to them."

**7. "Every amount on this Cover Page is in JPY" can sit under "$145 an hour".** `h-contra2`. The `other` fee and the insurance limits are free text, and their examples and help ask for a currency symbol. The sentence is then false on its face, and with USD beside CAD or AUD it is a real dispute. Suggest "Amounts are in [USD] unless the amount itself names another currency", with the help for `other` asking for the currency chosen below.

**8. The blank form is already filled in as USD.** Blank page 2 prints "USD" in the parties' blue. A pair filling it by hand in Europe must strike it out, and the kit's own rule is that a term nobody chose prints as a blank. If the default stays because Section 4.1 has the same one, leave the rule on the blank with the hint "U.S. dollars if left blank".

**9. "Each row below gives the meaning of a term the Standard Terms use" is not true of every row.** `plate.typ`, This Cover Page. Services and Third-Party Materials are defined in 13.17 and 13.20, and Acceptance, Invoices and Other Termination Rights are not defined terms at all. Read strictly, the page redefines Third-Party Materials as "Not allowed." Suggest "Each row below settles something the Standard Terms leave to the parties, and names the main sections it bears on." Name that row "Use of Third-Party Materials".

**10. Dates that contradict each other pass.** Only an SOW ending before it starts is caught. A deliverable due in January 2026 under an SOW of April to September 2027 (`h-big`), and an SOW that starts three months before the Effective Date (`h-contra`), draw nothing. Warn on both; each is a comparison of two stored dates.

**11. The Rejection Period is silent about a second delivery.** "10 days from delivery" does not say whether a corrected deliverable starts a new period. Section 1.4 deems approval when the period runs out, so a customer could lose the right to reject the correction. Suggest "days from each delivery, including a resubmission".

**12. Two fixtures are not contracts anyone would sign.**
- `maximal`: "A breach of Section 11" and the failure to insure are listed under both Increased Claims and Unlimited Claims, and "Fraud or willful misconduct … including a breach of the DPA" also appears to be generated filler.
- `monthly`: it accepts and assigns deliverables where Deliverables is None, and invoices a flat monthly fee "for the hours worked in it".

These ship in the public repository as examples of use. Give each a coherent story. Consider a warning where acceptance is required and there is no deliverable.

## Polish

**13.** The General Cap note reads "The most a party can owe for all other claims" before any claims have been named. "For claims not listed in the two rows below" reads in order, or move the row after Increased Cap Amount.

**14.** Expenses are not mentioned anywhere, and the standard terms are silent too. The help for Fees should say "Fees include expenses unless you say otherwise here", or ask for them under `other`, since travel is a frequent quarrel.

**15.** A cap of 0× or ¥0 prints without comment. It is lawful to write but almost always a slip. Set the minimum above zero, or warn.

**16.** In the parties' groups the form asks for the signer's name first and the company third, though the company is the party. `mutual_nda` has the same order, so change both or neither.

**17.** Printed labels and form labels differ: the page says "Name:" for the field labelled "Company", and the form's "Print Name" means the signer. "Signer's name" would be plainer in the form.

**18.** On `minimal` and other partly filled pages, open rules stand above the signatures with nothing to tell the writer. The mechanism is right for a paper form. One sentence in the quill's main description, "Do not sign while a rule is still blank", would help.

**19.** In Word through LibreOffice, "Professional Services Agreement" in the running header breaks over two lines beside an empty middle. The PDF is right.

## Read as each person

- **The customer:** protected on IP by the covered claims, but cannot tell when the code becomes theirs (1), and is misled about the caps (2, 4, 6).
- **The provider:** Payment Period, dispute period and customer obligations are clear and fair. The date of the invoice is a sensible anchor. Expenses are a gap (14).
- **A lawyer:** would accept the row structure and the citations at once and would redraw Time of Assignment and the cap. Leaving out an order of precedence and changes to the terms, and saying so in the brief, is a sound choice.
- **A first-time filler:** the groups are in a sensible order and the "Write None" habit works. The four liability fields are the hard part, and they are where the help is weakest. The help should say who usually wants what, in one sentence each, without giving advice.

## What was checked and holds

- `npm run check -- services_agreement` passes. `verify.mjs` reports 0 failures: the checksum matches, 22,726 characters agree in all six renders, and typed values copy out unchanged.
- Attribution names the publisher, the version and the licence, with links, and disclaims endorsement on the page. Nothing implies that Common Paper wrote the cover page.
- The declined choices close properly, and a choice taken without its number prints a rule.
- Long names, a long email address, an amount of twelve figures, Polish, Vietnamese and Maltese letters: no overlap or clipping.
- Fifteen deliverables over three pages repeat the row's name. No row is stranded.
- Money: ¥, €, CHF and $ print with the right decimal places.
- Design: the best feature is the note under each term with its section. The page is easy to scan, and what the parties agreed is distinct from the fixed words in greyscale too.

## Renders looked at

All in `/home/user/scratch/services_agreement/critic/`.

- Example: pages 1 to 3 at 110 ppi, part of page 2 at 200 ppi, pages 4 to 12 as a contact sheet.
- Blank, `minimal` and `hourly` (A4): pages 1 to 3. `maximal`: pages 1 to 6. `monthly` was seen only through my variants of it. The standard terms were looked at in the example only; the other renders were compared by text.
- My documents, in `in/`: `h-contra` pages 1 and 2, `h-contra2` page 2, `h-nocap` and `h-big` pages 1 to 3.
- The Word file through LibreOffice, pages 1 to 6. Word itself was not tried.
- The editor form with Customer, Statement of Work and Key Terms opened in turn.
