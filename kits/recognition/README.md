# The recognition kit

One design for documents made one per name on a list: Fraunces in its light display cut for names and titles, Archivo Expanded for the small type, and a border of woven hairlines that runs round the page and closes on itself as a seal. The quills in `kit.yaml` share it.

The kit is a Typst package, `recognition-kit`, under `package/`. `npm run kits` copies it into each member quill at `packages/recognition-kit/`; a quill joins by writing `kit: recognition` in its `provenance.yaml`. Edit the kit here, never the copy. The fonts and the QR encoder travel inside the package, so a member quill carries neither.

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/recognition-kit:0.1.0" as kit
```

Import it under a name, never with `*`. A name that opens with an underscore is the kit's own and may change; everything else is on this page. The cast for every example is the Alder Quay School of Craft, in `kit.yaml`.

## A sibling, whole

Gift vouchers, three to a sheet, for a quill with `vouchers` (rows of `name`, `value` and `code`), `verify_at`, `accent`, `paper` and `from.name`. It passes `quillmark check --strict` as it stands.

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/recognition-kit:0.1.0" as kit

#let d = qm.data
#let (width, height, edge) = (8in, 3.5in, 24pt)

#show: kit.sheet.with(paper: d.paper, title: "Gift certificates", author: qm.str(d.from.name))

#let voucher(row) = {
  let check = kit.verification(d.verify_at, number: if row != none { row.code })
  place(dx: edge, dy: edge, kit.border(width - 2 * edge, height - 2 * edge, accent: d.accent, band: 6pt, corner: 22pt))
  show: block.with(width: 100%, height: 100%, inset: (x: 0.75in, y: 0.65in))
  kit.parts(
    gap: 14pt,
    head: kit.issuer(name: qm.ink(d, "from.name")),
    foot: kit.sign-row(
      columns: (1.6in, 1.6in),
      (value: kit.cell(row, "value"), caption: [Value]),
      (value: kit.cell(row, "code"), caption: [Code]),
      under: 14pt,
    ),
    kit.write-on(kit.fit(kit.cell(row, "name"), size: 30pt, width: 70%, field: kit.cell-path(row, "name")), height: 44pt, drop: 10pt, width: 70%),
  )
  if check != none { place(right + horizon, kit.qr(check.link, alt: "QR code for " + check.words)) }
}

#kit.card-sheet(d.vouchers, voucher, width: width, height: height, paper: d.paper)
```

## Rows

A document in this kit is a list of rows and a function that draws one. An empty list draws the blank, by calling the function with `none`, so a plate reads a row through `cell` and never by `row.name`.

| Name | Does |
| --- | --- |
| `each-page(rows, draw)` | One page for each row. `draw(row)` fills the page inside its margins. |
| `card-sheet(rows, draw, width: 85mm, height: 55mm, paper: "us_letter", landscape: false, gutter: 0pt, marks: true)` | Cards of an exact size, as many to a sheet as the paper holds, centred, in order across and down. Cut marks stand 3 mm long outside the cards, or at the paper's edge on the cut itself where there is no room outside. The blank is one full sheet. Each sheet is a page without margins, whatever `sheet` set; give both the same `paper`. |
| `cell(row, key, ..pattern)` | What the row prints under `key`, tied to its field, with a date's pattern where it takes one. `none` where it is blank. |
| `cell-path(row, key)` | The field's address, for `qm.region`, `qm.warn` and a component's `field`. `none` on the blank. |

## Page

| Name | Does |
| --- | --- |
| `sheet(paper: "us_letter", landscape: false, title: none, author: none, lang: "en", accent: "indigo", frame: none, margin: (x: 84pt, top: 82pt, bottom: 70pt), body)` | Sets the page, the text and the PDF's title: `#show: kit.sheet.with(..)`. `frame` is `"seal"` for the border with its ring at the lower right, `"plain"` for four like corners, `none` for no border. |
| `parts(head: none, foot: none, gap: 34pt, clear: 20pt, field: none, warning: .., body)` | A page or a card in three parts: the foot stands at the bottom, `clear` of the body, and a body too tall for the space is scaled down and warns `field`. |
| `in-seal(body)` | Places `body(radius)` in the ring of `frame: "seal"`. `radius` is what is clear. Call it straight inside what `each-page` draws. |

