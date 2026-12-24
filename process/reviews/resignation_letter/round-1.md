# resignation_letter 0.1.0, round 1

The idea is right and most of the hard part is done well: the form is short, the wording is plain, no reason is prompted for, and every date I recounted by hand is counted correctly, month ends and leap year included. It is not ready to ship, for three reasons that all sit in the heart of the letter. When the notice runs out at a weekend the page states as fact a "last working day" that its own warning says it does not believe. One kind of disagreement between notice and day passes in silence. And a letter with no sender's name comes out clean, with "Sincerely," over nothing and no warning. After those, the page is correct but plain: the sender's block is typed rather than composed, and the last day, which the brief calls the one idea, is crammed between two lines in the narrow column.

## Counted by hand

| Given | Notice | By hand | Page |
| --- | --- | --- | --- |
| Fri Oct 2 2026 (example) | 2 weeks | Fri Oct 16 | same |
| Mon May 4 2026 (`minimal`) | 2 weeks | Mon May 18 | same |
| Mon Aug 31 2026 (`a4`) | 1 month | Wed Sep 30 | same |
| Mon Jun 1 2026 (`disagrees`) | 30 days | Wed Jul 1 | same, in the warning |
| Sat Nov 28 2026 (`maximal`) | 3 months | Sun Feb 28 2027; Friday before, Feb 26 | typed Friday accepted |
| Fri Nov 13 2026 (`immediate`) | 0 | the same day | same |
| Thu Dec 24 2026 | 2 weeks | Thu Jan 7 2027 | same |
| Thu Dec 24 2026 | 1 month, A4 | Sun Jan 24 2027 | same, warns |
| Jan 31 2027 / Jan 31 2028 | 1 month | Sun Feb 28 / Tue Feb 29 | same |
| Dec 31 2026 | 2 months | Sun Feb 28 2027 | same, warns |
| Mon Oct 5 2026 | 11 weeks | Mon Dec 21 | same |
| Dec 31 2026 | 366 months | Sat Jun 30 2057 | same, warns |

## Must fix

1. **A weekend is stated as the last working day.** `plate.typ`, `leaving` and the `weekend` warning. Give one month's notice in the UK on Thursday 24 December and the letter says "My last working day will be Sunday 24 January 2027." The warning asks the writer to choose, but the page still carries the sentence, and a person in a hurry, or a program sending JSON, downloads it. Two in seven monthly notices land here. For an office worker the sentence is false, and the employer files it. Suggestion: when the day is counted, not typed, and falls on a Saturday or Sunday, print only what is known: "My notice ends on Sunday 24 January 2027." Keep "last working day" for a typed day or a counted weekday, and let the label beside it follow ("Notice ends"). Keep the warning as the invitation to type the working day.
2. **Two days' notice, leaving today, no warning.** `plate.typ`, `agrees`. Date Friday October 2, `notice: 2`, `notice_unit: days`, `last_day: 2026-10-02` prints "with two days' notice. My last working day is Friday, October 2, 2026" and says nothing. The count lands on Sunday, the Friday before is the letter's own date, and the weekend exception accepts it. One day's notice given on a Friday does the same. This is the disagreement the quill exists to prevent. Suggestion: accept the Friday before only where it is later than the letter's date. Add a fixture.
3. **No sender, no warning.** A document with a position, a notice and a date but no `from.name` renders without one word from the plate: no name at the top, "Sincerely," with nothing beneath. The same document without `to.name` drops the greeting silently and opens on "Resignation". An unsigned resignation is not a resignation, and both names sit in groups the form shows as closed pills, `To` and `From`, below Paper (`form-full.png`), where a stressed writer is likeliest to miss them. Suggestion: once the letter resigns, warn at `from.name` when it is blank, and at `to.name` when both it and `greeted_as` are.

## Should fix

