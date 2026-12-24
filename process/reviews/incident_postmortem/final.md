# incident_postmortem: final review

Must fix 2 (both in the kit), should fix 3, polish 5. Gate: `check` passes, `references` same. Documents named below are in `/home/user/scratch/final/incident_postmortem/` (`ordinary.md`, `awkward.md`, `open.md`) and `/home/user/scratch/final/eng/run2/` or `eng/p/` (the rest).

## Must fix

1. **KIT. A long name beside a long address stops the render** with `unknown variable: unbroken` (`report-kit/kit.typ:366`; the name is defined at 621, below its use). Seen here with `Hubert Blaine Wolfeschlegelsteinhausenbergerdorff` and his 67-character address. Details and the fix tried: security_report/final.md, must fix 1.
2. **KIT. An address with an apostrophe prints changed.** `quot-incident_postmortem.md`: `siobhan.o'brien@x.example` prints, and copies out, as `siobhan.o’brien@x.example`, another address. Turn smart quotes off for the address in `byline`.

## Should fix

1. **An author without a name is dropped in silence.** `awkward.md` has `{role: Night shift}` as its second author; the page and the warnings say nothing. A blameless document is where people sign as a team. Print the role in the name's place and warn, as design_doc does for a reviewer.
2. **Rows left empty print as empty sections.** `ip-empty.md`, what a pressed "+ Add" leaves: `timeline: [{}]` prints the heading Timeline and "All times are in UTC." over nothing; `contributing_factors: [""]` and `went_well: [""]` each print a heading and a bare dash. security_report filters first and prints nothing. Round 1 found the same there, and only that quill was fixed.
3. **"Report" means two things in the family.** Here the label stands over the status and the date (`REPORT  FINAL  Oct 12, 2026`); in security_report it stands over the number. design_doc says Status and Document. Use Status here, with Issued for the date.

## Polish

1. `time_zone` holds 24 characters, and `America/Argentina/Buenos_Aires` is 30. The help shows only short forms; either raise the bound or say "an abbreviation".
2. Where the incident spans two years, the dates leave the bars about 30 pt, too short to compare (`awkward.md`). The dates could wrap instead.
3. Word: a day that runs on to a second page loses its repeated label, with `docx::shape_dropped` and `docx::ink_dropped` (`ordinary.md`, `maximal`). In LibreOffice the day's label is also left alone at the foot of page 1. The brief's Word section records neither.
4. KIT. A summary that runs over a page draws its closing rule at the foot of the first page too, so it looks finished (`maximal`, pages 1 and 2).
5. The type of an action prints as one grey word under it with no label. A reader who has not seen the form may not know what "Process" is.

## Where the form misled me

- An event with a comma in a YAML flow row lost its second half (`{at: .., event: The third customer .., who pages ..}`). The engine warned of an unknown field. The examples in the schema quote such rows, so a careful copier is safe.
- Nothing else. The four times, the rows and the lessons went in right the first time.

## Checked

- **Arithmetic by hand.** Example: 27 min, 41 min, 1 h 8 min, 3 h 21 min; −31 d 20 h, −30 d 5 h (rounded from 4 h 41), −41 min; `notAfter` 13:00Z is 06:00 PDT; September 6 to October 6 is 30 days; 19 of 130 is 14.6%, and 6.0% of 130 is 8, so 11 more. `maximal`: 6 h 25, 1 h 17, 5 h 8, 1 d 12 h 18; 56 / 6.1 is 9.2. `undetected`: 4 d 9 h 42. Mine: 42 min, 17 h 8 min, 14 d 4 h and 5 s over New Year. All right.
- **Weekdays**: September 4 (Friday), September 6 (Sunday) and October 6 (Tuesday) 2026, January 22, 2027 (Friday). Right.
- Order of times wrong: warned at the field, no durations. Four marks on shared seconds: right (`mom.md`). An open incident says so.
- **Pages.** The example, the blank, all fixtures and my documents: no overlap or clipping. The page's text matches what was typed, with no invisible characters.
- **Round 1.** Nothing it lists as must or should has come back.
- Provenance, licences and the catalogue's description are true.

## For the page-design review

- The bars are specks where the total runs far past the mitigation, which is the ordinary case (`ordinary.md`: 42 min of 17 h). The figures carry it.
- The gap between two days on the rail is large beside the gap between two events.
- The heavy tail of white on page 4 of the example.
