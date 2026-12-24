# contributor_agreement: final review

Must fix 0, Should fix 2, Polish 2.

Documents: `/home/user/scratch/final/contributor_agreement/ordinary.md` (a lone maintainer, a contributor in Portugal), `awkward.md` (A4, long steward, project and addresses, Vietnamese and Japanese names), `/home/user/scratch/final/t/c1.md` to `c4.md` (parts missing or wrong).

## Must fix

None.

## Should fix

1. **A form can be posted with no project and no warning.** `c3.md` fills in the steward and leaves `project` out: the page reads "manager of ______. To clarify", and nothing is said. A blank steward's name, email or nonprofit choice each warns. The project's rule is no form field either, so a contributor cannot fill it on screen. Warn at `project` once the form is started.
2. **The brief states the Word weight change backwards.** It says `docx::font_weight_flattened` makes "the medium weight of the filled-in words" regular. For this quill the export says the opposite, "Word shows Schibsted Grotesk's regular weight as medium": the small notes gain weight and the filled-in words keep theirs. It is true of the two siblings, from which it seems to have been copied.

## Polish

1. **The running title wraps to two lines in the Word file** ("Individual Contributor License / Agreement"), seen in LibreOffice on pages 2 and 3. `services_agreement` guards against this with a space after its title.
2. **An address for signed forms that is not an address prints without a word** (`c4.md`, "not an address"), while a privacy policy without `https://` warns. The plate already tests the address to decide on a link.

## Checked and right

- **Wording.** I downloaded the ASF's PDF and its FAQ from the recorded URLs; both sha256 match. My own word-by-word comparison of the PDF with `ordinary.pdf` found only the changes the brief lists: the steward and project for the Foundation, the address, the version number, the marks and lines about public profiles, the account ids and their note, the nonprofit promise, the privacy sentence and the derivation note. `verify.mjs`: 0 failures, 13 changes.
- **The FAQ's conditions.** The quotation in the brief and in `provenance.yaml` is exact. The ASF is named on the page only in the note that the version is derived and differs.
- The posted form carries eight text fields: seven on page 1 and the date on page 3. Each lies over its rule and has a spoken name. I read them from the PDF; I did not type into them in a reader.
- Long steward, project, email and policy addresses break after their marks and copy out as typed. Four account ids and a four-line address fit.
- Missing Japanese glyphs draw boxes and warn, as the brief says.
- Every fixture, the example and the blank looked at.
- `npm run check`: pass. References: same.
- The open question about scope (one project named, every product of the steward licensed) is stated plainly in the description, the help and the brief. It still needs the owner's answer and a lawyer's wording.
- **The earlier review**, read after these findings: nothing it lists has come back. The Word form still drops or misplaces rules, which the help now tells the maintainer.

## For the page-design review

- Clause 1 splits across pages 1 and 2 in every document; on the blank it breaks in the middle of the definition of control.
- Page 3 is more than half empty in most documents.
- Clauses 4 to 8 have a number alone in a wide left column. The source gives them no names.
