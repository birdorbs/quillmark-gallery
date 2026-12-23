# invoice 0.1.0 and the billing kit: critic review, round 1

## Verdict

Not good enough yet to be the exemplar, though it is close and the foundations are sound. The arithmetic is right everywhere I checked by hand, the gate passes clean, pagination never split a row or stranded a total across a 2-to-40-row sweep, and the page is recognisably the work of someone who cares. Three things stop it. A heading typed in the note prints as a 44 pt italic title overlapping the text under it, because the kit styles every level-1 heading in the document. The page is uneconomical: an invoice dressed like the example holds 7 rows on one sheet, and marking it paid drops that to 5, so a status change repaginates an ordinary invoice. And the kit, which is about to be frozen, is short of what its siblings need: it hard-codes English in the footer, cannot release the footer or bottom margin for a Swiss payment part, has no Swiss payment-part number style, prints ledger amounts to four decimals through its ready-made money column, and leaves the due-date, totals, party-block and blank-form logic in the invoice plate where nine other plates will each re-implement it. Fix the kit findings before the freeze; they are cheap now and expensive later.

Counts: invoice 3 must fix, 9 should fix, 9 polish. Kit 6 must fix, 10 should fix, 7 polish.

## Arithmetic, checked by hand

All correct, including rounding.

| Document | Lines | Subtotal | Discount | Tax | Total | Paid | Balance | Due |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| example (USD) | 8,400 + 3,200 + 6×450 = 2,700 + 14.5×160 = 2,320 | 16,620.00 | none | 5.5% = 914.10 | 17,534.10 | 5,000.00 | 12,534.10 | 16 Feb + 30 = 18 Mar 2026 |
| maximal (USD) | 35 rows, recomputed in decimal arithmetic, each printed amount matches | 63,790.58 | 7.5% = 4,784.2935 → 4,784.29 | 5.5% of 59,006.29 = 3,245.34595 → 3,245.35 | 62,251.64 | 12,500.00, then 49,751.64 on 2 Apr | 0.00 | 16 Feb + 45 = 2 Apr 2026 |
| paid (USD) | 2,400 + 4×85 = 340 | (not printed) | none | none | 2,740.00 | 2,740.00 on 23 Jan | 0.00 | 12 Jan + 15 = 27 Jan 2026 |
| draft (JPY) | 680,000 + 90,000 + 3.5×8,250 = 28,875 | 798,875 | 10% = 79,887.5 → 79,888 | 10% of 718,987 = 71,898.7 → 71,899 | 790,886 | none | 790,886 | 1 Jun 2026, on receipt |
| a4 (GBP) | 1,240 + 2,450 + 930 + 582 + 1,284.37 | 6,486.37 | none | 20% = 1,297.274 → 1,297.27 | 7,783.64 | none | 7,783.64 | 4 May + 14 = 18 May 2026 |

Half-away-from-zero rounding holds on the float traps I tried through the kit: 3 × 0.335 → 1.01, 1.005 → 1.01, 2.675 → 2.68, 1.115 → 1.12, 0.285 → 0.29, 4.35 × 100 → 435.00, −1.005 → −1.01, JPY 0.5 → 1, a thousand 0.1s → 100.00, and −0.004 prints `$0.00` with no sign.

## Invoice

### Must fix

1. **A heading in the note prints as a second title and overlaps the text.** `kits/billing/package/lib.typ:234-243` sets every level-1 heading to 44 pt italic serif with zero space above and below; the body is `richtext` blocks, so `# Terms` in the note renders at title size with "Payment within 30 days." running through its descenders (`hostile/h5.png`, left column under Notes; `hostile/h1-2.png`, where a two-line heading fills the column). It also gives the PDF two H1s. Writers do type a heading over payment terms. Suggestion: style the title inside `masthead` (wrap the `heading` call in its own `text`/`block` settings) rather than with a document-wide show rule, and in the plate demote or restyle headings inside the note (`show heading: it => text(weight: "semibold", it.body)` scoped to the note cell). See kit Must fix 1.

