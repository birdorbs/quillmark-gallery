# The two-column look of the job-search kit

The second look of the job-search kit (`kits/resume`), with no fields, vocabulary or cast of its own: Zilla Slab over Fira Sans, a pine accent, and a wide column for what was done beside a narrow one for what can be looked up, each section hanging from a rule. It draws what the resume kit reads and reads nothing itself, so a quill takes both: `kits: [resume, columns]`. It is a separate package so that `resume`, which uses none of it, does not carry its faces.

`package/` is the Typst package `columns-kit`, which imports `resume-kit`; `npm run kits` copies both into each member. The fonts travel inside it.

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/resume-kit:0.1.0" as kit
#import "@local/columns-kit:0.1.0" as look
```

`quills/resume_two_column/0.1.0/plate.typ` is the whole resume. A letter takes the header alone, gives it the columns of its own page and draws `rule` under it:

```typst
#look.header(d.basics, side: page.aside, gutter: page.gutter)
```

## Names

| Name | Holds |
| --- | --- |
| `ink`, `accent`, `muted` | The palette: near-black, pine and grey |
| `slab`, `sans` | Zilla Slab, for the name, headings and titles, and `"Fira Sans"` for the rest. `slab` is a list that falls back to Fira Sans. Set text in it with `slabbed` |
| `size`, `gap` | The type scale and the vertical spaces |
| `rule` | The pine rule each section hangs from, as a stroke |
| `side`, `gutter` | The narrow column, 142 pt, and the space before it, 30 pt |
| `hang` | How far a bullet stands in the margin, outside the text's left edge |

**`sheet(paper: "us_letter", title: none, author: none, name: none, lang: "en", words: words, body)`** sets the page, the text and the PDF's title, as the classic `sheet` does. It also lets any run of 24 letters or more break, for the whole document, since a word can be wider than the narrow column, and it sets paragraphs so that a last line is not one short word. From the second page on, a header prints `name` over the wide column and the page count over the narrow one.

**`pair(main, narrow, side: side, gutter: gutter, hang: 0pt)`** sets two bodies side by side, each flowing over as many pages as it needs. The wide one comes first in the file. Pass `hang: look.hang` where the wide one holds `entry-list`: the text stays where it is, and Word gets a column wide enough to hang the bullets in.

**`header(basics, summary: none, side: side, gutter: gutter)`** is the head of the page: the name as the level-1 heading over the headline and the summary, and the contact items one to a line in the narrow column, the first on the name's baseline. A name too long for one line shrinks from 36 pt to 26 and then wraps. A blank `basics` prints nothing.

An email or web address is never split while it could be set smaller. Contact items too wide for the narrow column shrink together, from 8.6 pt to 8. Past that their column grows to the left, into the room beside the name, by a gutter or more; then the widest item alone shrinks, to 6 pt at the least. Only an address that does not fit at 6 pt, near 60 characters beside a long name, breaks after its punctuation, with no character added.

**`reach(basics, width, side: side, gutter: gutter)`** is what `header` gives the contact items in a head `width` wide: a dictionary of `width`, their column, and `scale`. Call it in a `context` to line something up with them, as the letter does its date.

**`slabbed(body, ..style)`** is text in Zilla Slab with lining figures. A line that holds a letter Zilla Slab lacks is set whole in Fira Sans.

**`nameplate(basics, summary: none)`** is the left part of `header` by itself: the name, the headline and the summary.

**`split(sections)`** parts section ids into those of the wide column and those of the narrow one, `side-sections`, keeping their order. Without `work` among them, education, certificates and awards stand in the wide column.

**`section(title, narrow: false)`**, **`entry-list(entries, narrow: false, words: words)`** and **`term-list(terms)`** print a heading and the rows the resume kit's `entries` and `terms` return. `narrow` is for the narrow column, where every part of an entry stands on its own line, except that a certificate or an award shares one between its issuer and its date, and an entry stays on one page. In the wide column the role, the dates and the place share a line where they fit, a publisher shares one with the date, and a project's address shrinks before it breaks. A role that opens on a new page prints its employer again. `term-list` is made for the narrow column. Its labels run in before their keywords with a colon, since a label alone on its line, such as "Languages", extracts as a section heading.

`sheet` alone sets rules for the whole document.

## Why the narrow column is set in one size

`pdftotext` groups lines into blocks by size and spacing, then looks for tables: four blocks whose edges line up two by two read as cells, row by row, and the columns interleave. Headings level across the page above entries level across the page are such a table. In the narrow column every line is within 5% of one size and no more than one and a half sizes from the next, so a section is one tall block and nothing pairs with it. The first contact item stands on the name's baseline and not at its top for the same reason, and an entry's closing line is grey at the body's size, since a smaller line would part its section in two. The wide column's spaces count too: bullets 7 pt apart, or sections 19, were enough to interleave a page. Changing `size.narrow`, `size.body` or anything in `gap` can undo this; run `node design/resume_two_column/verify.mjs` after.

## Fonts

| Family | Files | Licence |
| --- | --- | --- |
| Zilla Slab 1.1 | Medium, SemiBold | OFL 1.1, `package/fonts/OFL-ZillaSlab.txt` |
| Fira Sans 4.203 | Regular, Italic, SemiBold, SemiBold Italic | OFL 1.1, `package/fonts/OFL-FiraSans.txt` |

Fira Sans covers Latin, Greek and Cyrillic; Zilla Slab covers the Latin of European languages and not Vietnamese, Greek or Cyrillic. A name or title that needs one of these, such as Nguyễn, prints whole in Fira Sans. Bold in a field prints in the semibold.
