# Gift certificate

## The document's job

A gift certificate is a promise a small business sells: an amount to spend, or a named thing such as a class for two. It is bought at a counter or on a website, given to somebody else, and read twice: by the person who opens it, who wants to know what it is and who sent it, and by the counter, which wants the code, the dates and the terms. The shop fills in this form with the cards it has sold, or prints a sheet of blanks to write on.

## Convention

A card in the shape of a banknote or a cheque, with the business's name, the words "Gift Certificate" (or "Voucher"), the value as its largest figure, lines for "For" and "From", a number, a date and a line of terms. The size is 8 by 3.5 inches, which lies three to a sheet of US Letter or A4 and goes flat into a No. 10 or a DL envelope.

It is not money and carries nothing that suggests a bank. Expiry of gift cards is governed by laws that differ by country and state, so the schema has **no default expiry**, the help for `expires` says that the rule varies and is to be looked up, and neither it nor the page advises.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `vouchers` | rows of `recipient`, `value`, `service`, `code`, `giver`, `message` | One card each. |
| `vouchers[].value` | `number?`, 0 to 1,000,000 | In the currency's major unit. Zero reads as blank, since a card worth nothing is not a card. An amount the currency cannot show, such as 12.345 dollars or 1,500.50 yen, warns with what the card prints, and one that rounds to nothing prints as blank. |
| `vouchers[].service` | text, max 60 | One rule covers both kinds of card: a card without an amount has the service as its headline, and a card with one prints it beside the amount as what it is meant for. |
| `vouchers[].code` | text, max 20 | From the shop's till or booking system. The plate never computes or invents one, since a code nobody recorded cannot be honoured. It warns when two cards share one. |
| `vouchers[].recipient`, `giver` | text, max 40 | Labelled "For" and "From", as on the card. `from` is the business in every quill of the gallery, so the giver has a name of its own. Blank prints a rule, since a buyer often writes these. |
| `vouchers[].message` | richtext, max 80 | One or two lines from the giver. |
| `currency` | enum of 19 codes | The gallery's shared enum; amounts come from the money kit. The code prints beside the amount for `$`, `¥` and other symbols that several currencies share. |
| `issued` | date, no default | Not `today`: on blank stock the day is the day of the sale and is written by hand. |
| `expires` | date, no default | Shared by the sheet. Blank prints nothing on any card, the blank included: a rule marked "Expires" that nobody filled in would leave a customer to guess. |
| `terms` | richtext, max 180 | Two lines of small print. |
| `redeem_at` | text | `certificate`'s `verify_at` for this document, with `{code}` where the code belongs. It prints as a QR code over the word "Redeem". The address itself is not printed: whoever cannot scan has the code, the telephone number and the website. |
| `title` | text, default "Gift Certificate" | "Gift Voucher" and "Gift Card" are as common. |
| `accent`, `paper` | enums | The kit's five inks; the sheet the cards are cut from. |
| `from` | object: `name`, `logo`, `address`, `phone`, `website` | The gallery's shared party, titled "Your business". A gift certificate has to say where it can be spent. |

Left out: a signature (the code is what the counter checks), a balance table (a till keeps it), a back, and a bleed for a print shop.

## What the plate computes

The amount as money, the size of the headline and of a long code, the address each QR code holds, and the PDF's bookmarks, which list the recipients. It warns at the row for a card with neither amount nor service, for a missing or repeated code, for letters the typefaces lack, and for a card too full; and at `expires` where it does not follow `issued`.

## The blank

A **paper form**: a sheet of three cards with rules for the business, the value, for, from, the code and the date. A shop fills in `from`, `terms` and perhaps `expires` once and prints stock (`fixtures/stack.md`). The rules for the code and the date are 22 pt apart, for a pen, or 17 where an expiry prints under them. With an address that needs a code the ring holds a rosette; with one that does not it holds the QR code.

## Design

**One idea: the line that ends in a loop,** the kit's cord drawn at the size of a banknote's border, with the way to spend the card inside the loop.

- **Two readers, two sides.** On the left, for the person who opens it: who it is from, what it is, a message, the names. Down the right, for the counter: the title, the code, the dates, the QR code.
- The value stands alone in the middle, at 58 pt, with clear space over it, and the message sits beside it where the middle would otherwise be slack. An amount takes the width it needs and leaves the rest to the message.
- A service is a sentence, so it is set at up to 28 pt on one line, or on two at about 21, with the message to its right where it is short, and under it where it is long.
- One left edge at 50 pt from the cut and one right edge at 50 pt; the two name rules fill the space to the loop.
- Ink stays 5 mm clear of every cut, but for hairline ticks of 10 pt on the cuts themselves, at the edge of the block of cards. A4 leaves 3.4 mm beside the cards and an office printer cannot reach the outer 4 mm of either sheet, so ticks in the margin alone would be missing or too short.
- The message is light italic, which has no bold in the kit: what is stressed in it stands upright, and what is bold is upright and semibold.
- A contact line breaks between its parts and never ends in the point that parts them.
- Scale: 58 value, 28 service, 21 business, 20 title, 14 names, 11.5 text, 8 terms, 7.5 contact, 6.5 labels.

QR codes in the example and the maximal fixture were decoded from 300 ppi renders with jsQR. None has been scanned from paper. At the caps a module prints at 0.4 mm.

## What Word cannot hold

- `docx::rasterized`: the borders and the QR codes arrive as pictures.
- `docx::font_weight_flattened`: Archivo's two weights become one.

Through LibreOffice the file is otherwise the same sheet, text live, with two differences: the small print runs to its full measure and a message may take a line more, and the text of the first card on a sheet stands about 6 pt higher than on the others, because the exporter writes its offset 5.6 pt short. An invisible line lies on the head and the foot of each card, without which Word closes the cards up under their borders, and everything else is placed. Word itself has not been tried, and the PDF is the file to cut from.

## Fields no click reaches

`accent` and `paper` set the page and print nothing.

## Fixtures

`minimal`; `maximal` and `maximal-a4` (every field at its cap, a second sheet); `a4` (a voucher, an expiry, no address, `indigo`); `stack` (blank stock for a café, `graphite`); `logo` (a square mark, Canadian dollars, `bronze`); `wordmark` (a wide logo, a service with no message).

## Check notes

`npm run check -- gift_certificate` prints the notes above and two that the maximal fixtures draw on purpose: a card whose six-figure amount, service and message are all at their caps is scaled down and says so, and a card without a code has no QR code.
