# EU invoice

## The document's job

A seller in the European Union asks a customer to pay, on a page that also serves both sides as the evidence for VAT. The seller or their bookkeeper fills it in. The customer's accounts desk reads who, how much and by when; a tax inspector reads the rest. The page is posted in a window envelope or sent as a PDF, and is paid by scanning a code.

It is a printed invoice. It holds no structured data and is neither an EN 16931 invoice nor a ZUGFeRD or Factur-X file, which some member states require between businesses. `quill.description` and `main.description` say so. Nobody should read this quill as tax advice: it prints what the directive lists, and a member state can regulate matters the directive leaves to it.

## What governs it

Article 226 of Council Directive 2006/112/EC, point by point.

| Point | Requires | Where |
| --- | --- | --- |
| 1 | Date of issue | `issued`; warned about when blank |
| 2 | A sequential number that identifies the invoice | `number`. The quill cannot see the sequence, so the description asks for it. Warned about when blank. |
| 3 | The seller's VAT number | `from.tax_id`; its absence is warned about, except where every item is `exempt`, `small_business` or `outside_scope`, whose seller may have none |
| 4 | The customer's VAT number, where they owe the VAT or the supply is an intra-Community one | `bill_to.tax_id`; warned about where an item is `reverse_charge` or `intra_community_supply` and it is blank |
| 5 | Full names and addresses of both | `from`, `bill_to`; a blank name or address is warned about |
| 6 | Quantity and nature of the goods, extent and nature of the services | `items`: `description`, `detail`, `quantity`; an item with no description is warned about |
| 7 | Date the supply was made or completed, or a payment on account arrived, where it differs from the date of issue | `supply`: the invoice's date, a day or a period, or an advance payment. A date prints in every case but an advance not yet received, which prints "Advance payment". A period that runs backwards and a day after the invoice date are warned about. |
| 7a | "Cash accounting" | `cash_accounting` |
| 8 | Taxable amount per rate or exemption, unit price without VAT, discounts not in the price | Computed per rate; `items.rate` under "Unit price excl. VAT"; `discount_rate`, or a row with a negative price |
| 9 | The rate | `items.vat_rate` |
| 10 | The VAT amount, except under an arrangement that excludes it | Computed per rate; a dash for untaxed items |
| 10a | "Self-billing" | `self_billed`, printed under the invoice's number, since it says who wrote the page |
| 11 | For an exemption, the provision or another indication that the supply is exempt | `vat_treatment: exempt` or `small_business` prints its mention and `exemption_reference`; `intra_community_supply` prints Article 138 itself |
| 11a | "Reverse charge" | `vat_treatment: reverse_charge` |
| 12 | The particulars of a new means of transport | `items.detail`, typed by the writer; no field of its own. The help of `vat_treatment` says so. |
| 13, 14 | The margin schemes' four mentions | Not offered; see below |
| 15 | The tax representative's VAT number, name and address | `tax_representative`; where one of the three is typed, a blank one of the others is warned about |
| Art. 230 | VAT in the member state's currency where the invoice is in another | `national_vat`, a currency and a rate; the plate computes the amount, and either without the other is warned about |

An advance that has arrived with `amount_paid` still 0 is warned about too, since the page would ask for all of it again, and so are terms that give no due date.

These warnings begin once there is an item to bill, so the blank and a stored letterhead stay quiet.

**No margin schemes.** Under Articles 312 to 325 the VAT lies on the seller's margin, inside the price, and the invoice may not state it separately. This page heads its prices "excl. VAT" and sums a taxable amount, both untrue of such an item, and one page cannot say both things clearly. `main.description` sends those sellers elsewhere.

**Two cases the directive's list does not name.** `outside_scope` is a supply that takes place outside the EU, such as design work for a client in Boston. `small_business` is a seller below the national threshold, an ordinary case with its own words: Germany asks for a note that the exemption for small businesses applies ([§ 34a UStDV](https://www.gesetze-im-internet.de/ustdv_1980/__34a.html), which also takes a tax number in place of a VAT number), France for "TVA non applicable, art. 293 B du CGI". A tax number goes in `from.registration`.

