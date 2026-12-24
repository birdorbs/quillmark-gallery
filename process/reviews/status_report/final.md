# status_report: final review

The page does its job in one look. Must fix 0, Should fix 3, Polish 5. Own documents: `/home/user/scratch/final/status_report/ord.md` (a library refurbishment) and `awk.md` (18 workstreams, German and Russian title, eight odd measures, no summary).

## Must fix

None of its own. The kit's heading fault (`report/final.md`, Must fix 1) also sets this quill's body headings at 13.2 pt.

## Should fix

1. **The state shapes are empty boxes in the Word file as LibreOffice opens it.** Every ■ ▲ ● ✓ of the example, in the band, the count and the pills. `design/status_report/brief.md` line 39 says "they survive Word", which is not so here. The embedded JetBrains Mono does hold the four glyphs; the runs name the font for `ascii`, `hAnsi` and `cs` but not `eastAsia`. Adding `w:eastAsia` to those runs by hand fixed all of them. The cause is the engine's export (feedback filed). I could not open the file in Word itself, which may choose the font differently. Until then, correct the brief.
2. **The running header stands 4.2 mm from the paper's edge** (12 pt, on `awk.md` and `maximal` from page 2). Many office printers cannot print that close. The top margin is 0.7 in and the kit's header sits high in it.
3. **The workstreams table squeezes the one long column.** In `awk.md` and `maximal`, "Where it stands" wraps to 6 and 10 lines while the short columns keep room to spare, although it is declared `3.3fr` against `1fr`. The kit's `shares` first grants every `fr` column up to an even share, so the weights hardly count.

## Polish

1. A decision whose date is before the issue date prints as "2 decisions needed, the first by February 20" on a report of March 1, with no warning. A `qm.warn` at `due` would catch a mistyped year.
2. The catalogue says "A one-page status report"; `awk.md` ran to three pages and `maximal` to six. "Short" would be true.
3. The form has Measures after Risks; the page prints them before Highlights.
4. "What is next" in the form is "Next" on the page.
5. A verdict sometimes ends its line with a comma and nothing after it ("worse," over "−$7.5M from −$5.0M").

## Checked and right

- Facts: 42 × $640 = $26,880; the extension is $115,880; eight weeks from December 18 is February 12 and four more March 12. Every change, verdict and count in the example and in my two documents is right, a negative balance, a zero and a missing value among them.
- `$M`, `£k`, `€`, `%` and a plain unit all printed as the help says.
- Schema: filled from the schema alone. `health` is asked for with a clear line between at risk and off track.
- Papers: provenance and packages agree; no unused font.
- Gate: `check` passes with the `paper` note only; `references` says `same`.

## Looked at

My two documents, the example, blank and all five fixtures, the Word file through LibreOffice, the whole form.

## For the page-design review

- With no summary the band is mostly empty beside the count of workstreams (`awk.md` page 1).

## Against round 1 (read after the findings above)

Finding 16, the narrow "Where it stands" column, was listed as Polish and is still there; it is Should fix 3 above. Round 1 passed the Word file; the empty boxes are new to this review. Nothing else it lists has come back in what I rendered.