2. **One page holds too little, and status changes the page count.** With the example's furniture (address, tax ID, note, tax, deposit, three payment lines) the page holds 7 rows; with `status: paid` it holds 5, and a draft with a three-line foot holds 6 (`hostile/sweepE.png`: 7 rows give a first page that is 40% empty and a second page holding one row and the totals). Marking a 6- or 7-row invoice paid sends it to two pages. Real one-page invoices routinely carry 10 to 15 lines. The causes are additive: the band takes 27% of a Letter page, each row with detail is 0.5 in, the stamp sits in the flow and costs 0.6 in, and the foot plus its 24 pt reserve is counted against the closing block. Suggestion: take the stamp out of the flow (place it in the empty note column, or over the right of the band, or beside the totals) so status never changes pagination; tighten the band (the 44 pt word and the 4-unit gaps); consider `1.25 * unit` row inset. Aim for at least 10 detailed rows with the example's closing block on Letter.

3. **A wide logo breaks the masthead.** `plate.typ:44` fixes the logo's height at 30 pt and leaves its width free. A wordmark, the commonest kind of logo, at 7.5:1 takes 3.1 in, pushes the name into a two-line wrap beside it and pushes the address under the name, off the logo's left edge (`hostile/h5.png`). Suggestion: bound the width as well (fit inside, say, 30 pt × 120 pt), and decide what the page does when a wordmark already says the name: the `logo` description should tell the writer to leave `from.name` to the footer only, or the masthead should drop the printed name when a logo is present and wide.

### Should fix

1. **The band's grid matches nothing under it.** Example at 200 ppi: band columns start at x = 146, 510, 784, 1058; the totals block starts at 891; the foot's second cell at 795, eleven pixels from the Due column's 784, a near miss that reads as an error. The amount due is left-aligned in a column whose right edge floats 125 px short of the margin, while every other money figure on the page, and the word "Invoice" and number directly above it, is right-aligned to the margin. Suggestion: right-align the amount-due cell to the margin; put the totals block's left edge, the foot's second cell and one band column on a shared line.

2. **The client column is too narrow.** `plate.typ:48` gives Billed to 1.4fr of 4.9, about 1.9 in. "Harbor Light Coffee Japan K.K." already wraps with "K.K." alone on a line (`draft.png`); the maximal name takes three lines and the attention line two, driving the band to 38% of page 1 (`maximal-1.png`). A legal name of 30 characters is ordinary. Suggestion: give the address roughly 2.6 in, and stack the four facts in a tighter 2 × 2 beside it, or move Reference/Terms under Issued/Due as now but in narrower columns (dates need 1.2 in, not 1.6).

3. **A negative balance is called "Amount due" and "Paid in full".** `hostile/h2.png`: credits and a deposit exceeding the charges print "Amount due · SEK kr −650.00" with "Paid in full" under it and "Balance due kr −650.00". An overpaid or net-credit invoice is plausible (the schema invites negative rates). Suggestion: when the balance is below zero label it "Credit balance" and print the absolute value, and print "Paid in full" only when the balance is exactly zero.

4. **Footer cells wrap at valid lengths.** The footer grid is `(1fr, auto, 1fr)` at 7.5 pt (`lib.typ:222-228`); a sender name near its `max: 60` wraps to two lines toward the page edge (`hostile/h1-1.png` at 76 characters; 60 still exceeds a third of the measure). The page-2 header wraps the same way, and its first line rides above the margin to within 6 px of the sheet edge (`hostile/h1-2.png`). Suggestion: `(auto, 1fr, auto)` with the page count centred by `place`, or drop `from.name` max to what fits, and give the header one line with the name clipped by `fit`.

5. **`rate` is unbounded and a large value kills the render with a Typst error.** `money(.., exact: true)` multiplies by 10⁴ before `int()`, so a rate near 10¹⁵ fails with "number too large" at `lib.typ:69` and no page. A pasted long number should warn, not crash. Suggestion: `max` on `rate` and `quantity` in the schema (and see kit Should fix 9).

6. **The printed rate and quantity can disagree with the amount.** A rate of 0.00125 prints "0.0013" beside 100,000 and an amount of 125.00 (`hostile/h1-1.png`); a quantity prints to three places but multiplies at full precision. A reader who checks the line gets 130.00. Suggestion: print a rate to as many places as it has, up to 6, and the quantity likewise, or round the factors before multiplying and say so in the descriptions.

7. **Word splits rows across pages.** In the LibreOffice rendering of `maximal.docx`, "Packaging design: Foghorn Espresso" ends page 1 and its detail line opens page 2; "Email templates" does the same on page 2 to 3 (`docx/maxdocx.png`). The brief's "What Word cannot hold" does not record it. Suggestion: check in Word proper; if it holds there, record that LibreOffice differs, and if not, record it and file engine feedback (rows need `cantSplit`).

