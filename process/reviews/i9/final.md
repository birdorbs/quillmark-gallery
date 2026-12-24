# i9, final review

**Must fix 0. Should fix 0 of its own (two shared ones are in `w9/final.md`). Polish 1.** The edition is current: `i-9.pdf` downloaded from uscis.gov on 2026-12-24 is edition 01/20/25, expiring 05/31/2027, byte-identical to `design/i9/source/i-9.pdf`, and uscis.gov/i-9 names that edition.

## Must fix

None.

## Should fix

None of its own. Shared, in `/home/user/reviews/w9/final.md`: 2 (the main description never shows in the editor; here it holds who fills which section and by when, that dates are not checked, and that the employer must give the employee the instructions) and 3 (the catalogue's "checked fields"). For 2, "by the first day of work" and "within three business days after it" would fit the descriptions of `section_1` and `section_2`, which the editor does show.

## Polish

1. `additional_information` in Section 2 prints at 12 pt beside entries at 9 pt, and is the loudest thing on page 1 when used (`maximal`, my `b`). The brief gives the reason: the engine offers no size.

## Checked and sound

- **Documents.** `a`: a citizen with a U.S. passport and a former name, List A. `b`: a Canadian address, a 53-character last name, a letter outside Windows-1252 as middle initial, item 4 with N/A and a foreign passport, long List B and C titles, a receipt, a preparer, a rehire with a new name. Every value fell on its line on pages 1, 3 and 4; text that shrank under 6 pt and letters lost to `?` all warned. A hyphenated social security number, a ZIP+4, a two-character initial, a fifth preparer and a List B document under List A each warn at the field.
- **Pages.** Pages 1, 3 and 4 of the example, `minimal`, `list-a`, `maximal` and my two; page 2 by the mapping script.
- **Facts.** Read against the instructions of 01/20/25: the deadlines and the short-hire rule, one name only, the ITIN ban, when the social security number is voluntary, who counts as a noncitizen national, conditional residents, refugees and asylees, N/A for no expiry, seven to nine and eleven digits, E-Verify's photograph, rehire within three years, and the quoted paragraph on reverification. All agree. The two USCIS quotations from the instructions in `provenance.yaml` stand on page 6 of them.
- **Dates.** In `maximal` both rehires (01/08/2029, 09/03/2030) are within three years of the first form (December 2027), and each document is valid on the day it is used.
- **Gate.** `npm run check` passes i9 and `npm run references` says `same`. The run also named a stale copy of a kit in `resume_two_column`, another agent's work in progress. `form-mapping.mjs` says every box answers its line and finds only the edge pixels `provenance.yaml` declares.
- **Round 1.** Nothing has come back.

## For the page-design review

None: the page is the government's.
