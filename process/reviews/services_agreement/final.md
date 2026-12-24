# services_agreement: final review

Must fix 0, Should fix 2, Polish 4.

Documents: `/home/user/scratch/final/services_agreement/ordinary.md` (a school and a freelancer, hourly, no deliverables), `awkward.md` (A4, yen, 20 deliverables, long names, "None" fields left out), `/home/user/scratch/final/t/s1.md` and `s2.md` (contradictions).

## Must fix

None.

## Should fix

1. **A count of one prints "1 days".** `payment_days: 1` gives "1 days from the date of the invoice."; `rejection_days: 1` and `resubmission_days: 1` give "is 1 days from each delivery" and "is 1 days from Customer's notice" (`awkward.md`, `s1.md`). The schema allows 1 in all three. `mutual_nda` already agrees "1 year" and "2 years".
2. **The Increased Cap warning sits on the choice, not on the number.** In `s1.md` both caps are multiples of 1. The warning is raised at `key_terms.increased_claims.value`, the drop-down, which is right as it stands; the slip is in `.multiple` (or `.amount`). The brief says contradictions "warn at the field". The message also names neither figure nor what to do.

## Polish

1. **Inline code in Services loses its voice.** "`rsync`" prints in a small serif among the blue sans (`awkward.md`, page 1). No monospaced face is carried and `kit.value` has no rule for raw text. Any quill of the kit with a `richtext` field that passes through `kit.value` has it. A `raw` rule in `value` that keeps the sans would settle it. That would change what an existing call draws, though no example or fixture uses code.
2. **"None" is bold under Deliverables and medium in every other row** (`ordinary.md`, `hourly`), since it prints as a deliverable's name.
3. A deliverable named None that also has requirements prints "None / Weekly report" (`s1.md`). It warns only when acceptance is required.
4. `customer.name` and `provider.name` are titled "Signer's Name", the same key in `mutual_nda` "Print Name"; `governing_law` holds "The laws of the State of Maine" here and "Maine" there. See `mutual_nda/final.md`.

## Checked and right

- **Wording.** I downloaded `psa.md` from the recorded URL. Its sha256 matches and the asset is byte for byte the source. My own comparison of the terms in `ordinary.pdf`: 22,726 characters, 0 missing. In `awkward.pdf` the only breaks were at page turns, where the header stands. `verify.mjs`: 0 failures, 27 linked terms, each with a row.
- Section 6.1 ends without a full stop. That is the source's.
- **Help against the terms**, read clause by clause: 12 months after the last SOW ends (5.1), insurance for six months after (10.1), U.S. dollars by default (4.1), disputes within the Payment Period (4.4), written authorization of third-party materials (2.4(a)), each SOW a separate agreement (1.1), which claims the caps and the damages waiver reach (8.1 to 8.3), "the Key Terms" ending every SOW (5.3(a)). All agree.
- Example dates: work starts after the Effective Date, and all three deliverables fall inside the SOW Term. The caps, 1x and 3x of $48,000, are in order.
- The warnings for reversed dates, work before the Effective Date, acceptance with no deliverable, claims of None under a cap and a cap that is not higher all fired where they should; the ordinary document drew none.
- 20 deliverables across a page turn, a 12-digit amount, Cyrillic and Icelandic names, a 95-character address: nothing clips or overlaps.
- Cover pages of the example, the blank and every fixture looked at, and the full terms in the example. The terms pages of the fixtures were checked by text only. The Word cover pages read as the same document in LibreOffice.
- `npm run check`: pass. References: same.
- Not checked: whether Common Paper publishes a cover page elsewhere. No lawyer has read the cover page, as the brief says.
- **The earlier review**, read after these findings: nothing it lists has come back.

## For the page-design review

- The terms open on page 4 under a second "Professional Services Agreement", the source's title, though the cover page calls them the Standard Terms. In `mutual_nda` the same place reads "Standard Terms". A reader sent to "the Standard Terms printed after it" finds no such heading. The title is the publisher's and must stay; a running header that says "Standard Terms" could help.
- The left column's notes make most one-line rows two or three lines taller than their answers.
