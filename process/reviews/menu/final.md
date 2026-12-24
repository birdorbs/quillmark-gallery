# menu: final review

Counts: Must fix 0, Should fix 2, Polish 4. No earlier review of this quill exists under `/home/user/reviews/` or `process/reviews/`, so nothing could be checked for coming back.

The quill is sound. A cafe menu, a rehearsal-dinner card and a 47-dish A4 menu in four scripts, all written from the schema alone, came out right the first time. My documents are in `/home/user/scratch/final/menu/`.

## Must fix

None.

## Should fix

1. **An "or" can open a new side.** `one_column.md` (mine; "From the kitchen", `choose_one`): side 1 ends on "Mushroom ragu" and side 2 begins with a lone "or" above "Seafood stew". `or-line` is an ordinary block, so nothing holds it to the dish before or after it. The guest sees the choice cut in two and a page that starts mid-sentence. Hold the "or" to the dish before it, or better, keep a short `choose_one` section whole.
2. **`provenance.yaml` says the FDA text was not read. It now has been, and it matches.** I downloaded https://www.fda.gov/media/164194/download whole (4,990,051 bytes) and read §3-603.11 on printed page "Chapter 3 - 38", PDF page 103.
   - (B)(2): "the items are served raw or undercooked, or contain (or may contain) raw or undercooked ingredients".
   - (C)(2): "Consuming raw or undercooked MEATS, POULTRY, seafood, shellfish, or EGGS may increase your RISK of foodborne illness".
   - The printed advisory is word for word both. `wording_check` and its `open` item, and the brief's "what could not be read", are out of date.
   - `changes` quotes "SEAFOOD, SHELLFISH" in capitals; the Code prints those two in lower case.

## Polish

1. With a title and a date but no subtitle (`two_columns.md`, `mine2.md`), the date sits 8 pt under the 32 pt title, closer than a subtitle would (12 pt), and looks jammed against it. Use the subtitle's gap when there is no subtitle.
2. `plate.typ` line 295 uses a bare `sym.wj`, twice, before each price. It does not reach the PDF or the Word file (checked below), but AUTHORING's Plate rule 7 names `hide(sym.wj)` as the way to write it.
3. The `maximal` fixture marks a rib of beef and a feta dish vegan. It is a stress test, but it sits in the public repository; plausible marks would cost nothing.
4. The A4 fixture's "Tarte aux pralines" is served "with raw cream" and carries no asterisk, on the one fixture that shows the `none` wording.

## The open point: side 1 ends about 190 pt short

Seen in `maximal`. It is a consequence of never splitting a course between sides, and the brief gives the reason. I would leave it: whole courses matter more to a guest than a level foot. The opposite case is more visible, and is in the last section.

## What I checked

- **Looked at**: the example, `minimal`, `maximal`, `card`, `a4`, `one_column`, the form, the Word file through LibreOffice, and six documents of mine: `mine1`, `mine2`, `mine3`, `two_columns`, `one_column`, `cardover`. The blank's reference PDF holds no text.
- **Dates**: June 12, 2027 Saturday; Sep 25, 2027 Saturday; Sep 3, 2027 Friday; Feb 29, 2028 Tuesday. All as printed.
- **Prices**: whole, two-place, euro with comma, grouped thousands, zero, blank and yen print as the help says.
- **Marks**: VG replaces V; a mark set to `false` prints nothing; the key on each side lists only what that side uses.
- **Hidden characters**: `pdftotext`, `pypdf` and the PDF's character maps show no U+2060, U+200B, U+00AD or U+2011 in the example or `a4`; `pdftotext` shows none in the other references. The example's `.docx` has none either. The only U+00A0 is the money kit's, before a trailing currency sign.
- **Word**: the chilli drifts off its marks and the note rises to the last dish, as the brief says.
- **Gate**: `npm run check -- menu` passes; references `same`.
- **Unchecked**: that "most" or "nearly every" US state requires the advisory; the UK and EU statements in the brief; the FDA's 2026 edition.

## For the page-design review

- A two-column menu a little too long for one side fills side 1 and leaves the rest at the head of an almost empty side 2 (`two_columns.md`: two short sections over about 700 pt of white). Sharing the sections between the sides would look deliberate.
