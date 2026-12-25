# The letter kit

One design for business correspondence: 1 in margins at both sides, one text width that the letterhead, the text, the tables and the rules all share, Newsreader for the text, and Hanken Grotesk for the printed matter of the stationery (the letterhead's details, the running head, the foot). The ink is near-black with one grey; the oxblood `accent` is kept for a notice that must be seen, such as an embargo. The quills in `kit.yaml` share it.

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
  date: date,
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

An offer words its own paragraphs. Pass them to `body` as an array, each guarded by the field it speaks of; a blank member leaves no gap. Guard the fixed sentences too, or they print on the blank form. The salutation prints only with a name.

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

`letterhead` takes any content. A cover letter passes the resume's header, and its faces to `sheet` as `text-font` and `label-font`. It gives `opening` neither an address nor a date and sets both as ordinary blocks after it, since it promises no window.

### No envelope

A memo or a press release gives `opening` a letterhead alone, and the text starts under it, set apart by the space the first block asks for. A `ledger` with `ruled: false` makes a memo's heading.

```typst
#show: kit.sheet.with(paper: d.paper, title: "Memo", running: qm.ink(d, "subject"))

#kit.opening(letterhead: kit.letterhead(name: [Memorandum], details: qm.ink(d, "organization")))

#kit.ledger(
  ruled: false,
  kit.entry([To:], qm.ink(d, "to")),
  kit.entry([Date:], qm.ink(d, "date", kit.date-pattern(d.paper))),
)

#kit.subject(qm.ink(d, "subject"))

#d.at("$body", default: "")
```

## Constants

| Name | Holds |
| --- | --- |
| `ink`, `accent`, `muted`, `hairline`, `rule` | The palette, and the hairline as a stroke |
| `serif`, `display`, `sans` | The text face, its display cut for the wordmark, and the label face |
| `size` | The type scale: `small` 8.5 pt, `note` 10, `body` 11.5, `name` 20 |
| `pitch` | The distance between baselines: `small` 11.5 pt, `note` 12.8, `address` 13.6, `body` 15.4 |
| `leading`, `gap` | Each pitch as a Typst `leading`, and the extra space between two paragraphs |
| `papers` | Each `paper` id's measures: the sheet, the margin, the envelope window, the folds |
| `salutations`, `closings` | What each salutation and closing id prints |

Names that begin with an underscore, and the measures not listed here, are the kit's own and may change.

## Paper and the envelope

**`geometry(paper)`** returns the measures of `us_letter` or `a4`, every length from the sheet's top-left corner: `width`, `height`, `margin` (at both sides), `measure` (the text width between them, 6 1/2 in or 160 mm, about 95 characters), `top` and `bottom` (the margins), `head` (the top of the letterhead), `window` (`left`, `top`, `width`, `height` of the address, with `lead`, the band above it for a notation, and `sender`, the part of that band for a return address), `date` (where the date stands over the address, or `none`), `body` (where the text starts), `folds`, `punch`, `pattern` (the date's form) and `mark` (what ends a salutation).

| | US Letter | A4 |
| --- | --- | --- |
| Envelope | No. 10, 4 1/8 × 9 1/2 in | DL or C6/5 |
| Window | 1 1/8 × 4 1/2 in, 7/8 in from the left, 1/2 in from the bottom | 45 × 90 mm, 20 mm from the left, 15 mm from the bottom |
| Address starts | 1 in from the left, 2 1/4 in from the top | 25 mm from the left, 62.7 mm from the top |
| Address holds | 3 1/4 in wide, five lines | 75 mm wide, six lines (27.3 mm) |
| Date | At the left over the address, 1.7 in from the top | At the right, level with the address |
| Notation | The line above the address | In the 12.7 mm above the address |
| Return address | None; the window has no room | One small line with its rule at 50 mm, the foot of a 5 mm band |
| Folds | 3 2/3 in and 7 1/3 in | 105 mm and 210 mm, with a punch mark at 148.5 mm |
| Text starts | 3 3/8 in, clear of the window; the first fold falls under the salutation | 98.5 mm, 8.5 mm below the address field |
| Salutation ends in | A colon | A comma |

Fold the sheet with the address facing out. The A4 column is the address field, left margin and marks of DIN 5008 form B. The two window rows are the usual sizes of the trade, from general knowledge; `design/letter/brief.md` says which figures have a source. On US Letter the address stays 1/8 in clear of the window's sides wherever the sheet sits, and shows whole where the sheet rests on its fold at the bottom of the envelope.

**`date-pattern(paper)`** is the pattern a date prints in: `March 12, 2026` on US Letter, `12 March 2026` on A4.

## Page

**`sheet(paper: "us_letter", title: none, author: none, lang: "en", running: none, page-label: .., footer: none, continued: none, fold-marks: false, banner: none, text-font: serif, label-font: sans, body)`** sets the page, the text and the PDF's title. From the second page on, a header prints `running` (the recipient and the date) with the page number over a hairline. `footer` prints at the foot of the first page, and the page number joins it when the letter runs to more than one page. `continued` prints centered under the text at the foot of every page that another follows, for a news release's "more". `banner` prints across the whole head of every page after the first, over `running` and in place of its hairline, for a notice that has to reach a reader who holds one page alone, such as an embargo. Keep it to one line. `fold-marks` draws the paper's fold and punch marks at the left edge of the first page.

`sheet` styles the text it wraps, and only that: paragraphs set apart by space with no indent, ragged right and unhyphenated; headings in the text's size, semibold; lists under a bullet; block quotes in italic; tables ruled under each row and as wide as the text, what the columns do not need shared among them, their header row semibold.

