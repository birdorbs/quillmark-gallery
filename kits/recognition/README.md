# The recognition kit

One design for documents made one per name on a list: Fraunces in its light display cuts for names and titles, Archivo Expanded for the small type, and borders of woven hairlines: a cord that loops over itself in the corner as a seal, or a chain that runs in under a medallion. The quills in `kit.yaml` share it.

The kit is a Typst package, `recognition-kit`, under `package/`. `npm run kits` copies it into each member quill at `packages/recognition-kit/`; a quill joins by writing `kit: recognition` in its `provenance.yaml`. Edit the kit here, never the copy. The fonts travel inside the package. The sheets of cards and the QR codes come from the [cards kit](../cards/README.md), which `npm run kits` copies in beside this one; a plate imports only this kit.

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/recognition-kit:0.1.0" as kit
```

Import it under a name, never with `*`. A name that opens with an underscore is the kit's own and may change; everything else is on this page. The cast for every example is Birdorbs Elementary School, in `kit.yaml`.

<p>
<img src="https://raw.githubusercontent.com/birdorbs/quillmark/main/crates/fixtures/resources/birdorbs/elementary.svg" height="64" alt="Birdorbs Elementary School">
</p>

## Two siblings, whole

Both pass `quillmark check --strict` as they stand. Each is a start and not a finished design.

Gift vouchers, three to a sheet, with the loop on a card: a quill with `vouchers` (rows of `name`, a `value` that is a `number`, and `code`), `verify_at` (an address with `{code}` in it), `accent`, `paper` and `from.name`. Its `provenance.yaml` names `kits: [recognition, money]`.

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/recognition-kit:0.1.0" as kit
#import "@local/money-kit:0.1.0": money

#let d = qm.data
#let (width, height, edge, ring) = (8in, 3.5in, 24pt, 46pt)

#show: kit.sheet.with(paper: d.paper, title: "Gift certificates", author: qm.str(d.from.name))

#let voucher(row) = {
  let check = kit.verification(d.verify_at, number: if row != none { row.code }, key: "code")
  let sum = if row != none { money(row.value, whole: true) }
  place(dx: edge, dy: edge, kit.border(
    width - 2 * edge,
    height - 2 * edge,
    accent: d.accent,
    seal: ring,
    band: 6pt,
    corner: 22pt,
    body: room => if check != none {
      kit.qr(check.link, side: 1.4 * room, alt: "QR code for " + check.words, field: "verify_at")
    } else {
      kit.rosette(2 * room - 8pt, accent: d.accent)
    },
  ))
  show: block.with(width: 100%, height: 100%, inset: (x: 0.75in, y: 0.65in))
  kit.parts(
    gap: 18pt,
    head: grid(
      columns: (1fr, auto),
      kit.issuer(name: qm.ink(d, "from.name")),
      if row != none and row.code != "" { kit.label[Code]; h(0.6em); kit.code(kit.cell(row, "code")) },
    ),
    foot: block(width: 340pt, kit.write-on(
      kit.fit(kit.cell(row, "name"), size: 25pt, field: kit.cell-path(row, "name")),
      caption: [For],
      height: 44pt,
      drop: 8pt,
    )),
    if sum != none {
      kit.figure-line(qm.region(kit.cell-path(row, "value"), sum), accent: d.accent, width: 340pt, field: kit.cell-path(row, "value"))
    } else { kit.write-on(none, caption: [Value], width: 160pt) },
  )
}

#kit.each-card(d.vouchers, voucher, width: width, height: height, paper: d.paper)
```

