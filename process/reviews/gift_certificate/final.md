# gift_certificate 0.1.0, final review

Counts: **Must fix 0, Should fix 3, Polish 5.** Scratch documents: `/home/user/scratch/final/gift_certificate/` (`a` ordinary, `b` to `f` awkward).

## Must fix

None.

## Should fix

1. **An ordinary card with an amount, a service and a message is crushed or shrunk beside empty paper.** `f.md`: $250, a 60-character service and a 73-character message, all inside their bounds, scale the whole offer down, so the amount prints at 43 pt instead of 58 and the text at 8.5 instead of 11.5; at $1,250 they are 37 and 7.3 pt. `c.md` card 1 ($1,250, service of 37 characters, message of 51) fits without a warning, but the message's last line stands about 4 pt above the giver's name and reads as part of it. Causes: the note's column is what is left of 326 pt after the amount, near 130 pt, and the scaling shrinks that width too, so about a third of the card to its right stays blank. The brief calls this a case of "six-figure" amounts at every cap; it is not. Let the note narrow the amount first, set the text a size smaller before scaling, or let the note use the width under the dates.
2. **A wrong placeholder in `redeem_at` makes every QR code useless, with no warning.** `e.md` writes `{number}`, the word `certificate` uses: all three codes decode to `https://willowbench.example/{number}`. The address is printed nowhere on the card, so the shop learns of it from a customer. Warn at `redeem_at` when a brace is left after the replacement. The same gap is in `certificate`.
3. **On a scaled card the currency code is too small to read.** `b.md` card 1, ¥1,000,000: "JPY" prints at 3.6 pt and the message at 6.3. `f.md` card 1, $1,250: "CAD" at 4.1 pt. The code is what tells yen from yuan and one dollar from another. Keep it at its 6.5 pt whatever the scale. Fixing 1 mostly cures this.

## Polish

1. **The gap between the amount and its code varies.** `c.md`: wide after "$1,250", tight after "$2,500.75" (about 15 against 8 px at 110 ppi).
2. **The warning says "page" on a card**: "There is too much text for the page". It is put on `message` even where the service is the longer text, or where there is no message. `parts` takes a `warning`; say "for the card" and name the service as well.
3. **A space before "For" name shows as an indent** on the rule (`e.md`, `" Dana"`). See `certificate`, Should fix 2: one kit fix.
4. **An issue date by hand under a printed code** (`e.md`): the rule for "Issued" stands 14 pt below the code and the expiry is close beneath it, so the three lines are unevenly spaced.
5. **A long title nearly meets a long business name** (`b.md`, 58 and 26 characters): 13 pt between them on one line. No overlap.

## Checked and sound

- **Pages looked at:** example, blank, every fixture (9 sheets), my 7 sheets. No overlap, nothing clipped, every cut marked on both papers.
- **Amounts:** recomputed by hand: 12.50, 1,250, 2,500.75, 1,000,000, 1234.56 yen printed as ¥1,235 with a warning, 12.345 dollars as $12.35 with a warning, 0 and 0.004 as a blank rule with a warning. GBP, CAD, SEK, CHF, JPY and USD print the right symbol or code.
- **QR codes:** all from the example, `maximal`, `maximal-a4`, `stack` and my sheets decode at 150 ppi to the right address; `Z/9?x=1&y` is escaped correctly. None was scanned from paper.
- **Repeated code, missing code, expiry not after issue, non-Latin name:** each warns at the right field.
- **Size:** 8 by 3.5 in is 203 by 89 mm; it fits a No. 10 envelope (9.5 by 4.125 in) and a DL (220 by 110 mm), as the brief says.
- **Expiry law:** the quill states no rule, only that rules differ. I checked no statute.
- **Schema:** "From" for the giver against "Your business" is now clear in both descriptions. Every field was filled right from its help.
- **Papers:** provenance names both kits and the three packages; `description` is true.
- **Word** through LibreOffice: the same sheet with the two differences the brief states.
- **Gate:** `check` passes with the notes the brief lists. `references`: same.
- **Earlier findings:** A4 cut marks, "$0", rounded amounts, bold in a message, wide codes, "Redeem" and the lifted name rules all hold. One part of round 1's finding 4 (the message crowding the name) is back in another form: see 1.

## For the page-design review

- In the form the third card is "Item 3", since it has no recipient.
- `terms` breaks to a narrow measure under half of the card while the rules above run on; the same words on one longer line and a short one may sit better.
