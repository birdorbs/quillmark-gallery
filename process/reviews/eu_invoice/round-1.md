# eu_invoice 0.1.0: critic review, round 1

## Verdict

Close, but not ready. The arithmetic is right everywhere I tried it, every payment code decodes to exactly the payload the document asks for, and the address and folds sit where DIN 5008 form B wants them. The page is handsome and calm. What fails is at the edges of what it claims. A margin-scheme invoice states two things that are untrue. The payment code's white border is invaded by its own label. The quill promises "the details Article 226 asks for", yet it lets an invoice go out with no number, no customer and no seller's name without a word. A freelancer has no way to bill a client outside the EU, and typing 0 % for an exempt sale drops the mention the law asks for. The German and French prescribed mentions are right; several of the ordinary words around them are not what a bookkeeper there would write.

Counts: **Must fix 2, Should fix 9, Polish 8.**

## Must fix

1. **A margin-scheme item prints a false price basis and a false taxable amount.** `h/margin`: a used grinder sold at €480 prints "Unit price excl. VAT €480.00", "Amount excl. VAT €480.00" and "Taxable amount €480.00". The schema asks for "the price as sold", which contains the VAT on the margin, and the taxable amount in these schemes is the margin, not the price. So four of the eight treatments print a wrong figure under a legal heading. Article 325 only forbids showing the VAT separately. Suggestion: keep these items out of the VAT table and say so in their mention line, for example "Margin scheme – Second-hand goods (price includes any VAT)". When every item is in a margin scheme, head the columns "Unit price" and "Amount" and drop the VAT table. In a mixed invoice, name the price basis in the footnote.
2. **The code's quiet zone is not clear.** `plate.typ`, end of file, pulls the code up by its border so its dark squares sit under the label. The label "Scan to pay" is 2.07 to 2.16 mm above the squares, measured at 600 dpi. The example is a version 5 code with modules of 0.71 mm, so four modules are 2.85 mm and only about three are clear. German and reverse-charge are the same; French (version 6) is short too; only the version 9 code of `maximal` nearly has its four. The brief says four modules are white on every side, and ISO/IEC 18004 asks for them. ZXing copes, but cheap scanner apps are why the rule exists. Keep the alignment on the left and right, and give the label the border's height above the squares.

## Should fix

