# The cards kit

Documents made from a list: a page or a card for each row, on sheets that cut exactly, with backs that register and QR codes that scan. It is a utility. It sets no typeface, no colour and no type, so any quill or kit uses it beside its own design.

The kit is a Typst package, `cards-kit`, under `package/`. A quill takes it by naming it in `provenance.yaml` (`kits: [cards]`) and running `npm run kits`; another kit takes it by writing `uses: [cards]` in its `kit.yaml`. A plate over the recognition kit imports only that kit, which hands on every function here.

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/cards-kit:0.1.0" as cards
```

## A name badge, whole

A quill for 4 x 3 in badges, six to a sheet of US Letter or A4, with the event on the back. These two files, the package and a font of your own are all it needs, and it passes `quillmark check --strict` as it stands.

```yaml
quill:
  name: badge
  version: "0.1.0"
  backend: typst
  description: Name badges for an event, six to a sheet
  requires: ">=0.156"

schema:
  document:
    description: Name badges for everyone on a list.
    fields:
      attendees:
        type: array
        description: Who gets a badge, one person to a row.
        ui: { layout: table }
        items:
          type: object
          properties:
            name: { type: text, description: The person's name., example: Priya Raman }
            organization: { type: text, description: Where they come from. Leave blank for none., example: Riverbend Community College }
      event: { type: text, description: The event's name., example: Two Rivers Watershed Forum }
      print_on: { type: enum, values: [letter_sheet, a4_sheet, one_per_page], default: letter_sheet, description: The paper the badges print on. }
```

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/cards-kit:0.1.0" as cards

#let d = qm.data
#let paper = (letter_sheet: "us_letter", a4_sheet: "a4", one_per_page: none).at(d.print_on, default: "us_letter")

#set document(title: "Name badges")

#let front(row) = {
  let name = cards.cell(row, "name")
  set align(center + horizon)
  if name != none { text(28pt, strong(name)) } else { line(length: 70%, stroke: 0.5pt) }
  block(text(14pt, cards.cell(row, "organization")))
}

#cards.each-card(
  d.attendees,
  row => block(width: 100%, height: 100%, inset: 5mm, front(row)),
  back: _ => align(center + horizon, qm.ink(d, "event")),
  width: 4in,
  height: 3in,
  paper: paper,
)
```

With no attendees it prints one sheet of badges with a line to write each name on, and one of backs. To print no backs on a blank sheet, pass `back: if d.attendees.len() > 0 { .. }`.

## Rows

A plate has a list of rows and a function that draws one. An empty list draws the blank, by calling the function with `none`, so a plate reads a row through `cell` and never by `row.name`.

| Name | Does |
| --- | --- |
| `cell(row, key, ..pattern)` | What the row prints under `key`, tied to its field, with a date's pattern where it takes one. `none` where it is blank. |
| `cell-path(row, key)` | The field's address, for `qm.region`, `qm.warn` and `qr`'s `field`. `none` on the blank. |

**`curled(value)`** is a string with its straight quotes and apostrophes curled as markup curls them. A plate that breaks, joins or cuts typed text itself puts a string on the page, which keeps its quotes straight. Leave an email or web address as it is typed.

A row need not be a table's: `each-card(range(101, 109), draw)` draws tickets 101 to 108. `cell` and `cell-path` read only rows of the document.

## Pages and cards

**`each-page(rows, draw)`** prints one page for each row. `draw(row)` fills the page inside its margins, which are the plate's own.

**`each-card(rows, draw, back: none, width: 3.5in, height: 2in, paper: "us_letter", landscape: false, bleed: 0pt, copies: 1, inner-ticks: 0pt)`** prints one card for each row, each exactly `width` by `height`.

| Argument | Is |
| --- | --- |
| `draw` | A function of the row that fills one card, whose `100%` is the card. The kit keeps no margin inside it: 5 mm clear of every cut allows for a home printer's drift. |
| `back` | A function of the row that draws its back; `_ => ..` draws the same back on every card. `none` prints no backs. |
| `paper` | `"us_letter"` or `"a4"`, or `none` for a page the size of the card, for a print shop or a badge printer. |
| `landscape` | Turns the paper on its side. |
| `bleed` | With `paper: none`, how far the page runs past the card on every side. The PDF's trim box marks the card. Draw a ground past the edge with a negative `place(dx: -9pt, ..)`; what runs past a card on a sheet is cut off at its edge. |
| `copies` | How many cards each row prints. `auto` fills a sheet with each row, for a person's business cards. |
| `inner-ticks` | The length of a second set of ticks, from the edge of the block of cards in over their clear margin, on the fronts only. Give it, at 10 or 12 pt, where the sheet's margin is under 6 mm, which holds no ticks of its own, or under what an office printer can reach. |

Cards lie edge to edge in the middle of the sheet, as many as it holds, left to right and down. Hairline ticks mark every line to cut along in each margin of 6 mm or more, on the fronts only. They end 1 mm short of the cards.

Each sheet is a page of its own, without margin, header or footer, whatever the plate has set.

**`card-grid(width, height, paper: "us_letter", landscape: false)`** says how the cards lie: `columns`, `lines`, `count` to a sheet, the margins `left` and `top`, and the sheet as `paper`. A plate that draws a card by where it lies takes a card's place from its index: the column of the *i*th card is `calc.rem(i, card-grid(..).columns)`.

### Backs

A sheet of backs follows its sheet of fronts, and each `paper: none` back its front. Print two-sided and turn on the **long edge**: each back then lands behind its own front, on a sheet part full too, and reads upright when the card is turned like a page of a book. On a landscape sheet that means the backs are upside down on the screen.

### The grids

Each was measured in the rendered PDF, front and back, and matches this table within 0.001 pt. "Sides" and "top" are the margins.

| Card | US Letter | A4 |
| --- | --- | --- |
| 5.5 x 2.125 in, landscape paper | 2 x 4, none | |
| 148.5 x 52.5 mm, landscape paper | | 2 x 4, none |
| 4 x 3 in | 2 x 3, sides 6.35 mm, top 25.4 mm | 2 x 3, sides 3.4 mm, top 34.2 mm |
| 4 x 6 in | 2 x 1, sides 6.35 mm, top 63.5 mm | 2 x 1, sides 3.4 mm, top 72.3 mm |
| 105 x 148 mm (A6) | 2 x 1, sides 2.95 mm, top 65.7 mm | 2 x 2, sides none, top 0.5 mm |
| 3.5 x 2 in | 2 x 5, sides 19.05 mm, top 12.7 mm | 2 x 5, sides 16.1 mm, top 21.5 mm |
| 85 x 55 mm | 2 x 5, sides 22.95 mm, top 2.2 mm | 2 x 5, sides 20 mm, top 11 mm |
| 91 x 55 mm | 2 x 5, sides 16.95 mm, top 2.2 mm | 2 x 5, sides 14 mm, top 11 mm |

Many printers cannot print the outer 4 mm of the paper. Where the margin is narrower than that, the 5 mm clear zone inside the card keeps the ink off it.

Stock with gaps between the cards is not covered, nor a grid that is off the middle of its sheet.

### Word

A sheet exports to Word as a table with the cards in the same places, through LibreOffice at least; Word itself has not been tried. A print shop's file is the PDF, since Word has no bleed.

## QR codes

**`qr(payload, side: 72pt, alt: "QR code", least: 0.4mm, field: none, ground: none, warning: ..)`** draws a code in black, at error correction M, with the four modules of white a reader needs inside `side`. `payload` is a `text` field or a string, in any script. A blank payload draws nothing. Where a module would print under `least`, or the payload is over the 2331 bytes a code holds, the schema field `field` is warned; past that limit nothing is drawn. The code has no ground of its own: on a color, pass `ground: "white"`, which is part of the picture and so reaches Word.

**`qr-modules(payload)`** is how many modules wide the code is, its white included, or `none` past the limit. A plate that has something to leave out compares `side / qr-modules(payload)` with the size it needs, before it draws.

Codes with accented Latin, Vietnamese, Cyrillic, Greek, Arabic, Japanese and emoji payloads, and vCards, were decoded from renders at 300 ppi with ZXing and OpenCV. None has been scanned from paper.

The encoder is [qrypst](https://typst.app/universe/package/qrypst) 0.1.1, carried whole in `package/qrypst/`: 42 KB of WebAssembly under the Unlicense, with qrcodegen under MIT inside it. It draws no one-dimensional barcode; tiaoma does, at 840 KB.

## Speed

Four hundred tickets render in about 1.5 seconds, and four hundred QR codes in about 7.
