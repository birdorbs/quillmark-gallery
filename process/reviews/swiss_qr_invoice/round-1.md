# swiss_qr_invoice 0.1.0: critic review, round 1

## Verdict

The payment part is excellent; what surrounds it is not finished. Measured with a script of my own against the guidelines and style guide I downloaded (2.4 and 1.1, same checksums as the brief), every size, position, corner mark, line and cross is right, in all four languages. Every code I decoded held the right 31 lines, all the VAT is correct, and nothing ever overlaps the slip from 1 to 40 rows. But the quill promises that whatever would make the code unusable is warned about, and it lets a postal code of `CH-1003` and a country of `UK` into the code without a word. Two of its own fixtures print pages that make no sense: an invoice that says the money has arrived and asks for all of it, and a donation appeal headed "Rechnung". Behind those stand a window position resting on one source that another contradicts, a fully paid invoice whose headline is "Amount due 0.00", names pasted from a Mac refused with an unreadable message, and foreign wording that is correct but not always what a Swiss office writes.

Counts: **Must fix 3, Should fix 11, Polish 9.**

Renders named `h/…` are in `/home/user/scratch/swiss_qr_invoice/critic/h/`.

## Must fix

1. **Two common mistakes reach the code in silence.** `bill.typ` `party-faults`, lines 53 to 71.
   - `h/cp`: `CH-1003` as postal code is written into the code and prints on slip and page. Guidelines 4.2.2: "The postal code must be provided without a country". `CH-1003` is how many people in Switzerland still write it, and the sole trader in Lausanne may well type it.
   - `h/uk`: `UK` passes as a country, as does `XX` (`h/xx`), and prints `UK-1700`. The rule is an ISO 3166-1 code; the United Kingdom's is GB.
   - The `payment` description says "Whatever would make the Swiss QR Code unusable is warned about at its field", so this is a false promise as well as a bad code.
   - Suggestion: strip or refuse a leading `[A-Z]{1,3}-` before digits in the postal code, and check the country against the full ISO list, with a hint for UK ("Type GB"). For CH and LI, also check that the postal code has four digits: `17000` passes today (`h/postal4`).
2. **An advance payment prints a contradiction.** Fixture `french`: "Acompte reçu 10.04.2026" beside "Montant à payer 1'921.50" and a code for the full sum, on an invoice dated 13.04. The customer paid and is asked to pay again. The plate says nothing. When no date is typed, the fact vanishes (`h/adv`) and the page no longer says it bills an advance. Suggestion: with a received date and `amount_paid` at 0, warn at `amount_paid`; without a date, print "Acompte" / "Anzahlung" as a fact; correct the fixture.
3. **A donation appeal is headed "Rechnung", with a "Rechnungsdatum".** Fixture `open-amount`. `payment.open_amount` is offered "as for a donation", so the quill invites this page, and an association that sends it demands money its reader does not owe. The appeal itself stands under the label "Bemerkungen". Suggestion: with no items and an open amount, drop the document's word and label the date plainly ("Datum"), and print the note without its label; or drop the donation from the description and the fixture.

## Should fix

1. **The window rests on one source, and another disagrees on the left.** `plate.typ` lines 12 and 13; the brief cites briefli only. KOMA-Script's options for Swiss letters, checked against its files `SN.lco` and `SNleft.lco`, give:

   | Window | Across | Down | The quill |
   | --- | --- | --- | --- |
   | Right | 112 to 202 mm | 45 to 90 mm | agrees; address from 118 mm, last baseline of `maximal` 88.5 mm |
   | Left | 20 to 120 mm | **35.5 to 80.5 mm** | first baseline 62.3, fifth line at 79.8, seventh at 88.5 |

   If the left figures hold, a five-line address ends 0.7 mm above the window's edge, a sixth line is lost, and the amount due (from 118 mm) starts to show at the window's right. The formatting guide of ePost, a Swiss Post company, lists 52 and 84 mm among its vertical figures for both sides. I read it only as unlabelled numbers, so that these bound the address is my inference. All three sources are met by an address that begins near 52 mm and not 60: lower `lead` to about 7 mm, keep the two-line return line clear, and cite both sources. Nobody has yet put the page in an envelope; the brief is honest about that.
