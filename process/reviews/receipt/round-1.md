# receipt 0.1.0: critic review, round 1

## Verdict

A sound, handsome receipt that belongs beside its invoice. The arithmetic is right on every page I checked, the example agrees with the invoice, the statement and the credit note to the cent, nothing overlaps or strands from 1 to 40 rows, and the blank is clean. Turning the headline from what is due to what was received is the right idea. The weakness is the one figure the document exists to state. The amount of this payment is the twelfth field in the form, is described as an exception, and when it is left blank the page prints the whole outstanding sum under PAID · IN FULL. The brief says a part payment cannot be stamped by mistake; leaving that one field out does exactly that. A receipt with no line items has the same gap from the other side: nothing in the schema says it is possible, or that the amount must then be typed. After that come smaller things: a part payment does not say so where the reader looks, a fixture receipts an invoice three weeks before it exists, and an earlier payment can vanish without a word. None needs a redesign.

Counts: 1 must fix, 5 should fix, 5 polish. Kit: 2 should fix, 1 polish (not counted against the quill).

## Must fix

1. **The amount of the payment is hard to find, and leaving it out makes a false receipt.** `Quill.yaml`, `amount_received`: 12th of the 14 ungrouped fields, after the discount and the tax, described as "only where it is not the whole of what was owed". Two results, both rendered:
   - `part.md` with that one line removed prints "Amount received $12,238.00", PAID · IN FULL, and no balance, for a $5,000.00 check (`h/part_blank.png`). `design/receipt/brief.md`, under Design, says "no one can stamp a part payment by mistake". That is untrue.
   - With no items and no amount, the page is a receipt that states no amount, and nothing warns (`h/onacct_noamt.png`). The brief calls a receipt on account a real use, but a stranger or a model reading only the schema cannot learn of it. `items` never says it may be left empty, and the help on `amount_received` ("Leave blank when it settles everything") points the wrong way.

   The computed default is worth keeping; it saves typing on most receipts. Move `amount_received` up beside `received`, before `method`. Reword it along the lines of: "How much arrived, tax included. Type it for a deposit, a part payment or a receipt with no line items. Leave it blank only when this payment settles the whole of what was owed: the page then works it out and stamps the receipt PAID." Add to `items`: "Leave empty for a payment taken before there is anything to itemise, and type the amount received." Call `qm.warn("amount_received", ..)` where the payer is named but there are neither items nor an amount, which keeps the blank form quiet. Correct the brief's sentence.

## Should fix

1. **A part payment does not say so in the band.** `part.png`: the head reads "Amount received $5,000.00" and differs from a full receipt only by the missing stamp, which a payer cannot notice. The balance waits at the foot of the totals, on the last page of a long receipt. The brief says the band answers "whether anything is still owed"; here it does not. `kit.headline` already takes a `note`. I tried `note: if itemised and balance > 0 [#money(balance) still owed]` in a scratch copy: it sits well under the figure and the band keeps its height (`try/p.png`). Claim it for a field with `qm.region`, as the totals are.
2. **`part.md` contradicts the story.** It is RCT-2026-015, the deposit of 26 January, which matches the statement of account. But it is "for invoice INV-2026-014", which was issued on 16 February, and its two items total $12,238.00 where the job was quoted, ordered and invoiced at $17,534.10. Its "Balance due $7,238.00" therefore disagrees with the invoice's $12,534.10. Drop `invoice_number`, use the cast's four services, and the balance comes out right.
3. **An earlier payment disappears when there are no items.** `h/onacct.png`: `paid_earlier: 300` with `amount_received: 700` prints only the $700.00. A typed figure should print or warn. Say in its description that it counts only against line items, and warn when it is filled without them.
4. **"Paid by" names a method, on a page about who paid.** Beside "Received from", a stranger may read "Paid by" as the payer. The field key is `method`, so the title is the only thing in the way. Use "Payment method" in the form and "Method" in the band. The word "Received" also labels four things on the example: from whom, the day, the amount and by whom. The bare "Received" over the date is the unclear one. The form already says "Received on"; print that.
5. **The brief's Word section is incomplete.** `maximal.docx` through LibreOffice splits the row "Stock illustration licences": its detail "Passed on at cost" opens page 3 alone (`w/mx.png`). The brief says "the table … [is] Word's own" and lists no such limit. The invoice's brief records the same fault. Record it here too. Word proper is untested.

## Polish