```typst
#show: kit.sheet.with(paper: "a4", lang: "de", page-label: (page, pages) => [Seite #page von #pages])
```

## The first page

**`opening(letterhead: none, address: none, date: none, references: (), field: none, warning: "…")`** places the head of the letter. On US Letter it reads down the left edge as a block letter does: the letterhead, the date with the references across from it, the address in the envelope window. On A4, where the return address fills the room over the window, the date and the references stand at the right, level with the address; a US letterhead too tall to leave room for the date sends them there too. The text after it starts at the paper's `body`. An address of fewer lines than the US window holds stands midway in it, so that the space over and under it is even. Nothing overlaps: an address that runs long moves the text down, and a letterhead that reaches the address moves the address down; where that takes it out of the window, the kit warns at the schema field `field`. With no address and no date, the text starts under the letterhead.

**`reference(name, body)`** is one of the `references`, `Our ref: 2417/TC`, or `none` where the value is blank.

**`letterhead(name: none, tagline: none, mark: none, details: ())`** prints `name` at 20 pt over `tagline`, with `details` at the right and a hairline under the whole. `details` is one group or an array of groups (the address, then the contact lines): side by side where they and the name fit on one line, else under each other. `mark` is a logo, given as a function of size arguments so the kit can hold it inside 180 × 40 pt; one up to twice as wide as it is tall stands to the left of the name, and a wider one replaces the name, which then opens the details with the tagline.

```typst
kit.letterhead(
  name: qm.ink(d, "from.name"),
  tagline: qm.ink(d, "from.tagline"),
  mark: (..size) => qm.image(d.from, "logo", decorative: true, ..size),
  details: (qm.ink(d, "from.address"), kit.lines(qm.ink(d, "from.phone"), qm.ink(d, "from.email"))),
)
```

**`address(..parts, notation: none, return-address: none, field: none, warning: fit => "…")`** sets the parts one to a line in the window. `notation` prints above them in bold. `return-address` prints on A4 only, its lines run together and shrunk a little to fit one line, on the foot of its band so that a sheet riding up in the envelope still shows it. When the address is taller than the window, the kit warns at the schema field `field` with `warning(fit)`, where `fit` is the number of lines the window holds, the name included.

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

**`acceptance(statement, name: none, title: [Acceptance], date: [Date])`** is a block for the reader to sign and return: the `title` in bold, the `statement`, a rule to sign on over `name`, and a rule for the day over `date`. It prints nothing without a name.

**`notes(..rows)`** prints the lines under the signature from **`note(name, items)`** rows, each a label beside an array of items. Blank items are left out, and a row with none left is too. `name` may be a function of the number of items: `count => if count == 1 [Enclosure] else [Enclosures (#count)]`.

**`postscript(body, mark: "P.S.")`** prints a postscript.

Another language supplies its own words: `kit.salutation(d.salutation, name: .., words: (dear: "Sehr geehrte"))`, `kit.sign-off(closing: "regards", words: (regards: "Mit freundlichen Grüßen"), mark: "")`, `kit.postscript(.., mark: "PS")`, `kit.acceptance(.., title: [Einverstanden], date: [Datum])`. The kit prints no other fixed word: the note labels, the reference labels and the page label are all passed in.

## The ledger

**`ledger(..rows, names: 72pt, ruled: true)`** sets facts in rows from **`entry(name, value, breakable: false)`** rows: each label in bold in a column `names` wide, its value beside it, hairlines between and around. `ruled: false` leaves the hairlines out and closes the rows up. A row stays whole across a page break, and one taller than a page runs off the foot of it: pass `breakable: true` for a value with no such bound, such as a long list of names, and give it as blocks or grid rows that may part. A blank value takes its row and its label with it, and a ledger with no rows prints nothing. The memo's heading and the offer letter's terms are ledgers.

```typst
#kit.ledger(
  names: 96pt,
  kit.entry([Position], qm.ink(d, "position")),
  kit.entry([Reports to], qm.ink(d, "reports_to")),
)
```

## Small parts

**`small(body, fill: muted)`** is small type in the label face. **`lines(..parts)`** joins the parts that exist with line breaks and drops the break a `lines` field ends in. **`inline(body, separator: [ · ])`** runs a `lines` value together on one line. **`held(body, width)`** sets `body` for a column `width` wide: a word or a telephone number that fits stays whole, and a longer word, such as an email address, breaks after its `@`, slashes and hyphens first, then after its full stops, and anywhere last. `letterhead` and `address` hold their own; use it for a narrow column of yours. **`bounded(draw, width: 180pt, height: 44pt)`** draws a picture inside a box, calling `draw(height: ..)` or, where that would be too wide, `draw(width: ..)`.

## Clicks

The kit prints what it is given, so content passed through `qm.ink` keeps its field. The words the kit supplies itself (the salutation, the closing) belong to no field until the plate claims them: `qm.region("closing", kit.sign-off(..))`. A region of nothing counts as blank to the kit, but still takes a paragraph where it stands alone in the plate, so claim a salutation only where there is one.

## Fonts

| Family | Files | Licence |
| --- | --- | --- |
| Newsreader 16pt 1.003 | Regular, Italic, SemiBold, SemiBold Italic | OFL 1.1, `package/fonts/OFL-Newsreader.txt` |
| Newsreader 72pt 1.003 | Medium | OFL 1.1, `package/fonts/OFL-Newsreader.txt` |
| Hanken Grotesk 3.014 | Regular, Medium | OFL 1.1, `package/fonts/OFL-HankenGrotesk.txt` |

All cover Latin with its accents. Newsreader has lining figures only, set proportional in the text.
