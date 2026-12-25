# Letter

## The document's job

A business letter carries one matter from a practice, a company or a person to a named reader, on paper that will be folded into a window envelope, read, and filed. A solicitor, an architect or a one-person consultancy fills it in. The reader looks for who it is from, what it is about and what is asked of them; the post office looks only at the address in the window; the filing clerk looks for the date and the references. The page answers the post office in the window, the clerk on the date's line, and the reader in everything below the fold.

It is the base of the gallery's correspondence: the letter kit it founds is what `offer_letter`, `cover_letter`, `memo` and `press_release` build on.

## Convention

A business letter always carries a letterhead, the date, the recipient's name and address, a salutation, the text, a complimentary close, room to sign over the signer's name and title, and where they apply a subject line, reference lines, a delivery notation, enclosures and copies. The quill follows the block style in use on both sides of the Atlantic: everything on one left edge, paragraphs set apart by space, the subject after the salutation. A4 puts the date at the right, as European letters do.

### What real letters do

- Berkshire Hathaway's shareholder letter sets Times on a 480 pt measure with equal side margins, black only, its name the one line of display. The page is even because every line shares two edges.
- The rest is general knowledge of the block letter as offices use it: 1 in margins, 11 to 12 pt text, the sender's details once at the head, and the date, address and greeting down the left edge. The university stationery manuals looked for could not be reached.

### The envelope

Every length is from the sheet's top-left corner. The sheet is folded with the address facing out.

**A4** takes the address field, the left margin and the marks of DIN 5008 form B, for a DL (110 × 220 mm) or C6/5 (114 × 229 mm) envelope with a window 45 × 90 mm, 20 mm from the envelope's left edge and 15 mm from its bottom.

| Part | Position | Source |
| --- | --- | --- |
| Address field | 85 × 45 mm, 20 mm from the left, 45 mm from the top | `typst-letter-pro` |
| Return address line | The field's first 5 mm, 45 to 50 mm from the top; the line stands on the foot of it, so a sheet that rides up a little still shows it | `typst-letter-pro`; its place within the zone is the gallery's |
| Notation zone | The next 12.7 mm, 50 to 62.7 mm | `typst-letter-pro` |
| Address zone | The last 27.3 mm, 62.7 to 90 mm: six lines | `typst-letter-pro` |
| Address text | Set in 5 mm, 25 mm from the left | `typst-letter-pro` |
| Address width | 75 mm | The gallery's: the field less 5 mm at each side |
| Left margin | 25 mm | `typst-letter-pro` |
| Fold marks | 105 mm and 210 mm | `typst-letter-pro` |
| Punch mark | 148.5 mm | `typst-letter-pro` |
| Text | From 98.5 mm, 8.5 mm below the address field | The gallery's |
| Envelopes and their window | As above | None; general knowledge |

The standard is sold by DIN and was not read here, nor its edition checked. The figures marked `typst-letter-pro` rest on that one open package (github.com/Sematre/typst-letter-pro, read for its numbers only, none of its code used). It says nothing of envelopes or windows, so the window's size and place are unsourced and the claim that the address shows through it depends on them. The quill takes nothing else of DIN 5008: the information block, the reference line and the type sizes are the gallery's own.

In a DL envelope the address shows wherever the sheet sits. A C6/5 envelope has 19 mm of play sideways, so the window always shows only 20 to 91 mm: an address line longer than 66 mm can lose its end if the sheet slides fully to the left.

**US Letter** has no standard for the sheet that we know of, so the position is worked out from the envelope. A No. 10 envelope is 4 1/8 × 9 1/2 in; its usual window is 1 1/8 × 4 1/2 in, 7/8 in from the left edge and 1/2 in from the bottom. **These figures are unsourced.** They are general knowledge of the envelope trade: no published source could be reached, so check them against a real envelope before relying on them commercially.