1. **Article 226's missing particulars pass in silence.** The plate warns for the two VAT numbers, a rate and the supply date only. `h/missing` has no invoice number, no customer, and no seller's name or address, and renders without a warning (points 2 and 5). `h/nocust`, a customer with no address, is silent too. Extend the block "What the directive asks for and the writer has left out" to `number`, `from.name`, `from.address`, `bill_to.name` and `bill_to.address`, under the same `itemised` guard. An item with no description (point 6) belongs there as well.
2. **No treatment for a supply outside the scope of EU VAT.** A designer in Lyon billing a client in Boston is the everyday case, and none of the eight choices fits. `exempt` prints "Exempt from VAT", which is a different thing. Add `outside_scope`, worded for instance "Not subject to VAT in [the seller's country]" / "Nicht im Inland steuerbare Leistung" / "TVA non applicable", followed by the typed provision.
3. **Zero per cent is a trap.** The help says "Type 0 for a zero rate". An exporter will type 0, fill `exemption_reference` with Article 146, and get a page that says 0% and nothing else: the reference is dropped without a warning (`h/exref_unused`), and point 11 is unmet. Say in the help that a sale free of VAT because it is exempt or exported takes the treatment `exempt`. Warn at `exemption_reference` when it is filled and no item is exempt.
4. **The freelancer below the VAT threshold gets a poor deal.** `h/freelancer` (exempt, § 19 UStG, no VAT number) warns "A VAT invoice states the seller's VAT number", although many such sellers have none and national rules let them give a tax number instead (from memory, not checked). In German that number can only go into `registration`, at the foot. In France the customary phrase for such a business, "TVA non applicable, art. 293 B du CGI", cannot be printed; the page insists on "Exonéré de TVA, …". Do not warn when every item is `exempt`; say in `from.tax_id` what to do without a VAT number; let the wording from item 2 cover the French case.
5. **Impossible supply dates print unremarked.** A range that runs backwards prints "20 Apr 2026 – 2 Apr 2026" (`h/reversed`). A supply "completed" on 1 May 2027 on an invoice of 8 April 2026 prints as fact (`h/future`), and so does an advance "received" after the invoice date (`h/adv_future`). Warn at the field for each. An advance payment with no date received drops the fact altogether (`h/adv_none`), so the page no longer says that it bills an advance. Print the label "Advance payment", or a line in the VAT block.
6. **The discount does not match its own percentage, and the page does not say why.** Four rates of €10.10 each with 5% off print "Subtotal €40.40, Discount (5%) −€2.04"; 5% of 40.40 is €2.02 (`h/disc4`). Rounding per rate is defensible, and the brief explains it, but the customer sees only the page. The printed rounding note covers VAT alone. Extend it when there is a discount and more than one rate ("The discount and the VAT are worked out for each rate and rounded once"), or spread the rounded discount over the rates by largest remainder. The second needs no words.
7. **The German is correct but not idiomatic.** The mentions are right. These are not what a German bookkeeper writes:
   - `MwSt-IdNr.`: every German invoice says **USt-IdNr.** (the law's word is Umsatzsteuer-Identifikationsnummer). This is the one that looks foreign at first glance, since it stands in the masthead. In capitals it becomes "IHRE MWST-IDNR.".
   - `MwSt`: the abbreviation takes a full stop, **MwSt.**; a business invoice more often says **USt.** Use one throughout.
   - `Preis je Einheit ohne MwSt` and `Betrag ohne MwSt`: **Einzelpreis (netto)** and **Gesamt (netto)**. Shorter too, which frees the two-line heading.
   - `Ausstellungsdatum`: the statute's word, but the label is **Rechnungsdatum**.
   - `Satz`: alone it means "sentence" or "set"; **Steuersatz** or **USt.-Satz**.
   - `Verkäufer`: wrong for a designer or a translator; **Rechnungssteller**, or **Leistungserbringer**. Under self-billing the first is wrong too, so prefer the second.
   - `QR-Zahlung`: **Per QR-Code zahlen**. `Anzahlung erhalten` over a date: **Anzahlung erhalten am**. `Steuervertreter`: the directive's word; in practice **Fiskalvertreter**.
   - `Besteuerung nach vereinnahmten Entgelten` is the directive's term. Germany makes a mention for cash-basis sellers compulsory from 1 January 2028 ([IHK Hagen](https://www.ihk.de/hagen/standortpolitik/steuer-und-finanzpolitik/aktuelles-aus-der-kammerarbeit/vorsteuerabzuges-bei-rechnungen-von-ist-versteuerern-6209846)). I recall its wording as "Versteuerung nach vereinnahmten Entgelten" but could not read it. Check it, and add the date to the brief's "Coming changes".
8. **So is the French.** Mentions right; these are odd:
   - `Prix unitaire hors TVA`, `Montant hors TVA`: **Prix unitaire HT**, **Montant HT**. HT is universal, and shorter.
   - `Total`: **Total TTC**. A French reader looks for it.
   - `Vendeur`: **Émetteur** or **Prestataire** for a studio.
   - `Conditions`: **Délai de paiement**. `30 jours net` then reads **30 jours**.
   - `Acompte reçu` over a date: **Acompte reçu le**. `Montant TVA`: **Montant de la TVA**. `Paiement QR`: **Payer par QR code**. `Numéro de TVA`: **N° TVA intracommunautaire**.
   - `arrondie … au plus proche` lacks its noun: **au centime le plus proche** (or "à l'unité la plus proche" for JPY).
9. **A long but ordinary letterhead breaks a four-line invoice in two.** `h/longaddr`: a two-line seller's name and a five-line address give a foot tall enough to send the last item, the totals and the foot to page 2, leaving the lower half of page 1 white. With short addresses, one-line items and one rate, ten fit and eleven split, and `every-treatment` leaves a third of its first page empty with one row carried over. The kit binds the last row, the totals and the foot together. That is frozen, but the quill can shorten what it binds: do not repeat the seller's name in both columns when it is also the account holder's, and give the foot's first column more than 5fr of the room. State the capacity in the brief.

## Polish

1. `Quote: LP-2026-014` reads, on a page of prices, as the number of a quotation. "Payment reference: LP-2026-014".
2. "Net 30" is American trade shorthand. An English-language invoice in Europe says "30 days".
3. The return line at its longest ends exactly on the window's edge: 105.0 mm in `maximal` and `h/longaddr`. A sheet slides a few millimetres in its envelope. Leave 3 to 5 mm on the right as on the left.
4. The VAT table's sum row has no label: "€13,880.00 €2,582.00" floats under the rates. Label it "Total" in small type. In the rate column "–¹" makes the reader hunt for a tiny raised figure; "Exempt¹" or "Reverse charge¹" would answer on the spot where it fits.
5. The facts line under the window does not use the page's grid. "Your reference" stands 142 mm across in the example and moves with what is blank, while the amount due, the VAT table and the total share 111 mm. Put the third fact on 111 mm.
6. A row with `vat_rate: 19` and `reverse_charge` drops the 19 in silence (`h/rc_novat`). The help says so; a warning would catch the slip.
7. "Gutschrift" and "Besteuerung nach vereinnahmten Entgelten" print under the heading "Mehrwertsteuer (MwSt)". Self-billing is not about VAT; it says who wrote the page. It belongs near the title or the seller. The sample name "… e.G" should be "eG".
8. In the foot of `maximal`, the e-mail and web addresses break mid-word: "exam/ple", "rechnung/en". Break after "@", "." and "/" first.

## Article 226, point by point

| Point | On the page | Result |
| --- | --- | --- |
| 1 date of issue | always | sound |
| 2 number | where typed | no warning when blank (Should 1) |
| 3 seller's VAT number | masthead | warned |
| 4 customer's VAT number | facts line | warned for reverse charge and intra-Community; tested |
| 5 names and addresses | window and foot | no warning when blank (Should 1) |
| 6 quantity and nature | table | sound; a blank description passes |
| 7 date of supply or advance | facts line | prints; not checked against anything (Should 5) |
| 7a cash accounting | mention | sound in all three languages |
| 8 taxable amount per rate, unit price, discounts | table and VAT table | sound, but untrue for margin schemes (Must 1) |
| 9, 10 rate and VAT amount | VAT table | sound |
| 10a self-billing | mention | sound |
| 11 exemption | mention | sound through `exempt`; lost through 0% (Should 3) |
| 11a reverse charge | mention | sound |
| 12 new means of transport | typed in `detail` | acceptable, but neither the help of `detail` nor of `intra_community_supply` says so |
| 13, 14 margin schemes | mention | words right, figures wrong (Must 1) |
| 15 tax representative | block | sound; a name without a VAT number is not warned about |
| Art. 230 national currency | row under the total | sound: 120.00 × 11.2345 = 1,348.14. Prints "VAT in EUR €0.00" on a reverse charge, harmless |

Read against the [NWB consolidated text](https://datenbank.nwb.de/Dokument/452295_226); [Article 325](https://datenbank.nwb.de/Dokument/452295_325) for margin schemes.

## Arithmetic, recomputed in decimals

All seven fixtures and 32 documents of my own agree to the cent: line amounts, subtotal, discount, base, VAT of each rate, total and balance. That includes halves (0.335 × 3 = 1.01, 1.005 → 1.01), four rates with a discount, a deposit larger than its rate's items, a negative quantity with a discount, zero rates and nine-figure sums. Amounts due: `german` 6,417.30; `french` 7,871.21; `maximal` 85,901.54; `every-treatment` 5,139.00; `other-currency` −507.40. At the bounds of the schema (a thousand million at a thousand million each) the sum loses its last digits, as floats must; no real invoice gets there.

## The payment code

ZXing at 110 ppi read every code expected, and each matched a payload built separately, line for line, over the fixtures and my own documents. None printed for a credit, another currency, or a British account without a BIC. With no invoice number the payload rightly ends at the amount. A BIC typed with spaces is cleaned.

EPC069-12 **version 3.0 can be read**, though the brief says it was not: the EPC's own [PDF](https://europeanpaymentscouncil.eu/sites/default/files/kb/file/2022-09/EPC069-12%20v3.0%20Quick%20Response%20Code%20-%20Guidelines%20to%20Enable%20the%20Data%20Capture%20for%20the%20Initiation%20of%20an%20SCT_0.pdf) answered through the fetch service. As summarised there it agrees with the plate on the order of lines, version 002, the BIC rule outside the EEA, 70 characters, 0.01 to 999,999,999.99, level M, version 13, 331 bytes, and no separator after the last element. It also asks that the same data stand in plain text beside the code, which they do. Update the brief.

## The window, in mm from the paper's edges

Window 20 to 105 across, 45 to 90 down.

| Page | Return line | Address | Verdict |
| --- | --- | --- | --- |
| example | 25.0–83.2, 46.5–49.5 | 25.0–65.9, 61.9–78.5 | good |
| `maximal`, 7 lines | 25.0–105.0, 46.6–51.9 | 25.0–101.2, 62.0–86.8 | fits; see Polish 3 |
| `h/longaddr`, 10 lines | 25.0–105.0, 46.7–51.1 | to 91.3; "DEUTSCHLAND" is cut | warned |
| `h/longaddr2`, 11 lines | | the last two lines are cut or below | warned |

Fold marks at 105 and 210 and the punch mark at 148.5 measure true. The amount due starts at 111.3, so 6 mm clear of the window; a sheet that slides that far would show it.

## The freelancer at the kitchen table

The form opens well: number, date, supply, terms, items. Then it asks for the exemption provision, "Issued by the customer" and "Cash accounting" before the customer and the seller, whose panels "From" and "Payment" are folded away below. Someone who fills what they see prints an invoice with no seller, no account and no warning; Should 1 cures the worst of it. The table's last column offers "Margin collectors items" beside "Exempt"; its help should lead with the two or three most people need. Nothing says that an invoice with no IBAN tells the customer nowhere to pay. The app's heading reads "Eu invoice", from the quill's name; that is the site's to fix.

## What is right

The design is a true sibling of the invoice: one left edge at 111 mm for headline, VAT table and total, and a page that still reads in grey. `npm run check -- eu_invoice` passes with only the notes the brief records. The blank is sound. The description is honest about not being an e-invoice. The Word file is as the brief says, unfit for a window; its return line falls between the name and the VAT number. The plate reads top to bottom, and no comment is wasted.

## Renders looked at

Under `/home/user/scratch/eu_invoice/critic/`.

- `r/`: the example at 110 and 200 ppi, the blank, all seven fixtures and every page, the Word file through LibreOffice, `form-full.png`
- `h/`, looked at: `disc4`, `negative`, `credit`, `rc_novat`, `margin`, `freelancer`, `longaddr`, `longaddr2`, `huge`, `noname`, `nat_rc`, `body`, `eleven`, `adv_none`, `future`, `reversed`; `win.png` for the window laid over three pages
- `h/`, measured by script only: `halves`, `rebate_disc`, `onlyfrom`, `adv_future`, `two_exempt`, `nat_disc`, `selfbill`, `twenty`, `nine`, `ten`, `hugeplain`, `gbbic`, `nonum`, `pastebic`, `missing`, `nocust`, `exref_unused`

Not done: a scan from paper or with a banking app, a real envelope, Word proper, and a logo. DIN 5008 itself was not read. Idiom in German and French is my judgment as a reader of both, not a native accountant's sign-off.
