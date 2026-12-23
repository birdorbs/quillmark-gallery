# Zine

## The document's job

A zine is a small self-published booklet: poems, a comic, a neighbourhood guide, a protest. Its makers print it at home or on a copier, fold it and hand it out. The hard part is the sheet: each page must land in place, the right way up. The quill takes pages in reading order and prints the sheet.

## Convention

Two formats cover most zines, and the quill offers both.

- **The one-sheet mini zine.** Eight pages on one side of one letter or A4 sheet, landscape, four by two. The top row prints upside down. Left to right, the top row holds pages 5, 4, 3, 2 and the bottom row 6, 7, 8 (back cover), 1 (front cover). Creased into eighths, cut through the middle two panels, folded with no staple. Each page is 2.75 × 4.25 in on letter, 74.25 × 105 mm on A4. Print at 100%, never "fit to page", or the folds miss.
- **The saddle-stitched booklet.** Sheets printed both sides, folded in half and stapled on the fold: half-letter from letter, A5 from A4. The page count is a multiple of 4, covers included. For N pages, sheet k (from 0) carries N − 2k and 1 + 2k on its front, 2 + 2k and N − 1 − 2k on its back, duplex with a short-edge flip.

Home printers leave up to 0.25 in unprinted at each edge, and folds wander by 3 to 5 mm, so nothing that matters sits near either. Full bleed is out of scope.

**One card is one page.** Typst has no linked frames and a plate cannot place its own rendered pages on a sheet, so text cannot flow between pages. Each page's words are written for it, as zinesters work anyway; overflow warns.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `title` | text, max 40 | On the front cover, fitted to the measure. Also the PDF title. |
| `number` | text, max 16; `title: Issue` | The shared key for a document's own number, printed as typed: "No. 2", "Spring", "#14". |
| `format` | enum `mini`, `booklet`; default `mini` | Chosen first: it sets the page count and size. |
| `author` | text, max 64 | A name, a pen name or a collective. |
| `cover_line` | richtext, line, max 80 | A line under the title. |
| `cover_image` | image | The description asks for high-contrast line art or a thresholded picture (a photo turns to mud on a copier) and a one-line `alt`. |
| `back_cover` | richtext, lines, max 400 | The back cover's words. |
| `issued` | date, no default | Month and year on the back cover. Blank prints nothing: many zines are undated or dated by `number`. |
| `contact` | text, max 80 | For swaps and letters. |
| `licence` | enum (below); blank prints none | Whether it may be copied. |
| `output` | enum `print_sheet`, `pages`; default `print_sheet` | The imposed sheet to fold, or one zine page per PDF page in reading order (for screens and copy shops). |
| `guides` | boolean, default `true` | Cut and fold marks and the printing line. The description says they print on the print sheet only, stay on the folded zine, and can be turned off for a final run once the fold works. |
| `paper` | enum `us_letter`, `a4` | Declared last. The sheet; the page size follows from it and `format`. |

`author` and `contact` are plain text, not the shared person object: a maker is often a pen name, a contact one line.

**Licence words**, at the foot of the back cover: `copy_freely` prints "Copy this and pass it on." `cc_by_4_0`, `cc_by_sa_4_0` and `cc_by_nc_4_0` print "CC BY 4.0" (BY-SA, BY-NC), and `cc0_1_0` "CC0 1.0. No rights reserved.", each with its deed address (creativecommons.org/licenses/by/4.0 and so on) on a line of its own at 6.5 pt; 39 characters fit the mini, so CC0's 41 break after `zero/`. `all_rights_reserved` prints "© Ada Finch 2027. All rights reserved.", the year from `issued`; "© Ada Finch. All rights reserved." with no date; "All rights reserved." with neither.

