# mutual_nda, round 1

## Verdict

The quill is close to excellent. The wording is Common Paper's, character for character, the version pairing is right, the attribution is on the page, nothing implies endorsement, and the cover page is one a lawyer would accept. Two things on the quill's own pages need work before release: an email address of ordinary length copies out of the PDF with invisible characters in it, which breaks a contract's notice address, and a declined option leaves an open blank on a page that gets signed. The kit is not ready. Run on the real text of its first sibling, `standard-terms` prints raw `<span class="keyterms_link">` tags in the liability cap; run on Apache's ICLA, it moves the grant paragraph and the definitions to the end, in 8 pt grey type. Both failures are silent.

Counts, quill: 1 must fix, 4 should fix, 5 polish. Counts, kit: 3 must fix, 5 should fix, 3 polish.

## Wording and version, checked independently

I fetched the files myself, extracted the PDFs with `pdftotext -raw`, removed only whitespace, and compared by character with quotation marks **not** normalised (`verify.mjs` ignores their style; I did not).

- **Checksums and URLs**: both recorded sha256 values match what the two recorded URLs serve. `assets/standard-terms.md` is byte for byte the source.
- **Standard terms**: 5,897 characters with 0 changed, missing or moved, in the example, blank, `a4`, `maximal` and my hostile document. The only additions are the running header and "Page n of m".
- **Cover page**: on the blank, the only text missing is Markdown table and checkbox marks and the "1" and its brackets in "[1 year(s)]", which became the rule. Nothing is added except the page number.
- **The 1.1 claim is true.** `git show f480fb9` ("Bumped to v1.1") changes one line of `Mutual-NDA.md`: the licence line's version and link. The next commit, tagged `1.1`, changes only blank lines and table syntax in the cover page, which still incorporates "Standard Terms Version 1.0".
- **The pairing is right.** Printing terms labelled 1.1 behind a cover page that incorporates 1.0 would contradict itself, and changing the number would alter the wording. I could not check commonpaper.com either.
- **Attribution**: the source's licence line prints where the source has it, on the cover page and after the terms, naming Common Paper, the version and the licence, with the licence linked. No logo, no "official", and an explicit disclaimer in the quill's description. The name appears only inside Common Paper's own sentences.

## The quill

### Must fix

1. **A notice address copies out of the PDF broken.** `kits/agreements/package/lib.typ`, `_breakable` and the `show regex("\S{25,}")` in `signatures`. Any unbroken run of 25 characters gets zero-width spaces inserted into its text. `maximal`'s `legal-notices@haldenbuoy.example`, 32 characters, extracts as `legal-notices@<U+200B>haldenbuoy.<U+200B>example`. Section 11 makes that address the place where legal notice is given. Pasted into a mail client it is a different, invalid address, and nobody can see why. A run over 36 characters gets one after every letter. Breaks also fall badly: `mailbox.name / .for.legal`, `examp / le`. Suggest measuring first and leaving text that fits alone, then stepping down the size, and only then breaking; if a break is needed, use one that leaves no character in the extracted text. Add an extraction check of the notice address to `verify.mjs`.

### Should fix

1. **A declined option leaves an open blank on a signed page.** `perpetual` and `a4`, MNDA Term and Term of Confidentiality: with "Continues until terminated" ticked, the other line still prints "☐ Expires ________ year(s)" with a rule to write on. The brief wants "nothing left open above the signatures", and the modifications field asks for "None" for that reason. Once a choice is made, a declined option should not print a rule. The published "[1 year(s)]", muted, would be both closed and faithful.
2. **In black and white the parties' words are weaker than the printed ones.** Greyscale, page 1: the pen blue prints as a mid grey (luma 61) beside near-black wording (luma 32), so what was agreed recedes. The typeface alone carries the difference, and the same sans also sets the printed notes and hints. It is legible, but not clear at a glance. Darken `pen` toward `#14296b`, or set values a step heavier. This is a kit constant, so settle it before the freeze.
3. **Continued modifications have no name.** `maximal` page 2 and its A4 twin: the page opens with an empty left column and blue text starting mid-sentence, directly above the signatures. Repeat the term's name in the left column on a continuation.
4. **The PDF has no author.** `plate.typ` sets only a title, and AUTHORING, Plate rule 4, asks for `document(title:, author:)`. `kit.sheet` has no `author` parameter, although the billing, letter and recognition kits do. Add it, and pass the companies.

### Polish

1. `provenance.yaml`, `changes`: say that a filled "[1 year(s)]" prints as "1 year" or "2 years". The brief says so; the shipped file says only that the fixed text is unchanged.
2. Help text for `mnda_term` and `term_of_confidentiality` uses raw ids (`fixed_term ends it…`) while the form shows "Fixed term". Word it so that both a person and a model can follow it.
3. Greek and Cyrillic values fall back to Literata with no warning, so the parties' voice turns into the agreement's serif. The brief's Scripts section mentions only Chinese, Japanese and Korean.
4. A document whose signature block does not fit leaves the lower third of page 1 empty (my hostile document). Keeping the block whole is right; a line pointing to the next page is not worth adding wording for. Record it in the brief.
5. The Word blank: the rule under Governing Law overruns the margin and the first Modifications rule sits on the hairline. The brief records it. The signature rules also join across both parties, so two signers share one line; an empty gutter column would be worth reconsidering for a page people sign.

