# The letter kit

One design for correspondence that fits a window envelope: Newsreader for the text, Hanken Grotesk for the small type, near-black ink with one oxblood accent, and a narrow column beside the text that carries the practical matter (the sender's details, the date, the references) under tracked small-cap labels. The quills in `kit.yaml` share it.

The kit is a Typst package, `letter-kit`, under `package/`. `npm run kits` copies it into each member quill at `packages/letter-kit/`; a quill joins by writing `kit: letter` in its `provenance.yaml`. Edit the kit here, never the copy.

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/letter-kit:0.1.0" as kit
```

The fonts travel inside the package (`package/fonts/`), so a member quill carries no `assets/fonts/` of its own.

The cast for every example is Birdorbs Architects, a two-partner architecture and preservation practice in Providence, Rhode Island, writing to Ines Marchetti of the Birdorbs Theatre in Warren.

<p>
<img src="https://raw.githubusercontent.com/birdorbs/quillmark/main/crates/fixtures/resources/birdorbs/architects.svg" height="64" alt="Birdorbs Architects">
<img src="https://raw.githubusercontent.com/birdorbs/quillmark/main/crates/fixtures/resources/birdorbs/theatre.svg" height="64" alt="Birdorbs Theatre">
</p>

## A letter, top to bottom

A complete plate, for a quill with `date`, `closing`, `paper`, `to.name`, `to.address` and `from.name`:

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/letter-kit:0.1.0" as kit

#let d = qm.data
#let date = qm.ink(d, "date", kit.date-pattern(d.paper))

#show: kit.sheet.with(
  paper: d.paper,
  title: "Thank-you note",
  running: (qm.ink(d, "to.name"), date).filter(part => part != none).join[ · ],
)

#kit.opening(
  letterhead: kit.letterhead(name: qm.ink(d, "from.name")),
  address: kit.address(field: "to.address", qm.ink(d, "to.name"), qm.ink(d, "to.address")),
  aside: kit.aside(date),
)

#kit.salutation("dear", name: qm.ink(d, "to.name"))

#kit.body(
  d.at("$body", default: ""),
  qm.region("closing", kit.sign-off(closing: d.closing, name: qm.ink(d, "from.name"))),
)
```

The paper is given once, to `sheet`; every component inside it reads it from there.

Every component is blank-safe: a value that is `none`, `""` or holds nothing but space prints nothing, its label goes with it, and the layout closes up. Pass `qm.ink(..)` straight in and leave the guarding to the kit. `body` leaves the sign-off out until there is text, so the blank form of the plate above prints the date and nothing else.

### Paragraphs made from fields

An offer or a resignation words its own paragraphs. Pass them to `body` as an array, each guarded by the field it speaks of; a blank member leaves no gap. Guard the fixed sentences too, or they print on the blank form. The salutation prints only with a name.

```typst
#import "@local/money-kit:0.1.0" as money-kit

#let salary = qm.region("salary", money-kit.money(d.salary, currency: d.currency, whole: true))

#kit.body(
  (
    if d.position != "" [We are pleased to offer you the position of #qm.ink(d, "position") at #qm.ink(d, "from.name").],
    if d.salary > 0 [Your salary will be #salary a year.],
    if d.contingencies.len() > 0 [This offer depends on the following:],
    if d.contingencies.len() > 0 { list(..qm.ink(d, "contingencies")) },
    qm.ink(d, "note"),
  ),
  qm.region("closing", kit.sign-off(closing: d.closing, name: qm.ink(d, "from.name"))),
  if d.position != "" { kit.acceptance(name: qm.ink(d, "to.name"))[I accept this offer on the terms set out above.] },
)
```

The kit formats no numbers. A plate that prints amounts takes the money kit too: `kits: [letter, money]` in `provenance.yaml`.

### A header of your own

A cover letter passes its own header to `opening` as `letterhead`, and its faces to `sheet` as `text-font` and `label-font`. Where that header has a right part taller than its left, pass the left part again as `nameplate`: only what stands over the address can push it out of the window.

### No envelope

A memo or a press release gives `opening` a letterhead alone, and the text starts under it. `across` sets what needs the whole width; `label` is inline, so it sits in a grid beside its value.

```typst
#show: kit.sheet.with(paper: d.paper, title: "Memo", running: qm.ink(d, "subject"))

#kit.opening(letterhead: kit.letterhead(name: qm.ink(d, "from.name"), details: qm.ink(d, "from.address")))

#kit.across(grid(
  columns: (54pt, 1fr),
  row-gutter: 9pt,
  ..(
    ([To], qm.ink(d, "to")),
    ([Date], qm.ink(d, "date", kit.date-pattern(d.paper))),
  ).filter(((_, value)) => value != none).map(((name, value)) => (pad(top: 2.7pt, kit.label(name)), value)).flatten(),
))

#kit.subject(qm.ink(d, "subject"))

#d.at("$body", default: "")
```

## Constants

| Name | Holds |
| --- | --- |
| `ink`, `accent`, `muted`, `hairline`, `rule` | The palette, and the hairline as a stroke |
| `serif`, `display`, `sans` | The text face, its display cut for the wordmark, and the label face |
| `size` | The type scale: `label` 7.5 pt, `small` 8, `note` 10, `body` 11, `name` 26 |
| `pitch` | The distance between baselines: `small` 10.8 pt, `note` 12.5, `body` 14.6 |
| `leading`, `gap` | Each pitch as a Typst `leading`, and the extra space between two paragraphs |
| `papers` | Each `paper` id's measures: the sheet, the columns, the envelope window, the folds |
| `salutations`, `closings` | What each salutation and closing id prints |

Names that begin with an underscore, and the measures not listed here, are the kit's own and may change.

## Paper and the envelope

**`geometry(paper)`** returns the measures of `us_letter` or `a4`, every length from the sheet's top-left corner: `width`, `height`, `left` (the left margin), `measure` (the text column, 354 pt, about 76 characters), `gutter`, `aside` (the narrow column), `top` and `bottom` (the margins), `head` (the top of the letterhead), `window` (`left`, `top`, `width`, `height` of the address, with `lead`, the band above it for a notation, and `sender`, the part of that band for a return address), `body` (where the text starts), `folds`, `punch`, `date` and `mark` (what ends a salutation).

| | US Letter | A4 |
| --- | --- | --- |
| Envelope | No. 10, 4 1/8 × 9 1/2 in | DL or C6/5 |
| Window | 1 1/8 × 4 1/2 in, 7/8 in from the left, 1/2 in from the bottom | 45 × 90 mm, 20 mm from the left, 15 mm from the bottom |
| Address starts | 1 in from the left, 2 1/4 in from the top | 25 mm from the left, 62.7 mm from the top |
| Address holds | 3 1/4 in wide, five lines | 75 mm wide, six lines (27.3 mm) |
| Notation | The line above the address | In the 12.7 mm above the address |
| Return address | None; the window has no room | One small line with its rule at 50 mm, the foot of a 5 mm band |
| Folds | 3 2/3 in and 7 1/3 in | 105 mm and 210 mm, with a punch mark at 148.5 mm |
| Text starts | 3 3/8 in, clear of the window; the first fold falls under the salutation | 98.5 mm, 8.5 mm below the address field |
| Salutation ends in | A colon | A comma |

Fold the sheet with the address facing out. The A4 column is the address field, margins and marks of DIN 5008 form B. The two window rows are the usual sizes of the trade, from general knowledge; `design/letter/brief.md` says which figures have a source. On US Letter the address stays 1/8 in clear of the window's sides wherever the sheet sits, and shows whole where the sheet rests on its fold at the bottom of the envelope.

**`date-pattern(paper)`** is the pattern a date prints in: `March 12, 2026` on US Letter, `12 March 2026` on A4.

## Page

**`sheet(paper: "us_letter", title: none, author: none, lang: "en", running: none, page-label: (page, pages) => [Page #page of #pages], footer: none, continued: none, fold-marks: false, banner: none, text-font: serif, label-font: sans, body)`** sets the page, the text and the PDF's title. From the second page on, a header prints `running` (the recipient and the date) with the page number over a hairline. `footer` prints at the foot of the first page, and the page number joins it when the letter runs to more than one page. `continued` prints centered under the text at the foot of every page that another follows, for a news release's "more". `banner` prints across the whole head of every page after the first, over `running` and in place of its hairline, for a notice that has to reach a reader who holds one page alone, such as an embargo. Keep it to one line: about 20 pt fits over the running head. `fold-marks` draws the paper's fold and punch marks at the left edge of the first page.

`sheet` styles the text it wraps, and only that: paragraphs set apart by space with no indent, ragged right and unhyphenated; headings in the text's size, semibold; lists under an en dash; block quotes in italic; tables ruled under each row, their last column widened to the end of the text, their header row semibold.

```typst
#show: kit.sheet.with(paper: "a4", lang: "de", page-label: (page, pages) => [Seite #page von #pages])
```

**`across(body)`** sets `body` over the text column and the narrow column together.

## The first page

**`opening(letterhead: none, nameplate: none, address: none, aside: none, field: none, warning: "…")`** places the three parts of the head: the letterhead at the top, the address in the envelope window, and the aside level with the address in the narrow column. The text after it starts at the paper's `body`, whichever part of the letter comes first. Nothing overlaps: tall details move the aside down by whole lines and leave the address in the window; an address or an aside that runs long moves the text down. Where a letterhead is so tall on the left that the address leaves the window, the kit warns at the schema field `field`. With neither an address nor an aside, the text starts under the letterhead.

**`letterhead(name: none, tagline: none, mark: none, details: ())`** prints `name` as a wordmark, any `&` in it in the accent italic, over `tagline` in small capitals. `details` is one group or an array of groups (the address, then the contact lines) set in the narrow column. `mark` is a logo, given as a function of size arguments so the kit can hold it inside 180 × 44 pt; it replaces the wordmark, and the name then opens the details. It takes its own width, so it also works outside `opening`.

```typst
kit.letterhead(
  name: qm.ink(d, "from.name"),
  tagline: qm.ink(d, "from.tagline"),
  mark: (..size) => qm.image(d.from, "logo", decorative: true, ..size),
  details: (qm.ink(d, "from.address"), kit.lines(qm.ink(d, "from.phone"), qm.ink(d, "from.email"))),
)
```

**`address(..parts, notation: none, return-address: none, field: none, warning: fit => "…")`** sets the parts one to a line in the window. `notation` prints above them in small capitals. `return-address` prints on A4 only, its lines run together and shrunk a little to fit one line, on the foot of its band so that a sheet riding up in the envelope still shows it. When the address is taller than the window, the kit warns at the schema field `field` with `warning(fit)`, where `fit` is the number of lines the window holds, the name included.

**`aside(..parts)`** stacks the date and any **`reference(name, body)`**, a label over its value, on the lines of the address beside it. Each value stands beside its label, one line of the address left empty under the date. Where one is too wide for that, every label stands over its value, and a value wider than the column prints smaller. A blank reference prints no label. `reference` returns a row for `aside` and prints nothing by itself.

```typst
kit.aside(date, kit.reference[Your ref][#qm.ink(d, "your_reference")])
```

## The letter

**`salutation(id, name: none, words: salutations, mark: auto)`** prints `Dear Ms. Marchetti:`. `id` is a key of `words`: `dear`, `dear_sir_or_madam` or `to_whom_it_may_concern`. `dear` takes `name` and prints nothing without one. The paper picks the `mark` as it picks the date's form: a colon on US Letter, a comma on A4. A quill for friendlier letters passes `mark: ","`.

**`subject(body)`** is the subject line, a level-1 heading.

**`body(text, ..ending)`** prints the text and then the ending parts: `sign-off` first, then any of `acceptance`, `notes` and `postscript`. `text` is content or an array of paragraphs. Without text the first ending part is left out, and the others print if they hold anything.

The sign-off never opens a page alone. A last paragraph of up to three lines moves over with it whole, and a single line brings the end of the paragraph before; a longer one breaks so that its last two or three lines go. A heading goes with its paragraph, and a short closing list or table with the line that leads into it. The parts after the sign-off stay with it while they are short, and flow on where they are not. Call `body` at the top level of the plate, not inside a `block` or a `grid`: it steers the page's own breaks.

```typst
#kit.body(
  d.at("$body", default: ""),
  kit.sign-off(closing: d.closing, name: qm.ink(d, "signature.name")),
  kit.notes(kit.note([Enclosures], qm.ink(d, "enclosures")), kit.note([cc], qm.ink(d, "cc"))),
  kit.postscript(qm.ink(d, "postscript")),
)
```

**`sign-off(closing: "sincerely", name: none, title: none, signature: none, words: closings, mark: ",")`** prints the closing one empty line under the text, three lines of room to sign, the name and the title, kept on one page. `closing` is a key of `words`: `sincerely`, `yours_sincerely`, `yours_faithfully`, `yours_truly`, `respectfully`, `kind_regards`, `best_regards` or `with_thanks`; `none` or `""` prints no closing. `signature` is a picture of the signature, a function of size arguments as `mark` is, printed in the signing room.

**`acceptance(statement, name: none, title: [Acceptance], date: [Date])`** is a block for the reader to sign and return: the label `title`, the `statement`, a rule to sign on over `name`, and a rule for the day over `date`. It prints nothing without a name.

**`notes(..rows)`** prints the lines under the signature from **`note(name, items)`** rows, each a label beside an array of items. Blank items are left out, and a row with none left is too. `name` may be a function of the number of items: `count => if count == 1 [Enclosure] else [Enclosures (#count)]`.

**`postscript(body, mark: "P.S.")`** prints a postscript.

Another language supplies its own words: `kit.salutation(d.salutation, name: .., words: (dear: "Sehr geehrte"))`, `kit.sign-off(closing: "regards", words: (regards: "Mit freundlichen Grüßen"), mark: "")`, `kit.postscript(.., mark: "PS")`, `kit.acceptance(.., title: [Einverstanden], date: [Datum])`. The kit prints no other fixed word: the note labels, the reference labels and the page label are all passed in.

## The ledger

**`ledger(..rows, names: 72pt)`** sets facts as ruled rows from **`entry(name, value, breakable: false, ruled: true, size: size.body)`** rows: each label in a column `names` wide, its value beside it on the same baseline, hairlines between and around. A row stays whole across a page break, and one taller than a page runs off the foot of it: pass `breakable: true` for a value with no such bound, such as a long list of names, and give it as blocks or grid rows that may part. `ruled: false` leaves out the hairline over a row, which joins it to the one before. Give `size` where the value is set in another size than the text: the label keeps to its baseline and the row takes room in proportion. A blank value takes its row and its label with it, and a ledger with no rows prints nothing. It is as wide as what holds it: the text column by itself, the whole page inside `across`. The memo's heading and the offer letter's terms are ledgers.

```typst
#kit.ledger(
  names: 96pt,
  kit.entry([Position], qm.ink(d, "position")),
  kit.entry([Reports to], qm.ink(d, "reports_to")),
)
```

## Small parts

**`label(body, fill: muted)`** is the tracked small-cap label, inline. **`small(body, fill: muted)`** is small type in the label face. **`lines(..parts)`** joins the parts that exist with line breaks and drops the break a `lines` field ends in. **`inline(body, separator: [ · ])`** runs a `lines` value together on one line. **`held(body, width)`** sets `body` for a column `width` wide: a word or a telephone number that fits stays whole, and a longer word, such as an email address, breaks after its `@`, slashes and hyphens first, then after its full stops, and anywhere last. `letterhead` and `address` hold their own; use it for a narrow column of yours. **`bounded(draw, width: 180pt, height: 44pt)`** draws a picture inside a box, calling `draw(height: ..)` or, where that would be too wide, `draw(width: ..)`.

## Clicks

The kit prints what it is given, so content passed through `qm.ink` keeps its field. The words the kit supplies itself (the salutation, the closing) belong to no field until the plate claims them: `qm.region("closing", kit.sign-off(..))`. A region of nothing counts as blank to the kit, but still takes a paragraph where it stands alone in the plate, so claim a salutation only where there is one.

## Fonts

| Family | Files | Licence |
| --- | --- | --- |
| Newsreader 16pt 1.003 | Regular, Italic, SemiBold, SemiBold Italic | OFL 1.1, `package/fonts/OFL-Newsreader.txt` |
| Newsreader 72pt 1.003 | Medium, Medium Italic | OFL 1.1, `package/fonts/OFL-Newsreader.txt` |
| Hanken Grotesk 3.014 | Regular, Medium | OFL 1.1, `package/fonts/OFL-HankenGrotesk.txt` |

All cover Latin with its accents. Newsreader has lining figures only, set proportional in the text.
