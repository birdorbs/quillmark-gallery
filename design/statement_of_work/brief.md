# Statement of work

## The document's job

A statement of work says exactly what one side will do for another, what it will not do, how both will know it is done, and when money changes hands. It follows a proposal. It is written by a project manager, a freelancer or a model given the proposal, and it is read twice: closely before signing, and again months later by two people who disagree. So where the proposal persuades, this one is exact. Every duty has an owner, every deliverable a test, and every amount is checked.

It is not legal advice, and the quill's description and the form both say so.

## Convention

No standard governs it. The parts are those that procurement offices and services contracts agree on: the parties, the governing contract, scope, exclusions, deliverables with acceptance criteria, dates, fees and milestones, each side's responsibilities, assumptions, change control, signatures. The wording the plate prints was written for this gallery. None of it comes from Common Paper or any other form.

The two sides are Customer and Provider throughout, as in `services_agreement`.

## Fields

Where `services_agreement` has a field of the same meaning, this quill takes its key, title and type, so that its first statement of work moves here: `effective`, `services`, `deliverables` (`name`, `requirements`, `due`), `acceptance`, `fees`, `currency`, `invoicing`, `payment_days`, `customer_obligations`, `sow_term`, `customer` and `provider` (`company`, `name`, `title`, `notice_address`, `signed`), `governing_law`, `chosen_courts`. There the parts of the work sit inside `statement_of_work`; here they are the document.

| Field | Type | Why |
| --- | --- | --- |
| `title`, `number`, `version`, `marking`, `paper` | the report kit's | |
| `governed_by` | enum `master_agreement`, `standalone`, no default | Whether the document is a whole contract is the most important fact about it, and a default would answer it in silence. Until it is chosen, a notice prints under Contract and the form warns. |
| `governed_by.agreement`, `.dated`, `.prevails` | text, date, enum | Which agreement, and which document holds where they disagree. The plate warns while `prevails` is blank. |
| `exclusions` | list of richtext | A section of its own, "Not included", directly after the services. |
| `deliverables.requirements` | text of lines | The other quill's key, titled "Accepted when" as on the page. |
| `milestones` | rows of `milestone`, `due`, `amount` | `amount` is `number?`, since a blank is not zero. |
| `expenses` | text of lines | The question a fee leaves open most often. |
| `provider_obligations` | text of lines | The pair of `customer_obligations`, in the same shape. The plate sets each line as a numbered duty, side by side. |
| `assumptions` | list of richtext | |
| `change_control` | richtext blocks | |
| body | Markdown | "Other terms", for what the fields have no place for. A document that stands alone needs ownership, confidentiality, liability and ending here, and warns while the body is blank. |

Left out: tax, since the fee is stated before taxes and tax belongs on the invoice; contacts and a governance schedule, which a master agreement or the body holds; line items, which the proposal had. `effective` has no default, since `today` would change a signed contract each time it is rendered.

## What the plate computes

- **The milestones against the fee.** They are added up beside the stated fee. Where they agree, the last row reads "Total, equal to the fee". Where they do not, both figures and the difference print in the table, in red, and the form warns. A cap on hourly fees is checked the same way, and warns only when the milestones pass it. The page never corrects either number, since only the writer knows which is wrong.
- The numbers D1 and M1, the section numbers, and the sentences on the contract, acceptance, the fee and payment.
- Warnings, besides those above: a deliverable due outside the SOW Term, one with no test although acceptance is required, a milestone with no amount, a term that ends before it starts, no governing law on a document that stands alone.

A period or a fee that a chosen term needs and nobody filled prints a rule to complete by hand.

## Design

**Everything has a number.** Sections, exclusions, duties and assumptions are numbered, and deliverables and milestones carry D and M marks in the accent, so that a milestone can say "D1 and D2" and a letter can cite "Section 3, item 2". The accent is a slate barely off the ink. No tint, no pill, no figure larger than the text: the one colour that stands out is the red of a sum that does not agree.

The strip under the title holds the facts of the contract in two columns, one for each party, then the dates and the fee.

The blank is a **document**: the words "Statement of Work". The lines to sign print for both sides once either is named.

## The example

The statement of work that follows the kit's proposal, under a master agreement: the same $115,880 in five milestones, and the proposal's dates with a test for each. The example keeps the options out by name.

## Fixtures

| Fixture | Shows |
| --- | --- |
| `minimal` | A master agreement, two sentences and a fee, on one page |
| `maximal` | Every field near its bound, 30 of each row, signed dates, amounts in CHF |
| `a4` | The example on A4 |
| `standalone` | Governing law and courts, no acceptance, hourly fees under a limit, pounds, a term with no end, terms in the body |
| `unsettled` | The notice, milestones that miss the fee by $250, periods left to write in, a deliverable outside the term and without a test |

`unsettled` prints its four warnings on every run of the gate: they are what it shows.

## Known limits

- The page's own sentences are English.
- The signatures keep to one page with the sentence above them, so a document that fills its last page puts them alone on the next, under the running title.

## What Word cannot hold

Checked through LibreOffice: the tables, the numbered lists, the two columns of duties and the signature lines hold. Semibold becomes bold.

## Fields no click reaches

`paper` switches the layout and prints nothing.
