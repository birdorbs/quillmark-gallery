# letter, round 1

## Verdict

The page is handsome and the example is close to shippable: a real letterhead, a disciplined narrow column, good Newsreader text, a signing space that holds, and an address that measures where the brief says it does. The fixtures all look right and `npm run check -- letter` passes. The trouble is under the example. The logic that keeps the sign-off with the last paragraph strands a heading at the foot of page 1, empties two thirds of a page, and, given composed text of the kind the README tells siblings to pass, moves the whole letter to page 2. A logo with ordinary contact details pushes the city and ZIP code out of the window with no warning. `letterhead` fails when used the way the README tells `memo` and `press_release` to use it. **The kit is not ready to freeze.** The list at the end is what must change first; none of it touches the look.

Counts: **Must fix 6, Should fix 11, Polish 9** (quill and kit together; K marks a kit finding).

## Envelope geometry, checked independently

Measured from the PDFs: text boxes with `pdftotext -bbox`, baselines with `intake.mjs`, ink bounds from a 300 dpi raster.

### US Letter, No. 10 window

Envelope 4.125 x 9.5 in; window 1.125 x 4.5 in, 0.875 in from the left, 0.5 in from the bottom. Panel 11/3 = 3.667 in tall.

- Vertical play: 4.125 - 3.667 = 0.458 in. Sideways play: 9.5 - 8.5 = 1.0 in.
- Sheet resting on its fold: the window shows y = 3.667 - 0.5 - 1.125 = **2.042** to 3.667 - 0.5 = **3.167 in**. Sheet at the top of the envelope: 2.500 to 3.625 in.
- Always visible sideways: x = 0.875 to 5.375 - 1.0 = 4.375 in.
- Printed ink of the five-line address in the example: y = **2.240 to 3.060 in**, x = 1.000 to 2.977 in; the block may reach x = 4.25 in.
- Settled: 0.20 in clear above, 0.107 in below the comma's tail in the last line (0.126 in below its baseline), and at least 0.125 in at each side. **It shows.**
- Notation (maximal): ink from 2.103 in, 0.061 in clear of the window's top. It shows, just.
- Sheet ridden fully up: y < 2.500 is hidden, so the name and title go and three lines remain, including city and ZIP. The first line starts to clip once the sheet rises about 0.2 in. The brief says 0.21 and is honest about it.

The brief's arithmetic is right, and five lines is the correct limit. The sheet must be folded with the address panel facing out; nothing says so.

### A4, DIN 5008 form B, DIN 680 window

Window 45 x 90 mm, 20 mm from the left, 15 mm from the bottom. Panel 105 mm.

- DL is 110 mm tall: play 5 mm. Settled the window shows y = 105 - 15 - 45 = **45** to 105 - 15 = **90 mm**; ridden up, 50 to 95 mm.
- C6/5 is 114 mm tall: play 9 mm, so 45 to 90 mm, ridden up 54 to 99 mm.
- Printed ink: return line 45.0 to 48.9 mm (its rule at about 50), notation 59.0 to 60.6, six address lines **62.5 to 88.0 mm**. The address shows in every position in both envelopes. The return line shows only in the settled position, which is form B's own behaviour.
- Sideways, DL: play 10 mm, always visible x = 20 to 100 mm; the block is 25 to 100. It fits exactly.
- Sideways, C6/5: play 19 mm, always visible x = 20 to **91 mm**. An address line longer than 66 mm can lose its end. The fixture's longest ends at 65.3 mm. Say this in the brief, or let lines wrap a little earlier.

**Both sizes pass at rest for the fixtures.** They fail when the letterhead is tall: see M1.

### Sources

- **DIN 680 is not supported by its source.** `provenance.yaml` names "the DIN 680 envelope window" and links only `typst-letter-pro`. I read its `src/lib.typ` and README: neither mentions a window, an envelope or DIN 680. The size and position of the A4 window, on which the claim that the address shows depends, therefore has no cited source.
- **The edition is not supported.** `version: "DIN 5008:2020-03"` appears nowhere in that package, which says only "DIN-5008-B".
- **"The figures are those every published implementation of it agrees on"** (brief) rests on one implementation. Say "one".
- **The linked package does support** the 105 and 210 mm folds, the 148.5 mm punch mark, the 45 mm head, the 85 x 45 mm field, the 5 / 12.7 / 27.3 mm zones, the 5 mm inset and the 25 mm margin. The 75 mm text width is the gallery's inference.
- **The No. 10 window** is admitted in the brief to come from general knowledge, but provenance calls it "the trade's standard size" without that caveat. The figures agree with what I know; I found no source either.
- **`origin: built-from-standard`** for a standard nobody read overstates it. `source.name` packs three things into one field.
- "How mail travels" (standing, settled on its fold) is an assumption the US position depends on. Label it as one.

## Must fix