- A sheet folded in thirds is 8 1/2 × 3 2/3 in, so inside the envelope it has 1 in of play sideways and 11/24 in (0.46 in) up and down.
- Sideways, the window always shows the sheet from 7/8 in to 4 3/8 in. The address is set from 1 in to 4 1/4 in, 3 1/4 in wide, which keeps 1/8 in clear on each side wherever the sheet sits.
- Up and down, the window is 1 1/8 in tall and the play is 0.46 in, so only 0.67 in (four lines) shows in every position. We assume a letter travels standing on its bottom edge with the sheet settled onto its fold; nothing we read says so. There the window shows 2.04 to 3.17 in from the top. The address therefore starts 2 1/4 in from the top and holds five lines at 13.6 pt, ending at 3.11 in, clear of the window's bottom in that position. A sheet that rides up more than 0.21 in hides the top of the first line.
- A notation takes the line above the address (its capitals top out at 2.06 in), which shows in the settled position too. There is no room for a return-address line, so US Letter prints none. The date stands above all of it, its foot at 1.81 in.
- Fold marks are at 3 2/3 in and 7 1/3 in. The text starts at 3 3/8 in, 0.2 in below the settled window. A sheet that rides up far enough to show the salutation has already clipped the address. The first fold falls in the space under the salutation.

A letterhead of up to seven lines of details stays clear of the address. One tall enough to leave the date no room on US Letter sends the date to the right, level with the address; one that reaches the address moves it, and the kit warns if it leaves the window.

Fold marks are a field, off by default. They earn their place on A4, where they are the convention, and on US Letter they make the tri-fold land where the address position assumes it does.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `date` | date, default `today` | The writer's own word for it, and the key the sibling letters share. US Letter prints `March 12, 2026` and A4 `12 March 2026`: the paper is the only sign of locale the schema has, and it is a good one. |
| `salutation` | enum `dear`, `dear_sir_or_madam`, `to_whom_it_may_concern`, default `dear` | A closed set, mapped to words by the kit. `dear` takes the name from `to.greeted_as`, else `to.name`. The blank prints no greeting; a letter with text and nobody to greet, as one to a company, warns at this field. The paper picks the mark after it, as it picks the date's form: a colon on US Letter, the American business form, and a comma on A4. One rule for every greeting, formal or first-name, since a writer can predict it and the kit would otherwise have to guess formality from the name; a friendlier sibling passes its own mark. |
| `subject` | text | Printed semibold under the salutation, as a level-1 heading. Also the PDF's title. |
| `closing` | enum of eight, default `sincerely` | The words above the signature. Printed only once the letter has text. |
| `enclosures` | array of text, max 8 | The plate counts them: "Enclosure", or "Enclosures (2)". |
| `cc` | array of text, max 6 | Titled "Copies to" in the form; printed under "Copy to" or "Copies to". |
| `postscript` | richtext, lines | One P.S. A field and not a card: a second postscript is too rare to cost every writer a card menu. |
| `your_reference`, `our_reference` | text, max 24 | Printed at the right on the date's line, or under the date on A4, each only when filled. |
| `notation` | text | "Private and confidential", "By hand": printed above the address, inside the window. |
| `fold_marks` | boolean | See above. |
| `paper` | enum `us_letter`, `a4` | Declared last among the ungrouped fields; it moves the address to suit the envelope. |
| `to` | object: `name`, `greeted_as`, `title`, `organization`, `address` | The address block prints the four that are lines of an address, in that order. `greeted_as` is what follows "Dear", a fact about the recipient, so it lives with them. |
| `signature` | object: `name`, `title`, `image` | Who signs. `name` falls back to `from.name`, so a sole practitioner types their name once. `image` is a scan of the signature, held inside the signing space. |
| `from` | object: `name`, `tagline`, `logo`, `address`, `phone`, `email`, `website`, `registration` | The shared party shape, with `tagline` for the letterhead and `registration` for the legal line some jurisdictions require, printed at the foot of the first page. `logo` stands beside the name, or in its place where it is more than twice as wide as it is tall. |
| body | richtext | The letter's text. |

