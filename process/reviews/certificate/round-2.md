# certificate, round 2 (with the recognition kit)

K marks a kit finding. Kit lines are in `kits/recognition/package/lib.typ`.

## Verdict

This is now an excellent page. The seal, broken in round 1, is the best thing on it: one cord that loops over itself, with every thread ending cleanly on the cord above at 400 and 1200 ppi. The three optical cuts are right, no hairline is below a quarter of a point, and long names keep their rank. All 21 round 1 findings are fixed, one of them (16) only in part. The fix for the printed address brought in one new fault: the address copies out of the PDF with invisible characters in it, so a stranger who pastes it to check a certificate gets a different address. **Do not freeze the kit until that is fixed (1) and the README lists what the kit now holds (2).** Both are small, neither moves anything on the page, and nothing else stands in the way of freezing.

Counts: **Must fix 1, Should fix 1, Polish 4**.

## Must fix

**1 (K). The printed verification address copies out broken.** `address`, the two `show` rules that add `sym.zws` and `sym.wj`.
- `pdftotext` on page 1 of the example gives `alderquay.example/<U+200B>verify/<U+200B>AQ-<U+2060>2026-<U+2060>0117`. It is so on every certificate that has an address, and in the kit for every sibling that prints one.
- The address exists so that a stranger can check the claim. An employer who copies it from the PDF into a browser or a mail sends an address, and a certificate number, that do not match. The link and the QR code are right, so only copying fails, and nobody can see why.
- `mutual_nda` had this same fault in its round 1, and `kits/agreements` solved it: `_fitted` breaks a run by joining its parts with an empty `box()`, which adds no character.
- *Suggestion:* split the address at `/ ? & =` and join the parts the same way, keeping the parts themselves unbroken at hyphens. Then check by extraction that the printed address equals `check.words`. The Word file needs the same look, since the agreements kit records that boxed text changes its hyphens there.

## Should fix

**2 (K). The README does not cover the kit.** It says "everything else is on this page", yet these are absent: `balanced`; the `key` argument of `verification`; a function as the `body` of `parts`; and the further arguments `title` now passes to `fit`. They are uncommitted additions made for `award_certificate` while I was reviewing. They are additive, and `npm run references -- certificate` still says `same`. A frozen kit's README is what the next owner builds from, so add them before the freeze. The README's voucher could then use `{code}`, which its writer would expect, in place of `{number}`.

## Polish

**3 (K).** A name on two lines is only just larger than the title: 33.6 pt against 30, both light, and the title has the colour. On "María del Carmen / Fernández de la Fuente Ruiz" the three lines read almost as one block. The round 1 fault is cured, since the name is never smaller than the title at ordinary lengths. If you want more, let the two lines go to about 38 pt, by raising `fold` in `recipient`, and give the row the height. This redraws pages with long names, so decide before freezing; I would accept it as it is.

**4.** "Dr. Jean-Philippe O'Connor- / Macpherson, MD, PhD, FRCP" breaks inside the surname, though "Dr. Jean-Philippe / O'Connor-Macpherson, MD, PhD, FRCP" is the better reading at a slightly smaller size. The rule allows the split when the unbroken form falls under 30 pt. A floor of about 27 pt would keep most surnames whole.

**5.** `fit`'s doc comment in `lib.typ` has one line of about 150 characters and a hard sentence ("text that would print under the share `fold` of `size` on one line is set on two of about one length, no larger than that share, where that is larger"). The README says it better; use that.

**6.** A letter outside the fonts draws up to three warnings: the row's own, the PDF/UA one listing every letter, and `missing_glyph`. The row's own is clear and comes with its address. The others are the engine's; `certificate--missing-glyph-names-no-field.md` in the feedback folder could mention the noise.

## Round 1 findings, each checked afresh