8. **`provenance.yaml` says `origin: original` and then describes a derivation.** `changes:` says the quill grew from the playground invoice. Same project and licence, so nothing is owed, but the fields contradict each other. Suggestion: `origin: derived` with a `source` naming the playground quill, or keep `original` and move the sentence to the brief.

9. **The sample addresses are real places.** "1 Monument Square, Portland" is a real office building, and 88 Commercial Street, Boston and 214 Wharf Street, Portland are real street numbers or close to them. AUTHORING asks for invented and plausible. Suggestion: invent the street names (the cast is shared by ten quills, so settle them once in `kit.yaml`).

### Polish

1. **The word "Invoice" is the largest thing on the page and says the least.** At 44 pt it outweighs the sender (21) and the amount due (26). Dropping it to about 34 pt returns the emphasis to the figure and helps Must fix 2.
2. **Twelve type sizes, not a few.** 6.5, 7, 7.5, 8.5, 9, 9.5, 13, 15, 17, 21, 26, 44. The 7/7.5/6.5 and 9/9.5 pairs do no separate job. `plate.typ:118` (`9pt`) and `lib.typ:211, 218, 265, 269, 351, 458, 460` bypass `kit.size`.
3. **The sender's address hangs from the name, not the margin** (x = 251 against 146 for everything else). The brief says "one left edge"; the page has two in the band. Either is defensible; the brief should say which was chosen.
4. **The blank form** prints Issued, Due and Terms in the middle of the band with an empty column to their left (`blank.png`). True to the "document" rule, but it reads as a mistake. Let the facts close up to the left margin when there is no client.
5. **`terms` has no custom value.** Net 10, net 21, end of month and a fixed agreed date are all in real use. An `other` variant carrying `days` would cover the first two without a stored due date.
6. **`bill_to` sits below `paper` in the form and renders collapsed** (`form-full.png`), though the brief rightly calls it the field that changes every invoice. The engine's field-after-object rule forces it; worth an engine feedback entry, and worth trying whether wrapping the first four fields in a group lets `bill_to` rise.
7. **The form gives the note no label**: the body editor sits unlabelled at the bottom of the form.
8. **`from.logo`'s description gives no size or shape guidance.** Say "square or nearly so, at least 200 px tall".
9. **The cream band and print honesty.** A quarter-page tint under 7 pt labels and grey address text is the one place the page spends toner on nothing. I could not test a real laser print; someone should print the example in black and white once and look at the labels.

## Kit

### What I built

A statement of account (`/home/user/scratch/invoice/critic/statement/`: dated ledger, charge and payment columns, running balance, opening and closing balance) and a Swiss/DIN probe (`.../swiss/`: A4, 25 mm left margin, a 210 × 105 mm block at the foot, an 85 × 45 mm window outline). The statement passed `check --strict` on the first compile from the README alone, in about fifteen minutes, and paginated a 47-entry ledger over three A4 pages with repeated headings and no split row. That is a real achievement and the README's top-to-bottom example is why. A stranger would have `receipt`'s plate drawing in an hour. They would not have a correct receipt in an hour, for the reasons below.

What was awkward:

- I had to read `lib.typ` to learn how a custom column claims its cell (`qm.region(row.at("$path") + "amount", ..)`); the README says the ready-made columns do it and not how.
- `money-column` printed my ledger amount `−320.555` as `−$320.555` (Must fix 2).
- My blank form printed "Account" and "Questions" labels over nothing; the README's own quote example has the same fault (Must fix 3).
- Date formats, the running sum and the "bold name, muted address" client block were mine to reinvent; each sibling will reinvent them differently.
- The Swiss block landed in the right 105 mm but with the page footer printed through it, and the address window lands on the band (Must fix 5, Should fix 4).

### Must fix (before the API freezes)

1. **`sheet` restyles every level-1 heading in the document** (`lib.typ:234-243`). Any richtext body in any sibling inherits the 44 pt title style. Style the heading inside `masthead` instead. This is invoice Must fix 1 at its source.

