# Swiss QR invoice

## The document's job

A seller in Switzerland or Liechtenstein asks a customer to pay. The seller, often one person at a kitchen table, fills it in. The customer reads who, how much and by when, then scans the code in a banking app, or tears off the foot and takes it to a post office. The page is posted in a window envelope or sent as a PDF.

The foot is the QR-bill: a payment part and a receipt whose layout, words and data are prescribed. The page above it is the billing family's.

## What governs it

Read on 2026-12-24 from www.six-group.com, linked from [its QR-bill page](https://www.six-group.com/en/products-services/banking-services/payment-standardization/standards/qr-bill.html). All files are under `/dam/download/banking-services/standardization/qr-bill/`.

| Document | Version | File | SHA-256 |
| --- | --- | --- | --- |
| Swiss Implementation Guidelines for the QR-bill | 2.4 of 24 February 2026, in force since 14 November 2026 | `ig-qr-bill-v2.4-en.pdf` | `a41e5887a4a2d16a060519014cebd1cf739c3d51d6ec74815bb7531659d38e17` |
| Style Guide QR-bill | 1.1, in force since 1 January 2026 | `style-guide-qr-bill-en.pdf` | `d4aed6873cc118a148e134658df2ebb64f9846157a8f871fbfb36608563aab16` |
| Factsheet, QR-bill in euros, for software | 14 December 2026 | `factsheet-qr-bill-euros-erp-en.pdf` | `45aa75fc220a7e71ffeafe4be3049c1186e8ccf1a64faf10172f2b863ed48084` |
| Implementation Guidelines, the version before | 2.3, valid until November 2027 | `ig-qr-bill-v2.3-en.pdf` | `26bdc05538aa99b77c9c08c1829c27972d2a19a35ffa84b92066450441ae527f` |
| The Swiss cross, a graphic | none given | `swiss-cross-graphic-en.zip` | `4ab33be5c190e1fc0d3e8207a28fefa0562da58a1b61131a8482fb0dd2244098` |

**Terms.** SIX Interbank Clearing Ltd is "entitled to all rights to the QR-bill", asks every user to comply with the guidelines, and claims no right to the QR code itself. Its website's terms forbid reproducing its documents and graphics. So the quill carries no file, sentence or picture of SIX's. It draws the prescribed layout from the published measures and prints the prescribed headings, which is the use the guidelines require. The cross was measured from SIX's graphic and drawn as rectangles.

**What the version in force changed.** Both points would be wrong in a quill written from older knowledge:

- Combined address lines (type "K") are gone. Only structured addresses are allowed, and only type "S" is written.
- A QR-IBAN with a QR reference takes CHF only. In EUR, an ordinary IBAN goes with a creditor reference or none. Banks still accept the old pairing until some day before December 2027; the quill already refuses it.

### Not read

The network refused the sites of the federal administration and the Swiss Post, so these rest on general knowledge or a second-hand source, and need a check by someone who can open them:

- **VAT.** That an invoice names both parties, the seller's VAT number, the date or period of supply, what was supplied, the price, and the rate and amount of tax (Article 26 of the VAT Act), and that only registered sellers may show tax (Article 27). The rates 8.1, 2.6 and 3.8 % appear only in a description and in sample rows; the plate knows none.
- **The window.** SN 010130 is sold, and was not read. Three second-hand sources disagree, so the address keeps to the part of the window they share:

  | Source | Right window | Left window |
  | --- | --- | --- |
  | [briefli](https://github.com/samvdst/briefli), an open-source letter template | address from 118 mm across, 60 mm down | address from 22 mm across, 60 mm down |
  | KOMA-Script's `SN.lco` and `SNleft.lco`, as the critic read them | 112 to 202 mm across, 45 to 90 mm down | 20 to 120 mm across, 35.5 to 80.5 mm down |
  | The formatting guide of ePost, a Swiss Post company, as the critic read it | 52 and 84 mm among its vertical figures, unlabelled | the same |

  The address starts 118 or 22 mm across and 53 mm down, 56 under a return line of two lines, and is set smaller where it would pass 84 mm. Six lines end above 80.5 mm. With a left window the amount due and the facts start at 122 mm, out of a window that reaches 120, and the seller's e-mail address and telephone number leave the letterhead, whose lower edge such a window shows, for the facts. Nobody has put the page in an envelope.

## Fields

Shared fields keep the keys, order and descriptions of `invoice` and `eu_invoice`. Those that differ or are new:

| Field | Type | Why |
| --- | --- | --- |
| `items.vat_rate` | `number?` | Zero is a real rate, for an export or an exempt supply. Blank on every row is a seller not registered for VAT, and the page then shows no VAT at all. A registered seller's blank row is warned about, and so is tax without a VAT number. |
| `currency` | enum of CHF and EUR | The QR-bill knows no other. |
| `window` | enum, default `right` | Swiss envelopes are sold with the window on either side. |
| `bill_to`, `from`: `street`, `building_number`, `postal_code`, `town`, `country` | text | The shared `address` of several lines cannot be split into the code's parts without guessing. The keys are the guidelines' own elements. |
| `bill_to.attention` | text | Also holds a care-of line, which the guidelines keep off the payment part. |
| `from.tax_id` | text | Printed as typed, since MWST, TVA or IVA after the UID is the seller's choice and says they are registered. |
| `payment.reference` | text | One field for both kinds. The IBAN decides which is right, so nobody has to know the names. |
| `payment.message` | text | Blank writes the invoice's number, but only where there is no reference, since for EUR the two together may not arrive. |
| `payment.account_holder` | text | Only where the account is not in the seller's name. |
| `payment.open_amount` | boolean | A blank amount, for a donation. With no items the page is then an appeal and not an invoice: it prints no "Invoice", dates itself "Date", and sets the body without the label "Notes". |
| `payment.perforated` | boolean | A PDF must show lines and "Separate before paying in"; perforated paper needs neither. |

There is no `paper`: the slip fits A4 only. There are no payment terms on the page beside the due date, which says the same.

Left out: the coded "billing information" and the alternative procedures (eBill), which are optional and serve software; the "do not use for payment" slip for a paid bill, since a page with nothing to pay prints no slip; rounding to five centimes, since the QR-bill pays to the centime.

### Warnings

A field warns where a fact an invoice states is missing (its number, the seller's or customer's name, an item's description, a VAT rate, the days of `other` terms), where a day cannot be right (a supply that ends before it begins, a supply or an advance after the invoice date), and where an advance payment has arrived but `amount_paid` is 0, since the page would ask for all of it again. They begin once there is an item, except the impossible days. A seller with a VAT number may leave the customer's name out up to CHF 400, the limit for simplified receipts; that figure is general knowledge and not checked at its source.

An advance payment without a date prints "Advance payment" under the date of supply, so the page still says what it bills.

### Languages

The payment part's words are Annex C's, in German, French, Italian and English, and the invoice's own words come in the same four from one table, `words.typ`. Annex C also gives Romansh since January 2026. It is not offered, because no one here can vouch for the invoice's own words in it. The French, German and Italian were written by the maker and not read by a native speaker. Dates outside English are numeric, since Typst prints month names in English only. The wording follows Swiss use (MWST, TVA, IVA; "Zwischentotal", "Rabais") with the choices made for `eu_invoice` where they hold in Switzerland too: "Acompte reçu le", "Montant HT", "Total TTC", "Anzahlung erhalten am". The last column's heading says that the amounts are without VAT; the unit price beside it does not repeat it. One label covers goods and services, a day and a period: "Liefer-/Leistungsdatum", "Livraison ou prestation", "Consegna o prestazione". Annex C prints "A détacher"; the slip gives the capital its accent.

## Computation

Quantity × unit price, rounded; summed for each rate; less the discount, rounded; VAT on that, rounded once for each rate. All to the centime, half away from zero (`sums-by-rate` in the kit). A discount spread over several rates can differ by a centime from the percentage of the whole, so the page then says how it is rounded. One rate prints as one line, "VAT 8.1% on 2'350.00"; several print as a table with a labelled sum.

## The payment part

`bill.typ` holds the data and every check, `slip.typ` the drawing. Text is Liberation Sans, one of the four typefaces allowed and the only one with a free licence. Headings and values are 8 and 10 pt, the recommended sizes; the receipt's are 6 and 8. A long address or message brings the payment part down in steps to 6 and 8 pt. The receipt first leaves out the streets, as the guidelines permit, then goes down to 6 pt.

The code's dark squares fill 46 mm, with its white border outside them. The guidelines ask for modules of at least 0.4 mm, and allow version 25, whose modules at 46 mm are 0.393 mm; the quill allows version 25.

A word processor's quotation marks, dashes and ellipsis are outside the code's character set, so they become the keyboard's, in the code and on the slip alike. An accent that is a character of its own joins its letter, and characters nobody sees are dropped. Any other foreign character is refused.

**Addresses.** The postal code goes without a country (4.2.2). Where the letters typed before it name the country beside it, as in CH-1003, FL-9490 or D-78462, they are left out of the code; other letters are warned about. A code in Switzerland or Liechtenstein has four digits. The number of digits is checked for the neighbors too, and for other countries whose codes can begin with 0: a document file that gives 01067 without quotes hands the plate 1067, which would send the letter and the payment to the wrong place. The country is checked against the 249 codes of ISO 3166-1, with the right one named for UK, EL and FL. Kosovo's XK is not among them and is refused. A house number typed in the street is warned about and accepted, as in 4.3.1. A hyphen in an IBAN is ignored.

**When it does not print.** With nothing to pay, there is none and no warning. Where the code would be unusable there is none either, and the field at fault says why: the IBAN's check digits, length, country, or a QR-IBAN in EUR; the reference's check digits, or the wrong kind for the account; a missing or overlong part of the seller's address; a foreign character; an amount over 999 999 999.99; more data than version 25 holds. A customer's address that is incomplete does not stop the payment: the payer's box is printed empty, and the field is warned about.

**Where it stands.** At the foot of the invoice's last page where there is room, else at the foot of a page of its own, whose number stands in the running head since the slip leaves no room for a footer. Tried with 1 to 40 rows in five shapes, 200 documents: the last baseline of the invoice stands at least 9 mm above the slip.

**Capacity.** With the slip on the same page: nine one-line items at one rate, six with a detail line, four with a detail line at two rates, two with three rates, a discount, a deposit and a long note. From a left window, eight one-line items.

The plate floats the slip with `place` and does not pass it to `items-table` as the kit's README shows. That argument keeps a slip on one page with the totals and the last row, which would move them to a second page together; floating, the invoice stays whole and only the slip moves.

### Proof

`measure.py` measures a rendered PDF against 33 to 51 rules and dimensions of the two guides, from the PDF's own coordinates and a raster at 1200 ppi. The example and every fixture with a slip pass; the greatest deviation is 0.02 mm. Style Guide dimensions marked as open to variation are kept too, save two: the receipt's details stop 2 mm above their section's foot, and the empty amount box starts 14 mm from the payment part's edge, clear of the payer's box.

`decode.py` works out the 31 lines from each document independently of the quill, then reads them back from rasters at 150 and 300 ppi with ZXing and OpenCV. ZXing read every code, byte for byte. OpenCV agreed on all but the maximal fixture at 150 ppi, which it could read only at 300. Nine of the eighteen samples SIX publishes, typed into the form, come back byte for byte; the other nine use combined addresses, which are no longer allowed, or hold no slip data. Twenty-four faulty documents print no code and warn at the right field.

Not done: the code was not put through SIX's online validation portal, and none was scanned from paper or with a banking app.

## Design

The payment part's text begins 118 mm from the paper's left edge. So does the address in a Swiss right-hand window. The kit's totals are 2.75 in wide, so between equal margins of 22 mm they start there as well, and one line runs down the whole page: address, totals, payee. The facts, ending in the amount due, stand beside the address under the letterhead's rule, which leaves the table enough room that a small invoice and its slip share one sheet.

Amounts print without their currency, which stands beside the amount due and the total. An address prints its country only where the letter crosses a border, in the return line as well, which is the one the post reads.

The blank is a **document**: the word and the date.

## What Word cannot hold

- Through LibreOffice the example is the same single page, with the address, the totals and the slip in place, and the code with its cross still scans. The heading words stand a millimetre or two lower, and the slip's details 1 to 2 mm higher than their prescribed place. A plate cannot leave a part out of Word, so the slip is there; its measures are guaranteed in the PDF only. Send the PDF. Word itself has not been tried.
- `docx::rasterized`: the code and its cross are pictures. `docx::font_weight_flattened`: medium weight prints regular.

## Fields no click reaches

In the example `discount_rate`, `amount_paid`, `open_amount` and `perforated` print nothing at their defaults; `language` and `window` print as the whole page; the two `country` fields print only across a border. Switzerland and Liechtenstein count as one country there, since they share their postal codes; on the slip the guidelines ask for `LI-`.

## Showcase

`showcase.md` is the example with its organisation's logo, which an example document cannot hold.

## Fixtures

`minimal` (a seller without VAT); `maximal` (40 items, every part of both addresses near its limit); `german` (three rates, a discount, a deposit, perforated paper, the slip on its own page); `french` (EUR, a creditor reference, a customer in Germany, an advance payment partly settling the bill); `advance` (German, an advance not yet received, a discount at one rate, a customer in Liechtenstein); `paid` (French, an advance that settled it all, so no slip); `italian` (a Liechtenstein seller, the left window, another account holder); `open-amount` (no amount, no payer); `credit` (overpaid, so no slip); `unusable` (a QR-IBAN in EUR and a customer without a postal code); `dresden` (a German postal code that lost its 0).

`npm run check` prints two warning notes on `unusable` and one on `dresden`. They are there on purpose.
