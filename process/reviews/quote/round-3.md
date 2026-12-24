# quote 0.1.0: critic review, round 3

## Verdict

Ready to merge as it stands. The change this round was made for works: with a fifth item or a third extra, the example now carries its extras, their caption and the signature to page 2 together, and page 1 ends cleanly on the balance. In about 470 generated documents no render warned of a layout that did not converge, no table printed its headings twice, no page was blank or held a stranded heading, and no short table of extras parted from its signature, with the exceptions in Polish 2. Options alone read properly, the arithmetic is right, and the example and blank are clean. What remains is finish: one doubled gap, and three places where the brief says a little more than the page does.

Counts: 0 must fix, 0 should fix, 4 polish. Kit: nothing new.

## Must fix

None.

## Should fix

None.

## Polish

1. **On a page of options alone, the gap over "Options" is twice what it should be.** `options_only.png`: about 42 pt of space between the offer and the heading, against 21 pt before the table on every other page. The first `kit.items-table(d.items, ..)` draws nothing there, but its empty block keeps the two 21 pt spaces from merging. Call it only `if itemised or not offered`. I tried it in a scratch copy: the gap halves, and the example and the blank are pixel for pixel unchanged (`critic-credit_note-3/try/qq.png`).
2. **"Never parted" has two exceptions the brief does not name.** Brief, Design, "Capacity".
   - *Options alone.* `claimed` runs only when `itemised`. Six options under a five-line offer leave the sixth on page 2 with the signature (`sw/o6_1.pdf`). Leaving this out is defensible, since moving the table would empty page 1, but the sentence should say it is about extras.
   - *Rates of a million or more.* `claimed` measures the description at the ordinary column width (`width - tick-column - kit.aside`). A rate such as $1,250,000.00 widens the number columns, a detail that just fitted wraps, and the claim is a line short for each row. Then three extras can split two and one (`sw/w5_3_0.pdf`; 4 of 48 documents at $1,250,000 and up, none of 24 at $150,000). Subtracting a few points more from `column` would cover it, or the brief can record it.
3. **Word does not keep the extras with the signature.** The claim has no effect there. Five items and four extras go to page 2 together in the PDF, but through LibreOffice the extras stay on page 1 and the signature stands alone on page 2 (`word/a5_4.docx`). Add a line to "What Word cannot hold", since the brief makes a point of the ticks being on the signed sheet.
4. **`options_only` warns on purpose too.** It types a 10% discount with no line items, and `npm run check` prints the warning. The fixtures list says this of `unbroken` only.

## Earlier findings, retested

| Round 2 | Result | How tested |
| --- | --- | --- |
| Should 1, a discount with options alone | Fixed | `options_only`: the caption no longer mentions a discount, and `discount_rate` warns with the right words |
| Should 2, boxes and signature part company | Fixed | The example with one more item and one more extra (`m9.png`), and the sweep below. Exceptions in Polish 2 |
| Polish 1, schema silent on options alone | Fixed | `items`: "Leave empty for a quote of options alone." |
| Polish 2, deposit floating above the options | Fixed | It follows them, on the totals' line |
| Polish 3, "Before tax" | Fixed | "Before 5.5% tax." with items or without |
| Polish 4, "On request" beside a tick box | Settled | The brief gives the reason and the fixture's offer shows how. I accept it |
| Polish 5, unbroken names | Recorded | In the brief |
| Polish 6, foot with no contact | Kept, recorded | `minimal` |
| Polish 7, British spellings in `maximal` | Fixed | "licenses", "catalog" |

## What was swept

- 1 to 12 items against 1, 2, 4, 7, 9, 10 and 12 extras; A4 with and without details, tax and conditions; wrapping descriptions; no contact lines; 57 documents growing by one line of offer at a time; 50 at random; 1 to 12 options alone. Every PDF was read by script for warnings, repeated or stranded headings, blank pages, and the page of each extra and of the signature.
- Extras that need more than 6 in do break between rows, as the brief says: from nine short ones, or from seven with two-line details and a two-line name.
- The claim is not wasteful. Where the block moved in the line-by-line sweep, page 1 was short of the space it needed by about 20 pt or more.

## Also checked

- Totals recomputed in decimals for the example and all six fixtures; all agree. No invisible character in the text of the example or `unbroken`.
- `npm run check -- quote` passes with the notes the brief records, `npm run references -- quote` says `same`, and the preview equals a fresh render.

## Renders looked at

Under `/home/claude/scratch/critic-quote-3/`: the example at 200 ppi; `f/`, the example, blank and all six fixtures at 110 ppi, every page; `m5.png`, `m8.png`, `m9.png`, thirteen generated or altered documents; `m6.png`, `m7.png`, the example, `options_only`, `maximal` and a two-page quote as Word through LibreOffice. The rest of `sw/` was read as text only. Not done: the form on screen, Word proper, a real print.