Coming changes from Directive (EU) 2025/516: point 7a refers to a renumbered Article 66 from 1 January 2027 (the mention stays); point 4 gains an exception from 1 July 2028; from 1 July 2030 there is a "triangular transaction" mention (11a), the number of the invoice a corrective one corrects (16) and the seller's account (17). In Germany, sellers who account for VAT on payment must say so on their invoices from 1 January 2028 (§ 14(4) no. 6a UStG, reported by the chambers in [Hagen](https://www.ihk.de/hagen/standortpolitik/steuer-und-finanzpolitik/aktuelles-aus-der-kammerarbeit/vorsteuerabzuges-bei-rechnungen-von-ist-versteuerern-6209846) and [Schwaben](https://www.ihk.de/schwaben/produktmarken/recht-und-steuern/steuerrecht/ist-versteuerung-und-vorsteuerabzug-7129976)). The statute's words were not read, so the page keeps the directive's term, "Besteuerung nach vereinnahmten Entgelten"; check them before that date. `provenance.yaml` therefore says `recheck: quarterly`. Directive (EU) 2026/2653 of 30 November 2026 is the newest amendment; the title the Spanish official gazette gives it concerns the optional reverse charge and the quick reaction mechanism, not invoice content. Its text was not read.

### What was read, and what was not

EUR-Lex, the Publications Office and at first the European Payments Council's site refuse connections from the machine this was built on. The copies used, all on 2026-12-24, were read through a fetch service that reports a page's content instead of handing over its file, so there is no checksum, and the table above paraphrases:

