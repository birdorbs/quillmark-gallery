# contributor_agreement 0.1.0, round 1

## Verdict

The adaptation is careful and the words are right: I fetched the ASF's PDF and FAQ myself (both hashes match), ran my own word diff of the source against the posted form, and found no change the brief does not list. The FAQ quotation is exact, and the page meets its conditions: the ASF is named only in the note that the version is derived and differs. Nothing overlaps or clips on any document I tried. It is not ready, for two reasons. The posted PDF cannot be filled in on screen, although the ASF's own can and this quill's main use is to be posted for others to complete. And two legal effects of the adaptation are not recorded or told to anyone: dropping the nonprofit promise removes the only thing the steward promises in return, and naming one project over terms that license every product of the steward invites a contributor to misread the scope. The layout should also change: page 1 is 44% empty because of a forced page break the document does not need.

## Must fix

1. **The posted form cannot be filled in.** `plate.typ:64-82`, `:91-95`; `posted.pdf` has no form fields. The source PDF has ten: Full Name, Family First, Public Name, Postal Address, Postal Address 2, Country, E-mail, Preferred Apache id(s), Notify Project, Date. The ASF's instructions tell contributors to use a form filler. Here a contributor must print, write by hand, scan and email, or draw text over the page. The brief never mentions the loss.
   *Suggestion:* where a contributor value is blank, place `qm.form-field(.., field: "contributor.…")` over the rule. I tried it on Country in a scratch copy and it renders as a working field. Limits to settle: width must be an absolute length, there is no checkbox (that box stays hand-marked), Word drops the field, and a PDF with fields is a tagged PDF and not PDF/UA-1. Leave the signature to be drawn. This is probably a new optional parameter on `kit.value`. If it is decided against, say so in the brief and in the `contributor` description, so a maintainer knows what they are posting.

2. **Leaving out the nonprofit promise has a legal effect the brief does not record.** Brief, change 11 and "Sentences that needed a decision"; `Quill.yaml:52-57`. The sentence opens "In return". It is the steward's only undertaking in the document. Without it the contributor grants an irrevocable licence and the steward promises nothing, so a lawyer will ask about consideration where the law needs it. The brief says only that contributors gain from the sentence. Other published CLAs do without such a promise, so omission is defensible; doing it unrecorded is not. The field's help does not tell the maintainer either.
   *Suggestion:* record the effect in the brief. Add to the help: "It is the only promise the steward makes in return for the license; ask a lawyer before leaving it out."

## Should fix

1. **The scope is wider than page 1 suggests, and only the maintainer is told.** Page 1, first sentence; `plate.typ:56`; clause 1 on page 2. The source names one party and no project. Change 2 puts "Driftlog" first, while clause 1 still covers "any of the products owned or managed by the Steward". For Halden Buoy Works that is every product the company owns. A contributor would think they are signing for Driftlog. The warning sits in the help under `steward.name`, which the contributor of a posted PDF never sees. The brief justifies keeping clause 1 but does not see that change 2 creates the misreading.
   *Suggestion:* lead with the party, as the source does: `Thank you for your interest in {steward} (the "Steward"), which manages {project}.` Record the effect in change 2's "Why". Whether to add a plain sentence on scope is a decision for the owner, since it adds wording.

2. **Remove the forced page break and let the terms follow the form.** `plate.typ:84`. In the example page 1 is about 44% empty, and page 3 about 20%. I rendered it with the break replaced by 16 pt of space: page 1 fills with the opening terms and definitions, page 2 is full, and page 3 holds clauses 7 and 8, the signature and the notes. It is still three pages, as the brief says, but the void goes, and "the license terms below" is literally true, as in the source. Page 1 still holds the whole form. A definition then splits across pages, which is ordinary in a contract.
   Alternatives I tried: the signature on page 1 leaves it still about a third empty and has people sign ahead of the terms, so no. Two pages, like the source, needs terms at 8.8 pt with tight leading, and the blank still spills its last note onto a third, so no.