| # | Finding | Now |
| --- | --- | --- |
| 1 | Ragged crossings in the seal | **Fixed.** One crossing, wide enough to read as over and under. No crumbs, hooks, slivers or gaps on US Letter, A4, the blank, or a card with a 46 pt ring and 6 pt band. |
| 2 | 144 pt cut used too small | **Fixed.** See the measurements below. |
| 3 | Letters the fonts lack | **Fixed.** Greek, Cyrillic, Japanese, Arabic, Hebrew and an emoji each warn at their own row and name the letters. Greek no longer falls into a maths face. The field's help and both documents are now true. |
| 4 | Long name smaller than the title | **Fixed.** 44 characters print at 33.6 pt on two lines. The 77-character fixture prints at about 26.5 pt, above its own shrunken title (23 pt) though it would be under a 30 pt one, as the brief says of names past seventy characters. My 82-character name of two unbroken words falls far below, and warns. |
| 5 | Row with no name | **Fixed.** It warns at the row, also for a name of spaces only. |
| 6 | Number rewritten in capitals | **Fixed.** `ab-7x` and `abé-7x` print as typed. |
| 7 | Distinction too small | **Fixed.** Its own line, 14 pt italic in the accent. It is now a pleasure to earn. |
| 8 | Blank phrase floats | **Fixed.** Both phrases meet their rules. |
| 9 | Long address moves the page | **Fixed.** The title stands at the same height on every page of a class, and the head holds three lines. |
| 10 | Wording before Issued by | **Fixed**, seen in the form. |
| 11 | Claim of other languages | **Fixed.** Withdrawn, and the brief says what stays English. |
| 12 | Nothing can be centred | **Fixed.** The README's award centres in every part. |
| 13 | Ring on a card | **Fixed.** `border(body: ..)` sets the code in the ring's middle. |
| 14 | Bookmarks | **Fixed.** They list the recipients' names. |
| 15 | Repeated number | **Fixed.** Warns on the second. |
| 16 | Address breaks inside the number | **Fixed to the eye, not to the clipboard.** See 1. |
| 17 | Signatories' titles uneven | **Fixed.** Titles start level with three signatories. |
| 18 | Descender on the rule | **Fixed.** "Achterberg" and "Nguyễn" clear it. |
| 19 | Date fills its column | **Fixed.** "September 30, 2026" has room to its right. |
| 20 | Rosette's dark hub | **Fixed.** The centre is open and the second ink runs over white. |
| 21 | Voucher value too small | **Fixed.** `figure-line` makes $150 the headline. |

## The seal and the optical sizes

**Seal, 400 ppi.** Six blue threads and two orange run evenly through the loop. At 1200 ppi each lower thread stops on the outline of the upper cord, on both sides. The loop is a little pointed toward the corner, which reads as a cord being pulled through itself and suits the idea. The ring stands clear of both sides of the border.

**Seal, 1-bit at 600 dpi.** The weave holds as separate threads and the crossing still reads. The orange threads break into dots, since a 1-bit raster must dither a colour. `graphite` is offered for a black printer, and the shape does not depend on that thread. The QR code decodes from this raster.

**The cuts**, crossbar of H measured in the font files:

| Cut | Used from | Hairline at its smallest use | At its usual size |
| --- | --- | --- | --- |
| 144 pt | 40 pt | 0.26 pt | 0.39 pt at 60 |
| 72 pt | 20 pt | 0.40 pt | 0.42 at 21, 0.50 at 25, 0.60 at 30 |
| 9 pt | below 20 | 0.33 pt at 10 | 0.37 at 11.5 |

At 1-bit the crossbars of A, e and Z and all serifs are continuous at every size I looked at: 11.5, 21, 25, 30, about 33 and 60 pt. The speckle inside thick strokes comes from the rasteriser dithering a near-black ink and is not a loss of shape. The steps between cuts cannot be seen on the page: title, course and name look like one face. These rasters stand in for a laser printer; no page has been printed.

## Can the kit be frozen?

**Yes, once 1 and 2 are done.** Decide on 3 at the same time, because it redraws finished pages. After 1, regenerate the certificate's references. They will differ in the text only, so compare the pages by eye once. No third review is needed for this; an extraction check that the address comes out as typed settles it.

For the siblings, I built both README examples exactly as printed there. Both pass `check --strict`. The voucher's codes decode, and the case-sensitive code `gv-Oo0-a` keeps its case and shows its zero slashed. The medallion award looks like a relative of the certificate and not its copy, which answers round 1's worry. In the centred award a two-line name stands close under the title; its owner should open that space.

## Also checked

- `npm run check -- certificate` passes with the notes the brief lists. The kit copy equals the kit. References say `same`.
- QR codes, by ZXing: every code in the example, maximal (both papers), long address, hostile, names, signed, wordmark, Word and voucher files decodes at 150 and 300 ppi with the exact address.
- Escaping of `A/B 12 #4?&é` is still right. A row without its number falls back to the rosette and warns.
- Word, through LibreOffice: three pages, the same layout. Word itself was not tried.
- The form: recipients as a table, then course to paper, then Issued by, then Wording. It reads well.
- Provenance covers the new 72 pt cut. I did not compare the font files with their upstream.

## Renders looked at

All in `/home/user/scratch/certificate/critic/r2/`.

- Example pages 1 and 2 at 110 ppi. Page 1 crops: the seal and the upper left corner at 400 ppi, the crossing at 1200 ppi, and seal, head, name and course in 1-bit at 600 dpi.
- As contact sheets: the blank and every page of `minimal`, `maximal`, `maximal-a4`, `a4`, `signed`, `stack`, `wordmark` and `h-longurl`. The A4 seal at 400 ppi, the blank's seal and the long address at 300, and the maximal name in 1-bit.
- My documents: `h-hostile` (4 pages) and the new `h-names` (8 pages), with page 3 in 1-bit and page 4 at 400 ppi. `h-scripts`, `h-greek`, `h-dup` and `h-nocourse` were rendered and their warnings read, but their pages were not looked at again.
- The Word file through LibreOffice, 3 pages. The editor form.
- The README's voucher sheet, its card seal at 500 ppi, and its award, 2 pages.