| Subject | Copy | Standing |
| --- | --- | --- |
| Article 226 in English, as amended to 18 July 2025, with later versions in footnotes | [NWB database](https://datenbank.nwb.de/Dokument/452295_226) | A legal publisher's consolidated text |
| Articles 226 and 230 | [legislation.gov.uk](https://www.legislation.gov.uk/eudr/2006/112/article/226), frozen at 31 December 2020 | Official, UK |
| Article 230, as amended to 30 November 2026 | [NWB database](https://datenbank.nwb.de/Dokument/452295_230/) | Legal publisher |
| The German mentions, and the German words for the headings | [lxgesetze.de](https://lxgesetze.de/mwstrl/226), checked against [§ 14a UStG](https://www.gesetze-im-internet.de/ustg_1980/__14a.html), which prescribes the reverse-charge and margin-scheme ones in the same words | Republisher; official, Germany |
| Self-billing, reverse charge and margin schemes in English, German and French | [Letter of the German finance ministry, 25 October 2013](https://www.ihk-muenchen.de/ihk/documents/Recht-Steuern/Steuerrecht/Neuer-Ordner/bmf-schreiben-vom-25.-oktober-2013.pdf) | Official text on a chamber of commerce's site |
| The French mentions | [BOFiP](https://bofip.impots.gouv.fr/export/pdf/319741); "Comptabilité de caisse" from [Guichet.lu](https://guichet.public.lu/fr/entreprises/gestion-juridique-comptabilite/facturation/encaissement/facture.html) | Official, France and Luxembourg |
| The payment code | [EPC069-12, version 2.1](https://bugs.launchpad.net/qr-tools/+bug/1946113/+attachment/5531293/+files/EPC069-12%20v2.1%20Quick%20Response%20Code%20-%20Guidelines%20to%20Enable%20the%20Data%20Capture%20for%20the%20Initiation%20of%20a%20SCT.pdf), the EPC's document attached to a public bug report | The [version 3.0](https://europeanpaymentscouncil.eu/sites/default/files/kb/file/2022-09/EPC069-12%20v3.0%20Quick%20Response%20Code%20-%20Guidelines%20to%20Enable%20the%20Data%20Capture%20for%20the%20Initiation%20of%20an%20SCT_0.pdf) of September 2022 was read since, as a fetch service summarises it: the same lines, limits and BIC rule, and it supposes the payment's data in plain text on the same page, as they are here. |
| The code's size on an invoice | [Febelfin's guide](https://febelfin.be/media/pages/publicaties/2023/febelfin-standaarden-voor-online-bankieren/93f44d7850-1744012292/febelfin-ig-qroninvoice.pdf) (Belgium): at least 2 × 2 cm | The banks' own federation |
| The window and the folds | The billing kit's DIN 5008 form B measures; folds at 105 and 210 mm from the manual of LaTeX's `dinbrief`; address and window rules from [Deutsche Post](https://www.deutschepost.de/dam/dpag/images/P_p/printmailing/downloads/dp-automationsfaehige-briefsendungen-2024.pdf) | DIN 5008 itself is sold, and was not read |

The French directive text itself was not read. The words outside the mentions are the ones a bookkeeper uses, not the directive's: "USt-IdNr.", "Einzelpreis (netto)", "Nettobetrag"; "Prix unitaire HT", "Base HT", "Total TTC". "Total TTC" gives way to "Total" where no item carries a rate. "Leistungserbringer" and "Fournisseur" name the seller, since both stay true of goods, of services and of an invoice the customer writes. No native accountant has read them.

## Fields

Shared fields keep the invoice's keys, order and descriptions. Those that differ or are new:

| Field | Type | Why |
| --- | --- | --- |
| `supply` | enum with variants, default `on_invoice_date` | Three different facts share one place on the page. A choice says which; a lone date could not tell "the same day" from "forgotten". |
| `items.vat_rate` | `number?` | Zero is a real rate, so a blank must be told from it. A taxable item with none is warned about, and prints none. |
| `items.vat_treatment` | enum, default `taxable` | One invoice can mix taxed, exempt and reverse-charged items. The writer picks the case and the page prints the prescribed words, so nobody types them. A rate typed beside a treatment that ignores it is warned about. |
| `discount_rate` | number | Taken off each rate's items alike, so each taxable amount is right. |
| `amount_paid` | number | Includes VAT, and is bounded at a thousand million, as a price is. A deposit already invoiced with VAT is a negative item at its own rate, as the description says, or its VAT would be charged twice. |
| `exemption_reference` | text | Titled "Reason for no VAT". One for the invoice, printed after the first of `exempt`, `small_business` and `outside_scope` on the page, since one provision cannot carry two cases; a second goes in `items.detail`. Warned about when no item uses it, which catches the exporter who typed a rate of 0. |
| `language` | enum | Switches the words, the dates and the number style together. |
| `from.tax_id`, `bill_to.tax_id` | text | The shared key. Unlike the invoice's, the page prints the label, since it changes with the language. |
| `from.registration` | text, lines | National company law often asks for the register on business letters. |
| `payment` | object | The invoice's free `payment_details` cannot fill a code. |
| `payment.account_holder` | text, max 70 | Only where the account is not in the seller's name. 70 is the code's limit, and `from.name` has it too. |

There is no `paper`: the page's size is its format, A4 for a DIN envelope. There is no `status`: nothing owed prints no code and no account to pay into, a bill paid to the cent says "Paid in full" under the invoice's number. The nineteen currencies are the kit's list, so CZK, HUF and RON can state the national VAT but not price the invoice.

### Languages

It is clean, so all three are offered. `words.typ` is one table with a column of terms for each language, and the plate never branches on the language. Typst prints month names in English only, so German and French dates are numeric.

### Letters

Figtree covers the Latin alphabet of every official language of the Union that uses it, and no other alphabet. A Bulgarian name prints as empty boxes. Greek prints in part, in the engine's fallback face, and as boxes elsewhere. The engine warns of every box, and `quill.description` and `main.description` say it beforehand.

## Computation and rounding

Quantity × unit price, rounded; summed for each rate; less the discount, rounded; VAT on that, rounded once for each rate. All to the currency's minor unit, half away from zero. The page states the rule beside the totals, and says so of the discount too where there are several rates, since the parts can differ by a cent from the percentage of the whole. The directive prescribes none; a sum of VAT rounded line by line can differ by a cent. `sums-by-rate` in the kit does it.

## The payment code

Version 002, UTF-8, `SCT`, with the BIC, the payee, the IBAN, `EUR` and the amount to two places, and the invoice's number as unstructured text; purpose and structured reference empty, line feeds, nothing after the last line. Error correction M. It is 32 mm wide with a white border of four modules on every side (ISO/IEC 18004, through the cards kit), its label standing above that border; measured at 300 ppi, at least 4.4 modules are clear over versions 5, 6 and 9. EPC069-12 asks for neither a size nor a border. The largest code it allows, version 13, would still print modules of 0.42 mm.

No code prints, and the field is warned, where the IBAN's check digits or its country's length are wrong, its country is outside SEPA, the BIC is malformed, or the BIC is missing for a country outside the European Economic Area. No code prints either, without a warning, where there is nothing to pay in this way: no IBAN, a currency other than the euro, an amount under 0.01 or over 999,999,999.99, or no payee's name. A name over 70 characters gets the engine's own warning.

The SEPA countries are 41, plus an entry for Gibraltar; lengths are from the IBAN registry as `python-stdnum`'s data holds it. The list changes when a country joins.

Proof, by two decoders (ZXing and OpenCV) over PNGs at 150 and 300 ppi, against a payload built separately from the document: the German, French, reverse-charge and maximal fixtures; a 70-character name full of umlauts, ñ, ø, Ł and €; the longest name, number and BIC in two-byte letters (251 bytes, version 11); the least and the greatest amount; a Swiss account with its BIC. ZXing read every one, line for line. OpenCV read all but the 70-character name at 150 ppi, which it read at 300. Fifteen documents that must print no code print none. The scripts are in the working scratch folder, not the repository. No code was scanned from paper or with a banking app.

## Design

The billing kit's page, made to travel. The address and the return line sit in the window. Opposite stands the block of facts a German business letter carries there: the invoice's date, the date of supply, the customer's reference and VAT number, the terms, the due date, and last the amount due. The table's last three columns are the totals' width, so that block, the VAT table and the totals share one left edge. Text runs between two equal margins of 25 mm, the left one set by the window. The seller, the account and the code follow the totals.

An untaxed item prints a dash and a raised number; the VAT table spells the case out beside that number, and the mention carries it again, so a page that mixes cases still says which item is which. The dark squares of the code, not its white border, line up with its label and with the right margin, and the label is set to their width.

Measured from the PDF: address from 25 mm across and 62 mm down, in a window that spans 20 to 105 mm and 45 to 90 mm; return line from 46.5 mm; folds at 105 and 210 mm, punch mark at 148.5. The kit's window is narrowed by 4 mm, so an address and the return line end 101 mm across, clear of the edge when the sheet slides.

A period of supply within one year names the year once, "19 Jan – 13 Feb 2026". The VAT table lists its rates from the highest down, then the untaxed supplies.

"Unit price excl. VAT" takes two lines at the head of its column. Point 8 asks for that price without VAT, so the heading says so.

**Capacity.** With one rate and a short letterhead, twelve one-line items fit on one page; eight with a second line. The table, the kit's rule, keeps the last item with the totals and the foot. So the foot is kept low: the account holder prints only where it is not the seller, and a long letterhead hands its e-mail address and telephone number to the payment's column, under "Questions". Four two-line items with a seven-line letterhead, a discount and three rates fit with room to spare.

A long seller's name takes two lines at the head, and a long return address takes two lines, or three where it would print under 6 pt. An address of more than about seven lines is scaled by the kit, which warns when even that is too little.

The blank is a **document**: the word, the date and the fold marks, which belong to the sheet.

## What Word cannot hold

- `docx::rasterized`: the code is a picture.
- `docx::font_weight_flattened`: medium weight prints regular.
- Through LibreOffice the letterhead, the return line and the address stand in their places. Word itself has not been tried, so post the PDF.

## Fields no click reaches

In the example `discount_rate`, `amount_paid`, `self_billed` and `cash_accounting` print nothing at their defaults, and `language` prints as every word on the page. Each of the others is reached where it prints.

## Showcase

`showcase.md` is the example with its organisation's logo, which an example document cannot hold.

## Fixtures

`minimal`; `maximal` (German, 40 items over four pages, a 70-character name, everything filled); `german` (a discount, two rates and an exemption); `long-letterhead` (the same with a tall foot, one page); `french` (cash accounting); `reverse-charge`; `outside-scope` (a French studio, a client in Boston, an advance not yet received); `small-business` (French, no VAT number and no warning); `every-treatment` (all six treatments, an advance payment, a tax representative, VAT in SEK, a British account without a BIC, so no code); `other-currency` (PLN, overpaid, so no code); `paid` (German, an advance that settled it all, so no account and no code); `unfinished` (no invoice date, `other` terms with no days, an advance received and not entered as paid, an item with no rate, half a tax representative, an exchange rate with no currency).

`npm run check` prints a warning note on `every-treatment` about the missing BIC, and one for each gap in `unfinished`. They are there on purpose.
