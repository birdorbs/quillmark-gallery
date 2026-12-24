# Statement of work

## The document's job

A statement of work says exactly what one side will do for another, what it will not do, how both will know it is done, and when money changes hands. It follows a proposal. It is written by a project manager, a freelancer or a model given the proposal, and it is read twice: closely before signing, and again months later by two people who disagree. So where the proposal persuades, this one is exact. Every duty has an owner, every deliverable a test, and every amount is checked.

It is not legal advice, and the quill's description and the form both say so.

## Convention

No standard governs it. The parts are those that procurement offices and services contracts agree on: the parties, the governing contract, scope, exclusions, deliverables with acceptance criteria, dates, fees and milestones, each side's responsibilities, assumptions, change control, signatures. The wording the plate prints was written for this gallery. None of it comes from Common Paper or any other form.

The two sides are Customer and Provider throughout, as in `services_agreement`.

## Fields

Where `services_agreement` has a field of the same meaning, this quill takes its key, title and type, so that its first statement of work moves here: `effective`, `services`, `deliverables` (`name`, `requirements`, `due`), `acceptance`, `fees`, `currency`, `invoicing`, `payment_days`, `customer_obligations`, `sow_term`, `customer` and `provider` (`company`, `name`, `title`, `notice_address`, `signed`), `governing_law`, `chosen_courts`. There the parts of the work sit inside `statement_of_work`; here they are the document.

What moves needs no rewriting. A lone "None" under an obligation or a deliverable, which that quill asks for, prints nothing, and the two lists of duties are headed by whose they are, so that "Lend one buoy" and "Customer will lend one buoy" both read. Three bounds are wider here: 6,000 characters of services and 30 deliverables against 3,000 and 20, since a statement of work of its own is where the long ones go, and 240 characters of `notice_address` against 200, the bound of a `project_proposal` address. One that long does not move back.

What follows from a `project_proposal`: its `to` is the `customer` and its `from` the `provider`, with `name` as `company`, `address` as `notice_address`, `signer` as `name` and `signer_title` as `title`. The first and last day of its `schedule` are the `sow_term`, and its price is the fixed fee.

| Field | Type | Why |
| --- | --- | --- |
| `title`, `number`, `version`, `marking`, `paper` | the report kit's | |
| `governed_by` | enum `master_agreement`, `standalone`, no default | Whether the document is a whole contract is the most important fact about it, and a default would answer it in silence. |
| `governed_by.agreement`, `.dated`, `.prevails` | text, date, enum | Which agreement, and which document holds where they disagree. The page says "made under", never "subject to", which would answer the second question on its own. |
| `currency` | enum, no default | As in `services_agreement`: a contract does not guess the currency of its fee. |
| `exclusions` | list of richtext | A section of its own, "Not included", directly after the services. |
| `deliverables.requirements` | text of lines | The other quill's key. The column is headed "Accepted when" where Customer may reject and "Requirements" where it may not, since a test for an acceptance nobody gives would contradict the sentence below it. |
| `milestones` | rows of `milestone`, `due`, `amount` | `amount` is `number?`, since a blank is not zero. Under an hourly or monthly fee a milestone is a date and has no amount: the same work would otherwise have two prices. |
| `expenses` | text of lines | The question a fee leaves open most often. |
| `provider_obligations` | text of lines | The pair of `customer_obligations`, in the same shape. The plate sets each line as a numbered duty, side by side. |
| `assumptions` | list of richtext | |
| `change_control` | richtext blocks | |
| body | Markdown | "Other terms", for what the fields have no place for. A document that stands alone needs ownership, confidentiality, liability and ending here, and warns while the body is blank. |

Left out: tax, since the fee is stated before taxes and tax belongs on the invoice; contacts and a governance schedule, which a master agreement or the body holds; line items, which the proposal had. `effective` has no default, since `today` would change a signed contract each time it is rendered.

## What the plate computes