1. **The last day is not given the prominence the brief claims.** Page 1, right column. "October 2, 2026 / LAST DAY / October 16, 2026" sits on three consecutive lines at one pitch, so the 6.6 pt label belongs as much to the date above as to the one below. For "effective immediately" the same date prints twice around it (`immediate`). Suggestion: a clear half line or more above the label, and a label ("Date" or "Given") on the first date so the two read as a pair. If one thing on this page deserves semibold or body size, it is the second date.
2. **The sender's block is bare, not composed.** Top left. Name, address and contact are one size, one weight and one colour, identical to the recipient's block 100 pt below, so the page opens with two interchangeable lists. With only a name and an email (`minimal`, `disagrees`) it is a stray line in the corner. Rejecting a company letterhead was right; giving a person nothing was not the only alternative. Suggestion, still private and modest: the name in the body size or semibold with the details under it, or the name on the left with the address and contact set in the narrow column that the rest of the page already uses.
3. **An ordinary British address draws a warning.** `to.address` with building, street, town and postcode, under a name, title and employer, is seven lines: "This address is too tall for the envelope's window. Shorten it to 6 lines." The help says the address can be left out for a letter handed over, but the warning does not say it, and it tells a worried person to damage a correct address. The page itself still looks fine. Suggestion: "Only matters if you post it in a window envelope: leave out the title or put two lines on one."
4. **The body of the page reads clipped for so personal a letter.** "Dear Thea," is followed by a bold "Resignation" and then "I am resigning from my position as Job Captain at Calder & Wynn, with two weeks' notice." The word arrives twice in two lines and the comma before "with" is limp. Suggestion: set the subject above the greeting where US business form also allows it, or drop it when the greeting is a first name; and word the notice as a clause of its own: "I am resigning from my position as Job Captain at Calder & Wynn and giving two weeks' notice."
5. **In Word the label touches the date.** `example.docx` through LibreOffice: "LAST DAY" collides with the top of "October 16, 2026". The brief records it as standing closer; it overlaps visually on the one coloured element of the page. The added space in item 1 may cure it; check again.

## Polish

1. **Contradictory pages still state both.** `notice: 0` with a day four weeks later prints "effective immediately. My last working day will be Friday, October 30, 2026." The warning is good and specific. Where the two cannot both be true (notice 0 and a later day; a day before the letter), consider printing the typed day alone.
2. **Working longer than the notice requires** (October 5, two weeks, last day October 30) is warned about in the same words as leaving early. It harms nobody; a softer sentence for a later day would spare the writer who is being generous.
3. **A day glued to its weekday leaves a short line on A4.** `a4`: "My last working day will be" breaks well short, with "Wednesday 30 September 2026." alone below. Let it break after the weekday, as the US form does.
4. **A position ending in a full stop** prints "as Clerk. at Bexley Dental". Trim a final stop from `position` unless it is an abbreviation's, or leave it and say so in the brief.
5. **Order of the form.** Closing, Copies to and Paper stand between the last day and the two names. Groups must follow ungrouped fields, so little can move, but the description could say "then open To and From", since they arrive closed.
6. **The sample** is warm and brief. "Punch list" and "glass log" in one sentence are jargon to most people who will copy it; one of them would do.

## What holds

`npm run check` passes with the one intended warning. The blank prints the date only. Two pages, long names, four copies and an eight-line sender's address overlap nothing. An employer ending in "Co." gets no second stop where the sentence ends on it. The title and author of the PDF are right. Provenance is true and complete. The schema is short and a model can fill it from the descriptions. No reason is asked for.

## Renders looked at

Example at 110 and 200 ppi, blank, `minimal`, `maximal` (both pages), `a4`, `immediate`, `disagrees`; Word through LibreOffice; the form. My own, in `/home/user/scratch/resignation_letter/critic/`: `p1-twoweeks`, `p2-today`, `p2b-today-default-two`, `p3-uk`, `jan31`, `jan31b`, `dec31`, `nov30`, `mon2w-fri`, `later`, `before`, `zero-later`, `zero-sunday`, `one-day-mon-weekend`, `satgiven1day`, `fri-two-days`, `nodate`, `nodate-both`, `dateblank`, `nothing-but-names`, `typed-weekend`, `eleven`, `no-position`, `no-names`, `no-sender`, `hostile`.
