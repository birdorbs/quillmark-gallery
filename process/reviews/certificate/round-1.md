# certificate, round 1 (with the recognition kit)

K marks a kit finding. Kit lines are in `kits/recognition/package/lib.typ` unless named.

## Verdict

This is a distinctive and well-composed page: one hanging line, a restrained pair of inks, and a border that becomes the seal which holds the check. The mechanics are strong. There is one page per recipient, every date and address I checked is right, every QR code decodes at print resolution, A4 is as good as US Letter, and Word is close to the PDF. It is not ready yet. The seal, the one idea of the design, is visibly broken where the line goes under itself. The display face is an optical cut made for 144 pt, used at 14 to 30 pt, where its hairlines are finer than one dot of a 600 dpi printer. A name in a script the fonts lack prints as boxes, or in a stray maths font with no warning at all. A long name, the thing the page exists for, becomes smaller than the title. **Do not freeze the kit yet.** K1, K2, K3 and K4 change what existing calls draw, so they must land first. The additions the siblings need are additive and can follow, but centring is best settled now.

Counts: **Must fix 4, Should fix 9, Polish 8**.

## Must fix

**1 (K1). The seal's two crossings are ragged.** Example page 1, 400 ppi crop of the lower right corner; `border`, lines 137 to 149.
- *Upper right:* the ring's end is sliced vertically by the clearing. Below the slice one thread hangs free as a small hook, in clear white, short of the border. The ring reads as cut off, not as passing under. This shows at 110 ppi and at arm's length.
- *Lower left:* where the bottom band goes under the ring, the cut leaves crumbs: three or four loose dashes, the orange thread ending in a barbed point, and a detached V at the outer edge.
- *Cause:* the lower pass stops at a fixed distance (`tuck = 0.38` of the radius), before all its threads are covered, so the thread ends are in the open.
- *Suggestion:* run the under pass on until its whole width is beneath the band above, and let the clearing and the upper pass hide the ends. If the two bands lie so nearly parallel that a clean tuck is impossible, clip the under pass to the outer edge of the clearing, so that every thread ends on one smooth curve with nothing beyond it. Check at 400 ppi on both papers and at the smaller sizes a card would use.

**2 (K2). The 144 pt optical cut is used far under its size.** `display`, used by `issuer` (21 pt), `title` (30), the course (25, down to 14) and shrunken names (down to 15).
- Measured in the font file, the crossbar of H is 13 units in 2000, or 0.0065 em: 0.39 pt at 60 pt, 0.20 at 30, 0.16 at 25, 0.14 at 21 and 0.10 at 16. A 600 dpi dot is 0.12 pt, and 0.25 pt is the usual floor for a printed hairline.
- In a 1-bit 600 dpi raster of the maximal page, the crossbar of A, the thin stroke of V and the serifs of the 16 pt name are single broken dots. The brief says the page has not been through a laser printer; this is what one would show.
- The face is right at 60 pt. *Suggestion:* let `fit` and `issuer` choose the cut from the final size: 144 pt from about 40 pt up, the family's 72 pt cut for 20 to 40 (check its hairline too), and the 9 pt cut below. Carry the 72 pt Light beside the others. Every page changes, so it must precede freezing.

**3 (K3). Names the fonts lack fail badly, and one case fails silently.** `h-scripts`, `h-greek`.
- Cyrillic, Japanese, Arabic and Hebrew names print as rows of heavy boxes at 60 pt. The engine warns once for the document, with a list of code points and no field, so in a class of sixty nobody is told whose certificate is ruined.
- A Greek name draws **no warning**. It prints in Noto Sans Math, an engine fallback face, bold-looking and quite unlike the page. `pdffonts` confirms the font. The README (line "a name in those scripts draws the engine's `typst::missing_glyph` warning") and the brief both say otherwise, and are wrong.
- The field description invites "their accents" and says nothing of scripts, so a model or a stranger cannot know.
- *Suggestion:* have the kit test display text against the coverage it documents, such as `\p{Latin}` with marks, digits and punctuation, and `qm.warn` the row's own `name` field: "This name has letters these fonts cannot print." Say "Latin letters only" in the field description. Set `fallback: false` so that Greek fails loudly too, or carry a companion face. Correct both documents.