A centred award with a medallion: a quill with `recipients` (rows of `name`), `title`, `reason`, a short `year`, `accent`, `paper` and `from.name`.

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/recognition-kit:0.1.0" as kit
#let d = qm.data
#show: kit.sheet.with(
  paper: d.paper, landscape: true, frame: "medal", accent: d.accent, title: "Award",
  margin: (x: 100pt, top: 160pt, bottom: 74pt),
)
#kit.each-page(d.recipients, row => {
  kit.parts(
    gap: 30pt,
    head: kit.issuer(name: qm.ink(d, "from.name"), width: 100%, align: center),
    foot: align(center, block(width: 400pt, kit.sign-row(
      align: center, gutter: 40pt,
      kit.signature(name: [Ingrid Solheim-Baptiste], title: [Director]),
      kit.signature(name: [Tomás Arreola], title: [Lead Instructor, Boatbuilding]),
    ))),
    align(center, {
      kit.title(qm.ink(d, "title"), accent: d.accent, align: center)
      v(18pt)
      kit.write-on(
        kit.recipient(kit.cell(row, "name"), align: center, field: kit.cell-path(row, "name")),
        height: 84pt, width: 88%, drop: 21pt, align: center,
      )
      v(18pt)
      block(width: 400pt, qm.ink(d, "reason"))
    }),
  )
  kit.in-seal(room => if d.year != "" { kit.fit(qm.ink(d, "year"), size: 24pt, width: 1.6 * room, align: center) })
})
```

## Rows

A document in this kit is a list of rows and a function that draws one. An empty list draws the blank, by calling the function with `none`, so a plate reads a row through `cell` and never by `row.name`. These functions are the cards kit's, under the same names, and its README says all they do. `cell` is that kit's too, but for the spaces round a pasted name, which it drops:

| Name | Does |
| --- | --- |
| `each-page(rows, draw)` | One page for each row. `draw(row)` fills the page inside its margins. |
| `each-card(rows, draw, back: none, width: 3.5in, height: 2in, paper: "us_letter", ..)` | One card for each row, of an exact size, edge to edge on the paper with ticks to cut by, or a page each. Each sheet is a page without margins, whatever `sheet` set; give both the same `paper`. |
| `card-grid(width, height, paper: "us_letter", landscape: false)` | How the cards lie: columns, lines, margins. |
| `cell(row, key, ..pattern)`, `cell-path(row, key)` | What a row prints under `key`, tied to its field, and the field's address. |
| `qr(payload, side: 72pt, alt: "QR code", least: 0.4mm, field: none, warning: ..)`, `qr-modules(payload)` | A QR code in black, and how many modules wide it is. |

## Page

| Name | Does |
| --- | --- |
| `sheet(paper: "us_letter", landscape: false, title: none, author: none, lang: "en", accent: "indigo", frame: none, ring: 58pt, margin: (x: 84pt, top: 82pt, bottom: 70pt), body)` | Sets the page, the text and the PDF's title: `#show: kit.sheet.with(..)`. `ring` is the radius of the loop or the medallion. |
| `parts(head: none, foot: none, gap: 34pt, clear: 20pt, field: none, warning: .., body)` | A page or a card in three parts: the foot stands at the bottom, `clear` of the body, and a body too tall for the space is scaled down and warns `field`. A `body` that is a function takes the height left over, to spend between its lines: `air => { v(0.5 * air); .. }`. |
| `in-seal(body)` | Places `body(radius)` in the loop or the medallion of the page's frame. `radius` is what is clear. Call it straight inside what `each-page` draws. |

| `frame` | Draws |
| --- | --- |
| `"seal"` | The cord, with its loop at the lower right. The certificate's. |
| `"medal"` | The chain with cut corners, and a medallion at its head whose foot is 142 pt from the top of the paper: give `margin` a `top` of about 160 pt. The award's. |
| `"plain"` | The cord with four like corners. Side by side with a certificate it reads as one with its seal missing, so give a new kind of document another frame. |
| a function | What `frame(width, height)` returns, drawn from the corner of the paper on every page. |
| `none` | Nothing. |

`sheet` styles only the document it wraps. It draws the ʻokina, which neither face has, as a left single quotation mark.

## Parts

Each takes `qm.ink(..)` or `cell(..)` straight in. A blank value prints nothing, or the rule to write it on.

| Name | Does |
| --- | --- |
| `issuer(name: none, mark: none, caption: [Issued by], width: 300pt, height: 40pt, align: left, fitted: false, lines: 1)` | The organisation: a logo, the name, or both where the logo is not a wordmark. With neither, a rule over `caption`. With `fitted: true` a long name prints smaller to stay on one line, or with `lines: 2` on two. |
| `title(body, accent: "indigo", align: left, bookmarked: true, ..)` | The document's title, its one level-1 heading, on one line. It takes `fit`'s `size` and the rest. |
| `recipient(body, lines: 2, fold: 56%, ..)` | The name a page is for, as a level-2 heading set by `fit`, whose arguments it takes. With the title's `bookmarked: false`, the PDF's bookmarks list the names. |
| `fit(body, size: 60pt, width: 100%, lines: 1, fold: 60%, align: left, least: 18pt, field: none, warning: ..)` | Display type on one line, smaller where it is too long. With `lines: 2`, text that would fall under the share `fold` of `size` goes on two lines of about one length instead. Under `least` it warns `field`, and still fits. |
| `figure-line(body, size: 48pt, accent: "indigo", ..)` | What the document is worth, as its headline, in lining figures and the accent's ink. It takes `fit`'s arguments. |
| `balanced(body, width: 100%, align: center)` | A few lines of text of about one length, for a citation or small print. A hyphenated word breaks only where that saves a line. |
| `code(body, size: 8pt, fill: muted)` | A number or a code, letter for letter as typed, with slashed zeros. Never put one in `label`, which sets capitals. |
| `unbroken(body)` | A few words kept on one line, such as a telephone number or a street address. A `box` would do it too, but Word receives the hyphens of a boxed text as another character. |
| `write-on(value, caption: none, width: 100%, height: 40pt, drop: 5pt, align: left)` | A value over a rule, or the rule alone. |
| `sign-row(..entries, columns: auto, gutter: 20pt, under: 31pt, align: left)` | Rules side by side. An entry is a `signature`, or a dictionary of `value` (over the rule), `name` or else `caption`, and `note` (straight under that). |
| `signature(name: none, title: none, image: none, caption: [Signature])` | An entry of `sign-row`: a scan of the signature, or room to sign. |
| `display(body, size: 30pt)` | Display type in the optical cut its size calls for. |
| `label(body, fill: muted)`, `small(body, fill: muted, size: 8pt)` | A tracked small-cap label; small type. |
| `bounded(draw, width: 180pt, height: 40pt)` | A picture held inside a box, its proportions kept. |

