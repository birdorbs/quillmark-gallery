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

An app that renders in the browser loads every quill at once from the gallery's packed quiver with `Quiver.fromBuiltUrl('https://quillmark.dev/gallery/app/quiver/')`, from [`@quillmark/quiver`](https://www.npmjs.com/package/@quillmark/quiver).

## Catalogue

<!-- catalogue:start -->
### Billing

One business's paperwork from quote to receipt, over one set of line-item fields.

| Preview | Quill | What it is |
| --- | --- | --- |
|  | [Invoice](https://quillmark.dev/gallery/invoice/)<br>[`invoice`](quills/invoice/0.1.0) | An invoice that computes its amounts, tax, total, due date and balance from typed line items |

### Meetings and reports

Long and short reports with a Markdown body, and the papers a meeting needs.

| Preview | Quill | What it is |
| --- | --- | --- |
|  | [Status report](https://quillmark.dev/gallery/status_report/)<br>[`status_report`](quills/status_report/0.2.0) | A one-page project status report, with its state and one entry per milestone |

### Letters and office

Correspondence that fits a window envelope, and the office forms around it.

| Preview | Quill | What it is |
| --- | --- | --- |
|  | [Letter](https://quillmark.dev/gallery/letter/)<br>[`letter`](quills/letter/0.1.0) | A letter on cream paper under a letterhead in spaced capitals, with enclosures and numbered P.S. notes |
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