1. "Balance due $0.00" under a PAID stamp asks for nothing in the language of asking. The quote and the credit note word this row for their own job ("Balance after deposit", "Credit remaining"). "Balance left" would suit both the settled and the part receipt.
2. The payer is "the payer" in the body and `from.email` help, and "the client" in all three fields of `bill_to`, which is titled "Received from". A shop's customer is neither billed nor a client. Use "payer" throughout, "address" for "billing address".
3. `received_by` is, in the brief's words, wanted on a cash receipt, and a cash receipt is normally signed. The kit has `signature`, and the packing slip offers `sign_for_receipt`. Either offer a line to sign or list it in the brief among what was left out on purpose.
4. `maximal.md` speaks of a deposit "paid in November" and INV-2026-014-REV-B, while the cast has the job quoted on 19 January and the deposit on the 26th. The text came from the invoice's fixture, which has the same slip.
5. `paid_earlier` and `amount_received` have no upper bound, while `rate`, `quantity` and the statement's amounts stop at a thousand million. A pasted account number should be refused at the field. A bound at the same figure would do.

## Kit

Not counted above.

### Should fix

1. **A long token that breaks across lines loses its click.** In `maximal`, `INV-2026-014-REV-B` breaks and `check --regions` reports `invoice_number` unreachable; in `unbroken`, `method`, `payment_reference` and `invoice_number` all are. The invoice's `unbroken` loses `reference` the same way. `_breaking` rebuilds the run and drops the field's link. A plate can avoid it: `qm.region("invoice_number", qm.ink(d, "invoice_number"))` restored the click in my scratch copy. A cure in `_breaking` would serve every member and draw nothing new.
2. **`_breaking` ignores a hyphen just before the edge.** "SEPA-DIRECT-D / EBIT-MANDATE-" and "INV-2026-014-R / EV-B", though each has a hyphen one or two characters earlier. Breaking after `-` or `/` first, and inside a run only when there is none, would read far better. It changes what a call draws, so it must wait for the kit's next version.

### Polish

1. The README's "complete sibling" is a receipt with the same name and version as this quill and fewer fields. It teaches well, but a reader will take it for this one. A line pointing to the shipped quill would settle it.

## Checked and found right

- **Arithmetic**, recomputed in decimal. Example: 16,620.00 + 914.10 = 17,534.10, less 5,000.00 and 12,534.10 = 0.00. `a4`: 6,486.37 + 1,297.27 = 7,783.64. `maximal`: 63,790.58 − 4,784.29 + 3,245.35 = 62,251.64, less 12,500.00 = 49,751.64. `part`: 11,600.00 + 638.00 − 5,000.00 = 7,238.00. `overpaid`: 100.00 in credit. `unbroken`: 2,469,135.78 + 0.01. A received 0.005 prints as 0.01.
- **The story.** The example's date, amount, method, invoice number and items agree with the invoice and with the statement's entry for RCT-2026-031. The credit note of 10 March follows it and does not contradict it. `on_account` agrees with the statement's `credit` fixture (RCT-2026-040, 20 April, €750.00).
- **Page breaks.** 1 to 40 rows with details, a note and a foot: one page to 10 rows, two to 31, three to 40. The last row, the totals and the foot stay together.
- **Edges.** Prepaid above the total, zero received, a 100% discount, a negative total, a blank date and a blank tax label all print sensibly, with no stamp where no money came. The stamp clears the table with no payer at all. A wordmark logo holds.
- **Typed values.** The text of `unbroken.pdf` holds no invisible character.
- **Long names.** A 65-character sender wraps to three lines at 21 pt under a 34 pt title and does not shrink; an 87-character payer wraps to three. Both draw the length warning.
- **Scripts.** The brief is true: Greek prints in Noto Sans Math without a semibold (`pdffonts` confirms the face), Cyrillic and Japanese draw boxes with `typst::missing_glyph`, and the Polish and Nordic line sets whole.
- **Blank, provenance, references, preview.** The blank is the word and today's date. `provenance.yaml` is complete. `npm run references -- receipt` says `same`, and the preview is pixel-identical to a fresh render.

## Renders looked at

All under `/home/claude/scratch/critic-receipt-1/`.

- `r/`: the example at 110 and 200 ppi, the blank and all seven fixtures at 110 ppi, every page; `zz-1.png`, the stamp enlarged from the reference PDF
- `h/`: `h1` (long names and number), `prepaid`, `zero`, `free`, `norate`, `neg`, `huge`, `onacct`, `onacct_noamt`, `part2`, `part_blank`, `scripts`, `greek`, `nodate`, `notax`, `logo_none` (no payer or address), `longnote` (two pages), `wm` (wordmark)
- `sweep/`: `s01` to `s40` by page count, with 10, 11, 31 and 32 rows looked at
- `w/`: the example and `maximal` as Word through LibreOffice 24.2, and the stamp enlarged there
- `try/p.png`: a scratch copy of the plate with the balance under the headline
- `npm run check -- receipt`: pass, with the three Word notes and the regions note the brief lists

Not done: the form in the app (no Chromium here; judged from the schema, the field order and the help), Word proper, and a real printer.
