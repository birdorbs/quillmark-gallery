# direct_deposit_form, final review

**Must fix 0. Should fix 5. Polish 3.** A strong form: the digit combs, the checks and the blank all do their job. What is left is warnings that are missing, wrong or needless, and two places on the page.

Documents named below are in `/home/user/scratch/final/direct_deposit_form/` (`a`, `b`, `t-…`) and `/home/user/scratch/final/forms2/dd/` (`u1` to `u3`, renders).

## Must fix

None.

## Should fix

1. **One missing number passes in silence.** `plate.typ`, the check `if routing == "" and account == ""`. An account typed with a bank, an account number and a type but no routing number (`u3`, `t-no-routing`), or with a routing number but no account number (`t-no-account-number`), renders with an empty comb and no warning, while an account missing both warns. Payroll cannot pay either. Warn for each at its own field, in the words already there ("Type it, or write it in by hand before signing").
2. **A warning gives advice that leads to the next warning.** With a fixed amount and a percentage and no rest (`b`; `t-amount+percent40`) it says "Make them add up to 100%, or choose “The rest” for one account." Doing the first (`t-amount+percent100`) brings "The percentages already make 100% of net pay, so this amount cannot be paid." Where any account takes an amount, offer only "The rest".
3. **The caps warn about ordinary values that print well.** They were measured in capitals, so mixed-case text that fits is told to shorten. `u2` is an everyday case and draws three warnings on a page with nothing wrong with it: a legal name of 36 characters (`max: 34`), "4410 Industrial Boulevard, Suite 210 / Cedar Falls, IA 50613" at 58 (`max: 46`), a payroll address at 36 (`max: 30`). `t-long-name` (46), `t-long-email` (43, no phone), `t-long-phone` (24) and `t-long-ins` (132 against 110) print whole as well. The field asks for the "full legal name", then says to shorten it. The plate already measures each of these and warns when one truly does not fit (`t-long-address` does, at 65). Raise the caps to what fits in mixed case, or drop them, and let the plate speak. Check any new cap against the fullest page (`logo`, about 1.3 mm to spare).
4. **The title all but touches the form number.** Seen in the example, so also in the preview, and in `stop`, `split`, `logo`, `maximal`, `a4`. At 300 ppi the tail of the "p" in "deposit" ends 0.25 mm above the tops of the characters of "PR-02 (rev. 2026-01)", and reads as touching at normal size. `v(1.4mm)` after the heading is too little under an 18 pt line with descenders.
5. **The account type reads as part of the deposit choice.** In every panel the tick boxes for "%", "Checking" and "Savings" stand in one column at nearly one pitch, and only the first belongs to "Deposit (tick one)". Checking and Savings are the only entry on the form with no label. On the blank, someone filling by pen sees a list of three under "tick one"; the plate itself warns when a typed form lacks the type, but paper cannot. Give the pair a label ("Account type") or clear space from the box above.

## Polish

1. An employer whose name ends in a full stop ("Co.", "Inc.", "Ltd.") hangs about 0.7 mm past the right edge that the address, the rules and the boxes share (`maximal`, `a4`, `u2`, `t-long-address`). Typst hangs end punctuation by default; `set text(overhang: false)` on the header block aligns it.
2. The rows of sections 2 and 4 sit high between their rules: about 2 mm above the tick boxes, about 5 mm below.
3. Past its width the address breaks as "…Sacramento, CA / 95814" (`t-long-address`). It warns, but a break between the typed lines would look intended.

## Checked and sound

- **Documents.** `a`: a change of accounts by percentage and rest, with a letter from the bank. `b`: A4, three accounts, a 17-character account number, 9,999.99, 0.01 and 33.33, Vietnamese and Polish letters, no address. Four rows, two rests, percentages of 99.99 and 100, accounts on a stop form, a negative and a too-large figure each give a message that names the right field.
- **Pages.** The example, the blank and all nine fixtures, on Letter and A4, one page each. Nothing overlaps but Should 4. The PDF's text reads back as typed, the combs one digit at a time.
- **Rules.** The check digit formula and the prefix ranges in the plate match the brief. The Labor Code and Regulation E sources could not be reached and are unchecked, as are the Nacha statements.
- **Word.** The example and the blank open in LibreOffice as the same form on one page, with the two losses the brief states.
- **Code.** No dead code or wrong comment found, apart from the two checks above.
- **Papers.** `provenance.yaml` names the three faces shipped, and all three are used. The catalogue's description is true.
- **Gate.** `npm run check` passes; `npm run references` says `same`. There is no earlier review of this quill to compare with.

## For the page-design review

- Section heads sit as close to the labels under them as those labels do to their boxes ("About you" over "Full name", "Your authorization" over its text), so the heads do not stand clear. The page has room: the example leaves about 45 mm empty above the payroll band. The employer's blank with a logo does not.
- The instructions break to a short second line in the example ("first payday ten days after we get it.") and `stop` ("we receive it."), with 70 mm of empty page beside them.
