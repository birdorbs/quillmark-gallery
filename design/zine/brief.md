# Zine

## The document's job

A zine is a small self-published booklet: poems, a comic, a neighbourhood guide, a protest. Its makers print it at home or on a copier, fold it and hand it out. The hard part is the sheet: each page must land in place, the right way up. The quill takes pages in reading order and prints the sheet.

## Convention

Two formats cover most zines, and the quill offers both.

- **The one-sheet mini zine.** Eight pages on one side of one letter or A4 sheet, landscape, four by two. The top row prints upside down. Left to right, the top row holds pages 5, 4, 3, 2 and the bottom row 6, 7, 8 (back cover), 1 (front cover). Creased into eighths, cut through the middle two panels, folded with no staple. Each page is 2.75 × 4.25 in on letter, 74.25 × 105 mm on A4. Print at 100%, never "fit to page", or the folds miss.
- **The saddle-stitched booklet.** Sheets printed both sides, folded in half and stapled on the fold: half-letter from letter, A5 from A4. The page count is a multiple of 4, covers included. For N pages, sheet k (from 0) carries N − 2k and 1 + 2k on its front, 2 + 2k and N − 1 − 2k on its back, duplex with a short-edge flip.

Folded, every mini page has its head on the sheet's centre line and its foot on a sheet edge; its spine is the crease it shares with the facing page (8|1 and 2|3 on the crease between columns 3 and 4, 4|5 and 6|7 between columns 1 and 2), and its fore-edge the other side. Home printers leave up to 0.25 in unprinted at each edge, and folds wander by 3 to 5 mm, so nothing that matters sits near either. Full bleed is out of scope.

**One card is one page.** Typst has no linked frames and a plate cannot place its own rendered pages on a sheet, so text cannot flow between pages. Each page's words are written for it, as zinesters work anyway; overflow warns. The gallery's owner accepted this for an exemplar.

**The imposition is proved, not trusted.** `design/zine/impose-check.py` renders documents whose every page carries its own number, in both formats on both papers and in the reading-order output, and reads back from each PDF where every page landed, its rotation and its spine. It checks each against the convention above and against what folding needs: on the mini, each page's cell and turn, head on the centre line, foot on a sheet edge, and each spread's two pages turned alike and sharing their spine on a crease; on the booklet, each side's two pages summing to N + 1, every recto on a right half and backed through a short-edge flip by the next page, and the sheets nesting outer first; in `pages`, page n as PDF page n, upright, at the zine page's size. Each inside page is found by its heading and again by its folio stamp. Fourteen cases (letter and A4; mini with 6 and 2 pages; booklet with 6, 3 and 38; `pages` for each format) pass; a plate with mini pages 3 and 4 swapped, and each booklet back's two pages swapped, fails all ten print-sheet cases, 128 checks in all, and still passes the four reading-order cases. `--mutate` makes that plate in a temporary copy of the quill, runs every case on it and passes only if it fails as it should, so the proof checks itself. `--strip DIR` also cuts the mini sheet into panels, turns them as read and lays them out in reading order, a simulated fold to look at. No sheet was printed and folded by hand: there is no printer here.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `title` | text, max 40 | On the front cover, fitted to the measure. Also the PDF title. |
| `number` | text, max 16; `title: Issue` | The shared key for a document's own number, printed as typed: "No. 2", "Spring", "#14". |
| `author` | text, max 64 | A name, a pen name or a collective. |
| `cover_line` | richtext, line, max 80 | A line under the title. |
| `cover_image` | image | The description asks for high-contrast line art or a thresholded picture (a photo turns to mud on a copier) and a one-line `alt`. |
| `back_cover` | richtext, lines, max 320 | The back cover's words. 320, not the first brief's 400: at 400, with the longest contact and licence lines, the mini's back cover cannot hold them all. |
| `issued` | date, no default | Month and year on the back cover. Blank prints nothing: many zines are undated or dated by `number`. |
| `contact` | text, max 80 | For swaps and letters. |
| `licence` | enum (below); blank prints none | Whether it may be copied. |
| `format` | enum `mini`, `booklet`; default `mini` | It sets the page count and size. With `output`, `guides` and `paper` it is one set of choices about the sheet that most leave alone, so the four come after the covers' fields. |
| `output` | enum `print_sheet`, `pages`; default `print_sheet` | The imposed sheet to fold, or one zine page per PDF page in reading order (for screens, copy shops and screen readers). |
| `guides` | boolean, default `true` | Fold and cut marks, the printing line, and the dotted outlines and labels of empty panels; its description names all of them, since with it off a blank form prints only the ringed page numbers. Print sheet only; they stay on the folded zine and can be turned off for a final run once the fold works. |
| `paper` | enum `us_letter`, `a4` | Declared last. The sheet; the page size follows from it and `format`. |

