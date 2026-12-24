# meeting_minutes: final review

Strong first page, true to the agenda. Must fix 0, Should fix 4, Polish 3. Own documents: `/home/user/scratch/final/meeting_minutes/ord.md` (an allotment society's annual meeting, draft, to sign) and `awk.md` (16 items over midnight, 24 people, long names, no chair).

## Must fix

None.

## Should fix

1. **A long double-barrelled name breaks inside a word in the actions table.** `awk.md` page 1: "Wilhelmina Kon / stantinopoulou- / Vandenbroucke", with no hyphen. The Owner column has `breaks: true`, and the kit breaks any run of 30 characters or more, which "Konstantinopoulou-Vandenbroucke" (31) is. It should break at the name's own hyphen first. The same rule is on titles and owners elsewhere in this plate.
2. **An end after midnight does not say so.** `awk.md` prints "22:45–01:10", and the `draft` fixture "22:30–00:50"; the agenda of the same meeting prints the weekday beside the end. The kit's README asks a plate to say it.
3. **Someone who joined by phone is printed as "online".** The help for `attendance` says "remote joined by phone or video", and a person with `remote` and the role "Dialled in by phone" prints "Dialled in by phone, online". "remote" would be true of both.
4. **A meeting name of two lines puts the running header 3.7 mm from the paper's edge**, as in `meeting_agenda/final.md`.

## Polish

1. A next meeting with a time and no date prints "09:00" alone under its label, with no warning.
2. In the signing block "Chair" and "Note taker" each stand twice, as the label and as the title.
3. The help for `status` says "Choose draft when an agenda is turned into minutes", which is one path of several; "Choose draft until the group approves them" covers all.

## Checked and right

- Every decision and action in my two documents and the example is in the list at the top with the right item number, once, and grouped by owner whatever the capitals ("li wu", "Li Wu").
- The example keeps the agenda's words; dates and weekdays are right, and its figures agree with `report`.
- Warnings read in the plate name the field at fault; I did not trigger each one.
- Schema: filled from the schema alone.
- Papers: provenance agrees, no unused font, the catalogue line holds for the example. In `maximal` and `awk.md` the actions run on to later pages.
- Word through LibreOffice: three pages, the third with the approval alone, as the brief says.
- Gate: `check` passes; its list of fields no click reaches is the one the brief explains. `references` says `same`.

## Looked at

My two documents (page 2 of `ord.md` only in the first pass), one probe, the example, blank and all five fixtures, the Word file, the whole form.

## For the page-design review

- Beside the agenda, the dash in the time range is spaced a little wider here.

## Against round 1 (read after the findings above)

Must fix 1, a long link printing under the owner's name, is gone. Its cure is the cause of Should fix 1 above: the rule that breaks long links also breaks long names. Nothing else it lists has come back in what I rendered.