Card kind `page` (title "Pages"), the inside pages in order: `heading` (text, max 60), `by` (text, max 48: compilation zines credit each page), `picture` (image, the cover's advice and `alt`). Body: the page's words. The layout follows from what is filled: a picture alone fills the content area; words alone set from the top; both put the picture in the upper half and the words below. A card with no heading, picture or body is absent.

`main` declares no body. Its description says "Every word goes on a page or a cover", since text typed under the front matter does not render.

**Counts.** A mini holds six inside pages; a booklet 38 (40 pages, ten sheets). A page beyond the cap warns (card kinds take no `max`) and does not print. Creep is slight up to about 40 pages (Printivity); a long-reach stapler closes 20 sheets. The plate pads with blank pages, stamped, before the back cover so the covers stay outside.

Left out: a poster on the mini's reverse (a later version), and a print-shop output with bleed and crop marks (a copy shop takes `pages` and imposes it). One render makes one file, hence `output`.

## What the plate computes

Page size from `paper` and `format`; the page count, padded to 8 (mini) or a multiple of 4 (booklet); each page's cell, rotation and sheet side; the folios; each page's content box; the title's size; the issued month and year; the licence words.

## Design

The idea is **photocopier black**: pure black, no greys, tints or accent, since greys break into dots on a copier. The recurring device is the **folio stamp**, the page number in Archivo Black at 8 pt reversed out of a solid black disc (5 mm on the mini, 6 mm on the booklet) at the outer foot of each inside page, which also helps check the fold.

- **Typefaces.** Archivo Black for the title, headings and folios; Courier Prime for the words: the typewritten feel zines grew up with.
- **Margins.** Mini: 0.4 in at the left and right sheet edges, 0.3 in at the top and bottom, 6 mm at a fold, the same content box on every page: 54 × 94 mm on letter, 58 × 91 mm on A4. The stamp sits inside it, leaving words 54 × 87 mm (58 × 84). Booklet: 0.5 in at the stapled fold, 0.4 in at the outer edge and head, 0.5 in at the foot for the stamp: 117 × 193 mm on half-letter, 125 × 187 mm on A5.
- **Type scale.** Mini: title fitted between 16 and 28 pt, heading 13 pt, words 8.5/11.5 pt (29 characters a line on letter, 32 on A4; about 530 a page). Booklet: title fitted between 28 and 44 pt, heading 18 pt, words 10/14 pt (55 characters on half-letter, 59 on A5; about 2,000 a page). Guide and licence-address lines 6.5 pt. Every other line takes the words size: issue and author in Archivo Black, the cover line in Courier Prime Italic, and the back cover (words, issued, contact, licence) in Courier Prime.
- **The cover.** The title takes the largest size in its range that sets it in three lines; at the floor it warns. On the mini, issue (4 mm), title (three lines at 28 pt, 30 mm), cover line (three lines, 12 mm), author (4 mm) and four 3.5 mm gaps take 64 mm of 94, leaving 30 mm for the image; if less would remain, the title steps down first. On the booklet the same stack at 44 pt and 10/14 pt takes about 91 mm of 193.
- **Guides.** On the mini, a dashed cut line across the centre of the middle two panels labelled "cut", and fold ticks on each crease from 0.25 to 0.4 in in from the sheet edge. On the booklet, centre fold ticks at head and foot, likewise inset. All guides are PDF artifacts.
- **The printing line.** With `guides` on, a 6.5 pt Courier Prime artifact says how to print. On the mini it runs along the left sheet edge beside page 6, in the band from 0.25 to 0.4 in, clear of the text by 1 mm and never on a cover: "Print at 100% (actual size). Fold on the ticks, cut on the dashes." (66 characters, 91 mm of the panel's 108, 105 on A4). On the booklet it sits in the head band of the outer sheet's back, over the inside covers: "Print at 100%, two-sided, flip on short edge. Fold and staple."
- **Little and a lot.** A short page sits at the top, not centred. A full page warns rather than shrinking type.

**Accessibility.** The title is the level 1 heading, page headings level 2. The print sheet places cells in reading order so the tags follow it; `pages` is the accessible output, and its description says so.

## The blank

A **paper form**: people print a blank to draw and write in by hand. With no pages, the mini sheet prints eight empty panels with their guides; the booklet prints one sheet of four. In pure black: each stamp is a 0.5 pt black ring with its number in black, and the content box is a 0.3 pt dotted black rule.

## Paper

`paper`: `us_letter` (default) and `a4`; the zine's page is a fraction of it. `pages` prints at the zine's own page size.

## Fonts and scripts

Archivo Black and Courier Prime (SIL OFL 1.1) are static TTFs on Google Fonts; both have the true minus, ×, en dash, curly quotes and ©, and cover Western and Central European Latin.

## Example

"Small Birds of Alder Street, No. 2", a mini zine by an invented neighbourhood birdwatcher: cover line "What I saw from the bus stop, March to May"; six pages, one bird each, a heading and a few lines of field notes; a back cover with a note, `contact: alderbirds@post.example` and `licence: copy_freely`. Picture pages are in fixtures.

## To settle at build

- The print sheet's tag order through rotated, placed blocks, and click-to-edit on an upside-down page.
- Word: imposition cannot survive; expect `docx::rasterized` or a flat run of pages.
- Test-print and fold a sheet of each format on letter and A4: duplex alignment, and whether the printing line's 3.8 mm band prints on a home printer.
- Placement and marks are written by hand: Sheetwise imposes finished PDF bytes, and attachments are PNG and JPEG only.

## Open questions for the gallery's owner

1. Is "one card is one page" acceptable for a gallery exemplar, or should the zine wait for an engine imposition step (render the reading-order pages, then impose them) that lets a body flow?
2. Should the engine expose PDF viewer preferences (no print scaling, duplex short-edge flip)? The printing line asks for them by hand; a preference would serve every print-to-fold quill.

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