`sheet` styles only the document it wraps. It draws the ʻokina, which neither face has, as a left single quotation mark.

## Parts

Each takes `qm.ink(..)` or `cell(..)` straight in. A blank value prints nothing, or the rule to write it on.

| Name | Does |
| --- | --- |
| `issuer(name: none, mark: none, caption: [Issued by], width: 300pt, height: 40pt)` | The organisation: a logo, the name, or both where the logo is not a wordmark. With neither, a rule over `caption`. |
| `title(body, accent: "indigo")` | The document's title, its one level-1 heading. |
| `fit(body, size: 60pt, width: 100%, least: 18pt, field: none, warning: ..)` | One line of display type, made smaller where it is too long. Under `least` it warns `field`, and still fits. |
| `write-on(value, caption: none, width: 100%, height: 40pt, drop: 5pt)` | A value over a rule, or the rule alone. |
| `sign-row(..entries, columns: auto, gutter: 20pt, under: 31pt)` | Rules side by side. An entry is a `signature`, or a dictionary of `value` (over the rule), `name` or else `caption`, and `note` (under it). |
| `signature(name: none, title: none, image: none, caption: [Signature])` | An entry of `sign-row`: a scan of the signature, or room to sign. |
| `label(body, fill: muted)`, `small(body, fill: muted)` | A tracked small-cap label; small type. |
| `bounded(draw, width: 180pt, height: 40pt)` | A picture held inside a box, its proportions kept. |

`mark`, `image` and `bounded` take a function of named size arguments, since a picture is measured before it is sized: `(..size) => qm.image(d.from, "logo", decorative: true, ..size)`.

## Ornament

| Name | Does |
| --- | --- |
| `border(width, height, accent: "indigo", seal: none, band: 8pt, corner: 30pt, wave: 25)` | The woven border, measured to the middle of its band, for a card or a panel. `seal` is the radius of the ring, or `none`. |
| `rosette(diameter, accent: "indigo")` | A round ornament of the same threads. |

Both are computed from sine waves in `weave.typ` and drawn as one vector picture, which a screen reader passes over. The ring is ornament. Never set words in it that claim an authority the issuer has not got: no state arms, no "official seal", no accreditation.

## Verification

| Name | Does |
| --- | --- |
| `verification(address, number: none)` | `(words, link)` for one row: what to print and what to encode, with `{number}` in the address replaced and `https://` added where no scheme is given. `none` without an address, or where the row lacks the number it asks for. |
| `qr(payload, side: 72pt, alt: "QR code", field: none, warning: ..)` | A QR code in black, its quiet zone inside `side`. Modules under 0.4 mm warn `field`. |

The encoder is [qrypst](https://typst.app/universe/package/qrypst) 0.1.1, carried whole in `package/qrypst/`: 42 KB of WebAssembly under the Unlicense, with qrcodegen under MIT inside it. The others looked at were tiaoma (840 KB, every barcode there is), cades (needs a JavaScript interpreter package) and zebra (113 KB, QR and Data Matrix). A sibling that needs a one-dimensional barcode should look at tiaoma again.

## Constants

| Name | Holds |
| --- | --- |
| `inks`, `pair(accent)` | The accents, `indigo`, `forest`, `oxblood` and `graphite`, each `first` (ornament and title) and `second` (the one thread) |
| `black`, `muted`, `rule` | The text's ink, the small type's, and the stroke of a rule |
| `display`, `serif`, `sans` | Fraunces 144pt (light), Fraunces 9pt (light, light italic, semibold), Archivo (expanded: `stretch: 125%`) |
| `size` | `label` 6.5 pt, `small` 8, `body` 11.5, `lead` 25, `title` 30, `name` 60 |
| `papers`, `date-pattern(paper)` | Each paper's size and how it writes a date |

The faces cover Latin with every accent of the European languages, Turkish and Vietnamese. They have no Greek, Cyrillic, Arabic or CJK: a name in those scripts draws the engine's `typst::missing_glyph` warning.

## Word

`place` with a table inside is measured from the ink, so room to sign belongs to `parts` (`clear`) and not to a tall empty row. Spaces between rules are columns of their own, since Word gives a grid's gutter to the cell beside it.
