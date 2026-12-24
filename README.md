# Quillmark Gallery

Everyday documents you fill in like a form, and download as PDF or Word.

**[Browse the gallery](https://quillmark.dev/gallery/)**

<p>
<a href="https://quillmark.dev/gallery/invoice/"><img src="previews/invoice.png" width="23%" alt="An invoice"></a>
<a href="https://quillmark.dev/gallery/resume/"><img src="previews/resume.png" width="23%" alt="A resume"></a>
<a href="https://quillmark.dev/gallery/menu/"><img src="previews/menu.png" width="23%" alt="A menu"></a>
<a href="https://quillmark.dev/gallery/certificate/"><img src="previews/certificate.png" width="23%" alt="A certificate"></a>
</p>

## Use a quill

A quill is a document template. Open any of them in the [gallery](https://quillmark.dev/gallery/) and fill it in there. To run one on your machine, with Node.js 22 or later:

<!-- use:start -->
```sh
curl -LO https://quillmark.dev/gallery/quills/invoice-0.1.0.quill
npx quillmark@latest serve --open invoice-0.1.0.quill
```
<!-- use:end -->

Each quill's page has the commands to render it or make it your own.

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
**Billing**<br>
[Invoice](https://quillmark.dev/gallery/invoice/) · [Quote](https://quillmark.dev/gallery/quote/) · [Receipt](https://quillmark.dev/gallery/receipt/) · [Purchase order](https://quillmark.dev/gallery/purchase_order/) · [Packing slip](https://quillmark.dev/gallery/packing_slip/) · [Timesheet](https://quillmark.dev/gallery/timesheet/) · [Statement of account](https://quillmark.dev/gallery/statement_of_account/) · [Credit note](https://quillmark.dev/gallery/credit_note/) · [EU invoice](https://quillmark.dev/gallery/eu_invoice/) · [Swiss QR invoice](https://quillmark.dev/gallery/swiss_qr_invoice/)

**Job search**<br>
[Resume](https://quillmark.dev/gallery/resume/) · [Two-column resume](https://quillmark.dev/gallery/resume_two_column/) · [Cover letter](https://quillmark.dev/gallery/cover_letter/)

**Meetings and reports**<br>
[Report](https://quillmark.dev/gallery/report/) · [Status report](https://quillmark.dev/gallery/status_report/) · [Minutes](https://quillmark.dev/gallery/meeting_minutes/) · [Agenda](https://quillmark.dev/gallery/meeting_agenda/) · [Project proposal](https://quillmark.dev/gallery/project_proposal/) · [Statement of work](https://quillmark.dev/gallery/statement_of_work/)

**Letters and office**<br>
[Letter](https://quillmark.dev/gallery/letter/) · [Memo](https://quillmark.dev/gallery/memo/) · [Offer letter](https://quillmark.dev/gallery/offer_letter/) · [Resignation letter](https://quillmark.dev/gallery/resignation_letter/) · [Press release](https://quillmark.dev/gallery/press_release/) · [Direct deposit form](https://quillmark.dev/gallery/direct_deposit_form/)

**Engineering**<br>
[Security report](https://quillmark.dev/gallery/security_report/) · [Incident postmortem](https://quillmark.dev/gallery/incident_postmortem/) · [Design document](https://quillmark.dev/gallery/design_doc/)

**Agreements**<br>
[Mutual NDA](https://quillmark.dev/gallery/mutual_nda/) · [Services Agreement](https://quillmark.dev/gallery/services_agreement/) · [Contributor Agreement](https://quillmark.dev/gallery/contributor_agreement/)

**Recognition and events**<br>
[Certificate](https://quillmark.dev/gallery/certificate/) · [Award](https://quillmark.dev/gallery/award_certificate/) · [Gift certificates](https://quillmark.dev/gallery/gift_certificate/) · [Event ticket](https://quillmark.dev/gallery/event_ticket/) · [Name badges](https://quillmark.dev/gallery/name_badge/) · [Business cards](https://quillmark.dev/gallery/business_cards/)

**School and community**<br>
[Lesson plan](https://quillmark.dev/gallery/lesson_plan/) · [Syllabus](https://quillmark.dev/gallery/syllabus/) · [Newsletter](https://quillmark.dev/gallery/newsletter/)

**Home and hobby**<br>
[Year calendar](https://quillmark.dev/gallery/year_calendar/) · [Recipe card](https://quillmark.dev/gallery/recipe_card/) · [Menu](https://quillmark.dev/gallery/menu/) · [Character sheet](https://quillmark.dev/gallery/character_sheet/) · [Zine](https://quillmark.dev/gallery/zine/)

**Official forms**<br>
[Form W-9](https://quillmark.dev/gallery/w9/) · [Form W-4](https://quillmark.dev/gallery/w4/) · [Form I-9](https://quillmark.dev/gallery/i9/)
<!-- catalogue:end -->

## Contribute

[AUTHORING.md](AUTHORING.md) is the standard every quill here meets: its schema, example content, plate, design, fonts and provenance, and what proves it done. A new quill adds its directory, its brief and fixtures, its reference renders, and its name and opening line in `gallery.yaml`.

## Licence

Layouts, plates and schemas are under [Apache-2.0](LICENSE). Example content is under [MIT-0](LICENSE-EXAMPLES), so a document started from an example owes no attribution. A quill that carries someone else's wording or files says so in its `provenance.yaml`, with the licence and the attribution each asks. Fonts ship whole and unmodified beside their own licence texts.

## Quillmark

Quillmark renders these quills: [quillmark.dev](https://quillmark.dev/) documents it, and [birdorbs/quillmark](https://github.com/birdorbs/quillmark) holds its source. [Creating Quills](https://quillmark.dev/quills/creating-quills/) starts a quill of your own.