**4 (K4). A long name stops being the largest thing on the page.** `fit`; `plate.typ` lines 57 to 61.
- "María del Carmen Fernández de la Fuente Ruiz", 44 characters and an ordinary full name, prints at about 29 pt, under the 30 pt title. The 77-character fixture name is about 16 pt, near half the title and hardly larger than its own course line, in a row 84 pt tall that is mostly empty. The brief's own rule is "the name is twice anything else".
- *Suggestion:* when one line would fall under about 34 pt, set the name on two balanced lines, which the 84 pt row nearly holds. In the kit, `fit(lines: 2, ..)`. The schema's "stays on one line" changes with it.

## Should fix

**5. A row with no name prints a finished certificate, and nothing warns.** `h-hostile-3`: `name: ""`, `number: "77"` gives a nameless page, dated, numbered, with a working QR code. An empty row pasted from a spreadsheet is a likely accident, and the result is a verifiable certificate anyone may complete. Warn on `recipients[i].name` when the list has rows and one has no name.

**6 (K). The label rewrites the certificate's number.** `plate.typ` line 33 passes the number through `kit.label`, which applies `upper`. `ab-7x` prints as "NO. AB-7X" above an address ending `ab-7x`; `é` becomes `É`. A number is an identifier and must print as typed. Set only "No." as a label and the number in `small`, which has the same face.

**7. The distinction is among the smallest type on the page.** `plate.typ` lines 43 and 68. "With distinction" is what sets that graduate apart, and it prints at 8 pt beside the hours. Give the result its own place, in the serif at 11.5 pt or more in the accent's ink, and leave the hours small.

**8. On the blank, "This certifies that" does not meet its rule.** `plate.typ` line 57, `drop: 19pt`. The phrase sits about 23 pt above the name's rule while "has completed" stands on its own. By hand, a name is written on the rule, so the phrase floats above it and the two rows disagree. Without a name, use the same drop as the course row.

**9. A long verification address moves the whole page down.** `plate.typ` lines 23 to 37. `h-longurl`: four lines of address push the title and everything under it 8 pt lower than on other certificates. Since the address holds each row's number, two people in one class can differ, against the brief's "all pages of a class register exactly". Give the head a fixed height and shorten or shrink the printed address inside it; the QR code carries the whole.

**10. The `wording` group comes before `from`.** `Quill.yaml` lines 147 to 173. Every certificate has an issuer and few change the wording. The form shows a collapsed "Wording" chip above "Issued by", at the very bottom. AUTHORING rule 2 puts what every document fills first. Swap them.

**11. The brief claims other languages, but the page is fixed in English.** The brief says `wording` lets "a certificate be set in another language". "No.", "Verify at", "Date", "Signature", "Issued by" and the month names stay English, and the PDF's language stays `en`. Withdraw the claim, or add a language choice that covers all of them.

**12 (K). Nothing in the kit can be centred.** `fit` always shifts its text left and fills the width, `write-on` is fixed to `bottom + left` (line 272), and `sign-row` is left-aligned. In my probe of an award under `set align(center)`, the issuer and title centred while the name and signatures stayed left (`a-1.png`). An award is the document most likely to be centred. Add `align: left` to `fit`, `title`, `write-on`, `sign-row` and `issuer`. It is additive, but cheapest while the kit is open.

**13 (K). A card cannot use the seal.** `border(seal: ..)` moves the radius it was given, and only `sheet` knows the result, through a private state, so `in-seal` works on a page alone. `gift_certificate` cannot centre its QR code in a ring on a card. Let `border` take `body: radius => ..` for the ring, and have `in-seal` use the same path.

## Polish

**14.** All PDF bookmarks read "Certificate of Completion" (three in the example, sixty in a class). Put the recipient in the bookmark, so an office can find one page.

**15.** Two rows with one number print two certificates with the same address, unremarked. Warn on the second.

**16.** The printed address breaks inside the number: "MCHS-2026-SPRING-" then "0000001&lang=en" (`fx-maximal-1`, top right). A reader cannot tell whether the hyphen belongs. Prefer breaks at `/`, `?`, `&` and `=`, and keep the number whole.

**17.** The third signatory's narrow columns break "Prof. Anneliese / Oberhuber-Castellanos, / PhD" over three lines (`fx-maximal-1`), against two for its neighbours, so the titles under the rules start at different heights. Balance the lines, or align the titles across the row.