2. **A paid invoice does not say it is paid.** `h/paid`: "Montant à payer 0.00" in the largest figure on the page, then "Solde à payer CHF 0.00". The slip is rightly absent. The kit's `amount-due` takes `settled: true` with a label; pass it in four languages ("Paid in full", "Vollständig bezahlt", "Entièrement payé", "Interamente pagato").
3. **Names from a Mac are refused, with a message nobody can read.** `h/nfd`: "Zoé Müller" with decomposed accents, as macOS file names and some PDFs give them, prints no payment part and warns "The Swiss QR Code cannot hold the character ́." `plain` in `bill.typ` line 28 should compose first: `text.normalize(form: "nfc")`, as the recognition kit does.
4. **Impossible or missing facts pass without a word.** No invoice number (`h/nonum`: the payment then carries neither reference nor message, so the seller cannot match it), a supply that ends before it begins (`h/rev`, "20.05.2026 – 02.04.2026"), an advance received after the invoice date (`h/advfuture`), and an item without a description (`h/nodesc`). `terms: other` with no days (`h/days`) is silent too. Warn at each field, under the existing `itemised` guard. The missing number matters most.
5. **A deposit already invoiced gets VAT twice.** `amount_paid` is described without the advice `eu_invoice` gives in the same field: where the deposit was itself invoiced with VAT, deduct it as a negative line at its rate. The final invoice after an advance is an ordinary Swiss case, and this quill offers the advance invoice. Copy the sentence.
6. **The last lines crowd the slip.** The brief claims the invoice's text ends at least 10 mm above the slip and 6 mm above "Separate before paying in". Measured: the total's baseline is at 183.9 mm in `h/s-detail-27`, 3.8 mm above the note and 8.1 mm above the line; `h/s-short-7` is 5.3 mm above the note. It is tight to the eye, the big serif total sitting on the official note. Raise `clearance` in `plate.typ` line 213 from 5 mm to about 9 mm, and correct the brief.
7. **A small invoice often becomes two sheets.** One rate and one-line items: 7 fit with the slip. With a detail line: 4. With a discount, a deposit, three rates and a note: 1. Four items at four rates with a discount split (`h/disc4`), and the second page is white above the slip. 45 mm of band and an address block to 95 mm use most of what is there. Starting the address at 52 mm (item 1) gives back about 8 mm, one or two rows. With one rate, the VAT table could be one line, "TVA 8.1% on 2'350.00 … 190.35", which gives back another row. State the capacity in the brief.
8. **The German, French and Italian need a native's pass.** The slip's own words match Annex C. On the page:
   - German is the best of the three, with "Zwischentotal", "Total" and "MWST" properly Swiss. "Leistungsdatum" over a range is **Leistungszeitraum**, and for goods **Lieferdatum**; one safe label is **Liefer-/Leistungsdatum**. "Anzahlung erhalten" over a date: **Anzahlung erhalten am**. "Zahlbar bis: Sofort" does not parse: **Sofort zahlbar** needs a label such as "Zahlungsfrist". "Beschreibung" is understood; **Bezeichnung** is the usual heading.
   - French: "Montant hors TVA" is **Montant HT**, also in Switzerland, and shorter, which frees the heading that now nearly touches "TVA". "Total" with VAT in it: **Total TTC**. "Acompte reçu" over a date: **Acompte reçu le**. "Date de prestation" for goods: **Date de livraison / prestation**; over a range **Période de prestation**.
   - Italian: "Prezzo" is **Prezzo unitario** (the other three say unit price). "Alla ricezione" is **Al ricevimento**. "Importo netto" heads two different columns: the table's should be **Importo IVA escl.** "Acconto ricevuto" over a date: **Acconto ricevuto il**.
9. **The discount does not equal its own percentage.** `h/disc4`: subtotal 40.40, "Rabais (5%) −2.04"; 5% of 40.40 is 2.02. Rounding per rate is defensible and the brief explains it, but the customer sees only the page. It was raised on `eu_invoice` too; solve it the same way in both.
10. **The QR reference is the hardest field, and its help leaves the user alone.** A sole trader whose bank gives out a QR-IBAN must invent 26 digits, different for each invoice, and a check digit. The plate can already tell them the digit ("which for these 26 is 7", `h/r26`), but the description does not say so. Add: "Use a new one for each invoice. Type 26 digits of your own and the page tells you the 27th." Say first that an ordinary IBAN and no reference is the simple way.
11. **The Word file is not the same document.** Through LibreOffice the totals and the VAT leave the page for a second one, "Amount due" prints over the e-mail address, the return line runs into the word "Invoice" and the cross in the code is hard to make out. The brief admits it and calls the slip unfit to pay from, but the file itself says nothing, and AUTHORING asks that Word read as the same document. At least keep the band and head from overlapping, and drop the code and slip from Word if it must not be paid from.

## Polish

