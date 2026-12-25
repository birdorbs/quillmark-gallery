# Quillmark Gallery

Everyday documents you fill in like a form, and download as PDF or Word.

**[Browse the gallery](https://gallery.quillmark.dev/)**

<p>
<a href="https://gallery.quillmark.dev/invoice/"><img src="previews/invoice.png" width="23%" alt="An invoice"></a>
<a href="https://gallery.quillmark.dev/resume/"><img src="previews/resume.png" width="23%" alt="A resume"></a>
<a href="https://gallery.quillmark.dev/menu/"><img src="previews/menu.png" width="23%" alt="A menu"></a>
<a href="https://gallery.quillmark.dev/certificate/"><img src="previews/certificate.png" width="23%" alt="A certificate"></a>
</p>

## Use a quill

A quill is a document template. Open any of them in the [gallery](https://gallery.quillmark.dev/) and fill it in there. To make one your own, with Node.js 22 or later:

<!-- use:start -->
```sh
npx quillmark@latest init my-invoice --from invoice
npx quillmark@latest serve my-invoice --watch --open
```
<!-- use:end -->

Your copy opens in the browser, and the page redraws on every save.

## Use these in your app

An app that renders in the browser loads every quill at once with [`@quillmark/quiver`](https://www.npmjs.com/package/@quillmark/quiver):

```js
import { Quiver } from '@quillmark/quiver';

const quiver = await Quiver.fromBuiltUrl('https://gallery.quillmark.dev/app/quiver/');
const quill = await quiver.getQuill('invoice');
```

[`quiver.json`](https://gallery.quillmark.dev/app/quiver/quiver.json) lists the quills and versions it holds. [`llms.txt`](https://gallery.quillmark.dev/llms.txt) indexes the gallery for a model: each quill with its page, its schema and its file.

## Catalogue

<!-- catalogue:start -->
**Billing**<br>
[Invoice](https://gallery.quillmark.dev/invoice/) · [Quote](https://gallery.quillmark.dev/quote/) · [Receipt](https://gallery.quillmark.dev/receipt/) · [Purchase order](https://gallery.quillmark.dev/purchase_order/) · [Packing slip](https://gallery.quillmark.dev/packing_slip/) · [Timesheet](https://gallery.quillmark.dev/timesheet/) · [Statement of account](https://gallery.quillmark.dev/statement_of_account/) · [Credit note](https://gallery.quillmark.dev/credit_note/) · [EU invoice](https://gallery.quillmark.dev/eu_invoice/) · [Swiss QR invoice](https://gallery.quillmark.dev/swiss_qr_invoice/)

**Job search**<br>
[Resume](https://gallery.quillmark.dev/resume/) · [Classic resume](https://gallery.quillmark.dev/classic_resume/) · [Two-column resume](https://gallery.quillmark.dev/resume_two_column/) · [Cover letter](https://gallery.quillmark.dev/cover_letter/)

**Meetings and reports**<br>
[Report](https://gallery.quillmark.dev/report/) · [Status report](https://gallery.quillmark.dev/status_report/) · [Minutes](https://gallery.quillmark.dev/meeting_minutes/) · [Agenda](https://gallery.quillmark.dev/meeting_agenda/) · [Project proposal](https://gallery.quillmark.dev/project_proposal/) · [Statement of work](https://gallery.quillmark.dev/statement_of_work/)

**Letters and office**<br>
[Letter](https://gallery.quillmark.dev/letter/) · [Memo](https://gallery.quillmark.dev/memo/) · [Offer letter](https://gallery.quillmark.dev/offer_letter/) · [Resignation letter](https://gallery.quillmark.dev/resignation_letter/) · [Press release](https://gallery.quillmark.dev/press_release/) · [Direct deposit form](https://gallery.quillmark.dev/direct_deposit_form/)

**Engineering**<br>
[Security report](https://gallery.quillmark.dev/security_report/) · [Incident postmortem](https://gallery.quillmark.dev/incident_postmortem/) · [Design document](https://gallery.quillmark.dev/design_doc/)

**Agreements**<br>
[Mutual NDA](https://gallery.quillmark.dev/mutual_nda/) · [Services Agreement](https://gallery.quillmark.dev/services_agreement/) · [Contributor Agreement](https://gallery.quillmark.dev/contributor_agreement/)

**Recognition and events**<br>
[Certificate](https://gallery.quillmark.dev/certificate/) · [Award](https://gallery.quillmark.dev/award_certificate/) · [Gift certificates](https://gallery.quillmark.dev/gift_certificate/) · [Event ticket](https://gallery.quillmark.dev/event_ticket/) · [Name badges](https://gallery.quillmark.dev/name_badge/) · [Business cards](https://gallery.quillmark.dev/business_cards/)

**School and community**<br>
[Lesson plan](https://gallery.quillmark.dev/lesson_plan/) · [Syllabus](https://gallery.quillmark.dev/syllabus/) · [Newsletter](https://gallery.quillmark.dev/newsletter/)

**Home and hobby**<br>
[Year calendar](https://gallery.quillmark.dev/year_calendar/) · [Recipe card](https://gallery.quillmark.dev/recipe_card/) · [Menu](https://gallery.quillmark.dev/menu/) · [Character sheet](https://gallery.quillmark.dev/character_sheet/) · [Zine](https://gallery.quillmark.dev/zine/)

**Official forms**<br>
[Form W-9](https://gallery.quillmark.dev/w9/) · [Form W-4](https://gallery.quillmark.dev/w4/) · [Form I-9](https://gallery.quillmark.dev/i9/)
<!-- catalogue:end -->

## Contribute

[AUTHORING.md](AUTHORING.md) is the standard every quill here meets: its schema, example content, plate, design, fonts and provenance, and what proves it done. A new quill adds its directory, its brief and fixtures, its reference renders, and its name and opening line in `gallery.yaml`.

## Licence

Layouts, plates and schemas are under [Apache-2.0](LICENSE). Example content is under [MIT-0](LICENSE-EXAMPLES), so a document started from an example owes no attribution. A quill that carries someone else's wording or files says so in its `provenance.yaml`, with the licence and the attribution each asks. Fonts ship whole and unmodified beside their own licence texts.

## Quillmark

Quillmark renders these quills: [quillmark.dev](https://quillmark.dev/) documents it, and [birdorbs/quillmark](https://github.com/birdorbs/quillmark) holds its source. [Creating Quills](https://quillmark.dev/quills/creating-quills/) starts a quill of your own.
