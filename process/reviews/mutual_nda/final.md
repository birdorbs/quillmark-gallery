# mutual_nda: final review

Must fix 0, Should fix 2, Polish 2.

Documents: `/home/user/scratch/final/mutual_nda/ordinary.md` (a publisher and an illustrator who signs for herself), `awkward.md` (long names, Greek, Cyrillic, Japanese, lists and a table), `/home/user/scratch/final/t/n1.md`.

## Must fix

None.

## Should fix

1. **A party without a company drops out of the running header and the PDF's author.** The help for `company` says "Leave blank for a person signing for themselves". Doing so (`ordinary.md`) gives pages 2 and 3 the header "Reedmace Press LLC" and the author "Reedmace Press LLC"; Pilar Quiñones is in neither. In `n1.md`, with two individuals, both are empty. The loose pages of terms then do not say whose they are. Fall back to `name` where `company` is blank, in `companies` and in `author`.
   - The sibling differs: `services_agreement` tells a person to write their own name in `company`, and its header is right.
2. **`governing_law` means two things in the family.** Here it is a bare state ("Maine"), because Section 9 supplies "the laws of the State of"; in `services_agreement` the same key holds "The laws of the State of Maine". Carrying that value across (`n1.md`) prints it with no warning, so Section 9 reads "the laws of the State of The laws of the State of Maine". The help explains it; the plate could warn at `governing_law` when the value contains "law". The page's words must stay as they are.

## Polish

1. The signer's name is titled "Print Name" here and "Signer's Name" in `services_agreement`, for the same key and the same printed row. "Print Name" is the source's label but reads as an instruction in a form.
2. Following the help for a person signing for themselves leaves open rules beside Title and Company, while the help for `modifications` asks for None "so no blank is left on a signed page". One sentence could reconcile them.

## Checked and right

- **Wording.** I downloaded both source files from the recorded URLs. Their sha256 match, and `assets/standard-terms.md` is byte for byte the source. My own comparison (not the repo's script) of the terms in the two new PDFs with the source: 5,897 characters, 0 differences but the running header. The cover page's fixed text was read against the source line by line: the same. `verify.mjs`: 0 failures.
- Licence line in both places, as in the source. Version pairing is as the brief says. commonpaper.com was not tried; the claim that the text matches the web page is unchecked.
- Leap day, 1 and 99 years, "year" and "years", 102-character company, five-line address, table and lists in modifications: nothing clips or overlaps.
- Missing Japanese glyphs draw boxes and warn, as the brief says.
- The cover pages of every fixture, the example and the blank looked at; page 3 of the fixtures was checked by text. The Word file reads as the same document in LibreOffice. The form's order and labels are sensible.
- `npm run check`: pass. References: same.
- **The earlier review**, read after these findings: nothing it lists has come back. The address copies clean, a choice not taken leaves no rule, the PDF names its authors where a company is given, and a continued term repeats its name.

## For the page-design review

- Where the signatures move to page 2, page 1 ends early (`unbroken`: nearly half the page is empty) and nothing says the signatures follow. The brief records why.