To centre a page, pass `align: center` to each part and set the rest in `align(center, ..)`; the parts do not take it from around them.

`mark`, `image` and `bounded` take a function of named size arguments, since a picture is measured before it is sized: `(..size) => qm.image(d.from, "logo", decorative: true, ..size)`.

## Ornament

| Name | Does |
| --- | --- |
| `border(width, height, accent: "indigo", seal: none, body: none, band: 8pt, corner: 30pt, wave: 25)` | The cord, measured to the middle of its band, for a card or a panel. `seal` is the radius of its loop, or `none`; `body(radius)` is set in the loop. A card takes a `seal` of 46 pt with a `band` of 6. |
| `medal-border(width, height, medal: 58pt, accent: "indigo", open: 0.52, petals: 24, body: none, band: 6pt, corner: 42pt)` | The chain with cut corners. Its medallion stands `medal` above the box. |
| `chain(length, accent: "indigo", band: 5pt)` | A straight run of the award's chain, drawn to a point at both ends, to stand on either side of a word. |
| `rosette(diameter, accent: "indigo", open: 0.36, petals: 12, body: none)` | A round ornament. `open` is the share of its radius left clear, where `body(radius)` is set: a year, a place, a monogram. |

All are computed from sine waves in `weave.typ` and drawn as vector pictures, which a screen reader passes over; a `body` it reads. Where the cord crosses itself, each of the threads beneath ends on the outline of the cord above and starts again on its other side. The medallion hides the ends of the chain under a disc of white, so the award's border is for white paper; the cord is for any.

The ring and the medallion are ornament. Never set words in them that claim an authority the issuer has not got: no state arms, no "official seal", no accreditation.

## Verification

| Name | Does |
| --- | --- |
| `verification(address, number: none, key: "number")` | `(words, link)` for one row: what to print and what to encode, with `{number}` in the address, or `{code}` with `key: "code"`, replaced and `https://` added where no scheme is given. `none` without an address, or where the row lacks the number it asks for. |
| `check-address(address, field, key: "number")` | Warns `field` where the address holds any brace but `{number}`, or `{code}` with `key: "code"`, since `verification` would leave it on the page. |
| `address(check, lead: none, lines: 3)` | That, printed small as a link after `lead`. It breaks at a slash or between the parts of a query, never at a hyphen, prints smaller past `lines` lines, and copies out letter for letter. |

## Constants

| Name | Holds |
| --- | --- |
| `inks`, `pair(accent)` | The accents, `indigo`, `forest`, `oxblood`, `graphite` and `bronze`, each `first` (ornament and title) and `second` (the one thread) |
| `black`, `muted`, `rule` | The text's ink, the small type's, and the stroke of a rule |
| `cuts` | The display face's optical cuts, light: Fraunces 144pt from 40 pt up, 72pt from 20, 9pt below. A larger cut under its size prints hairlines finer than a laser printer holds. |
| `serif`, `sans` | Fraunces 9pt (light, light italic, semibold), Archivo (expanded: `stretch: 125%`) |
| `size` | `label` 6.5 pt, `small` 8, `body` 11.5, `lead` 25, `title` 30, `name` 60 |
| `papers`, `date-pattern(paper)` | Each paper's size and how it writes a date |

## Scripts

The faces cover Latin with every accent of the European languages, Turkish, Vietnamese and Pinyin, and no Greek, Cyrillic, Arabic, Hebrew or CJK. `sheet` turns the engine's fallback faces off, so a letter they lack prints as a box and never in a stray face.

| Name | Does |
| --- | --- |
| `check-letters(value, field)` | Warns `field` where `value` holds letters the faces cannot print. The engine's own warning names no row, so call it for every name on a list: `kit.check-letters(row.name, kit.cell-path(row, "name"))`. |
| `unprintable(value)` | Those letters, or an empty string. |

## Word

`place` with a table inside is measured from the ink, so room to sign belongs to `parts` (`clear`) and not to a tall empty row. Spaces between rules are columns of their own, since Word gives a grid's gutter to the cell beside it. A card's text needs a line at its head and at its foot, empty or not, or the cards of a sheet close up in Word: `gift_certificate` lays an `ends` there and places the rest. An empty `write-on` over other text needs a no-break space for its value.
