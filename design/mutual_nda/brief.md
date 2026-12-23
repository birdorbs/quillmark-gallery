# Mutual NDA

## The document's job

Two parties want to talk before they have a deal, and each needs the other to keep what it hears to itself. A founder, a salesperson or a developer fills in a cover page of seven choices; a counterparty, and often their lawyer, reads it; both sign it. The lawyer wants to know three things quickly: is this the standard text, what did you choose, and what did you change. The page answers all three without a comparison: the fixed wording is in one voice, everything the parties chose is in another.

It founds the agreements kit, which `services_agreement` and `contributor_agreement` build on.

## The source

Common Paper publishes its Mutual NDA in [its own repository](https://github.com/CommonPaper/Mutual-NDA) as two Markdown files, the cover page and the standard terms. The licence statement, read in the repository's `README.md` on 2026-12-23:

> ## What license is this agreement released under?
>
> Common Paper agreements are free to use and modify under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

Both files end with the licence line too, and the quill prints it in both places, as the source does.

**Which version.** The quill carries Version 1.0. On 2026-12-16 Common Paper changed the standard terms file to "Version 1.1" and tagged the repository `1.1`. That change touches one line, the version number and link in the licence line; the eleven sections are the same byte for byte. The cover page in the same tag was not changed: it still incorporates "the Common Paper Mutual NDA Standard Terms Version 1.0 … identical to those posted at commonpaper.com/standards/mutual-nda/1.0" and calls itself Version 1.0. A contract that incorporates Version 1.0 and prints terms labelled 1.1 contradicts itself, and correcting the number on the cover page would alter Common Paper's wording. So the quill pairs the newest cover page with the terms it names, from the last commit that carried them. When Common Paper publishes a 1.1 cover page, moving up is a new file, three numbers in the plate and new checksums. commonpaper.com could not be reached from the build machine, so the web page and its downloads were not compared.

**Fidelity.** `assets/standard-terms.md` is the published file byte for byte, and the kit lays it out. `node design/mutual_nda/verify.mjs` checks the file against its recorded sha256, then compares the words of the source with the words of the rendered PDF: the standard terms on every fixture, and the cover page's fixed text on the blank form. It reports 1036 words and 226 words with 0 differences. It ignores whitespace, a hyphen broken at a line end and the style of quotation marks. On the cover page the "1" of "[1 year(s)]" is a rule to write on and is left out of the comparison, and so are the table's borders and which boxes the source pre-ticks.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `purpose` | text, lines | The bracketed blank under Purpose. The source's suggested sentence is in the description and prints as a hint on the blank, never as a default: it limits what each party may do with what it learns, so it must be chosen. |
| `effective` | date | The gallery's key for the day, titled "Effective Date" as the form has it. The source suggests today's date; the field has no default, because a contract whose date moves each time it is rendered is a trap. |
| `mnda_term` | enum `fixed_term`, `until_terminated`; `fixed_term` carries `years` | The form's two checkboxes. |
| `term_of_confidentiality` | enum `fixed_term`, `in_perpetuity`; `fixed_term` carries `years` | The same shape, so the two read alike. |
| `years` | integer?, 1 to 99 | Optional, so an unanswered count prints a rule and not "0 years". "[1 year(s)]" is one blank in the source, so a filled count agrees in number: "1 year", "2 years". |
| `governing_law`, `jurisdiction` | text | Two blanks under one term. Governing law is text and not an enum of states: the form does not limit it, and a modification can change what Section 9 says around it. |
| `modifications` | richtext, blocks | Lawyers list changes, so it takes paragraphs and lists. The one field that can push the cover page to a second page. |
| `paper` | enum | The gallery's shared field. |
| `party_1`, `party_2` | objects: `name`, `title`, `company`, `notice_address`, `signed` | The two signature blocks, labelled as the form labels them ("Print Name", "Date"). The order is the form's. |

There is no field the cover page does not have, `paper` aside. No signature image: a picture of a signature on a contract invites pasting one in.

## Decisions

- **The unchosen option prints**, as in the source, its box empty and its wording muted. A lawyer can see what was offered and not taken. While neither is chosen both print in full, for a pen.
- **An empty field in a finished document prints its rule and hint.** That is the form saying it is not finished. The description of `modifications` says to write None, so nothing is left open above the signatures.
- **No PDF signature fields.** `qm.signature-field` would put two boxes on the page, and a document with form fields cannot be PDF/UA. Signing services place their own fields over the page, and the paper form needs a rule. The clean, accessible file is worth more.
- **The clauses' parts stay in their sentences.** "(a) …; (b) …" would scan better on separate lines, but tabulating a clause can change what its closing words apply to. The source runs them on; so does the page.
- **No endorsement.** The page carries Common Paper's name only where its own text does. The disclaimer that this quill is not Common Paper's and is not legal advice is in the quill's description and the form's, not on the contract, whose words are not ours to add to.

The blank is a **paper form**: the cover page with rules and empty boxes, the source's bracketed suggestions in small type under the rules, over the full terms.

## Design

- **The idea: two voices.** The agreement speaks in Literata, near-black. The parties speak in Schibsted Grotesk, medium, in the blue of a pen. A reader sees what was agreed without reading what was printed. In the terms, a word such as Purpose or MNDA Term is in the same blue, because the cover page fills it; in the PDF it links there. On a black-and-white printer the change of typeface still carries the difference.
- **One grid.** Names stand in a 118 pt column on the left and wording in the wide column on the right, on the cover page, in the signature table and through the terms. The eleven clause names form an index down the left margin of pages 2 and 3, their numbers hanging.
- **Type.** Literata was drawn for reading books on screens: sturdy, open, with a real semibold for defined terms. The terms are 9.7 pt on 13 pt, in lines of about 70 characters. Its 36 pt cut sets the two titles. Schibsted Grotesk tells I, l and 1 apart, which matters in an address and a company name.
- **Hairlines, not boxes.** A light rule opens each term, broken at the gutter so the two columns read as columns. The only heavier rules are the ones a pen writes on.
- **Three pages** on US Letter and A4: the cover page and two pages of terms, no smaller than the cover. A clause of ordinary length stays on one page. The signature table never splits, and the sentence the parties sign under stays with it.

## What Word cannot hold

- `docx::font_weight_flattened`: the medium weight of the parties' words becomes regular. The typeface and the blue remain.
- Word joins the hairlines and the signature rules across the gutters, since a Word table has no gutter.
- On the blank form's Word file, seen in LibreOffice, the drawn rules sit a few points off their place under MNDA Modifications and overrun the margin slightly under Governing Law & Jurisdiction. Print the blank from the PDF.

Checkboxes, their marks, the links to the cover page, the header and the page count all arrive as Word's own.

## Fields no click reaches

In the example, `paper`, which sets the page, and `party_1.signed` and `party_2.signed`, which the unsigned example leaves blank.

## Scripts

Literata and Schibsted Grotesk cover Latin with its accents. A company name in Chinese, Japanese or Korean draws the engine's `typst::missing_glyph` warning.
