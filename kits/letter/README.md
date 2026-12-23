# The letter kit

One design for correspondence that fits a window envelope: Newsreader for the text, Hanken Grotesk for the small type, near-black ink with one oxblood accent, and a narrow column beside the text that carries the practical matter (the sender's details, the date, the references) under tracked small-cap labels. The quills in `kit.yaml` share it.

The kit is a Typst package, `letter-kit`, under `package/`. `npm run kits` copies it into each member quill at `packages/letter-kit/`; a quill joins by writing `kit: letter` in its `provenance.yaml`. Edit the kit here, never the copy.

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/letter-kit:0.1.0" as kit
```

The fonts travel inside the package (`package/fonts/`), so a member quill carries no `assets/fonts/` of its own.

The cast for every example is Calder & Wynn, a two-partner architecture and preservation practice in Providence, Rhode Island, writing to Ines Marchetti of the Fenner Street Meeting House Trust in Warren.

## A letter, top to bottom

A complete plate, for a quill with `date`, `closing`, `paper`, `to.name`, `to.address` and `from.name`:

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/letter-kit:0.1.0" as kit

#let d = qm.data
#let date = qm.ink(d, "date", kit.date-pattern(d.paper))

#show: kit.sheet.with(paper: d.paper, title: "Thank-you note", running: [#qm.ink(d, "to.name") · #date])

#kit.opening(
  paper: d.paper,
  letterhead: kit.letterhead(name: qm.ink(d, "from.name")),
  address: kit.address(paper: d.paper, field: "to.address", qm.ink(d, "to.name"), qm.ink(d, "to.address")),
  aside: kit.aside(date),
)

#kit.salutation("dear", name: qm.ink(d, "to.name"))

#kit.body(
  d.at("$body", default: ""),
  qm.region("closing", kit.sign-off(closing: d.closing, name: qm.ink(d, "from.name"))),
)
```

Every component is blank-safe: a value that is `none`, `""` or empty prints nothing, its label goes with it, and the layout closes up. Pass `qm.ink(..)` straight in and leave the guarding to the kit.

A quill that composes its paragraphs from fields (an offer, a resignation) passes them to `body` as content with a blank line between paragraphs. A quill with its own header (a cover letter) passes that header to `opening` as `letterhead`, and its faces to `sheet`. A quill with no envelope (a memo, a press release) takes `sheet`, `letterhead`, `label` and the text styles, and leaves `opening` out.

## Constants

| Name | Holds |
| --- | --- |
| `ink`, `accent`, `muted`, `hairline` | The palette |
| `serif`, `display`, `sans` | The text face, its display cut for the wordmark, and the label face |
| `size` | The type scale: `label` 6.6 pt, `small` 7.8, `note` 10, `body` 11, `name` 22 |
| `pitch` | The distance between baselines: `small` 10.8 pt, `note` 12.5, `body` 15.4 |
| `papers` | Each `paper` id's measures: the sheet, the columns, the envelope window, the folds |
| `salutations`, `closings` | What each salutation and closing id prints |

Names that begin with an underscore, and the measures not listed here, are the kit's own and may change.

## Paper and the envelope

**`geometry(paper)`** returns the measures of `us_letter` or `a4`, every length from the sheet's top-left corner: `width`, `height`, `left` (the left margin), `measure` (the text column, 333 pt), `gutter`, `aside` (the narrow column), `head` (the top of the letterhead), `window` (`left`, `top`, `width`, `height` of the address, with `lead`, the band above it for a notation, and `sender`, the part of that band for a return address), `body` (where the text starts), `folds`, `punch` and `date`.

| | US Letter | A4 |
| --- | --- | --- |
| Envelope | No. 10, 4 1/8 × 9 1/2 in | DL or C6/5 |
| Window | 1 1/8 × 4 1/2 in, 7/8 in from the left, 1/2 in from the bottom | 45 × 90 mm, 20 mm from the left, 15 mm from the bottom |
| Address starts | 1 in from the left, 2 1/4 in from the top | 25 mm from the left, 62.7 mm from the top |
| Address holds | 3 1/4 in wide, five lines | 75 mm wide, six lines (27.3 mm) |
| Notation | The line above the address | In the 12.7 mm above the address |
| Return address | None; the window has no room | One small line at 45 mm, the window's top edge |
| Folds | 3 2/3 in and 7 1/3 in | 105 mm and 210 mm, with a punch mark at 148.5 mm |
| Text starts | 3 3/4 in, below the first fold | 107.5 mm, below the first fold |

The A4 column is DIN 5008 form B. The US Letter column is worked out from the envelope: a sheet folded in thirds has 1 in of play sideways and 11/24 in up and down, so the address stays 1/8 in clear of the window's sides wherever the sheet sits, and clear of its top and bottom where the sheet rests on its fold at the bottom of the envelope, which is how mail travels.

**`date-pattern(paper)`** is the pattern a date prints in: `March 12, 2026` on US Letter, `12 March 2026` on A4.

## Page

**`sheet(paper: "us_letter", title: none, author: none, lang: "en", running: none, page-label: (page, pages) => [Page #page of #pages], footer: none, fold-marks: false, text-font: serif, label-font: sans, body)`** sets the page, the text and the PDF's title. From the second page on, a header prints `running` (the recipient and the date) with the page number over a hairline. `footer` prints at the foot of the first page, and the page number joins it when the letter runs to more than one page. `fold-marks` draws the paper's fold and punch marks at the left edge of the first page.

`sheet` styles the text it wraps, and only that: paragraphs set apart by space with no indent, ragged right and unhyphenated; headings in the text's size, semibold; lists under an en dash; block quotes in italic; tables ruled under each row.

```typst
#show: kit.sheet.with(paper: "a4", lang: "de", page-label: (page, pages) => [Seite #page von #pages])
```

## The first page

**`opening(paper: "us_letter", letterhead: none, address: none, aside: none)`** places the three parts of the head: the letterhead at the top, the address in the envelope window, and the aside level with the address in the narrow column. The text after it starts below the first fold. A letterhead too tall for its place moves the address down, and an address too tall for the window moves the text down, so nothing overlaps.

**`letterhead(name: none, tagline: none, mark: none, details: ())`** prints `name` as a wordmark, any `&` in it in the accent italic, over `tagline` in small capitals. `details` is an array of groups (the address, then the contact lines) set in the narrow column. `mark` is a logo, given as a function of size arguments so the kit can hold it inside 180 × 44 pt; it replaces the wordmark, and the name then opens the details.

```typst
kit.letterhead(
  name: qm.ink(d, "from.name"),
  tagline: qm.ink(d, "from.tagline"),
  mark: (..size) => qm.image(d.from, "logo", decorative: true, ..size),
  details: (qm.ink(d, "from.address"), kit.lines(qm.ink(d, "from.phone"), qm.ink(d, "from.email"))),
)
```

**`address(..parts, paper: "us_letter", notation: none, return-address: none, field: none, warning: fit => "…")`** sets the parts one to a line in the window. `notation` prints above them in small capitals. `return-address` prints on A4 only, its lines run together. When the address is taller than the window, the kit warns at the schema field `field` with `warning(fit)`, where `fit` is the number of lines the window holds.

**`aside(..parts)`** stacks the date and any **`reference(name, body)`**, a label over its value. A blank reference prints no label, and one too wide for the column prints smaller.

```typst
kit.aside(date, kit.reference[Your ref][#qm.ink(d, "your_reference")])
```

## The letter

**`salutation(id, name: none, words: salutations, mark: ",")`** prints `Dear Ms. Marchetti,`. `id` is a key of `words`: `dear`, `dear_sir_or_madam` or `to_whom_it_may_concern`. `dear` takes `name` and prints nothing without one.

**`subject(body)`** is the subject line, a level-1 heading.

**`sign-off(closing: "sincerely", name: none, title: none, signature: none, words: closings, mark: ",")`** prints the closing, three lines of room to sign, the name and the title, kept on one page. `closing` is a key of `words`: `sincerely`, `yours_sincerely`, `yours_faithfully`, `yours_truly`, `respectfully`, `kind_regards`, `best_regards` or `with_thanks`. `signature` is a picture of the signature, a function of size arguments as `mark` is, printed in the signing room.

**`notes(..rows)`** prints the lines under the signature from **`note(name, items)`** rows, each a label beside an array of items. A row with no items is left out.

**`postscript(body, mark: "P.S.")`** prints a postscript.

**`body(text, ..ending)`** prints the text and then the ending parts. The first ending part never opens a page: where it would, the text's last paragraph moves to the next page with it. The parts after it move with it too while they are short, so no page holds a lone "Enclosure" line.

```typst
#kit.body(
  d.at("$body", default: ""),
  kit.sign-off(closing: d.closing, name: qm.ink(d, "signature.name")),
  kit.notes(kit.note([Enclosures], qm.ink(d, "enclosures")), kit.note([cc], qm.ink(d, "cc"))),
  kit.postscript(qm.ink(d, "postscript")),
)
```

Another language supplies its own words: `kit.salutation(d.salutation, name: .., words: (dear: "Sehr geehrte"))`, `kit.sign-off(closing: "regards", words: (regards: "Mit freundlichen Grüßen"), mark: "")`, `kit.postscript(.., mark: "PS")`. The kit prints no other fixed word: the note labels, the reference labels and the page label are all passed in.

## Small parts

**`label(body, fill: muted)`** is the tracked small-cap label. **`small(body, fill: muted)`** is small type in the label face. **`lines(..parts)`** joins the parts that exist with line breaks and drops the break a `lines` field ends in. **`inline(body, separator: [ · ])`** runs a `lines` value together on one line. **`bounded(draw, width: 180pt, height: 44pt)`** draws a picture inside a box, calling `draw(height: ..)` or, where that would be too wide, `draw(width: ..)`.

## Clicks

The kit prints what it is given, so content passed through `qm.ink` keeps its field. The words the kit supplies itself (the salutation, the closing) belong to no field until the plate claims them: `qm.region("closing", kit.sign-off(..))`.

## Fonts

| Family | Files | Licence |
| --- | --- | --- |
| Newsreader 16pt 1.003 | Regular, Italic, SemiBold, SemiBold Italic | OFL 1.1, `package/fonts/OFL-Newsreader.txt` |
| Newsreader 72pt 1.003 | Medium, Medium Italic | OFL 1.1, `package/fonts/OFL-Newsreader.txt` |
| Hanken Grotesk 3.014 | Regular, Medium | OFL 1.1, `package/fonts/OFL-HankenGrotesk.txt` |

All cover Latin with its accents. Newsreader has lining figures only, set proportional in the text.