**M1 (K). A tall letterhead moves the address out of the window, silently.** `lib.typ:354-361` shifts the address by `over`, but the warning at line 304 looks only at the address's own height. Reproduction, every value inside its `max`: logo, tagline "Architecture, Preservation and Conservation", a four-line `from.address`, phone, email, website, and the example's five-line recipient. The last address line moves from 2.94-3.06 in to about 3.15-3.27 in; the window ends at 3.167, so **the city and ZIP are hidden**. On A4 the last line's text box starts at 93 mm and the window ends at 90. No warning on either paper (`critic/h/clip.md`, `clipa4.md`). A one-line-shorter tagline already shifts it 4 pt. Fix: never move the address silently. Pass the shift into the check and `qm.warn` when the shifted block leaves the window, naming a sender field; and win room first, for example by dropping the reserved notation band when there is no notation, or setting address and contact details side by side.

**M2 (K). A heading before the last paragraph is stranded at the foot of the page.** Text of five or six paragraphs, then `# What we ask`, then one paragraph: page 1 ends with the bare heading and page 2 opens with its paragraph and "Sincerely," (`h/hd5.md`, `hd6.md`, `hdshort.md`; all three fail). The heading's `sticky` attaches to the zero-height marker block (`lib.typ`, `body`), not to the paragraph. Fix: carry any heading directly before the last paragraph into the kept block.

**M3 (K). The keep-together moves a paragraph of any length whole.** A short paragraph then one long closing paragraph (18 lines) leaves page 1 two thirds empty (`h/longlast.md`). A closing list or table goes whole too, leaving "We need three things from you:" alone on page 1 above a large gap (`h/lenlist.md`, `table.md`). Fix: carry only what convention asks, the last two or three lines. Let a paragraph longer than about four lines split, keeping its tail with the sign-off. For a list, carry the last item, or the lead-in with the list when it is short.

**M4 (K). Composed text can move the whole letter to page 2.** `_last-paragraph` looks for a `parbreak` only among the top-level children. When a plate builds its paragraphs in code and drops them into markup, as in `kit.body([#(p, p, p, p, last).join(parbreak())], ..)`, the breaks are nested, the entire text counts as "the last paragraph", and it becomes one unbreakable block. Page 1 then prints an empty letter and page 2 all five paragraphs (`critic/sx`). This is the natural way to write `offer_letter` and `resignation_letter`, and the README promises it works. Fix: flatten nested sequences before cutting, or accept an array of paragraphs (`body(paragraphs: (..))`), which is the better API for these siblings. Document it with an example.

**M5 (K). `letterhead` does not work without `opening`.** The README tells `memo` and `press_release` to take `sheet` and `letterhead` and leave `opening` out. The page's text area is 333 pt wide and the letterhead's first column is 333 pt, so the details column has no width: the address prints one word to a line (`critic/memo.png`). In the same plate `kit.label[Subject]` followed by `kit.subject(..)` overprints the subject. Fix: have `letterhead` set its own full width, give those quills a documented way to use the full page width, and put real memo code in the README.

**M6 (K). Blank safety is claimed and not kept.**
- An enclosure row left blank (`enclosures: [""]`, one press of "+ Add") prints "ENCLOSURE" over nothing, and with real rows it inflates "Enclosures (n)". `note` tests only an empty array, and `plate.typ:71` counts raw rows.
- `sign-off(closing: none)` and `salutation(none)` crash: `expected string, found none`, at `words.at(..)`. The README says "a value that is `none`, `""` or empty prints nothing".
- The README's "complete plate", copied verbatim, prints "Sincerely," on the blank form. The letter's own plate needs an `if message != ""` guard the README never mentions. A sibling copying the README breaks the document-blank rule on day one.

Fix: filter blank items in `note` and count what remains, accept `none` ids, and have `body` leave out the endings when the text is blank.

## Should fix

**S1 (K). A US business letter takes a colon after the salutation.** "Dear Ms. Marchetti:" is the American business form; the comma is social or British. The paper already decides the date's form, so let it decide the default `mark`. "To whom it may concern" is likewise usually "To Whom It May Concern:" in US use.

**S2. The page holds too little for a letter.** At 333 pt the body starts at 3.75 in and leaves about 29 lines. A 234-word letter with a subject runs to a second page (`h/len6.md`), as did my short throwaway offer letter once it had two signature blocks; an ordinary one-page letter is 250 to 350 words. The right 37% of every page below the references is empty, and on continuation pages the full-width header sits over a column that never holds anything. Try a measure near 360 pt with a narrower gutter, or a smaller bottom margin when there is no footer. Decide before freezing, since `measure` is documented.

**S3 (K). Copying the email address yields a broken one.** The `@/` rule in `letterhead` inserts U+200B after "@", and it survives in the PDF text: `studio@<U+200B>calderwynn.example` in the example itself. Someone who copies it gets a bounced mail. Break the line without adding a character, or insert it only when the address is too wide.

**S4. Short notes cannot stay on the page they fit.** In maximal, page 3 is a third empty yet Enclosures, Copies and P.S. all go to page 4, because `notes` is sticky to the postscript. Let notes stay with the signature where they fit.

