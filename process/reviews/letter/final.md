# letter 0.1.0, final review

Counts: **Must fix 1, Should fix 2, Polish 4.** The example, blank, five fixtures and two new letters were looked at. (K) marks a finding in the letter kit, which is frozen.

## Must fix

1. **(K) A long email domain or website runs off the sheet, with no warning.** `from.email: info@massachusettshistoricalpreservationtrust.example` and the matching `website` (53 and 48 characters; both fields allow 60) print past the right edge of US Letter and lose their end. A 36-character domain already stops 23 pt from the paper's edge, where the column ends 50 pt from it. Cause: `letterhead` in `kits/letter/package/lib.typ` offers a break after `@` and `/` only. The column holds about 28 characters. Offer a break anywhere in a word wider than the column, as press_release does (measured in the face it is set in, see that review). It changes only pages that overflow today. `offer_letter` uses the same function (not rendered); `resignation_letter` has its own copy of the fault. Shown by `/home/user/scratch/final/letter/e/web.md` and `letter/awkward.md`.

## Should fix

1. **The tall-address warning gives advice the writer has already followed.** With a title, an organization and a five-line `to.address` it says, on `to.address`, "This address is too tall for the envelope's window. Shorten it to 5 lines." The field holds five. The count includes the name, title and organization. `resignation_letter` words it properly ("lines from the name down", and what to leave out). `kit.address` takes `warning:`, so the plate can pass its own. Shown by `letter/awkward.md`.
2. **A letter with nobody to greet says nothing.** With `to.organization` filled, no `to.name`, and the default `salutation: dear`, the greeting is left out in silence and the letter opens on its text. This is the ordinary letter to a company. `resignation_letter` warns in the same case. Warn on `salutation` once there is text, and name the two impersonal greetings. Shown by `letter/e/web.md`.

## Polish

1. **(K) The A4 return address uses the top of its 5 mm zone, not the foot.** Measured: capitals from 44.9 mm, rule at about 47.3 mm, zone 45 to 50 mm. The window starts at 45 mm when the sheet is settled, so a rise of 1 to 2 mm hides the line. Set on the foot of the zone it would gain about 2.7 mm. This moves existing pages.
2. **(K) A table's rules run 1.2 em past its last column**, so right-aligned amounts do not meet the end of the rule (`maximal`, page 2; also press_release `maximal`).
3. **A full letterhead sits hard on the date.** With an eight-line sender's block the website and the date are one line apart and read as one list (`letter/awkward.md`).
4. **(K) The tracked labels copy out in pieces in Poppler-based readers**: "A RC H I T E C T U R E A N D ..", "E N C LO S U R E S ( 2 )" from `pdftotext`; pypdf reads them whole. It touches the writer's own tagline, notation and, in memo, classification, which a search would miss. The cause is the 0.11 em tracking at 6.6 pt; other viewers were not tried.

## Fold and window, measured at 288 dpi

| | US Letter | A4 |
| --- | --- | --- |
| Address, top of capitals | 161.5 pt = 2.24 in (window from 2.04) | 62.5 mm (window from 45) |
| Address, foot of the longest that fits | 220.2 pt = 3.06 in (window to 3.17) | 87.1 mm (window to 90) |
| Notation | from 2.10 in | from 59.0 mm |
| Fold marks | 264.0 and 528.0 pt, as 11 in / 3 | 105.0 and 210.0 mm |
| Punch mark | none | 148.5 mm |
| Text starts | 3.37 in | 98.4 mm |

All agree with the brief. The No. 10, DL and C6/5 envelope and window sizes are unchecked against a source, as the brief and provenance say. DIN 5008 itself was not read.

## What holds

Facts: weekdays and dates in the example and fixtures are right; `maximal` adds up (186,400 + 4,200 + 1,150 - 2,310 = 189,440; 1.6 percent over). `check` passes and references say `same`. No invisible characters in the PDF text. Schema and form words led me right in both new letters. Provenance and the catalogue line are true.

Earlier review: a blank enclosure row is left out and not counted; a heading before the last paragraph travels with it at three lengths; no U+200B. Nothing I retested has come back.

## Across the family (letter, memo, resignation_letter, press_release)

- Long unbroken text in a narrow column fails in all four, each in its own way: off the sheet (letter, resignation_letter), over the next name (memo), broken in the wrong place (press_release). One kit function would settle all four.
- `date`, `subject`, `closing`, `cc`, `paper` and the `to`/`from` parts agree in name and meaning. `to.greeted_as` is titled "Greeting name" in resignation_letter and untitled ("Greeted as") here; `to.organization` is titled Employer there with reason. `cc` is rows of text here and rows of name and title in memo, which memo's brief explains.
- Left edge, text column and narrow column agree. press_release's head stands 5 pt higher than the other three (see its review).

## For the page-design review

- The space above the closing equals the space between two paragraphs, so "Sincerely," reads as another short paragraph.
