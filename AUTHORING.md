# Authoring a gallery quill

The standard every quill in this gallery meets. A quill here is an exemplar: someone copies it to start their own, a developer sends it data, and a model reads its schema to fill it in. Read [Creating Quills](https://quillmark.dev/quills/creating-quills/), the [Quill.yaml reference](https://quillmark.dev/quills/quill-yaml-reference/) and [Writing a Plate](https://quillmark.dev/quills/typst-backend/) first; this page adds only what the gallery asks beyond them.

## Layout

| Path | Holds |
| --- | --- |
| `quills/<name>/0.1.0/` | The quill: `Quill.yaml`, `plate.typ`, `provenance.yaml`, `assets/`, `packages/` |
| `kits/<kit>/` | A kit: `kit.yaml` and the Typst package its quills share |
| `design/<name>/brief.md` | What the document is, who fills it, and the design decisions taken |
| `design/<name>/fixtures/` | Stress documents: `minimal.md`, `maximal.md`, and one for each layout a choice switches |
| `design/<name>/showcase.md` | The full document the gallery shows, where the example is sparse ([Showcase](#showcase)) |
| `references/<name>/` | The reference renders every engine release is compared against |
| `previews/<name>.png` | The first page of the showcase, or else of the example |
| `gallery.yaml` | The catalogue: which quills show, under which heading, in what order, and the line each quill's page opens with |
| `app.yaml` | Quillmark App over the gallery's quills |
| `site/`, `scripts/site.mjs` | The published site's stylesheet and its generator |

Everything in a quill's directory ships in its `.quill` file, so briefs, fixtures and renders live outside it.

| Command | Does |
| --- | --- |
| `npm run check` | Gates every quill: it renders clean and carries what this standard asks |
| `npm run references` | Compares every render with its reference |
| `npm run kits` | Copies each kit's package into its quills |
| `npm run serve` | Opens the quills in the live editor, redrawn on every save |
| `npm run site` | Writes the site into `dist/` |
| `npm run readme` | Rewrites the generated parts of the README |

## Schema

The schema is the quill's interface. A writer sees it as a form, a developer as a JSON Schema, a model as the whole of what it knows.

1. **Name fields in the writer's words.** `bill_to`, not `customer_entity`. A key reads well humanized, since that is its label; set `title` only where it does not.
2. **Order fields by the writer's task.** What every document fills comes first, what most leave alone comes last. Group what belongs together under an `object`, and keep groups shallow.
3. **Give every field a `description`** that says what to type, in one or two short sentences, and when to leave it blank. It is the help text and the instruction a model follows. Say what the plate does with the value where that is not obvious: "The due date counts from it."
4. **Give every field an `example`**, so the example document is a finished page. A field left without one must look right at its default.
5. **Store facts, compute the rest.** A total, a due date, a count, a page number and a day of the week are the plate's to compute. A field never holds what another field determines.
6. **Type by meaning.** A closed set is an `enum` of stable `snake_case` ids, mapped to words in the plate. A day is a `date`. An amount is a `number` in the currency's major unit beside a `currency` enum of ISO 4217 codes. Text a writer may emphasise is `richtext`; a name, a number or a reference is `text`.
7. **Bound what the page bounds.** An array the page holds only so many rows of takes `max`. A number that cannot be negative takes `min: 0`. A box of fixed size warns through `qm.warn` when its value does not fit.
8. **Use `t?` where zero is an answer.** A `number` nobody answered reads `0`; where the plate must tell that from a written zero, the type is optional.
9. **A repeated record is a row, a written part is a card.** Line items, attendees, skills and the items of an agenda are arrays of objects. A finding with its write-up, an appendix and an article are cards with a body. A record that holds more than one text, or that has to be seen as a list to be put in order, stays a row even where one of its fields is prose.
10. **Share vocabulary across the gallery.** The same thing carries the same key and shape in every quill, so data moves between them:

| Thing | Shape |
| --- | --- |
| A person or organisation | An `object` with `name`, then what the page prints of `address` (`text`, `shape: lines`), `email`, `phone`, `website`, `tax_id` |
| The sender and the receiver | `from` and `to`; in billing, `from` and `bill_to` |
| A document's own number | `number`, a `text` |
| A day | A `date` named for the event: `issued`, `due`, `effective`, `held_on`. A document dated when written takes `default: today` |
| Money | `number` fields and one `currency` enum |
| Line items | `items`, rows of `description`, `detail`, `quantity`, `rate` |
| Paper | `paper`, an enum of `us_letter` and `a4`, default `us_letter`, declared last among the ungrouped fields, since groups follow them |

The resume kit's quills take their keys from [JSON Resume](https://jsonresume.org/schema), so data people already keep fills them.

11. **Offer `paper` on a document printed on office paper.** The design holds on both sizes. A document whose size is its format, such as a badge, a card or an official form, has none.
12. **Put what heads a card in its title, and give a title no default.** An article's headline is its card's title, declared under `title:`, and not a field. A document's or a card's title is what the writer typed: blank prints nothing, or the word the plate supplies so that the PDF has a first heading. A new card starts with the `$title` its kind's `seed` gives, or else its label. Where the label is no title, as "Finding" is none, seed `$title: ""`, so that an empty card stays empty in the blank form.

## Changing a quill

- **Every quill stays at 0.1.0 and changes in place.** There are no older versions to keep, so rename a field, move it or change its type wherever that makes the quill better.
- **A visitor's draft survives an update the quill can still read, and is reset by one it cannot.** The browser keeps the draft. The page opens on the example instead where the draft holds a field, a card, a body or an enum member the quill no longer declares, or a value of another type. Nothing is migrated.
- **A changed meaning needs a changed name.** Where a field keeps its key and type and comes to mean something else, rename it, or old drafts print it wrongly.

## Example content

- Every word of sample text is written for this gallery. No vendor's sample text, no lorem ipsum.
- Organisations are the Birdorbs companies, whose names, logos and colours have their source in [birdorbs/quillmark](https://github.com/birdorbs/quillmark/tree/main/crates/fixtures/resources/birdorbs). A quill that shows a logo keeps its own copy. A fixture may invent another to test a long name or a script. People are invented and plausible.
- Email addresses and websites end in `.example`, a company's under `birdorbs.example`, and telephone numbers use the 555-01xx range.
- A kit shares one cast, so its documents read as one business's paperwork.
- The example is the page most people judge the quill by. It is full enough to show every part, and short enough to sit well on its page.

## Showcase

An example document holds at most one card of each kind and no picture, so a quill built of cards or made for pictures looks sparse in it. `design/<name>/showcase.md` is an ordinary document of the quill that leads in the example's place: the gallery's pictures, thumbnail and "Example document" come from it, and the editor on its page opens on it.

- **Write one only where the example undersells the quill.** A document with a place for a logo gets one, since its example cannot hold the logo. A form or a page that is already finished has none.
- **Make it the document a real writer would be proud of**, not a stress test: one believable subject, every part the quill is known for, its pages full and its last page not a stub. The first page is the thumbnail, so it carries the design.
- **It holds to the rules above for example content**, and to no warning at all: `npm run check` fails on any.
- **A picture is a PNG or JPEG under `design/<name>/`**, in `images/` or shared with the fixtures as `fixtures/images/…`, with alt text. Keep it under about 200 KB, since a visitor downloads it to open the editor.

After writing or changing one, run `npm run references -- --update <name>`, then `npm run readme`.

## Plate

1. **Print with `qm.ink`, claim computed content with `qm.region`.** `quillmark check --regions` over the example lists no filled field a click cannot reach.
2. **The blank is a page someone may print.** State which blank the document has in its brief. A *document* blank prints nothing the writer did not type: a label appears only with content under it. A *paper form* blank prints its labels over rules to write on by hand.
3. **Design constants open the plate**: the palette, the typefaces and the measures, named once and used by name.
4. **Set `document(title:, author:)` and `text(lang:)`.** The first heading is level 1, and a title is a heading rather than large text, so the PDF passes as PDF/UA-1.
5. **Use real typography**: curly quotes, en dashes in ranges, a true minus sign and multiplication sign, lining tabular figures in columns of numbers, old-style or proportional figures in running text where the face offers them.
6. **Nothing overlaps and nothing falls off the page**, at the minimal and the maximal fixture alike. A table that outgrows its page repeats its header on the next. A block that must stay whole is `breakable: false`.
7. **The page copies out as it was typed.** No kit or plate puts an invisible character, such as a zero-width space, a soft hyphen or a word joiner, into the text: an empty `box()` offers a line break and `hide(sym.wj)` refuses one, and neither is copied. Keep an address or a code out of a `box`, whose hyphens reach Word as U+2011.
8. **A plate reads top to bottom as the page does.** No comment the code carries itself.
9. **Word export loses nothing it need not.** Render `-f docx` and read the `docx::` warnings; record in the brief what Word cannot hold.

## Design

A gallery quill looks like the work of a designer who cares about the document's job.

- **Start from the convention.** A reader recognises an invoice, a memo or a certificate before reading a word. Learn what the document always carries and where, then design within that.
- **One idea per quill.** A typeface pairing, one accent colour, one recurring device. Restraint reads as confidence.
- **A type scale of few sizes**, each with a job. Hierarchy comes from size, weight, colour and space, in that order of last resort.
- **Align to a grid.** Left edges line up down the page. Numbers align on the right. Space between parts is larger than space within them.
- **Print-honest.** The page works on an office laser printer in black and white, and wastes no ink on floods of colour that carry nothing.
- **A kit shares one design.** Its quills take their palette, typefaces and components from the kit's package, and differ only where their jobs differ.
- **Its own voice.** A quill outside a kit takes a typeface pairing no other quill or kit uses, so the gallery shows range.
- **Original.** The layout, palette, ornament and typeface choices are made here. Nothing is traced from a vendor's template.

## Fonts

A quill carries every face its plate names, as whole, unmodified files under `assets/fonts/` or its kit's package, each beside its licence text. Only fonts under the SIL Open Font License or a more permissive licence are carried. Static instances only: the engine reads no variable font axis.

## Provenance

Each quill carries `provenance.yaml`, which `npm run check` validates:

```yaml
origin: original            # original | built-from-standard | ported-wording | official-form | derived
kit: billing                # the kit it belongs to, or `kits: [letter, resume]` where it takes more than one
blank: document             # document | paper-form
source:                     # required unless origin is original
  name: Common Paper Mutual NDA
  url: https://github.com/CommonPaper/Mutual-NDA
  version: "1.0"
  retrieved: 2026-12-23
licence:
  layout: Apache-2.0
  example: MIT-0
  wording: CC-BY-4.0        # only where the quill carries someone else's wording
attribution: Based on the Common Paper Mutual NDA, CC BY 4.0.
changes: Set in Typst; blanks became fields; wording unchanged.
third_party_files: []       # each as { path, source, licence }
fonts:
  - { family: Figtree, licence: OFL-1.1, licence_file: assets/fonts/OFL-Figtree.txt, reserved_name: none, modified: false }
packages: []                # each vendored Typst package as { name, version, licence, source }
recheck: none               # none | quarterly, for official forms and versioned standards
```

A kit's package carries its own `provenance.yaml` for the fonts and code it brings.

## Kits

A kit is a family of quills over one design and one vocabulary. A kit may also be a utility with no design of its own, which any quill or kit uses beside another. Its shared Typst lives in `kits/<kit>/package/`, and `npm run kits` copies that package into each member's `packages/`, since a quill is self-contained and imports only what it carries. Edit the kit, never the copy; `npm run check` fails where they differ.

## Verification

A quill is done when all of these hold. `npm run check` runs the mechanical ones.

1. `quillmark check --strict` passes: the empty document, the blank form and the example render with no warning.
2. Every fixture renders with no error, and every page of every render has been looked at: the showcase, the example, the blank form, `minimal`, `maximal`, and each layout a choice switches, on each paper size.
3. `quillmark check --regions` reaches every filled field of the example.
4. The Word file opens and reads as the same document.
5. The form reads well in the app: `quillmark serve --watch <name>` shows the fields in a sensible order, with labels and help a stranger understands.
6. A port matches its source: `compare.mjs` inside 1 pt where the source is a PDF, and a side-by-side look in every case.
7. `provenance.yaml` is complete and true.
8. The reference renders are committed: `npm run references -- --update <name>`.