1. Liechtenstein is treated as abroad: fixture `italian` prints "SVIZZERA" on a letter from Vaduz to Lugano, and `h/li` the reverse. The two countries share one postal code system, so the line is unusual there. On the slip the `LI-` prefix is right, since the guidelines ask for it.
2. In EUR, a reference and a message together may lose the message (guidelines 4.3.3). The brief knows; the user is not told (`h/eurboth`). Say it in `payment.message` or warn.
3. A house number typed into the street passes (`h/streetnum`). The guidelines tolerate it "for the time being" (4.3.1, note 2) and advise against it. A gentle warning where the street ends in a number and `building_number` is blank would help, sparing "Postfach 12" and "Case postale 12".
4. The hyphenated IBAN `CH49-0000-…` (`h/hyph`) is called mistyped with wrong check digits, which is untrue. Drop hyphens.
5. `words.typ` says Annex C's words "are not to be reworded" and then prints "À détacher"; Annex C and the style guide print "A détacher". The accent is better French. Keep it, and say so in the comment.
6. In `maximal` the band's four small lines end on its lower edge, and the web address breaks as "www.lumenandpine. / example". Move contacts out when four lines are needed, or give the band 3 mm.
7. The example is a Geneva Sàrl that writes MWST after its number, on an English page. A Geneva firm writes TVA. The `maximal` fixture is a German invoice with English line items; the longest German words would test the column better.
8. The VAT table's sum row has no label ("11'560.00 911.06"), as noted on `eu_invoice`.
9. The kit's README says to pass a slip to `items-table`; the plate floats it with `place` (line 213). It works. Record the reason in the brief, or a sibling's author will copy the wrong one.

## What I checked and found right

- **Measures.** Slip 210 × 105 mm at the page's foot, division at 62 mm. Titles 11 pt bold at 5 and 67 mm. Headings and values 8/10 pt and 6/8 pt, lines 11 and 9 pt apart as in the style guide's example. Code 67.0 to 113.0 by 17.0 to 63.0 mm. Cross 6 mm black in 7 mm white, arms 3.9 by 1.15 mm (drawn 1.17). Corner marks 3 mm at 0.75 pt round 52 × 20, 30 × 10, 65 × 25 and 40 × 15 mm. Liberation Sans, black. `measure.py` passes on the five fixtures I gave it. The empty amount box standing under its heading follows the style guide's page 7.
- **Codes.** All seven fixtures with a slip and some 40 documents of my own, at 200 ppi: 31 lines, level M. `NON`, `SCOR` and `QRR` paired with the right IBAN; QR-IBAN refused in EUR, without a reference, and with the wrong kind; small letters, no-break and narrow spaces in the IBAN accepted; blank amount, blank payer, incomplete payer, Polish and Turkish letters, addresses in DE, GB, US and PL right; Greek refused with a clear message; a 72-character name refused.
- **Sums**, recomputed in decimal: example 11'100.00 + 460.00 + 899.10 + 11.96 = 12'471.06; `german` 7'388.09 less 2'000 = 5'388.09; `credit` 135.12; `h/huge` 877'230'001.03.
- **Rows.** 1 to 40 in three shapes, 120 documents: no overlap, no row split, no total without a row.
- **VAT Act, Article 26** (read as a summary of an English translation): seller, number, customer, date or period of supply, nature, price, rate and tax all have a place. The number, description and customer can be missing without a warning (Should 4).
- **Family.** Plainly a sibling of `invoice` and `eu_invoice`, with a reason of its own: address, totals and payee share the line at 118 mm down the whole sheet. That is a fine idea, and it shows.
- **Provenance.** Reads complete. I could not compare the fonts with the upstream release: the download failed.

## Not checked

No phone, printer or envelope was used, nor SIX's validation portal. A Swiss envelope maker's data sheet (myelco.ch) turned up in a search; my attempt to open it was blocked by the session's permission check, and I left it. The payment group of the form was collapsed in the screenshot, so I read its order and help from the schema only.

## Renders looked at

`example` (200 ppi, and in the form), `blank`, `minimal`, `maximal` 1 to 4, `german` 1 and 2, `french`, `italian`, `open-amount`, `credit`, `unusable`; `h/paid`, `h/longname`, `h/gb`, `h/de`, `h/it`, `h/eurlong`, `h/huge`, `h/disc4` page 1, `h/rev`, `h/cp`, `h/uk`, `h/adv`, `h/s-detail-27` page 2; the Word file of the example, pages 1 and 2; the form; `eu_invoice` and `invoice` examples; style guide pages 7 and 16.
