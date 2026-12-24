# Services Agreement

## The document's job

A customer hires a provider for a piece of work. The two agree what will be done, for how much and by when, and also what happens if it goes wrong. A founder, a freelancer or a buyer fills in the form; the other side and often a lawyer read it; both sign it. Common Paper's standard terms settle everything that can be settled in advance and leave twenty-odd terms to the parties. This cover page is where those terms are set.

It is the second member of the agreements kit, after `mutual_nda`.

## The source, and whose words are whose

Common Paper publishes the Professional Services Agreement in [its own repository](https://github.com/CommonPaper/PSA). The licence statement, read in the repository's `README.md` on 2026-12-24:

> ## What license is this agreement released under?
>
> Common Paper agreements are free to use and modify under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

**Common Paper's:** the thirteen sections that print under the second "Professional Services Agreement" title. `assets/standard-terms.md` is the published `psa.md` byte for byte, unchanged since the repository's tag `1.1`, whose merge reads "Add PSA 1.1 changes". The file itself names no version.

**Ours:** the whole cover page. The README tells readers to "download a copy of the Cover Page", but the repository holds none, and commonpaper.com could not be reached from the build machine, so theirs was neither seen nor copied. Every label, note and checkbox sentence was written for this gallery. The page says so in three places: its first row names the Standard Terms as Common Paper's; a line under the signatures says who wrote the Cover Page and that Common Paper has not reviewed or endorsed it; the licence line closes the terms.

`node design/services_agreement/verify.mjs` checks the file against its recorded sha256 and compares it with every rendered PDF: 22,726 characters, whitespace aside, 0 differences.

**A lawyer has not reviewed the cover page.** Its choices are legal wording, short as they are. The ones that carry most weight are listed under Decisions.

## Where each term comes from

The rows are found from the text, not from habit. The source links 27 words and phrases to the cover page; `verify.mjs` checks that each has a row, and that each section a row names exists and uses the term. Reading the text for what it leaves to the SOW or the Key Terms without a link gives six more, marked *.

| Row | Used in |
| --- | --- |
| Customer, Provider, each with a Notice Address* | 1.1 and throughout; 12.8 |
| Effective Date | 5.1 |
| Services* | 1.1, 13.17: "the services described in a SOW" |
| SOW Term | 5.1, 6.4 |
| Deliverables, with their requirements | 1.4, 2.1, 6.3 |
| Acceptance*, with the Rejection Period and Resubmission Period | 1.4: "If according to the SOW Deliverables are subject to this section" |
| Time of Assignment | 2.1 |
| Use of Third-Party Materials* | 2.4(a): "only if allowed in the SOW" |
| Fees, and their currency | 4.1, 4.2 |
| Invoices* | 4.1: "will send invoices for Fees as described in the SOW" |
| Payment Period | 4.2, 4.4 |
| Customer Obligations, Insurance Minimums | 1.6, 10.1 |
| Governing Law, Chosen Courts | 12.3 |
| General Cap Amount, Increased Claims, Increased Cap Amount, Unlimited Claims | 8.1, 8.3 |
| Provider Covered Claims, Customer Covered Claims | 9.1, 9.2 |
| Additional Warranties | 6.1(d) |
| Customer Policies, Security Policy, DPA | 1.1, 3.2, 3.1 |
| Other Termination Rights* | 5.3(a): "pursuant to Section 5.2(a) or the Key Terms" |

SOW Term and Insurance Minimums carry the source's key-terms class, but the text says "SOW Term" and "required in the SOW", so they stand in the Statement of Work.

**Left out on purpose.** The standard terms name no row for changes to them, and say nothing of which prevails if the cover page and the terms disagree. Adding either would be a term of ours, so the page has neither. A pair that needs to change the terms should have a lawyer write it.

## Fields

`effective` and `paper`, then four groups in the order a writer works: `customer`, `provider`, `statement_of_work`, `key_terms`. The parties have the keys and the order of `mutual_nda`'s: `name`, `title`, `company`, `notice_address`, `signed`.

| Field | Type | Why |
| --- | --- | --- |
| `services` | richtext, blocks | The one part people write at length. |
| `deliverables` | rows of `name`, `requirements`, `due` | Section 6.3 warrants each against its requirements, so they are a field and not an afterthought. |
| `acceptance`, `time_of_assignment`, `fees`, `general_cap` | enum with variants | Each choice prints as a checkbox and carries only its own blanks. |
| `increased_claims` | enum with variants: `none`, or claims under a multiple or an amount | One answer fills two rows, Increased Claims and Increased Cap Amount, so a page cannot list claims and say there are none. |
| `rejection_days`, `resubmission_days`, `payment_days` | integer?, 1 to 365 | Optional, so an unanswered count prints a rule and not "0 days". |
| amounts | number?, through `kits/money` | Whole amounts print without cents, as in a contract; an hourly rate of 92.5 prints €92.50. A cap starts above zero, since a cap of nothing is a slip. |
| `currency` | the gallery's enum, no default | A currency nobody chose prints a rule, with Section 4.1's own default beside it: "U.S. dollars if left blank". Amounts then print without a symbol. |
| `governing_law` | text | The whole phrase, "The laws of the Commonwealth of Pennsylvania", since Section 12.3 adds no words to it. `mutual_nda` holds the state alone, because its Section 9 supplies the rest. |
| The "if any" terms | text, lines | Their help says to write None, so a signed page leaves nothing open. |

## Decisions

- **Ours, and worth a lawyer's eye.** The Payment Period counts from the date of the invoice, since that is written on it. The Rejection Period counts from each delivery, so a corrected Deliverable is not approved by silence, and the Resubmission Period from the customer's notice. No value for any of them is suggested on the page or stored as a default.
- **Time of Assignment, on payment, is when "Customer has paid all Fees under this SOW".** Every way of charging has an answer to that; fees "due for the Deliverable" exist only where each has its own price. It is late for the customer, so the help says so and Another time is there.
- **A cap by multiple is of "the total Fees for the whole SOW Term, paid or unpaid".** One figure for all claims, whenever they arise, so a claim in the first weeks does not meet a cap near zero, as it would under the common "fees in the 12 months before". It holds for each SOW alone, as Section 1.1 makes each SOW an agreement of its own. Its weak spot is hourly work with no limit, where the figure is known only at the end; the help points to a fixed amount.
- **An end date is always asked for**, retainers included, because Section 5.1 counts the agreement's length from it. A Change Order moves it.
- **The first SOW is on the cover page.** Section 13.6 lets a Cover Page hold a SOW, Key Terms or both, and a first engagement needs both. A later SOW is a separate paper.
- **Notes under each name** say what the term is for and where the standard terms use it. A reader who meets "Resubmission Period" can go to Section 1.4; from the PDF's terms, the linked words lead back to the rows.
- **A choice not taken** prints muted and short, with nothing left to fill in.
- **An hourly rate with no limit** prints none. On the blank form both blanks print.
- **Contradictions warn at the field and still render**: an SOW that ends before it starts, or starts before the Effective Date; a Deliverable due outside the SOW Term; a Deliverable named None that has requirements or a date; acceptance required where Deliverables is None; a cap on Increased Claims that read "None"; an Increased Cap Amount no higher than the general one, a multiple being compared with an amount where the fee is fixed.
- **A claim listed as both Increased and Unlimited does not warn.** Section 8.3 settles it, no cap applies, and listing both is how the parties lift the cap and the damages waiver together.
- **A row stays whole** unless what it holds is taller than a third of a page. Services and Deliverables always may continue, with their names repeated.

The blank is a **paper form**: three pages of rules and boxes, then the terms.

## Design

**Looked at.** The same papers as `mutual_nda`: Common Paper's published cover-page form and Stanford's mutual NDA. Taken from them: a table of terms with a plain sentence under each name, and numbered terms at full measure.

- **An index to the contract.** Each row pairs a plain sentence with the section that calls on it, so the cover page reads as a map of the nine pages behind it. The section follows its note on the same line, so a one-line answer is not held open by a three-line label. Each reference keeps together at a line's end.
- **The header names the part.** The source titles its terms "Professional Services Agreement", as the cover page is titled, and that title stays as published. In the terms the header adds "Standard Terms", the name the cover page sends a reader to.
- Everything else is the kit's: black Literata, an 18 pt title, what the parties filled in standing alone beside its name or underlined inside a sentence.
- Two section titles, Statement of Work and Key Terms, split business from law, so a manager and a lawyer each find their half.

## What Word cannot hold

- Word joins the hairlines across the gutter, since a Word table has none.
- A section of the standard terms is one table row, and a long one breaks earlier in LibreOffice's rendering than in the PDF, leaving white space at the foot of the page where the terms begin. No text is lost.
- On the blank form's Word file, seen in LibreOffice, the first rule of a row sits close to the hairline above it, and the rules beside "Name:" run slightly past the margin. Print the blank from the PDF.

## Fields no click reaches

In the example, `paper`, which sets the page. `customer.signed` and `provider.signed` are blank there, for dating by hand.

## Scripts

As for `mutual_nda`: Latin, Greek and Cyrillic print in full; Chinese, Japanese and Korean draw a `typst::missing_glyph` warning.
