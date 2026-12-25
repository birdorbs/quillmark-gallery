# Mutual NDA

## The document's job

Two parties want to talk before they have a deal, and each needs the other to keep what it hears to itself. A founder, a salesperson or a developer fills in a cover page of seven choices; a counterparty, and often their lawyer, reads it; both sign it. The lawyer wants to know three things quickly: is this the standard text, what did you choose, and what did you change. The cover page answers the last two in one table, and the terms behind it print exactly as published.

It founds the agreements kit, which `services_agreement` builds on.

## The source

Common Paper publishes its Mutual NDA in [its own repository](https://github.com/CommonPaper/Mutual-NDA) as two Markdown files, the cover page and the standard terms. The licence statement, read in the repository's `README.md` on 2026-12-23:

> ## What license is this agreement released under?
>
> Common Paper agreements are free to use and modify under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

Both files end with the licence line too, and the quill prints it in both places, as the source does.

**Which version.** The quill carries Version 1.0. On 2026-12-16 Common Paper changed the standard terms file to "Version 1.1" and tagged the repository `1.1`. That change touches one line, the version number and link in the licence line; the eleven sections are the same byte for byte. The cover page in the same tag was not changed: it still incorporates "the Common Paper Mutual NDA Standard Terms Version 1.0 … identical to those posted at commonpaper.com/standards/mutual-nda/1.0" and calls itself Version 1.0. A contract that incorporates Version 1.0 and prints terms labelled 1.1 contradicts itself, and correcting the number on the cover page would alter Common Paper's wording. So the quill pairs the newest cover page with the terms it names, from the last commit that carried them. When Common Paper publishes a 1.1 cover page, moving up is a new file, three numbers in the plate and new checksums. commonpaper.com could not be reached from the build machine, so the web page and its downloads were not compared.

**Fidelity.** `assets/standard-terms.md` is the published file byte for byte, and the kit lays it out. `node design/mutual_nda/verify.mjs` checks the file against its recorded sha256, then compares the source with the rendered PDF character for character, quotation marks included and only whitespace aside: the standard terms on every fixture, and the cover page's fixed text on the blank form. It reports 5,897 and 1,268 characters with 0 differences. On the cover page the "1" of "[1 year(s)]" is a rule to write on and is left out of the comparison, and so are the table's borders and which boxes the source pre-ticks.

**The kit's wider check.** The same script runs the published terms of the kit's other member through the kit: the Common Paper Professional Services Agreement (22,726 characters, 0 differences). The text is fetched when it runs and never kept; `siblings/sources.yaml` records its URL, commit, checksum and licence. It also checks that every value typed in a fixture copies out of the PDF as typed, that no page holds an invisible character, that long values reach Word unchanged, and that seventeen kinds of markup the kit cannot read stop the render.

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

**Looked at.** Common Paper's own page for the agreement (commonpaper.com/standards/mutual-nda), whose cover page is a plain two-column table of terms over a signature block; Stanford's mutual NDA (web.stanford.edu/group/OTL/documents/mutualNDA.pdf), black book type on one-inch margins, numbered paragraphs at full measure, the blanks underlined in the text and the signatures in two columns. Taken from them: one face in black, a modest title, the table of terms, full-measure clauses with run-in names, and underlined answers.

- **What the parties filled in is told by its place.** It stands alone in the right column of the table, and inside a sentence it is underlined, as a blank completed at a desk is. Nothing depends on a colour or on a second typeface, so a photocopy says as much as the PDF.
- **Type.** Literata, a book face with a real semibold for defined terms: 10 pt text, 18 pt title, 13 pt for the title of the standard terms, 8.5 pt notes, page numbers and the licence line. No capitals but the source's own, and no letterspacing.
- **Cover page.** Names in a 126 pt column with their notes under them, wording in the wide column on the right, a rule over the table and hairlines between its rows. The two companies stand on one line under the title, joined by "and", so the first glance says between whom. The names are the fields' own and stand in the header of every later page, unless they need more than two lines there; the blank form prints none.
- **Standard terms.** Numbered paragraphs the full width of the page, each opening with its name in semibold, every number hanging at the left margin. In the PDF a word such as Purpose or MNDA Term links to its row on the cover page and prints as the words around it do.
- **Signatures.** Two columns, one for each party, with a rule under each line; a rule still to be written on is black, and once a value stands on it, a hairline. What is left to sign and date shows by itself.
- **Three pages** on US Letter and A4: the cover page and two pages of terms. A clause of ordinary length stays on one page. The signature table never splits, and the sentence the parties sign under stays with it.

## What Word cannot hold

- Word joins the cover page's hairlines across the gutter, since a Word table has no gutter. The signature table holds an empty column between the parties instead, so each signer has a line of their own.
- On the blank form's Word file, seen in LibreOffice, the drawn rules sit a few points off their place under MNDA Modifications and overrun the margin slightly under Governing Law & Jurisdiction. Print the blank from the PDF.

Checkboxes, their marks, the links to the cover page, the header and the page count all arrive as Word's own.

## Fields no click reaches

In the example, `paper`, which sets the page, and `party_1.signed` and `party_2.signed`, which the unsigned example leaves blank.

## Scripts

Literata covers Latin with its accents, Greek and Cyrillic. A company name in Chinese, Japanese or Korean draws the engine's `typst::missing_glyph` warning.
