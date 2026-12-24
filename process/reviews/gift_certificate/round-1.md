# gift_certificate 0.1.0, round 1

**Verdict.** This is close to a card a good shop would be proud of. The value is unmistakable, the looped border is original and does a job, the giver's side and the till's side are truly separate, and every QR code printed in the renders I decoded opens the right address. It is not ready, chiefly because the object is made to be cut and on A4 there is nothing to cut the cards apart by. An amount can also print as "$0" with no warning, emphasis the writer asks for disappears, a long but legal code breaks the till's column, and the Word file draws the same three cards three different ways. All are fixable without disturbing the design.

## Must fix

1. **On A4 no mark shows where one card ends and the next begins.** `a4`, `maximal-a4`: only the four vertical ticks at top and bottom print. The kit draws horizontal ticks in a side margin of 6 mm or more, and A4 leaves 3.4 mm beside an 8 in card, so the four horizontal cuts, including the two between cards, are unmarked. The quill's own description promises "three to a sheet with lines to cut by". Cutting by eye between two borders gives cards of different heights. The border stands 5.3 mm inside every cut, so there is clear paper on the card itself: draw a short hairline on the cut line at each side of the sheet, in this plate or as a new optional parameter of `each-card`. If short marks on the cut are not wanted, make the card 198 mm wide on A4, which leaves the 6 mm the kit asks for (and check the ticks still clear the printer's margin).
2. **An amount that rounds to nothing prints "$0".** `value: 0.004` prints a 58 pt "$0 USD", and in yen any value under 0.5 prints "¥0", with no warning. `worth()` tests the raw value against 0 and not what will be printed. Test `round-money(value, currency: ..)` instead.

## Should fix

1. **An amount is silently changed.** `12.345` USD prints $12.35 and `1500.5` JPY prints ¥1,501. A card is a promise, and the till's record says otherwise. Warn at `value` when it has more decimal places than the currency.
2. **Bold in a message vanishes.** `message: This **bold** word.` prints with no difference, and so does "**your**" in the `maximal` fixture, which nobody noticed. The message is set in light italic and the kit has no semibold italic. The field is `richtext` and offers bold in the form. Set `strong` inside the message to the upright semibold, as `emph` already turns upright.
3. **A wide code breaks the till's column.** `GIFT-WOMBAT-MMXXVI-W`, 20 characters and inside `max`, wraps: "CODE" is left alone on a line, the code drops beneath, and "EXPIRES" is pushed on to the loop (`odd`, card 2; `hostile-2`, card 2). Digits at 19 characters fit. Fit the code to the line by size, or let the block grow leftward, since there is empty paper there.
4. **The message crowds the name on a card for a service.** Example, card 2: headline, message and recipient fall at almost equal spacing, so "Bring Zoë. She has the steadier hands." seems to belong to "Łukasz Wiśniewski" beneath it. This is the example most people will judge by. Set the message beside a short headline as the amount cards do, or drop the headline a size where it takes two lines, and give the message at least twice the space below that it has above.
5. **The QR code says nothing about itself.** No word on the card says what scanning does: redeem, check the balance or visit the shop. The recipient meets an unexplained code, and one who cannot scan has only the shop's home page, since `redeem_at` is printed nowhere. The brief's reason, "the website and the code are already in words", is not true of the redemption page. A 6.5 pt label by the loop, "Scan to redeem", would do, or let the writer choose the words.
6. **Word draws the cards unequally.** Through LibreOffice, the first card's contents ride up about 6 pt towards the border while the second and third stand lower, and the "From" rule shrinks to the length of the name on cards 1 and 2 while it is full width on card 3. The brief says the file is "otherwise the same sheet". Fix the rule (its cell needs a width Word keeps), look into the first card, and correct the brief either way.
7. **Print margins on Letter.** The ticks run from 0.35 mm to 5.35 mm from the paper's edge. Many office printers cannot print the outer 4 mm or so, which leaves about a millimetre of each tick. Short marks inside the card's clear margin, as for A4, would mend both. The card's own ink is safe: 11 mm from the edge on Letter, 8.7 mm on A4.
8. **Handwriting room on the blank.** The Code and Issued rules are 90 pt long and about 16 pt, 5.8 mm, apart: tight for a pen, and short for "December 24, 2026" or a 19-digit number. There is empty paper to their left. With no terms, "FOR" and "FROM" sit almost on the border while the middle of the card is slack; lift the pair when `terms` is blank (also visible in `minimal`, `logo` and `wordmark`).
9. **`giver` is titled "From" beside a group whose key is `from`**, titled "Your business". A model filling the JSON sees title and key together and may put the shop in the wrong one. Say it in the descriptions: "The person who bought it, not your business", and in `from`, "Not the giver."