**18.** A name's descender nearly touches the rule in "Achterberg" and "Nguyễn", while a small name floats well above it. Scale the drop a little with the size, or open the drop by 2 to 3 pt.

**19.** The date fills its column almost wholly ("September 30, 2026", `fx-maximal-1`), so the rule reads as an underline. A slightly wider margin column would help.

**20 (K).** `rosette` packs its threads into a dark ring at the hub, where the blue and the orange turn to mud in print (`c-rosette`). Open the centre or use fewer threads there.

**21 (K).** The README's voucher sets the value at 11.5 pt over a rule, as small as the code. A value is the headline of a gift certificate. Siblings copy this example, so it should show `fit` for the value.

## What was checked and holds

- **One page per recipient:** 3 rows give 3 pages, 60 give 60 in 5.6 s and 3.1 MB. A row's own date overrides the shared one.
- **Border at 400 ppi, away from the seal:** the three plain corners and the long sides are clean, evenly spaced and without a seam.
- **Printing margins:** measured ink starts 9.08 mm from all four edges of US Letter, outside the 4 to 6 mm an ordinary printer cannot reach. A4 uses the same inset.
- **QR codes:** decoded with ZXing from rasters of the example, maximal, long address and hostile documents, and the Word file. All read at 110, 150, 300 and 600 ppi, upright and clean, with the exact expected address; so do versions turned 4 degrees, blurred and with contrast reduced, from 150 ppi up. The example also reads at 72 ppi. Nothing was scanned from paper.
- **Addresses:** `A/B 12 #4?&é` is escaped correctly, and `{number}` twice is replaced twice. A missing number warns on the right row and falls back to the rosette.
- **A4:** the right date form, and composition as good as US Letter.
- **Word, through LibreOffice:** three landscape pages, live text, the same layout, with the border and codes as pictures. Word itself was not tried.
- **Gate:** `npm run check -- certificate` passes, with two Word notes and the note that no click reaches `accent` and `paper`, as the brief says.
- **Provenance:** complete; the fonts carry their licence texts and the sample content is fictional. I did not compare the font files with their upstream.

## The kit for the siblings

**`award_certificate`.** Usable as they are: `sheet`, `each-page`, `parts`, `cell`, `signature`, `verification`, `qr`, `inks`. Missing:
- Centring (12).
- A border that is not this one. `frame: "plain"` is the certificate without its ring, and side by side the two would look like one document with the title changed. Let `sheet(frame: ..)` also take a function that draws the frame, and expose the weave with thread count, band and wave, or a second route. A broad medallion at the top centre with the line running into it would be kin and still an occasion.
- A larger `rosette` with an open centre that takes a `body` (a year, a place, a monogram) and a choice of petals.
- Perhaps one more accent. None of the four is festive.

**`gift_certificate`.** The README's voucher compiles, passes `check --strict`, lies three to a Letter sheet with cut ticks, and all four of its codes decode. 150 cards take 5.7 s. `each-card`, `border` at a small band, `sign-row`, `verification` and `qr` carry it, and the expiry is a further `sign-row` entry with `date-pattern`. Missing:
- The ring on a card (13).
- A figure style for the value (21), with currency from `kits/money`; list both kits in `provenance.yaml`.
- The number fix (6), since a voucher code is case sensitive.

**Can it be frozen?** Not yet. Before: 1, 2, 3, 4 and 6, which change existing pages, and preferably 12 and 13. The rest can be added after freezing without redrawing a finished page. `kits/cards` gave no trouble and needs no change.

## Renders looked at

All in `/home/user/scratch/certificate/critic/`.

- Example at 110 ppi (pages 2 and 3; page 1 at 200 ppi and in the app screenshot) and page 1 crops at 400 ppi: the seal, both crossings, two corners.
- Blank at 110 ppi and its seal at 400 ppi.
- Every page of `minimal`, `a4`, `maximal`, `maximal-a4`, `signed`, `stack` and `wordmark` at 110 ppi, some as contact sheets.
- My own documents, in `in/`: `scripts` (6 pages), `hostile` (4), `nocourse`, `longurl`, `dup` (pages 2 and 3). `greek` was checked through its fonts and its page in `scripts`.
- The maximal name at 600 dpi, 1-bit.
- The Word file through LibreOffice, 3 pages at 80 ppi.
- The editor form, whole.
- Kit probes: the README's voucher sheet (page 1) and a centred award.