`author` and `contact` are plain text, not the shared person object: a maker is often a pen name, a contact one line.

**Licence words**, at the foot of the back cover: `copy_freely` prints "Copy this and pass it on." `cc_by_4_0`, `cc_by_sa_4_0` and `cc_by_nc_4_0` print "CC BY 4.0" (BY-SA, BY-NC), and `cc0_1_0` "CC0 1.0. No rights reserved.", each with its deed address (creativecommons.org/licenses/by/4.0 and so on, linked) on a line of its own at 6.5 pt; 39 characters fit the mini on letter, so CC0's 41 break before the last slash there ("…/publicdomain/zero" / "/1.0"), as any address too wide for its line breaks (Design, Long runs). The date, contact and licence stand half a line apart at the foot, so that a contact or licence that wraps still reads as its own fact and not as one paragraph with the next. `all_rights_reserved` prints "© 2027 Ada Finch. All rights reserved.", the year from `issued`, in the conventional order of symbol, year and owner; "© Ada Finch. All rights reserved." with no date; "© 2027. All rights reserved." with no author; "All rights reserved." with neither.

Card kind `page` (title "Page"), the inside pages in order: the card's title is the page's heading (max 60), `by` (text, max 48, printed as typed: compilation zines credit each page), `picture` (image, the cover's advice and `alt`). Body: the page's words; a `#` heading in it becomes a level 3 heading at the words' size. The layout follows from what is filled: a picture alone fills the page under any heading; words alone set from the top; with both, the picture comes first and takes the room the words leave, never less than a third of the page; the picture's description says exactly this. A card with nothing in it prints as an empty page (Design, Empty pages), so a writer can leave a page to draw or paste on after printing, and every later card keeps its page number; the card's description says so.

`main` declares no body. Its description says "Every word goes on a page or a cover", since text typed under the front matter does not render.

**Counts.** A mini holds six inside pages; a booklet 38 (40 pages, ten sheets). A page beyond the cap warns (card kinds take no `max`) and does not print. Creep is slight up to about 40 pages (Printivity); a long-reach stapler closes 20 sheets. The booklet pads with empty pages before the back cover so the covers stay outside.

Left out: a poster on the mini's reverse (a later version), and a print-shop output with bleed and crop marks (a copy shop takes `pages` and imposes it). One render makes one file, hence `output`.

## What the plate computes

Page size from `paper` and `format`; the page count, padded to 8 (mini) or a multiple of 4 (booklet); each page's cell, rotation and sheet side; the folios; each page's content box; the title's size; the issued month and year; the licence words; whether each page overruns.

## Design

The idea is **photocopier black**: pure black, no greys, tints or accent, since greys break into dots on a copier. The recurring device is the **folio stamp**, the page number in Archivo Black at 8 pt reversed out of a solid black disc (5 mm on the mini, 6 mm on the booklet) at the outer foot of each inside page; read in a row, the stamps also check the fold.

- **Typefaces.** Archivo Black for the title, headings, issue, author and folios; Courier Prime for the words: the typewritten feel zines grew up with. Typst files Archivo Black under the family `Archivo` at weight black, and the plate names it so.
- **Margins** are set from each page's own reading position, so every page of a format has one content box in the same place relative to its spine. Mini: spine 6 mm, fore-edge 0.4 in, head 6 mm, foot 0.3 in, which keeps 0.4 in from the left and right sheet edges, 0.3 in from the top and bottom, and 6 mm from every fold: 53.7 × 94.3 mm on letter, 58.1 × 91.4 mm on A4. The stamp sits inside it with 2 mm above, leaving the words 53.7 × 87.3 mm (58.1 × 84.4). Booklet: 0.5 in at the stapled fold, head and foot, 0.4 in at the outer edge: 116.8 × 190.5 mm on half-letter, 125.1 × 184.6 mm on A5. The head is 0.5 in, not 0.4, so that the printing line in the head band of the inside front cover stands 4 mm clear of page 2's heading rather than reading as a running head glued to it.
- **Type scale.** Mini: title fitted between 16 and 28 pt, heading 13 pt, words 8.5/11.5 pt (29 characters a line on letter, 32 on A4; about 500 a page). Booklet: title between 28 and 44 pt, heading 18 pt, words 10/14 pt (about 2,000 a page). Guide and licence-address lines 6.5 pt. Every other line takes the words size: issue and author in Archivo Black, the cover line and credits in Courier Prime Italic, and the back cover in Courier Prime. The words keep their baseline grid: paragraphs are a blank line apart. Ragged right, unhyphenated, with short last lines penalised (`runt` 1000%; a monospace measure leaves few choices, so a one-word last line still happens). Courier Prime sets no ligatures, so fi and fl keep two cells each, as a typewriter would.
- **The cover.** Issue, title, cover line and picture, 3.5 mm apart (4.5 mm on the booklet), the cover line 1.45 times that under the title so that it reads apart from it, and the author on the foot of the box. The title takes the largest size in its range that sets it in three lines and leaves the picture 30 mm (60 mm on the booklet); failing that, four lines with that room; failing that, four lines. A title that fits none even at the floor breaks its longest word where it hyphenates, and warns. The picture takes the room left, scaled whole and centred in it. With no picture the cover is type alone, the title block at the head and the author at the foot, and the room between is left open: zinesters often draw or paste a cover picture by hand after printing, and a rule or a moved issue there would be in the way.
- **Overrun.** A page, the back cover's words or the cover that runs past its box warns at its field and stops at the last whole line that fits, never slicing a line or spilling onto the next panel. An inside page warns at its body. The cover warns at the cover line if there is one, else the author, else the issue, else the title, and names the parts that fill it rather than blaming one.
- **Footnotes.** A page's notes print under its own words, at their size, and count towards what fits; each page numbers its own from 1. Typst sets a footnote at the foot of the PDF page, which on the print sheet is the paper's bare edge, under another zine page, and in `pages` makes a ninth page that shifts every one after it.
- **Long runs.** A run with no space in it that is wider than the content box (an email or web address, a long compound word, a German or Finnish heading) breaks, so nothing runs past a panel's side or across a fold: an address at its marks (`@`, then `/`, then `?&=#%~`, then `._-`), a word where it hyphenates, and failing both anywhere. An address breaks as Chicago (14.18) has it, after `@` and `//` and before every other mark, so that a line never ends in a dot or hyphen that a reader copying the contact out by hand takes for a full stop or a hyphenation; a mark that ends the sentence stays with the address. In `long-values.md` the 49-character email breaks "alder.street.birdwatchers" / ".collective@post.example", and the web address "https://" / "alder-street-birdwatchers" / "-collective.example/zines" / "/archive". Each part is set in boxes, which add no character, so the PDF's text and Word's copy out as typed, with no invisible characters. A hyphen stays outside the boxes, because Word turns a hyphen inside a box into a non-breaking hyphen (U+2011), which copies out as another character; so where an address has hyphens, the line can still break after one where Typst finds that break better (a hostile credit "someone@a-very-long-subdomain-name.post.example" broke "someone@a-very-long-" / "subdomain-name.post.example"). Every fixture breaks before its hyphens. Straight quotes stay outside a run, because Typst curls only the quotes no show rule has matched: "launderette's" would keep a typewriter's apostrophe beside curled ones. Headings hyphenate by English patterns (`lang: "en"`), so a German or Finnish compound can break in the wrong place: the hostile title "Donaudampfschifffahrtsgesellschaftskapitän" set "…gesellschaft-" / "skapitän", not "gesellschafts-" / "kapitän", and still warns; the fixture's 13 pt heading "Rotkehlchenbeobachtung" breaks "Rotkehlchen-" / "beobachtung", rightly. A `lang` field is a later MINOR. A hyphenated word copies out of the PDF with a soft hyphen (U+00AD) where it broke, which Typst adds and the plate cannot stop (`process/feedback/zine--hyphenated-heading-copies-out-with-soft-hyphen.md`).
- **Guides.** On the mini, a dashed cut line through the middle two panels with "cut" set in a gap at its centre, and fold ticks on each crease from 0.25 to 0.4 in in from the sheet edge. On the booklet, centre fold ticks at head and foot of each side, likewise inset. All guides are PDF artifacts, and a click on one opens `guides`.
- **The printing line.** With `guides` on, a 6.5 pt Courier Prime artifact says how to print, its descenders 1 mm short of the band's inner side. On the mini it runs up the left sheet edge beside page 6, centred on the room for its words above the stamp band, so it ends clear of the stamp, and never on a cover: "Print at 100% (actual size). Fold on ticks, cut on dashes." On the booklet it sits in the head band of the outer sheet's back, centred over the inside front cover (the centre fold tick takes the middle of that band): "Print at 100%, two-sided, flip on short edge. Fold and staple."
- **Empty pages.** A page with nothing on it, whether a booklet's padding, an inside page not yet written, or the blank form, prints its stamp as a 0.5 pt ring instead of a disc and, with guides on the print sheet, the room for its words as a 0.3 pt dotted rule to draw in, stopping above the stamp's band so that ring and rule never touch. An empty Page card prints the same. An empty front or back cover is labelled "front cover" or "back cover" in 6.5 pt inside its box.
- **Little and a lot.** A short page sits at the top, not centred. A full page warns rather than shrinking type.

**Accessibility.** The title is the level 1 heading, page headings level 2 (level 1 when there is no title), body headings level 3. Pictures carry their `alt`; stamps and guides are artifacts. The print sheet places cells in reading order, so on the mini the tags run 1 to 8; on the booklet they run sheet side by sheet side. `pages` is the accessible output, and its description says so.

## The blank

A **paper form**: people print a blank to draw and write in by hand. With no pages, the mini sheet prints eight empty panels with their guides; the booklet prints one sheet of four. Every panel shows its dotted content box, the inside pages their ringed numbers, the covers their labels.

## Paper

`paper`: `us_letter` (default) and `a4`; the zine's page is a fraction of it. `pages` prints at the zine's own page size. It keeps each page's spine and fore-edge margins, because a copy shop imposes `pages` and folds on them; read one page at a time on a screen the box steps from side to side, and in a viewer's two-page view the spreads face as they will in print.

## Fonts and scripts

Archivo Black 1.006 and Courier Prime 3.018 (SIL OFL 1.1, no reserved names) are static TTFs from Google Fonts, carried whole, Courier Prime with its italic, bold and bold italic. Both have the true minus, ×, en and em dashes, curly quotes, ellipsis and ©, and cover Western and Central European Latin (the hostile document set Łódź, Plzeň and Øyvindsdóttir). Neither has № or arrows. Archivo Black is set small (issue, author, folios at 8 to 10 pt), but it is a heavy grotesque with no hairlines to break up in print, so it needs no text cut.

**Other scripts**, tested with names and words in each (Dec 24): neither face has Greek, Cyrillic or Japanese. Greek prints in the engine's fallbacks, which read but are not the zine's type, and are mixed: in the author line "Ελένη Παπαδοπούλου" sets in a light sans where it should be Archivo Black, with each π in a bold glyph from another fallback, so a Greek name looks broken, not merely off-style; Cyrillic and Japanese print empty boxes, and the render warns (`typst::missing_glyph`) naming the characters. The `title` description says so. A zine in those scripts is out of scope for 0.1; adding a face that covers them is a MINOR.

No other quill or kit uses either face; the recognition kit's Archivo Expanded is a sibling family, not the same face.

## Example

"Small Birds of Alder Street, No. 2", a mini zine by an invented neighbourhood birdwatcher, Ada Finch: cover line "What I saw from the bus stop, March to May"; a back cover with a note, `issued` June 2026, `contact: alderbirds@post.example` and `licence: copy_freely`.

The engine's example document holds one card of each kind and no picture, so the example shows the cover, one written page (the house sparrow) and five empty panels, and its cover is type alone. The gallery shows `showcase.md` in its place: the whole zine as a print sheet, a cover picture, six written pages in the three layouts, and pages 4 and 5 as one spread, words facing the flock they describe. Its six pictures are linocuts in one ink, drawn for the gallery by `design/zine/draw-showcase.py`: blocks of black with white cut out, which a copier prints cleanly and which hold their own beside Archivo Black. The fixtures' simpler line art comes from `design/zine/draw-pictures.py`.

## What Word cannot hold

- `docx::rasterized`: on the mini's print sheet, each upside-down panel becomes a picture (five groups in the example). The sheet still reads as the same page, but the turned pages' words are not Word text. Imposition cannot survive in a word processor in any case.
- The booklet's sheets and `pages` export as Word pages with no rotation, so their words stay Word text. An inside page's heading, picture and words are placed each on its own at the depth the parts above leave, and the cover's picture apart from its type, because the export lifted a stack that held a picture by up to an inch and LibreOffice cut its heading off. Placed apart, every heading and picture of `booklet.md` stands where the page has it in LibreOffice's rendering; Word proper has not been tried.
- `docx::footnote_frozen`: a page's footnotes print as their marks and the text under the words, as on the page, not as Word footnotes. The warning says their text ends the section; it is under the page's words. In `pages` and the booklet the export counts the marks through the whole zine, so a second page's notes are marked 2 and 3 over texts numbered 1 and 2; the PDF numbers them alike.
- `docx::columns_flattened`: only on a page that overruns, where the cut-off words flow into a hidden second column; Word shows them as one column, under the page.

## Fields no click reaches

`format`, `output` and `paper` set the sheet and print nothing of their own. `guides` is reached through its marks.

## Fixtures

- `minimal.md`: a title and one page of words; the rest of the sheet empty panels to draw on.
- `long-values.md`: a 49-character email, a credit with an email, a one-word compound heading, web addresses in the words and on the back cover, CC0, and an empty Page card between two written ones.
- `accents-and-notes.md`: accented capitals and tall letters on the first line of the cover, a page, a page under a picture and the back cover, where a box that clips at the cap height would cut them; footnotes on two pages, one marked twice; eight PDF pages as `output: pages`.
- `maximal.md`: every field at or near its cap, six pages with three-line headings, two-line credits and three pictures, the title set in four lines, a full back cover with the longest licence line. Renders with no warning.
- `pictures.md`: the brief's six-page Alder Street zine, with the cover picture, a picture over words, a picture alone, a credit, and `cc0_1_0` (its deed address breaks before "/1.0").
- `a4.md`: `pictures.md` on A4, `cc_by_4_0`.
- `pages.md`: `pictures.md` as `output: pages`.
- `no-guides.md`: a short zine with `guides: false`: no marks, no outlines, rings on the empty pages.
- `booklet.md`, `booklet-a4.md`: the maximal content as a booklet of eight pages on letter and A4 (two sheets), `cc_by_sa_4_0` and `cc_by_nc_4_0`.
- `booklet-full.md`: 38 pages, the cap: ten sheets, 40 pages.
- `booklet-blank.md`: the booklet's paper form on A4, one sheet of four empty panels.

## Check notes

`npm run check -- zine` prints the `docx::rasterized` note and the regions note above, and nothing else.

## To settle later

- A test print and fold of each format on letter and A4: duplex alignment on a real printer, and whether the 3.8 mm guide band prints on a home inkjet. The geometry is proved from the PDF; the paper is not.
- PDF viewer preferences (no print scaling, duplex short-edge flip) would serve every print-to-fold quill; the gallery's owner is asking the engine for them. The printing line asks for them by hand meanwhile.

## Sources

- https://madegooddesigns.com/tools/zine-template/
- https://en.wikibooks.org/wiki/Zine_Making/Putting_pages_together
- https://pdfimpose.readthedocs.io/en/latest/_modules/pdfimpose/schema/onepagezine/
- https://sites.saic.edu/servicebureau/home/services/saddle-stitch-books/
- https://www.printivity.com/insights/what-is-creep-in-a-saddle-stitch-booklet
- https://www.staples.com/swingline-12-long-reach-stapler-20-sheet-capacity-black-34121/product_SWI34121
- https://creativecommons.org/licenses/by/4.0/
- https://typst.app/universe/package/sheetwise
- https://typst.app/docs/changelog/0.14.0/