3. **"account id(s)" does not say whose.** Page 1, last row; brief change 7. The ASF's label named its own ids. With "Apache" gone, a contributor with paper in hand cannot tell which account is wanted, and a bare "doyelaran" is useless to a steward with more than one host. The explanation is only in the schema.
   *Suggestion:* print a short `note` under the label, such as "the account you submit work from", listed as an adaptation in the brief, and make the example name its host.

4. **A form can be posted with no steward or no address, and nothing warns.** `plate.typ:31`. A document with `project` and `contributor.name` filled but `steward.name` and `steward.email` blank renders with no diagnostic: a licence to nobody. The only warning depends on `steward.name` being filled.
   *Suggestion:* once anything outside `paper` is filled, `qm.warn` on a blank steward name and a blank email. The untouched blank stays silent.

5. **("Agreement") is stranded.** Page 1, top of the left column; `plate.typ:52`. In the source it finishes the title. Here it stands where every other left-column entry is a label, so it reads as the label of the paragraph beside it.
   *Suggestion:* set it directly after or under the title, small and muted, and let the introduction keep the right column alone.

6. **The Word form is broken where it matters most.** Posted and blank `.docx`, page 1, in LibreOffice. The rule for the full name falls under the checkbox line, so there is no room for the name, and the blank reads "managed by (the "Steward")" with no rule at all. A maintainer who wants an editable form to post will choose Word. The brief and the feedback files record this honestly; the schema does not warn anyone.
   *Suggestion:* it is a kit and engine matter. If the kit cannot give the rule real height, put "Post the PDF, not the Word file" in the `contributor` description. Check in Word itself before calling it a Word fault.

## Polish

1. **Contributors are no longer told that names may be published.** Changes 4, 5, 6 and 9 are right to drop the ASF's claims, but a "Public name" row with no statement can suggest the full name stays private. Add to `public_name`'s help that the form does not promise the full name is kept private, and suggest in `privacy_policy`'s help that the policy say what is published.
2. **A policy address without `https://` prints unlinked and silently.** `plate.typ:20`; `drift.example/privacy` in my document. Warn, since the help requires the prefix.
3. **On the blank, the two opening paragraphs run together.** `plate.typ:55`: spacing of 1.2em over leading of 1em leaves almost no gap. Use about 1.6em. Also, one missing value loosens the whole introduction; that is acceptable for a form but worth knowing.
4. **Labels change weight.** "Please sign:" and "Date:" on page 3 are regular, while the labels on page 1 are semibold. They are the same kind of label. This is the kit's `signature-row`, so pass the label in semibold from the plate.
5. **"Not legal advice" is not in the form.** It is only in the quill's and main card's descriptions, which the form screenshot does not show. Repeat it once in the `steward` description, where the maintainer starts.
6. **`verify.mjs` compares with all spaces removed on rendered pages.** A lost space between words in the plate's own fixed text would pass. `terms.md` is checked with spaces, the introduction is not. My diff found none missing.

## What I checked and found sound

- Changes 1, 3, 8, 10, 12 and 13: necessary, listed and neutral. "the Foundation" became "the Steward" everywhere, 19 times. The remaining text is word for word, including straight quotes and "Corporate CLA".
- The nonprofit choice has no default and warns, which is right; the promise prints whole when included.
- Dates, checkbox, joined account ids with an empty entry, Vietnamese and Icelandic names, markup characters, a six-line address and 100-character names all print correctly.
- `npm run check` passes with no failure. `verify.mjs` reports 0 failures.
- Provenance is true. The kit's fonts carry their licences. The sample content is fictional.
- Schema names, order and grouping are good, and the editor opens on the right group.

## Renders looked at

Example at 200 ppi (3 pages); at 110 ppi the example through its 200 ppi twin, blank (3), posted (3), minimal (3), maximal (3), a4 (3); hostile documents of my own (3 + 3); Word through LibreOffice for example, blank and posted; form.png and form-full.png; the ASF's PDF (2 pages); experiments with terms running on and with the signature on page 1. All in `/home/user/scratch/contributor_agreement/critic/`.