### What holds up

- **Blank**: one page plus terms, room to write on every line, unticked boxes, and suggestions as hints rather than defaults. It can be signed by hand as it stands.
- **Long input**: long names, an 80-letter company name, six-line addresses, tables, lists, strikethrough and quotes in modifications all stay in their columns on both papers. A zero year count is refused with a clear message.
- **Would a lawyer accept it?** Yes, once the notice address and the declined blank are fixed.
- **Schema**: a stranger or a model would fill it correctly first time. Order, names and descriptions are right, and refusing silent defaults is the right call.
- **Gate**: `npm run check` passes.

## The agreements kit

Tested with two throwaway quills in `/home/user/scratch/mutual_nda/critic/`: `psaq`, over Common Paper's real `psa.md`, and `iclaq`, over the ICLA's real terms.

### Must fix

1. **Raw HTML prints in the contract.** `_tokens` and `_inline`: a `**…**` run is passed to `strong` unparsed. In the PSA, 8.1 Liability Caps wraps four `<span class="keyterms_link">` terms in bold, so the page reads "If there are <span class="keyterms_link">Increased Claims</span>, each party's…". Every other word of the PSA's 13 sections prints. Parse the inside of a bold run recursively, and stop with an error if any `<` tag is left over.
2. **Unnumbered paragraphs are moved and demoted.** `_read` pushes every line that is not a heading or an item into `closing`. In the ICLA the granting paragraph ("You accept and agree…") and both definitions under clause 1 land after clause 8, as 8 pt muted licence lines, and clause 1 is left empty. That changes a legal text's structure without a warning. Support a paragraph before the first clause and an indented paragraph inside one, each in its place; only paragraphs after the last clause may be an attribution.
3. **`_breakable` corrupts copied text.** This is the quill's must-fix 1, and it lives here, so both siblings inherit it.

### Should fix

1. **Numbers from 10.10 up touch their text.** The hang is a fixed 24 pt; the PSA runs to 13.21, and "13.10" sits about 2 pt from "“Feedback”". Size the hang to the widest number in the group.
2. **A subclause heading is stranded.** PSA page 2 ends with "2.4 Third-Party Materials." alone, its a., b., c. on page 3. A named subclause with no text of its own must stick to its first child.
3. **`standard-terms` collides with a table above it.** Its title has no space above, so in the ICLA, which has no page break there, it touches the last hairline. Give it space that collapses at a page top.
4. **`sheet` has no `author`**, and **a declined `option` keeps its `value` rule open** ("☐ Fixed at ______" beside a ticked "Hourly"). Both belong in the kit.
5. **An `anchors` key that matches nothing, or a linked term with no anchor, is silent.** The PSA has 18 possessives ("Customer's", "Provider's") that turn blue but do not link unless each is listed. Match on the term without its possessive, or document it.

### Polish

1. Clauses with no name, ICLA 4 to 8, leave a bare "4." in the left column and a heading that is only a number in the PDF's outline. Set the number as text there.
2. Keep "Section 2" together; the PSA breaks it as "Section / 2."
3. README: state the limits of `standard-terms` (bold holding a link, unnumbered paragraphs, a clause named by plain words) and how to attribute a source with no licence line in the file. `psa.md` has none, so the plate must supply it.

### Does the API serve both siblings?

The cover-page half does. `key-terms`, `term`, `value`, `entries`, `options`, `signature-row` and one-party `signatures` all worked first time from the README alone; options with several ticks and an inline value read well, and options nest inside entries. The standard-terms half serves neither sibling's real text yet. For the `services_agreement` owner: the Common Paper `PSA` repository holds only the standard terms, so there is no published cover page there to port word for word. Its brief must say where that wording comes from.

## Is the kit ready to freeze?

**No.** Change these first, then freeze:

1. `_inline` parses markup inside bold, and an unparsed tag is an error.
2. `standard-terms` keeps unnumbered paragraphs where the source has them.
3. No zero-width characters in values' text.
4. A declined option prints no open rule.
5. `sheet` takes `author`, and a continued term repeats its name.
6. The number hang fits 13.21, a subclause heading stays with its first child, and the title has space above it.
7. `pen` is settled for black and white.

Then add the PSA and an ICLA-shaped text to the kit's own tests, compared word for word, before a sibling starts. Everything else can follow.

## Renders looked at

At 110 ppi, all pages: example, blank, `minimal`, `maximal`, `perpetual`, `a4`; hostile `h1` (Greek, Cyrillic, Chinese, 80-letter company, 99-character email, table, lists, quote, missing years), `h2` (`maximal` on A4), `h3_2` and `h3_3` (modifications of growing length). For the terms pages other than the example's I looked at reduced contact sheets and relied on the text comparison for content. Example page 1 at 200 ppi in colour (cropped) and in greyscale (whole). Word files of the example and the blank through LibreOffice. The full form screenshot. Throwaway PSA and ICLA renders, filled and blank, all pages, with PSA pages 1, 2, 5 and 9 enlarged.
