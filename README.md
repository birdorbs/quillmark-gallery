# Quillmark Gallery

Everyday documents as [Quillmark](https://quillmark.dev/) quills. A quill is a document template: a typed form over a designed page. A writer fills the form in an editor, a program sends it data, and a model reads its schema, and each gets the same finished page as PDF or Word.

The gallery is published at [quillmark.dev/gallery](https://quillmark.dev/gallery/). Each quill has a page there with pictures of its example, its fields, its JSON Schema, a link that opens it in the editor, and its `.quill` file.

## Use a quill

With Node.js 22 or later, and `invoice` standing for any quill below:

<!-- use:start -->
Download the quill:

```sh
curl -LO https://quillmark.dev/gallery/quills/invoice-0.1.0.quill
```

Fill it in on your machine, in the editor:

```sh
npx quillmark@latest serve --open invoice-0.1.0.quill
```

Render its example to a PDF:

```sh
npx quillmark@latest render invoice-0.1.0.quill -o invoice.pdf
```

Unpack it to make it your own, with the page redrawn on every save:

```sh
unzip invoice-0.1.0.quill -d invoice
npx quillmark@latest serve --watch --open invoice
```
<!-- use:end -->

A `.quill` file is a zip of the quill's directory, so any unzip tool unpacks it. To render a document of your own, pass it after the quill: `npx quillmark@latest render <name>-<version>.quill document.md -o document.pdf`.

## Use these in your app

An app that renders in the browser loads every quill at once with [`@quillmark/quiver`](https://www.npmjs.com/package/@quillmark/quiver):

```js
import { Quiver } from '@quillmark/quiver';

const quiver = await Quiver.fromBuiltUrl('https://quillmark.dev/gallery/app/quiver/');
const quill = await quiver.getQuill('invoice');
```

[`quiver.json`](https://quillmark.dev/gallery/app/quiver/quiver.json) lists the quills and versions it holds. [`llms.txt`](https://quillmark.dev/gallery/llms.txt) indexes the gallery for a model: each quill with its page, its schema and its file.

## Catalogue

<!-- catalogue:start -->
### Billing

One business's paperwork from quote to receipt, over one set of line-item fields.

| Preview | Quill | What it is |
| --- | --- | --- |
| <img src="previews/invoice.png" width="140" alt="The first page of the example Invoice"> | [Invoice](https://quillmark.dev/gallery/invoice/)<br>[`invoice`](quills/invoice/0.1.0) | An invoice that computes its amounts, tax, total, due date and balance from typed line items |
| <img src="previews/quote.png" width="140" alt="The first page of the example Quote"> | [Quote](https://quillmark.dev/gallery/quote/)<br>[`quote`](quills/quote/0.1.0) | A quote with optional extras to tick, a deposit, an expiry date and a line to accept it on |
| <img src="previews/receipt.png" width="140" alt="The first page of the example Receipt"> | [Receipt](https://quillmark.dev/gallery/receipt/)<br>[`receipt`](quills/receipt/0.1.0) | A receipt for a payment, itemized, that says how it was paid, what it settles and what is still owed |
| <img src="previews/purchase_order.png" width="140" alt="The first page of the example Purchase order"> | [Purchase order](https://quillmark.dev/gallery/purchase_order/)<br>[`purchase_order`](quills/purchase_order/0.1.0) | A purchase order with numbered lines, a delivery address and date, and an authorized signature |
| <img src="previews/packing_slip.png" width="140" alt="The first page of the example Packing slip"> | [Packing slip](https://quillmark.dev/gallery/packing_slip/)<br>[`packing_slip`](quills/packing_slip/0.1.0) | A packing slip that counts what is in the shipment and what is still to follow, with no prices |
| <img src="previews/timesheet.png" width="140" alt="The first page of the example Timesheet"> | [Timesheet](https://quillmark.dev/gallery/timesheet/)<br>[`timesheet`](quills/timesheet/0.1.0) | A weekly timesheet of hours by job and day, with totals, an optional price and two lines to sign |
| <img src="previews/statement_of_account.png" width="140" alt="The first page of the example Statement of account"> | [Statement of account](https://quillmark.dev/gallery/statement_of_account/)<br>[`statement_of_account`](quills/statement_of_account/0.1.0) | A statement of account with a running balance, and what is owed sorted by how late it is |
| <img src="previews/credit_note.png" width="140" alt="The first page of the example Credit note"> | [Credit note](https://quillmark.dev/gallery/credit_note/)<br>[`credit_note`](quills/credit_note/0.1.0) | A credit note against an invoice, typed in positive amounts, that says why and how the credit is given |
| <img src="previews/eu_invoice.png" width="140" alt="The first page of the example EU invoice"> | [EU invoice](https://quillmark.dev/gallery/eu_invoice/)<br>[`eu_invoice`](quills/eu_invoice/0.1.0) | A printed VAT invoice for a seller in the European Union, in English, German or French, with several VAT rates, a window-envelope address and a SEPA payment QR code. It sets the Latin alphabet, not Greek or Cyrillic. It is a page, not a structured e-invoice (EN 16931, ZUGFeRD, Factur-X), which some member states require between businesses |
| <img src="previews/swiss_qr_invoice.png" width="140" alt="The first page of the example Swiss QR invoice"> | [Swiss QR invoice](https://quillmark.dev/gallery/swiss_qr_invoice/)<br>[`swiss_qr_invoice`](quills/swiss_qr_invoice/0.1.0) | An invoice for a seller in Switzerland or Liechtenstein, in English, German, French or Italian, with VAT at several rates, a window-envelope address, and the QR-bill payment part and receipt at its foot |

### Job search

A resume in two looks and the letter that goes with it, on JSON Resume's field names.

| Preview | Quill | What it is |
| --- | --- | --- |
| <img src="previews/resume.png" width="140" alt="The first page of the example Resume"> | [Resume](https://quillmark.dev/gallery/resume/)<br>[`resume`](quills/resume/0.1.0) | A classic one-column resume on JSON Resume's fields, set as plain text under the section names applicant tracking systems look for |
| <img src="previews/resume_two_column.png" width="140" alt="The first page of the example Two-column resume"> | [Two-column resume](https://quillmark.dev/gallery/resume_two_column/)<br>[`resume_two_column`](quills/resume_two_column/0.1.0) | A two-column resume on the same fields as resume, with your work in the wide column and your skills and education beside it. A long history with few skills or credentials looks better in resume |
| <img src="previews/cover_letter.png" width="140" alt="The first page of the example Cover letter"> | [Cover letter](https://quillmark.dev/gallery/cover_letter/)<br>[`cover_letter`](quills/cover_letter/0.1.0) | The one-page letter that goes with a resume, under the same header as either resume in the gallery, with the reader's address placed for a window envelope |

### Meetings and reports

Long and short reports with a Markdown body, and the papers a meeting needs.

| Preview | Quill | What it is |
| --- | --- | --- |
| <img src="previews/report.png" width="140" alt="The first page of the example Report"> | [Report](https://quillmark.dev/gallery/report/)<br>[`report`](quills/report/0.1.0) | A report with a Markdown body of numbered sections, figures, tables, equations, code, footnotes and citations |
| <img src="previews/status_report.png" width="140" alt="The first page of the example Status report"> | [Status report](https://quillmark.dev/gallery/status_report/)<br>[`status_report`](quills/status_report/0.1.0) | A short status report for a project or a team, with its health, workstreams, risks, measures and the decisions it needs |
| <img src="previews/meeting_minutes.png" width="140" alt="The first page of the example Minutes"> | [Minutes](https://quillmark.dev/gallery/meeting_minutes/)<br>[`meeting_minutes`](quills/meeting_minutes/0.1.0) | Meeting minutes that gather every decision and action onto the first page, for whoever was not there |
| <img src="previews/meeting_agenda.png" width="140" alt="The first page of the example Agenda"> | [Agenda](https://quillmark.dev/gallery/meeting_agenda/)<br>[`meeting_agenda`](quills/meeting_agenda/0.1.0) | A meeting agenda that works out the clock time of every item, with the people attending and what to prepare |
| <img src="previews/project_proposal.png" width="140" alt="The first page of the example Project proposal"> | [Project proposal](https://quillmark.dev/gallery/project_proposal/)<br>[`project_proposal`](quills/project_proposal/0.1.0) | A priced proposal a client accepts by signing, with its price, dates and deliverables on the first page |
| <img src="previews/statement_of_work.png" width="140" alt="The first page of the example Statement of work"> | [Statement of work](https://quillmark.dev/gallery/statement_of_work/)<br>[`statement_of_work`](quills/statement_of_work/0.1.0) | A statement of work with its scope, exclusions, acceptance criteria and milestone payments checked against the fee, under a master agreement or on its own; not legal advice |

### Letters and office

Correspondence that fits a window envelope, and the office forms around it.

| Preview | Quill | What it is |
| --- | --- | --- |
| <img src="previews/letter.png" width="140" alt="The first page of the example Letter"> | [Letter](https://quillmark.dev/gallery/letter/)<br>[`letter`](quills/letter/0.1.0) | A business letter on a letterhead, with the recipient's address placed to show through a window envelope |
| <img src="previews/memo.png" width="140" alt="The first page of the example Memo"> | [Memo](https://quillmark.dev/gallery/memo/)<br>[`memo`](quills/memo/0.1.0) | An office memorandum with its To, From, Cc, Date and Subject set out in a ruled heading, and room for several pages of text |
| <img src="previews/offer_letter.png" width="140" alt="The first page of the example Offer letter"> | [Offer letter](https://quillmark.dev/gallery/offer_letter/)<br>[`offer_letter`](quills/offer_letter/0.1.0) | A job offer as a letter, with the terms in one table and a block for the candidate to sign. A layout, not legal advice |
| <img src="previews/resignation_letter.png" width="140" alt="The first page of the example Resignation letter"> | [Resignation letter](https://quillmark.dev/gallery/resignation_letter/)<br>[`resignation_letter`](quills/resignation_letter/0.1.0) | A short letter of resignation from a person to an employer, with the last working day counted from the notice |
| <img src="previews/press_release.png" width="140" alt="The first page of the example Press release"> | [Press release](https://quillmark.dev/gallery/press_release/)<br>[`press_release`](quills/press_release/0.1.0) | A news release in the standard form, for immediate release or under an embargo that prints on every page |
| <img src="previews/direct_deposit_form.png" width="140" alt="The first page of the example Direct deposit form"> | [Direct deposit form](https://quillmark.dev/gallery/direct_deposit_form/)<br>[`direct_deposit_form`](quills/direct_deposit_form/0.1.0) | A US direct deposit form that splits net pay across up to three bank accounts, with a digit box for every number, checks on each routing number and on the split, and a blank to fill in by pen |

### Engineering

The documents engineers are asked to write, as typed forms an agent can fill.

| Preview | Quill | What it is |
| --- | --- | --- |
| <img src="previews/security_report.png" width="140" alt="The first page of the example Security report"> | [Security report](https://quillmark.dev/gallery/security_report/)<br>[`security_report`](quills/security_report/0.1.0) | A penetration test or security assessment report that counts, orders and numbers its findings by severity |
| <img src="previews/incident_postmortem.png" width="140" alt="The first page of the example Incident postmortem"> | [Incident postmortem](https://quillmark.dev/gallery/incident_postmortem/)<br>[`incident_postmortem`](quills/incident_postmortem/0.1.0) | A blameless incident postmortem that works out how long users were affected and draws the incident as a timeline |
| <img src="previews/design_doc.png" width="140" alt="The first page of the example Design document"> | [Design document](https://quillmark.dev/gallery/design_doc/)<br>[`design_doc`](quills/design_doc/0.1.0) | A software design document or RFC, with its review at the head, numbered goals, alternatives, risks, a rollout and open questions |

### Agreements

Open standard agreements, their wording unchanged or every change listed, with the cover page as a form.

| Preview | Quill | What it is |
| --- | --- | --- |
| <img src="previews/mutual_nda.png" width="140" alt="The first page of the example Mutual NDA"> | [Mutual NDA](https://quillmark.dev/gallery/mutual_nda/)<br>[`mutual_nda`](quills/mutual_nda/0.1.0) | Common Paper's standard Mutual NDA, Version 1.0, with its cover page as a form and its terms word for word. Not legal advice, and not affiliated with or endorsed by Common Paper. |
| <img src="previews/services_agreement.png" width="140" alt="The first page of the example Services Agreement"> | [Services Agreement](https://quillmark.dev/gallery/services_agreement/)<br>[`services_agreement`](quills/services_agreement/0.1.0) | A professional services agreement on Common Paper's standard terms, Version 1.1, printed word for word behind a cover page that sets the first statement of work and the key terms. The cover page is this gallery's own. Not legal advice, and not affiliated with or endorsed by Common Paper. |
| <img src="previews/contributor_agreement.png" width="140" alt="The first page of the example Contributor Agreement"> | [Contributor Agreement](https://quillmark.dev/gallery/contributor_agreement/)<br>[`contributor_agreement`](quills/contributor_agreement/0.1.0) | An individual contributor license agreement for any open-source project, to post as a PDF with the project's details filled in and the contributor's left as blanks to type in or write on. It licenses contributions to everything the project's steward owns or manages, not to one project alone. An adaptation of The Apache Software Foundation's agreement, V2.2, whose text differs from the original. Not legal advice, and not affiliated with or endorsed by the ASF. |

### Recognition and events

Certificates, tickets and badges, one page or one card for each name on a list.

| Preview | Quill | What it is |
| --- | --- | --- |
| <img src="previews/certificate.png" width="140" alt="The first page of the example Certificate"> | [Certificate](https://quillmark.dev/gallery/certificate/)<br>[`certificate`](quills/certificate/0.1.0) | Certificates of completion for a whole class, one landscape page for each recipient on the list |
| <img src="previews/award_certificate.png" width="140" alt="The first page of the example Award"> | [Award](https://quillmark.dev/gallery/award_certificate/)<br>[`award_certificate`](quills/award_certificate/0.1.0) | Awards and prizes for one winner or a whole list, one landscape page each with its own result and citation |
| <img src="previews/gift_certificate.png" width="140" alt="The first page of the example Gift certificates"> | [Gift certificates](https://quillmark.dev/gallery/gift_certificate/)<br>[`gift_certificate`](quills/gift_certificate/0.1.0) | Gift certificates for an amount or a service, three to a sheet with lines to cut by |
| <img src="previews/event_ticket.png" width="140" alt="The first page of the example Event ticket"> | [Event ticket](https://quillmark.dev/gallery/event_ticket/)<br>[`event_ticket`](quills/event_ticket/0.1.0) | Numbered admission tickets with a tear-off stub, as a run or one for each seat on a list, eight to a sheet or one to a page for a print shop |
| <img src="previews/name_badge.png" width="140" alt="The first page of the example Name badges"> | [Name badges](https://quillmark.dev/gallery/name_badge/)<br>[`name_badge`](quills/name_badge/0.1.0) | Name badges for an event, one for each person on a list, sized for the inserts badge holders take |
| <img src="previews/business_cards.png" width="140" alt="The first page of the example Business cards"> | [Business cards](https://quillmark.dev/gallery/business_cards/)<br>[`business_cards`](quills/business_cards/0.1.0) | Business cards for each person in a small team, over one shared organization, for a print shop or for sheets of perforated card |

### School and community

Plans and papers for a class or a club.

| Preview | Quill | What it is |
| --- | --- | --- |
| <img src="previews/lesson_plan.png" width="140" alt="The first page of the example Lesson plan"> | [Lesson plan](https://quillmark.dev/gallery/lesson_plan/)<br>[`lesson_plan`](quills/lesson_plan/0.1.0) | A one-lesson plan with objectives, timed phases and a period ruler, its clock times and total computed |
| <img src="previews/syllabus.png" width="140" alt="The first page of the example Syllabus"> | [Syllabus](https://quillmark.dev/gallery/syllabus/)<br>[`syllabus`](quills/syllabus/0.1.0) | A course syllabus with a contact panel, a dated week-by-week schedule and a grading table that totals itself |
| <img src="previews/newsletter.png" width="140" alt="The first page of the example Newsletter"> | [Newsletter](https://quillmark.dev/gallery/newsletter/)<br>[`newsletter`](quills/newsletter/0.1.0) | A school or club newsletter in two columns, with a nameplate, a sorted calendar of dates, articles, notices and a contact box |

### Home and hobby

Pages for the kitchen, the wall and the game table.

| Preview | Quill | What it is |
| --- | --- | --- |
| <img src="previews/year_calendar.png" width="140" alt="The first page of the example Year calendar"> | [Year calendar](https://quillmark.dev/gallery/year_calendar/)<br>[`year_calendar`](quills/year_calendar/0.1.0) | A whole year on one sheet, twelve months with the household's holidays, birthdays and events marked in red and in shape |
| <img src="previews/recipe_card.png" width="140" alt="The first page of the example Recipe card"> | [Recipe card](https://quillmark.dev/gallery/recipe_card/)<br>[`recipe_card`](quills/recipe_card/0.1.0) | A recipe on an index card or a page, with fractions, times, oven conversions and a card that continues on its back |
| <img src="previews/menu.png" width="140" alt="The first page of the example Menu"> | [Menu](https://quillmark.dev/gallery/menu/)<br>[`menu`](quills/menu/0.1.0) | A centred menu for a restaurant, cafe or dinner, with prices, diet and allergy marks and their key computed per page |
| <img src="previews/character_sheet.png" width="140" alt="The first page of the example Character sheet"> | [Character sheet](https://quillmark.dev/gallery/character_sheet/)<br>[`character_sheet`](quills/character_sheet/0.1.0) | A two-page fifth-edition character sheet that works out modifiers, saves, skills and spell numbers from the scores you type, with room to pencil what changes at the table |
| <img src="previews/zine.png" width="140" alt="The first page of the example Zine"> | [Zine](https://quillmark.dev/gallery/zine/)<br>[`zine`](quills/zine/0.1.0) | A small self-published zine, typed page by page and printed as a sheet to fold, or as a booklet to staple |

### Official forms

US government PDF forms, each on its issuer's own page, filled from typed fields to print and sign.

| Preview | Quill | What it is |
| --- | --- | --- |
| <img src="previews/w9.png" width="140" alt="The first page of the example Form W-9"> | [Form W-9](https://quillmark.dev/gallery/w9/)<br>[`w9`](quills/w9/0.1.0) | The official IRS Form W-9 (Rev. March 2024), Request for Taxpayer Identification Number and Certification, filled from typed fields. Not affiliated with or endorsed by the IRS. |
| <img src="previews/w4.png" width="140" alt="The first page of the example Form W-4"> | [Form W-4](https://quillmark.dev/gallery/w4/)<br>[`w4`](quills/w4/0.1.0) | The official IRS Form W-4 for 2027, Employee's Withholding Certificate, filled from typed fields. Not affiliated with or endorsed by the IRS. |
| <img src="previews/i9.png" width="140" alt="The first page of the example Form I-9"> | [Form I-9](https://quillmark.dev/gallery/i9/)<br>[`i9`](quills/i9/0.1.0) | The official USCIS Form I-9 (edition 01/20/25), Employment Eligibility Verification, filled from typed fields. Not affiliated with or endorsed by USCIS or DHS. |
<!-- catalogue:end -->

## Layout

| Path | Holds |
| --- | --- |
| `quills/<name>/<x.y.z>/` | A quill: `Quill.yaml`, `plate.typ`, `provenance.yaml`, and the assets and packages it carries |
| `kits/<kit>/` | The Typst package a family of quills shares |
| `design/<name>/` | A quill's brief and its stress documents |
| `references/<name>/` | The renders every engine release is compared against |
| `previews/<name>.png` | The first page of each example |
| `gallery.yaml` | The catalogue: which quills show, under which heading, in what order |
| `app.yaml` | Quillmark App over the gallery's quills |
| `site/`, `scripts/site.mjs` | The published site's stylesheet and its generator |

| Command | Does |
| --- | --- |
| `npm run check` | Gates every quill: it renders clean and carries what the standard asks |
| `npm run references` | Compares every render with its reference |
| `npm run kits` | Copies each kit's package into its quills |
| `npm run serve` | Opens the quills in the editor, redrawn on every save |
| `npm run site` | Writes the site into `dist/` |
| `npm run readme` | Rewrites the generated parts of this file |

## Contribute

[AUTHORING.md](AUTHORING.md) is the standard every quill here meets: its schema, example content, plate, design, fonts and provenance, and what proves it done. A new quill adds its directory, its brief and fixtures, its reference renders and its name in `gallery.yaml`.

## Licence

Layouts, plates and schemas are under [Apache-2.0](LICENSE). Example content is under [MIT-0](LICENSE-EXAMPLES), so a document started from an example owes no attribution. A quill that carries someone else's wording or files says so in its `provenance.yaml`, with the licence and the attribution each asks. Fonts ship whole and unmodified beside their own licence texts.

## Quillmark

Quillmark renders these quills: [quillmark.dev](https://quillmark.dev/) documents it, and [birdorbs/quillmark](https://github.com/birdorbs/quillmark) holds its source. [Creating Quills](https://quillmark.dev/quills/creating-quills/) starts a quill of your own.