Left out on purpose: a stored page count or "continued" marker (computed); a second signer; an attention line (it is `to.name`); a free-text salutation or closing (the enum keeps the sibling quills and other languages on one vocabulary, and the kit takes other words as a parameter); a date-style choice (the paper decides).

## What the plate computes

The greeting from `salutation` and the recipient's name; the count of enclosures and the singular or plural of both note labels; the date's form from the paper; the signer from `signature.name` or `from.name`; the continuation header (recipient, date, "Page 2 of 3") and the first page's "Page 1 of 3" when there is a second page; the PDF title; and where the page breaks at the end of the letter.

A closing must never open a page alone. When the sign-off does not fit under the text, a last paragraph of up to three lines moves over with it, a one-line paragraph also brings the end of the one before, and a longer paragraph breaks so that its last two or three lines go. A heading goes with its paragraph, and a short closing list or table goes with the line that leads into it. Short notes and a postscript stay with the sign-off; long ones flow on after it.

## Design

An ordinary business letter, set well. Nothing on it asks to be noticed but the sender's name and the bold subject.

- **One width.** 1 in at both sides on US Letter and 25 mm on A4. The letterhead, its hairline, the text, the tables and the foot all run between the same two edges, 6 1/2 in at 11.5 pt, about 95 characters, which is what business letters use.
- **A quiet letterhead.** The name at 20 pt with the tagline under it at the left, beside a round or square logo, or with a wide logo in its place, no taller than 40 pt; the address and the contact lines once, at the right, side by side where they fit so that the whole is three lines deep; one hairline under it.
- **Down the left edge**: date, address, greeting, subject, text, closing, signer, notes. The references stand across from the date. A US address of fewer than five lines stands midway in its window, so the window's room is shared above and below it.
- **All the white space is at the foot.** Only the registration line and the page number are pinned there.
- **One page for an ordinary letter**, with room: the example fills three quarters of one.
- **Typefaces.** Newsreader for the text, at its 16 pt optical size; its 72 pt display cut, medium, for the name. Hanken Grotesk for what a printer would have put on the stationery: the details, the running head and the foot.
- **Colour.** Black and one grey. The logo and the scanned signature are the only colour.
- **Type scale.** 20 pt name, 11.5 pt for all that is typed from the date to the signer's title, 10 pt for the enclosures and copies, 8.5 pt for the stationery. The return address in the A4 window is 7 pt: it is for the post office and is set small everywhere.
- **Spacing.** The closing stands one empty line under the text and the signing space is three lines.
- **Continuation.** From page two a small header carries the recipient, the date and the page count over a hairline.

The blank is a **document**: with nothing typed the page prints the date its default determines and nothing else. No label prints without a value under it.

## Fonts and scripts

Newsreader and Hanken Grotesk cover Latin with its accents (a test document set Polish and German). A name in another script draws the engine's `typst::missing_glyph` warning. Newsreader has lining figures only; they are set proportional.

## What Word cannot hold

- `docx::font_weight_flattened`: Hanken Grotesk's regular and medium become one weight in Word, so the small type is a little heavier there.
- The address is placed by position on the page; LibreOffice shows it where the PDF does, but a Word file is not something to trust for the envelope window. Print from the PDF.
- A table column of short amounts can come out a hair too narrow in LibreOffice and break a figure ("$186,40 / 0" in `maximal`); widen the column in Word.
- The breaking of the last paragraph and the sign-off is computed for the PDF's pages; Word breaks pages its own way.

The letterhead, the address, the date, the notes and the continuation header all arrive as Word's own text.

## Fields no click reaches

In the example, `fold_marks` (off) and `paper` (it sets the page) print nothing to click. `fold_marks` draws its marks in the page background, which no region claims.

## Check notes

`npm run check -- letter` prints the Word note and the regions note above and nothing else.

## Showcase

`showcase.md` is the example with its logo and signature. An example document holds no picture, and a letter without its signature is an unfinished one. `images/signature.png` is drawn for the gallery.
