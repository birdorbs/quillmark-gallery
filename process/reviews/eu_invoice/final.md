# eu_invoice 0.1.0: final review

**Must fix 1, Should fix 5, Polish 5.** Documents named `p/…`, `ord`, `awk`, `awk2` are in `/home/user/scratch/final/eu_invoice/`.

## Must fix

1. **An advance that has arrived is billed again, with a live payment code and no warning.** `p/advrec`: `supply: advance_payment`, `received: 2026-12-02`, `amount_paid` left at 0. The page prints "Advance payment received 2 Dec 2026" beside "Amount due €754.75, due 17 Dec 2026" and "Scan to pay". The writer followed the help to the letter: neither `supply` nor `received` mentions the amount paid. `swiss_qr_invoice` warns at `amount_paid` in this case and says "Type what arrived as the amount paid" under `received`. Take over both.

## Should fix

1. **Missing dates pass in silence.**
   - `p/issued2`, `issued: ""`: no invoice date and no due date, no warning. This is point 1 of Article 226, and the plate warns for points 2, 3, 5, 6 and 7. The facts under the window also leave the grid the brief promises: "Your reference" leaves the line of the amount due and starts some 36 mm further left.
   - `p/other` (`terms: other` with no days) and `p/noterms` (`terms: ""`): no due date, no warning.
   - The sibling warns at `issued`, `terms.days` and `terms.value`; its three sentences fit here as they are.
2. **The Word file lies about the page, and a parameter now cures it.** The band starts lower, the monogram is gone, the return line runs between the name and the VAT number, and the customer's name straddles the band's edge. `kit.window-head` has `placed-band: true`, which `swiss_qr_invoice` passes. In a scratch copy with that one line added, Word (through LibreOffice) shows band, monogram, return line and address in place, and the example's PDF is pixel for pixel unchanged at 100 ppi (`docx/pb-1.png` against `docx/ex-1.png`). Then correct "What Word cannot hold" in the brief. Look at the other fixtures in Word before keeping it.
3. **A Bulgarian name or item prints as empty boxes, and Greek does in part.** `awk`, `p/greek`: "Счетоводни услуги" is all boxes; "Κτίριο" prints in Noto Sans Math but "όροφοι" is boxes, in the same cell. Both scripts are at home in the EU. The engine warns, but after the fact, and nothing in the quill's description or the brief says which letters it has. Say so in both ("Latin letters only"), or give the kit a fallback face. The sibling prints Cyrillic, only because it carries Liberation Sans.
4. **A settled invoice still says how to pay.** `p/paid`: "Amount due €0.00" as the headline, "Balance due €0.00", then "Payment, IBAN …, Payment reference". Fixture `other-currency`, a credit balance, tells the customer the same beside "We will transfer the difference". The sibling passes `settled:` ("Paid in full") and prints no slip. Pass it here in three languages, and drop the payment block, or at least its reference, when nothing is owed.
5. **Half-filled groups drop or print fragments without a word.** `p/natrate`: an exchange rate with no `national_vat.currency` prints nothing and warns nothing, though the reverse is warned about. `p/repid`: a tax representative with an address and a VAT number but no name prints nameless and unwarned; point 15 asks for the full name.

## Polish

1. The heading "UST." overhangs the right margin by 0.5 mm in the VAT table, in every German document (`awk` page 2 at 300 ppi). The full stop hangs out past the figures and the rule. It comes from the kit's label; the sibling's "IMPORTO IVA ESCL." does the same.
2. The VAT table lists rates in the order the items use them: 24, 6, 13 % (`awk`). Descending would read better and would not depend on the rows.
3. `awk2`: a row with neither rate nor treatment leaves a nameless line in the VAT table ("1 201 ¥ –"). It is warned about, so only a dash or "?" in the first cell is missing.
4. `items.vat_rate`: a model that types `0.19` gets 0.19 %. The help says "as a percentage, such as 19"; "not 0.19" would settle it.
5. The heading of the example's price column takes two lines ("Unit price / excl. VAT") while the sibling says "Unit price" over the same figures. See the family notes.

## What I checked and found right

- **Sums.** Example, ten fixtures and my documents recomputed in decimals: every net, VAT, total and balance agrees, among them 0.0035 × 1,250,000, a negative quantity under a discount, JPY without minor units, and VAT in SEK and EUR. Due dates agree.
- **Codes.** Decoded from renders at 200 and 300 ppi with ZXing and OpenCV, which agree: `BCD/002/1/SCT`, BIC, payee, IBAN, amount and number are right in the example, all seven fixtures with a code, and my Greek and Irish documents. None prints for PLN, JPY, the British account without a BIC, a mistyped IBAN or a settled bill.
- **Article 226**, read today in the NWB text: the brief's table matches it point for point, with the changes of 2027, 2028 and 2030.
- **SEPA table**: 41 countries and Gibraltar, lengths as I know them. Not checked against the registry today.
- **Page.** Example, blank and every fixture page looked at: no overlap or clipping. The text copies out as typed.
- **Gate.** `check` passes with the notes the brief records; `references` says `same`. An earlier run failed on `maximal` with "can only be used when context is known", while the kit was being edited; it passed after the sync.
- **Round 1.** Nothing it lists has come back, though its remarks on missing particulars were answered without `issued` and `terms`.

Unchecked: idiom in German and French by a native accountant; the EPC guideline (taken from the brief); Word proper; a scan from paper.

## Family: eu_invoice beside swiss_qr_invoice

- Keys, order, titles and bounds agree for all shared fields. `bill_to.name` holds 80 here and 70 there, and `from.tax_id` 24 and 30; both have reasons.
- The behaviour does not agree: Must 1, Should 1, 2 and 4 are all things the Swiss plate already does.
- Words differ without a national reason in English: "Advance payment received" and "Payment received on"; "Taxable amount / VAT amount" and "Net amount / VAT"; "Due on receipt" and "On receipt"; "Unit price excl. VAT" and "Unit price".

## For the page-design review

- With no code and a short invoice (`minimal`, `awk2`) the lower half is empty but for three lines at the left.
- `every-treatment` and `maximal` carry one row over beside the totals and leave a third or more of the page before white. This is the kit's rule and is recorded.