**S5 (K). No acceptance or countersignature block.** An offer letter needs "Accepted" with a name, signature and date. A second `sign-off(closing: "")` works, but its caption reads "Accepted" under the name, it has no rule or date line, and it stands no further off than a paragraph. Add a component, or state that `offer_letter` makes its own.

**S6. The A4 return line wraps in the gallery's own fixture**: "... RI 02903 · United / States". Two lines in a 5 mm zone look like a mistake. Shrink to fit one line, as `reference` does, or shorten the sender's address. In my hostile document it reached three lines and grew into the notation zone.

**S7. The reference column almost lines up with the address and does not.** Baselines: address 168.7, 181.2, 193.7, 206.2, 218.7; aside 168.7, 195.5, 222.3. A 1.8 pt and a 3.6 pt miss read as error. Date, label, value, label, value is exactly five lines: set the aside on the same 12.5 pt grid.

**S8 (K). README gaps I hit building siblings from it.** No example of composed paragraphs with a condition; no word on currency or number formatting ("$84500" came out unformatted, and the billing kit is not mentioned); `size.label` is given but not that `label` is inline; nothing says how a kit member guards its blank form. The cover-letter route (`resume.header` inside `opening`, with `text-font`) worked first time and looks good.

**S9. Two descriptions leave out what matters.** `from.address` and `from.logo` never say the letterhead has limited room before it displaces the address. `fold_marks` should say to fold with the address facing out.

**S10. Provenance**: correct the source claims listed above.

**S11. Word.** Seen through LibreOffice, maximal's Enclosures row touches the signer's title with no gap, and table amounts break as "$186,40 / 0". Neither is in the brief's list of what Word cannot hold. Example.docx is good.

## Polish

- **P1 (K).** Table headers look like any other row; set them semibold. The maximal fixture's amounts are left-aligned: use `---:`.
- **P2 (K).** Space above a block quote is larger than below (maximal page 3).
- **P3.** The signature scan reads "J m C" over "Thea Calder".
- **P4.** A Rhode Island practice writes "licence", "fortnight", "in the post" and "colour" (logo and maximal fixtures). Use American spelling in US Letter fixtures.
- **P5.** With no greeting, the text starts a little lower than a greeting would. An empty `qm.region` still takes a paragraph.
- **P6.** The minimal fixture prints "Dear Ms. Ines Marchetti,". The behaviour is documented; the fixture should show `greeted_as`.
- **P7.** The registration line breaks inside "Suite / 2" (maximal page 1).
- **P8 (K).** `lib.typ:286` has one overlong doc line; `letterhead` reads `papers.us_letter` for both papers, true only because the numbers happen to match.
- **P9.** `To` sits collapsed below eleven other fields in the form. The engine draws ungrouped fields first, so this is not the quill's fault, but the letter's first question comes twelfth. Worth raising as feedback.

## The kit

- **Small and obvious:** mostly yes. The names are the right ones, and `opening` / `letterhead` / `address` / `aside` / `sign-off` / `note` read well. `mark: (..size) => ..` is odd but explained.
- **Blank-safe:** no (M6).
- **Correctly factored:** nearly. `body` does too much with too little information (M2 to M4); `letterhead` depends on its caller's width (M5); `opening` displaces what `address` guards (M1).
- **Sufficient:** for `cover_letter`, yes. For `offer_letter` and `resignation_letter`, not until M4 and S5. For `memo` and `press_release`, not until M5.
- **Fonts:** all eight files are byte-identical to the upstream files their provenance names, with licence text alongside.
- **Throwaway offer letter:** built from the README, and it crashed at first on `closing: none`. After that the typed salary, dates and conditional paragraphs composed correctly; the acceptance block is makeshift.

## Is the kit ready to freeze?

**No.** Before anyone builds on it, change:

1. `body`: keep a heading with its paragraph, stop moving long paragraphs, lists and tables whole, and handle nested or array paragraphs (M2, M3, M4).
2. `opening` / `address`: warn when the letterhead displaces the address, and make more room before it does (M1).
3. `letterhead`: work outside `opening`, with a documented page for memos (M5).
4. Blank safety: blank list rows, `none` ids, and an ending that prints nothing without text; correct the README plate (M6).
5. Decide the API-visible choices now: the text measure (S2), the salutation mark by paper (S1), and whether an acceptance block belongs to the kit (S5).

The palette, faces, type scale, window constants, `sheet`, `aside`, `reference`, `salutation` ids and `closings` ids can be treated as settled.

## Renders looked at

Example at 110 and 200 ppi; blank; minimal; a4; logo; unnamed; maximal pages 1 to 4; example.docx and maximal.docx through LibreOffice; the full form screenshot. My own, under `/home/user/scratch/letter/critic/`: hostile on US Letter and A4; letters of five, six and seven paragraphs; closing list; closing table; heading before the last paragraph (four lengths); one long last paragraph; very wide and very tall logos; hard breaks with a postscript; no names at all; throwaway offer letter (example and blank), memo and cover letter. Checked by measured text positions only, not by eye: `logobig`, `logobig2`, `clip`, `clipa4`, the README plate, and the composed-text case `sx`.