## Polish

1. **The amount shares its baseline with nothing.** "USD" sits below the figures' baseline once the amount shrinks (`odd`, card 3: visibly under "$1,500.50"; `cur-HKD`, card 3). Align it to the baseline.
2. **Last words left alone** in the text beside the amount: "Happy birthday from / all.", "school shop" (`cur-*`, card 3). `kit.balanced(align: left)` is already used for the terms.
3. **A service and a message beside an amount run together.** In `maximal` card 1 and `odd` card 3 the only separation is italic. Half a line between them would keep what the card buys apart from what the giver says.
4. **A separator is left hanging** at the end of the contact line when it wraps: "Saint-Vaast-la-Hougue ·" (`maximal`).
5. **Rupees print as "INR 2,500"**, and as 100,000 where an Indian shop writes ₹1,00,000. The kit's faces have the ₹. This is the money kit's choice and it is frozen, so report it there.
6. **Business and title baselines differ** by a point or two when the name is fitted smaller or stands beside a logo (`logo`, `maximal`).
7. **The third row reads "Item 3" in the form**, since the card has no recipient. A shop selling unnamed cards sees a list of "Item n". Putting `code` first would label every row and is how the till knows the card; weigh it against the giver's order.
8. **Unnamed measures in the plate**: `164pt`, `292pt`, `170pt`, `33pt`, `7pt`, `90pt`, `180pt`. The two right-hand widths (164 and 170) ought to be one name.

## Judged at real size

- *Giver*: finds the amount, the name and the message at once; the message at 11.5 pt is legible and personal. Card 2 is the exception above.
- *Recipient*: amount or service first, then who it is from. Good order. Does not learn what the QR code is for.
- *Till*: code in black medium, dates under it, all in one corner: right. 8.5 pt is the least it should be, and the slashed zero helps. The terms at 8 pt light grey are the faintest thing on the card and matter to both sides; the muted ink could be darker.

## Checked and sound

Amounts and symbols in USD, EUR, GBP, CAD, HKD, JPY, CNY, INR, SEK, PLN, BRL, ZAR and CHF; shared symbols carry a code, whole amounts drop decimals. Value alone, service alone, both, neither, each with and without a message. 40-character names shrink and stay legible. No overlap at the caps, and one correct warning. Repeated and missing codes, reversed dates and non-Latin names all warn at the right row. Cards are 8 by 3.5 in and centred on both papers.

QR codes decoded with jsQR from 300 ppi renders: example 3 of 3 (also at 150 ppi), `maximal` 3 of 3, `maximal-a4` 3 of 3, `stack` 3 of 3, `hostile` 4 of 4, including a code of `X/9 é&1`, which is escaped correctly. Every payload matched its card. Cards that print an ornament have no code to decode. None was scanned from paper.

Provenance is complete and true; sample text is original and fictional. `expires` gives no legal advice and has no default: right.

## Renders looked at

In `/home/user/scratch/gift_certificate/critic/`: `ex200`, `blank`; fixtures `minimal`, `stack`, `logo`, `wordmark`, `a4`, `maximal` (2), `maximal-a4` (2); own `hostile` (3), `odd` (USD), `oddj` (JPY), and `cur-` BRL, CHF, CNY, EUR, HKD, INR, JPY, PLN, SEK, ZAR; Word through LibreOffice: example and blank; `form-full.png`.