2. **`money-column` always formats with `exact: true`** (`lib.typ:333`). Right for a unit rate, wrong for an amount: a statement entry, a receipt's tendered amount or a credit note's amount prints three or four decimals. The README's own statement example uses it for an amount. It also requires the formatter to accept `exact`, so a plate cannot pass its own function. Suggestion: `money-column(heading, key, format, exact: false, width:)`, with the invoice passing `exact: true` for Rate; or name the two columns `rate-column` and `money-column`.

3. **Nothing in the kit implements the blank rule, and the README's examples break it.** `fact` prints its label whatever its body, so `kit.fact[Prepared for][#qm.ink(d, "bill_to.name")]` prints a bare label on a blank document. The invoice plate guards every fact by hand (`plate.typ:49-74, 128-129`). Nine plates will each forget some. Suggestion: a field-aware fact, for example `kit.field(d, "issued", name: "Issued", format: ..)` that returns `none` when the value is empty, so `facts` and `foot` drop it; and state the rule in the README.

4. **The footer's "Page 1 of 3" is English with no parameter**, while `sheet` takes `lang` (`lib.typ:226`). `eu_invoice` and `swiss_qr_invoice` set in German or French print "Page". Suggestion: `page-label: (n, total) => [Page #n of #total]`.

5. **`sheet` cannot give up its footer or bottom margin on the last page.** The Swiss payment part must occupy the bottom 105 mm of the sheet edge to edge. With `foot:` and `move` I could place a block there, and the kit's footer rule, sender and page count print inside it (`swiss/all.png`, pages 1 and 5). Widening `margin.bottom` costs every page 105 mm. Suggestion: `items-table(.., slip: content, slip-height: 105mm)`, or a `sheet(footer: false)` switch plus a documented `kit.slip(height, body)` that reserves the space on the last page and bleeds by the page's margins as `band` does.

6. **No number style for the Swiss payment part.** The QR-bill amount is written with a space between thousands and no currency (`2 500.25`). `styles` offers `en`, `continental`, `swiss` and `money`/`quantity` take only a key into it, so a plate cannot supply its own. Suggestion: accept a dictionary wherever a style name is accepted, and add `plain` (space group, point decimal).

### Should fix

1. **The invoice plate carries logic every sibling needs.** Terms to days and words, and the due date (`plate.typ:8-9, 23`): quote, purchase order, EU and Swiss invoices need it. Subtotal, discount, tax, total (`15-19`): quote, receipt, credit note, purchase order. The client block (`50-56`), the amount-due figure (`70-73`) and the note-beside-totals-with-stamp arrangement (`113-126`): nearly all. As it stands "kit components used rather than re-implemented" cannot be met by a sibling. Suggestion: `kit.terms`, `kit.due(issued, terms)`, `kit.sums(amounts, discount-rate:, tax-rate:, currency:)` returning a dictionary, `kit.party(record)`, `kit.figure(body)`, `kit.closing(note:, totals:, stamp:)`.

2. **`kit.ink` is a colour and `qm.ink` prints a field.** Both appear in every plate. Rename the colour (`kit.black`, or a `kit.palette` dictionary).

3. **Undocumented names are public and will freeze with the rest**: `digits`, `places-of`, `round-half-up`, `decimals-of`, `trimmed`, `minus`, `nbsp`. Prefix them with an underscore or document them. `kit.label` shadows Typst's `label` for anyone who imports `*`, and `items-table` has an inner `sheet` that shadows the kit's.

4. **No answer for a windowed address.** DIN 5008 wants the address at 45 mm from the top in an 85 × 45 mm field. The band, masthead and facts occupy that zone and their height varies with content (`swiss/all.png`, red outline). Suggestion: a `band` variant or an `address-window` component that fixes the head's height, decided now, since it constrains `masthead`'s signature.

5. **No total row inside the table.** A timesheet's hours per day and a packing slip's quantity need a sum under their own column. `totals` is a separate 2.8 in block, and because `items-table` computes its widths internally (and grows them), nothing outside can align to a column. Suggestion: `items-table(.., summary: (none, [Total], total-hours, ..))` drawn as a last row under a strong rule.

6. **`totals` is 2.8 in because 0.7 + 1 + 1.1 is.** The link is unnamed, and it breaks when a column grows (`hostile/h1-2.png`: labels wrap in a block narrower than the columns above). Name the default widths and derive one from the other, or let `items-table` pass the width of its trailing columns to `after`.

7. **`line-amounts` reads `quantity` and `rate` only.** A timesheet multiplies `hours`. Add `quantity: "quantity", rate: "rate"` key parameters, as the columns have.