- **Whether it can be signed.** A contract that contradicts itself, or leaves open what only the two sides can decide, prints a list of what is open under Contract and no lines to sign. The list holds: whether it stands alone, which document prevails, the currency, the fee behind a table of milestones, a milestone without an amount, milestones that miss a fixed fee, and an amount under an hourly or monthly one.
- **The milestones against the fee.** They are added up beside the stated fee. Only where every milestone has an amount and they agree does the last row read "Total, equal to the fee". Where they do not, both figures and the difference print in the table, in red, and the form warns. Where an amount is missing the row says which. The page never corrects a number, since only the writer knows which is wrong.
- An hourly rate prints with every decimal place it has. Any other amount prints to the places of its currency, and one typed with more warns, since the page would state a sum nobody wrote.
- The numbers D1 and M1, the section numbers, and the sentences on the contract, acceptance, the fee, payment and the force of an assumption. Every period the page words is in calendar days and says so.
- Warnings, besides those above: no fee and no services, a document that binds before the date of its master agreement, acceptance required with nothing to accept, a deliverable due outside the SOW Term, one with no test although acceptance is required, no answer about acceptance, a term that ends before it starts or starts before the document binds, and, on a document that stands alone, no governing law, no way to change it, or no other terms. The last is met by any word in the body; the plate cannot read whether it covers ownership or liability.

A period, a fee or an agreement's name that a chosen term needs and nobody filled prints a rule to complete by hand, and the lines to sign stay, since a pen can settle it. They stay too where no fee is chosen, since the master agreement may hold it.

## Design

**Everything has a number.** Sections, exclusions, duties and assumptions are numbered, and deliverables and milestones carry D and M marks in the accent, so that a milestone can say "D1 and D2" and a letter can cite "Section 3, item 2". The numbers of the sections stand in the margin, the one place a reader looking for "Section 5" has to run down, and every heading starts on the edge of the text. The accent is a slate barely off the ink. No tint, no pill, no figure larger than the text: the one colour that stands out is the red of a sum that does not agree.

The title keeps to one line where it can, smaller than the kit's others: a contract does not raise its voice. Under it stand the two parties, their names the largest type after the title, and below a hairline the dates and the fee. The number is in the line over the title, where a filed contract is looked up.

The blank is a **document**: the words "Statement of Work". The lines to sign print for both sides once either is named and nothing is open, each under whether it is Customer or Provider, and its name.

## The example

The statement of work that follows the kit's proposal, under a master agreement: the same $115,880 in five milestones, and the proposal's dates with a test for each. The six transfer points alone are due later, on March 19 where the proposal has them in service on March 14: their test measures five weekdays of running. The example keeps the options out by name.

## Fixtures

| Fixture | Shows |
| --- | --- |
| `minimal` | A master agreement, two sentences and a fee, on one page |
| `maximal` | Every field near its bound, 30 of each row, signed dates, amounts in CHF |
| `a4` | The example on A4 |
| `standalone` | Governing law and courts, no acceptance, hourly fees under a limit with milestones as dates, pounds, a term with no end, changes, terms in the body |
| `other-fee` | A fee in words with amounts by milestone in Canadian dollars, requirements without acceptance, this document prevailing, duties worded as `services_agreement` words them |
| `unsettled` | The list of what is open and no lines to sign: no contract chosen, no currency, milestones that miss the fee by 250. Also periods left to write in, a deliverable outside the term and without a test |

`unsettled` prints its five warnings on every run of the gate: they are what it shows.

## Known limits

- The page's own sentences are English.
- The signatures keep to one page with the sentence above them, so a document that fills its last page puts them alone on the next, under the running title.

## What Word cannot hold

Checked through LibreOffice: the tables, the numbered lists, the two columns of duties and the signature lines hold. Semibold becomes bold. The example keeps its three pages, the last one full.

## Fields no click reaches

`paper` switches the layout and prints nothing.
