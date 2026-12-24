# offer_letter: final review

A letter first and a table of terms second; it no longer says more than its data does. Must fix 1, Should fix 1, Polish 6. (K) marks a finding in the frozen letter kit. Own documents, all in `/home/user/scratch/final/fp/src/`: `ol1.md` (a head baker, hourly), `ol2.md` (a fixed-term post in yen, A4, eight-line address, Vietnamese, Polish and Greek name), four probes `ol3.md` to `ol6.md`, and a second round, `ol7.md` (a Vienna post in euros by the month, A4, long legal name) and `ol8.md` (a part-time night nurse, hourly, paid weekly).

## Must fix

1. **(K) A long email domain or website runs off the sheet, with no warning.** `ol5.md`: `info@massachusettshistoricalpreservationtrust.example` and its website, 53 and 48 characters where 60 are allowed, are cut at the paper's edge ("…trust.exam"). `letterhead` in `kits/letter/package/lib.typ` breaks after `@` and `/` only. This is Must fix 1 of `letter/final.md`, now seen here too; one fix in the kit settles both.

## Should fix

1. **The tall-address warning asks for what the writer has done.** `ol5.md`: a name and a five-line address on US Letter draw "This address is too tall for the envelope's window. Shorten it to 5 lines", on `to.address`, which holds five. The count includes the name. On A4 it says 6 in the same way. The description of `to` says that five lines fit, without saying that the name is one of them. `kit.address` takes `warning:`, so the plate can say "The name and address together…". Also reported for `letter`.

## Polish

1. A first day of work before the date of the letter draws no warning (`ol3.md`: December 1 in a letter of December 20). Only the deadline is compared with it, so with no deadline a mistyped year goes out unremarked.
2. (K) The tracked labels copy out in pieces from `pdftotext`: "S TA RT DAT E", "LO CAT I O N". `pypdf` reads them whole. It touches the writer's own `other_terms` names, tagline and notation. Also reported for `letter`.
3. The candidate in the `seasonal` fixture is Priya Raman, who is Brightwater's Director of Engineering in the proposal and the statement of work. Give her another name.
4. The last two words of the employer's name are joined by a no-break space, so the name copies out of the offer and the acceptance with U+00A0 in it, and a search for it can miss. An empty `box()` or a `box` cannot do the same without other harm; note it in the brief at least.
5. A condition typed as "Proof of the right to work." prints with its capital and full stop after "This offer depends on:" (`ol3.md`). The help says how to write it, and a model that skips the help will not.
6. A job title of one very long word crosses the end of the ledger's rules into the right column, with no warning (`ol7.md`, 68 letters). The ledger holds about 55.

## Checked and right

- **Pay**, by hand: 78,000 ÷ 26 = 3,000; 27.50 × 40 × 52 = 57,200 and ÷ 26 = 2,200; 28.75 × 22.5 × 52 ÷ 24 = 1,401.56; 124,500 ÷ 26 = 4,788.46; 4,250 × 12 = 51,000; 1,234,567.895 × 12 = 14,814,814.74, printed as ¥14,814,815, and ÷ 52 = 284,900; 2,345.67 × 12 = 28,148.04 and ÷ 24 = 1,172.835, printed as about 1,172.84; 41.85 × 24 = 1,004.40 and × 52 = 52,228.80. "About" stands where the brief says. A seasonal job without an end prints no yearly or period figure, and unpaid work prints neither.
- **Weekdays** in the example, all fixtures and my documents are right, February 29, 2028 (a Tuesday) among them.
- At will and notice never print together. A blank notice period, a term with no detail and a deadline after the first day each warn at the right field, and the advice works.
- **Schema**: filled from the schema alone with no wrong guess. The `position` help tells the writer that the candidate is further down, which the form needs.
- **Law**: `maximal`'s "Form I-9, within three business days of your start date" and the exempt and non-exempt wording agree with what I know of the US rules; I opened no source, so count them as unchecked. The overtime and at-will wording is stated as a layout and not advice, in both descriptions.
- **Code and papers**: no dead code or untrue comment found; provenance and the catalogue line are true.
- **Word** (LibreOffice): two pages, breaking where the PDF does.
- **Gate**: `check` passes with the two known notes; `references` says `same`.

## Looked at

My eight documents, the example, blank and all five fixtures, every page, rendered twice, the second time after every kit change so far; the whole form; Word pages at 60 ppi.

## Against round 1 (read after the findings above)

Its four Must fix have not come back: short and seasonal jobs print no figure they could not earn, a rate of three decimals prints as given, and the form to sign always prints with the request. "Remote (remote)", "1 hours", the trading name and the doubled at-will sentence are settled too.

## For the page-design review

- `ol1.md`, `hourly`, `a4` and `seasonal` each take a second page for the signatures alone, over half of it empty. The brief gives the reason.