8. **`quantity(-0.0001)` prints `−0`.** `money` guards against a signed zero (`lib.typ:113`); `quantity` (`127`) does not.

9. **`money` and `round-money` abort the compile above about 9 × 10¹⁴ major units** (10¹⁸ scaled, with `exact`). Clamp, or fall back to an ungrouped float string with a `qm.warn`.

10. **The README lacks what a sibling author needs outside the plate.** The cast is two names in `kit.yaml`; the addresses, people, tax ID, telephone, bank lines and catalogue of services live only in the invoice's `Quill.yaml`. No date formats are named (the invoice defines `long-date` privately), so ten documents of "one business" will date themselves ten ways. The `$path` claim idiom for a custom column, where the stamp goes, and which invoice fields a sibling should copy verbatim are not stated. Suggestion: a full cast block in `kit.yaml`, `kit.dates` (`long`, `short`, `stamp`), and a short "Starting a sibling" section.

### Polish

1. **Letter symbols in the `en` style.** `kr 1,234.50` and `zł 1,234.50` are unusual in English; `SEK 1,234.50` or a trailing `1,234.50 kr` is what readers see. `R$1,234.50` and `R1,234.50` are fine. INR groups in thousands rather than lakhs, acceptable for an international invoice but worth a line in the README.
2. **The brief says INR, CHF, the kronor and PLN print a code "because a face lacks the symbol".** True of INR only; CHF has no symbol, and kr and zł are the symbols.
3. **`facts` and `foot` duplicate their grid** (`lib.typ:294-302`, `347-357`); `foot` could call `facts`.
4. **`stamp`'s sizes and `masthead`'s monogram size are literals**; see invoice Polish 2.
5. **`initials` takes two words by position**, so "van der Berg" gives VD and "O'Neil-Smith" gives O. Fine for a monogram; say so in the docstring, and let `masthead` accept `initials: auto` from `name` so plates stop passing `kit.initials(qm.str(d.from.name))`.
6. **`after` is a vague name** for the block that carries totals, notes, terms and signatures. `closing` says what it is.
7. **`README.md` says both faces carry `¥`, `£`, `€`, `$`**; I confirmed them in renders. It should also say which Latin ranges are covered (Polish, Czech, Nordic and German rendered correctly; CJK draws `typst::missing_glyph`).

### Number formatting, as tested

`kit-probe/out.pdf` holds 21 values × 10 currencies × 3 styles. Decimals are right for all 19 codes (JPY 0, the rest 2). Symbol placement, the true minus, the non-breaking space before a trailing symbol and after a letter code, the Swiss apostrophe and the continental `19 %` are all correct. Line amounts round per line and totals sum the rounded lines, so every column adds up as printed. The faults are the ones listed: `exact` in `money-column`, `−0` in `quantity`, the overflow, and the missing payment-part style.

## Renders looked at

All under `/home/user/scratch/invoice/critic/`.

- `example.png` (110 ppi), `example200.png` (200 ppi), `blank.png`
- Fixtures: `minimal.png`, `maximal-1.png`, `maximal-2.png`, `maximal-3.png`, `paid.png`, `draft.png`, `a4.png`, `logo.png`
- Hostile: `hostile/h1-1.png`, `h1-2.png` (long names, CHF, 10¹² amounts, non-ASCII, list, table and heading in the note), `h2.png` (net credit, overpaid, one-letter sender), `h3.png` (no items), `h4.png` (missing rate, missing description, literal markup characters, INR), `h5.png` (wide logo, heading in note)
- Row sweep, 2 to 22 and 40 rows: contact sheets `hostile/sweepA.png` to `sweepE.png`, plus page counts for example-like and paid documents of 5 to 10 rows
- Word through LibreOffice: `docx/example-1.png`, `docx/maxdocx.png` (three pages)
- Editor form: `form.png`, `form-full.png` (the first run of `form-shot.mjs` hung and was stopped; the second completed)
- Kit: `kit-probe/out.pdf` (text extracted), `statement/ex.png`, `statement/all.png` (blank and a three-page ledger), `swiss/all.png`
- `npm run check -- invoice`: pass, with two Word notes and the regions note; `check --regions` on `paid`, `draft` and `maximal`: pass

Not done: a real black-and-white laser print; Word proper (LibreOffice only).
