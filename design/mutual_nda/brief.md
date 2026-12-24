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

**Fidelity.** `assets/standard-terms.md` is the published file byte for byte, and the kit lays it out. `node design/mutual_nda/verify.mjs` checks the file against its recorded sha256, then compares the source with the rendered PDF character for character, quotation marks included and only whitespace aside: the standard terms on every fixture, and the cover page's fixed text on the blank form. It reports 5,897 and 1,268 characters with 0 differences. On the cover page the "1" of "[1 year(s)]" is a rule to write on and is left out of the comparison, and so are the table's borders and which boxes the source pre-ticks.

**The kit's wider check.** The same script runs the published terms of the kit's next two members through the kit: the Common Paper Professional Services Agreement (22,726 characters, 0 differences) and the Apache ICLA V2.2 (4,756, 0 differences). The texts are fetched when it runs and never kept; `siblings/sources.yaml` records each URL, commit, checksum and licence. It also checks that every value typed in a fixture copies out of the PDF as typed, that no page holds an invisible character, that long values reach Word unchanged, and that seventeen kinds of markup the kit cannot read stop the render.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `purpose` | text, lines | The bracketed blank under Purpose. The source's suggested sentence is in the description and prints as a hint on the blank, never as a default: it limits what each party may do with what it learns, so it must be chosen. |
| `effective` | date | The gallery's key for the day, titled "Effective Date" as the form has it. The source suggests today's date; the field has no default, because a contract whose date moves each time it is rendered is a trap. |
| `mnda_term` | enum `fixed_term`, `until_terminated`; `fixed_term` carries `years` | The form's two checkboxes. |
| `term_of_confidentiality` | enum `fixed_term`, `in_perpetuity`; `fixed_term` carries `years` | The same shape, so the two read alike. |
| `years` | integer?, 1 to 99 | Optional, so an unanswered count prints a rule and not "0 years". "[1 year(s)]" is one blank in the source, so a filled count agrees in number: "1 year", "2 years". |
| `governing_law`, `jurisdiction` | text | Two blanks under one term. Governing law is text and not an enum of states: the form does not limit it, and a modification can change what Section 9 says around it. It holds the state's name alone, because Section 9 supplies "the laws of the State of"; `services_agreement` has no such sentence and holds the whole phrase. A value that says "law" or "state" itself warns, since the sentence would read twice. |
| `modifications` | richtext, blocks | Lawyers list changes, so it takes paragraphs and lists. The one field that can push the cover page to a second page. |
| `paper` | enum | The gallery's shared field. |
| `party_1`, `party_2` | objects: `name`, `title`, `company`, `notice_address`, `signed` | The two signature blocks, labelled on the page as the form labels them ("Print Name", "Date"). The order is the form's. A person signing for themselves writes their own name under `company` and None under `title`, so no blank is left open; where `company` is blank, the header and the PDF's author take `name`, so loose pages of terms still say whose they are. |

There is no field the cover page does not have, `paper` aside. No signature image: a picture of a signature on a contract invites pasting one in.

## Decisions

- **The unchosen option prints**, as in the source, its box empty and its wording muted. A lawyer can see what was offered and not taken. While neither is chosen both print in full, for a pen. Once one is, the other's blank prints as the source words it, "[1 year(s)]", and not as a rule: an open blank on a signed page invites a number.
- **An empty field in a finished document prints its rule and hint.** That is the form saying it is not finished. The description of `modifications` says to write None, so nothing is left open above the signatures.
- **A long address is never altered to fit.** It stays whole where it fits, is set up to 14 percent smaller where that is enough, and otherwise breaks after `@`, `/` or `.`, with nothing added to its text. Section 11 makes the notice address the place notice is given, so it must copy out as typed. Where an address breaks at a hyphen, the hyphen is its own.
- **The signature block stays whole**, so a cover page it does not fit on ends early and the block opens the next page. A line pointing there would add words to the agreement.
- **A term that continues onto another page repeats its name** there, in the muted grey.
- **No PDF signature fields.** `qm.signature-field` would put two boxes on the page, and a document with form fields cannot be PDF/UA. Signing services place their own fields over the page, and the paper form needs a rule. The clean, accessible file is worth more.
- **The clauses' parts stay in their sentences.** "(a) …; (b) …" would scan better on separate lines, but tabulating a clause can change what its closing words apply to. The source runs them on; so does the page.
- **No endorsement.** The page carries Common Paper's name only where its own text does. The disclaimer that this quill is not Common Paper's and is not legal advice is in the quill's description and the form's, not on the contract, whose words are not ours to add to.

The blank is a **paper form**: the cover page with rules and empty boxes, the source's bracketed suggestions in small type under the rules, over the full terms.

## Design

- **The idea: two voices.** The agreement speaks in Literata, near-black. The parties speak in Schibsted Grotesk, medium, in the dark blue of a pen, `#0a1a6b`. A reader sees what was agreed without reading what was printed. In the terms, a word such as Purpose or MNDA Term is in the same blue, because the cover page fills it; in the PDF it links there. In greyscale the blue is a shade darker than the printed ink (luma 30 against 32) and the medium weight a step heavier, so on a black-and-white printer the parties' words stand at least as strong as the agreement's, and the typeface tells them apart.
- **One grid.** Names stand in a 124 pt column on the left and wording in the wide column on the right, on the cover page, in the signature table and through the terms. The eleven clause names form an index down the left margin of pages 2 and 3, their numbers hanging.
- **Type.** Literata was drawn for reading books on screens: sturdy, open, with a real semibold for defined terms. The terms are 9.7 pt on 13 pt, in lines of about 70 characters. Its 36 pt cut sets the two titles. Schibsted Grotesk tells I, l and 1 apart, which matters in an address and a company name.
- **Title, then parties.** The title runs nearly the width of the page, and the two companies stand under it in their own voice, so the first glance answers what this is and between whom. The names are the fields' own and stand in the header of every later page too; the blank form prints none, and no word is added to the agreement.
- **Rules by job.** A dark rule opens the cover page's table and hairlines part its rows, broken at the gutter so the two columns read as columns. In the signature table a rule still to be written on is grey and heavier; once a value stands on it, it is a hairline. What is left to sign and date shows by itself.
- **Three pages** on US Letter and A4: the cover page and two pages of terms, no smaller than the cover. A clause of ordinary length stays on one page. The signature table never splits, and the sentence the parties sign under stays with it.

## What Word cannot hold

- `docx::font_weight_flattened`: the medium weight of the parties' words becomes regular. The typeface and the blue remain.
- Word joins the cover page's hairlines across the gutter, since a Word table has no gutter. The signature table holds an empty column between the parties instead, so each signer has a line of their own.
- On the blank form's Word file, seen in LibreOffice, the drawn rules sit a few points off their place under MNDA Modifications and overrun the margin slightly under Governing Law & Jurisdiction. Print the blank from the PDF.

Checkboxes, their marks, the links to the cover page, the header and the page count all arrive as Word's own.

## Fields no click reaches

In the example, `paper`, which sets the page, and `party_1.signed` and `party_2.signed`, which the unsigned example leaves blank.

## Scripts

Literata and Schibsted Grotesk cover Latin with its accents. A value in Greek or Cyrillic prints in Literata, which has both scripts and Schibsted Grotesk neither: the blue remains, the change of typeface does not, and nothing warns. A company name in Chinese, Japanese or Korean draws the engine's `typst::missing_glyph` warning.
