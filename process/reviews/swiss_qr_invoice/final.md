# swiss_qr_invoice 0.1.0: final review

**Must fix 0, Should fix 2, Polish 6.** Documents named `p/…`, `ord`, `awk`, `awk2` are in `/home/user/scratch/final/swiss_qr_invoice/`.

## Must fix

None.

## Should fix

1. **A German postal code that begins with 0 loses it, on the page and in the code, in silence.** `p/de`, `awk`: `postal_code: 01067` in a document file is read as a number, so the letter goes to "1067 Dresden" and the code holds `1067 / Dresden / DE`. No warning, and `quillmark check` says pass. The form is not affected; a developer or a model writing the file is, and Leipzig and Dresden are ordinary customers. The plate already checks four digits for CH and LI. Check five for DE, FR and IT as well, and add to the help: "In a document file, put a code that begins with 0 in quotes."
2. **The references are out of date.** `npm run references -- swiss_qr_invoice` says `MOVED`, twice in a row, after the billing kit's changes of today. In `paid` five lines ("Entièrement payé" and the two facts under it) stand 3 pt lower, and in `maximal` the long customer's reference now breaks at its hyphen, "…/0010-HL- / 2291-ABCDE", and no longer inside "2291". I saw both pages only as they were before that change; by its words the second break is better. Look at both once the kit is settled, then update the references.

## Polish

1. The last column's heading "IMPORTO IVA ESCL." overhangs the right margin and the rule by about 0.5 mm in every Italian document (`awk`, fixture `italian`). It comes from the kit's label, as "UST." does in `eu_invoice`.
2. `p/eur400`: an invoice in EUR for 5'974.69 is told "A VAT invoice of more than CHF 400 names the customer." The limit is compared with euros as if they were francs. Close enough to be useful, but the sentence should not name an amount the plate did not compare.
3. The page that holds only the slip prints no page number, while the page before it says "Seite 1 von 2" (`german`, `maximal`). The running head has room for it.
4. A letter abroad names the sender's country in the band and not in the return line above the address (`awk`, `french`), which is the one the post reads.
5. `items.rate`: French heads the column "Prix unitaire HT"; German, English and Italian say only "Einzelpreis", "Unit price" and "Prezzo unitario" beside an amount "excl. VAT". Say it in all four or in none.
6. "Total TTC" heads a total where every rate is 0 (`french`), so nothing is included. `eu_invoice` treats 0 the same way.

## What I checked and found right

- **The code.** I decoded it from my own renders at 200 and 300 ppi with ZXing. Every one holds the 31 lines the document asks for: the example (`QRR`, 12471.06), the eight fixtures with a slip, and my two documents (a joiner in Frutigen, `NON`; a consortium in Val Müstair billing 9'393'136.29 EUR to Dresden, `SCOR`). OpenCV agrees wherever it reads; it returned nothing for the example at 200 ppi. Curly quotes and the en dash in a house number become the keyboard's on slip and code alike.
- **Refusals.** Cyrillic in the seller's name and the customer's, and an emoji in the message, are each named at the right field and print no slip (`awk2`). A 27-digit reference typed without quotes is refused with a clear message (`p/qrref`).
- **Against SIX's guidelines 2.4**, the copy whose checksum the brief gives: character set (4.1.1), postal code without a country, amounts from 0.01 to 999 999 999.99, QR-IBAN for CHF only, bank numbers 30000 to 31999. The checksums of the guidelines, the style guide and the euro factsheet match.
- **Sums.** Example, ten fixtures and my documents recomputed in decimals, all right, with four rates and a discount of 12.5 % over 19 rows. Due dates right.
- **Page.** Example, blank and every fixture page looked at, on both window sides: nothing overlaps the slip or is clipped. The text copies out as typed.
- **Word** (through LibreOffice): one page, everything in place.
- **Papers.** Provenance complete; both fonts shipped are used; the catalogue's words are true.
- **Gate.** `check` passes with the notes the brief records.
- **Round 1.** Nothing it lists has come back.

Unchecked: the slip's millimetres, since `measure.py` needs a package this machine's Python lacks and I did not rebuild it; the VAT rates and the CHF 400 limit; the native reading of German, French and Italian; SIX's validation portal; a scan from paper; a real envelope.

## Family

The comparison with `eu_invoice` stands in that quill's `final.md`. In short, this plate is the more careful of the two, and four of its behaviours should be copied there.

## For the page-design review

- On a page that holds only the slip, the upper two thirds are blank but for the running head.
- An unregistered seller's page (`minimal`) sets a heavy rule over the total straight after the last row's hairline, with nothing between.
