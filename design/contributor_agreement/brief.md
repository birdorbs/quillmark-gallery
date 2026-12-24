# Contributor Agreement

## The document's job

A maintainer of an open-source project wants each contributor to say, once and in writing, that the project may use their work. The maintainer fills in the project, who stands behind it and where to send the form, leaves the rest blank and posts the PDF. A contributor completes it on screen or by hand, reads eight clauses, signs and emails it back. The reader at the other end checks the name, the address and the signature, and matches the account name to the work.

It is the third member of the agreements kit. The other two carry their source's words unchanged; this one is an adaptation, because its source is written for one organisation alone.

## The source, and the permission to adapt it

The text is the ASF's ICLA, V2.2, from the PDF its website serves. The form states no licence. The ASF's CLA FAQ answers the question at [www.apache.org/licenses/cla-faq.html#CLA-Usage](https://www.apache.org/licenses/cla-faq.html#CLA-Usage), read in the website's own repository on 2026-12-24:

> ### May I re-use (and modify) the ASF Contributor License Agreements (CLAs) for my own purposes?
>
> Yes, you may re-use and modify them. You just can't hold the ASF legally responsible if these documents are not exactly what you intend them to be. We recommend that you obtain your own legal advice so you know exactly what you are getting yourself into.
>
> And if you do adapt these agreements for your purposes, make sure that the phrase 'Apache Software Foundation' and any confusingly similar references or parts that specifically refer to the Apache organisation do not appear in your version of the agreements (except to note that your version is derived and differs from the original provided by the ASF).

The quill rests on this answer alone. No lawyer has reviewed the adapted text, and both descriptions say it is not legal advice.

## The changes

Every change from the source, in the order `verify.mjs` applies them. The script reads this table, so the list and the proof cannot part. "Times" is how often the words stand in the source. "When" is blank for a change every document has; `unpromised` is a form whose steward has not included the nonprofit promise, `policy` one with a privacy policy and `unpublished` one without. `{project}`, `{steward}`, `{email}` and `{policy}` are what the maintainer typed.

| No. | The ASF's words | Here | Times | When | Why |
| --- | --- | --- | --- | --- | --- |
| 1 | `("Agreement") V2.2` | `("Agreement")` | 1 | | The number is a version of the ASF's text, which this is not. |
| 2 | `The Apache Software Foundation (the "Foundation")` | `{steward} (the "Steward"), manager of {project}` | 1 | | The party comes first, as in the source, because the licence runs to the party. The source names no project; naming one lets a contributor know the form is theirs, and can suggest the licence stops there. See "The scope" below. "Manager" follows clause 1, which covers what the Foundation "owned or managed", and reads true of a person and an organisation alike. |
| 3 | `secretary@apache.org` | `{email}` | 1 | | |
| 4 | `* if you do not enter a public name your full name will be public` | | 1 | | A claim about what the ASF publishes. |
| 5 | `*Public name:` | `Public name:` | 1 | | The star marks what the ASF publishes. |
| 6 | `* E-Mail:` | `E-Mail:` | 1 | | The same. |
| 7 | `* (optional) preferred Apache id(s):` | `(optional) account id(s): the account you submit work from, and the site it is on` | 1 | | The ASF hands out ids. Another project needs the one a contributor already has, to match work to the form. With "Apache" gone the label no longer says whose ids, so a note under it does. |
| 8 | `* (optional) notify project:` | | 1 | | Tells the ASF which of its projects to notify. Here the form names the project. |
| 9 | `* The starred fields above will become part of your public profile.` | | 1 | | The ASF's profile pages. |
| 10 | `the Foundation` | `the Steward` | 19 | | The defined term from change 2. |
| 11 | `In return, the Steward shall not use Your Contributions in a way that is contrary to the public benefit or inconsistent with its nonprofit status and bylaws in effect at the time of the Contribution. ` | | 1 | unpromised | See below. |
| 12 | `https://s.apache.org/cla-privacy-policy` | `{policy}` | 1 | policy | |
| 13 | `Please refer to https://s.apache.org/cla-privacy-policy for the policy governing how this information is used and shared.` | | 1 | unpublished | No policy is claimed where none is given. |

One note is added after the last sentence, in the terms the FAQ allows:

> This agreement is derived from the Individual Contributor License Agreement V2.2 provided by The Apache Software Foundation, and differs from the original.

It says no more than that. Whether the ASF endorses the form is answered in the quill's description, off the contract.

The ASF's logo is not carried.

`node design/contributor_agreement/verify.mjs` applies the table to the ASF's PDF and compares the result with the rendered blank, example and every fixture, from the first word to the last. It also checks that the ASF is named nowhere but in the note, the PDF's own title and author included, and that the FAQ still says what is quoted.

## Sentences that needed a decision

- **The nonprofit promise** (change 11) is a promise by the receiving party, and it states that the party has nonprofit status and bylaws. For a company or a lone maintainer that is false. It is also something contributors gain from, so leaving it out unasked would be a silent choice. `steward.nonprofit_promise` asks: `included` prints the sentence whole, `left_out` drops it, and until one is chosen the form prints without it and the editor warns. Dropping only the words about nonprofit status would leave a promise the ASF did not write.
- **What leaving it out may mean.** The sentence opens "In return" and is the steward's only undertaking in the document. Without it a contributor grants a perpetual, irrevocable licence and the steward promises nothing for it. Where the law asks for something given in exchange before it enforces a promise, a lawyer may ask what that is. Agreements of this kind are published without such a promise, so leaving it out is a choice open to a steward, but it is theirs to make with advice. The field's help says that this is the only promise and to ask a lawyer first.
- **What is published** (changes 4, 5, 6 and 9). Projects differ, and a contributor would rely on it, so the form says nothing. "Public name" stays with its own note, which claims nothing.
- **The privacy policy** (changes 12 and 13) is a field, and the sentence prints only with an address in it. The sentence before it, that the form holds personal information, is true of every signed copy and stays.
- **The kind of entity** is not a field. Only the nonprofit sentence depended on it.

These stay as written, since they are true of any project or are the contributor's own statements:

- **"any of the products owned or managed by the Steward"** in clause 1. The licence reaches everything the steward owns or manages and not only the project named above, as it does at the ASF. Narrowing it would change the bargain.
- **"your employer has executed a separate Corporate CLA with the Steward"** in clause 4 is one of the ways a contributor may be cleared. It does not say that the project offers one.
- **"Please ... email a pdf copy to ... only"** is an instruction and holds wherever forms go to one mailbox. A project that collects signatures through a service needs another form.
- **"its users", "its representatives"** read a little stiffly where the steward is one person, and mean the same.

## The scope: a question for the owner

The page names one project, and clause 1 licenses contributions to "any of the products owned or managed by the Steward". For Halden Buoy Works that is every product the company owns. The ASF's form names no project, so this gap comes from change 2.

No sentence about scope is added, since it would be wording of ours in the contract. The opening names the steward first, and both descriptions and the help under the steward's name say how far the licence reaches and ask the maintainer to tell contributors. A contributor who has only the posted PDF still learns it from clause 1 alone. **Open question:** whether the page should say it in a plain sentence, which needs a lawyer's wording.

## Why "Steward"

The party that receives the licence must be a person or an organisation, and a project's name is often neither. "Foundation" is the ASF's word for itself and would be false of most. "Owner" and "Company" claim something, and "Recipient" collides with "recipients of software". "Steward" is true of a maintainer, a company and a foundation alike.

## Fields

The maintainer's come first, then the contributor's in one group to leave blank.

| Field | Type | Why |
| --- | --- | --- |
| `project` | text | What contributors know it by. |
| `paper` | enum | The gallery's shared field. |
| `steward.name` | text | The legal party. The help says a project's name alone is not enough. |
| `steward.email` | text | Where signed forms go. |
| `steward.privacy_policy` | text | Optional; its sentence comes and goes with it. |
| `steward.nonprofit_promise` | enum `included`, `left_out` | No default, and a warning until it is answered. |
| `contributor.name`, `.public_name` | text | The form's two names. The first is titled "Full name" in the editor, the label the page prints. The other two members say "Print name", which is what theirs print. |
| `contributor.family_name_first` | boolean | The form's one checkbox. |
| `contributor.address`, `.country`, `.email` | text | |
| `contributor.account_ids` | array of text, up to 4 | People commit from more than one account. Each names its site, since a bare username does not say where. |
| `contributor.signed` | date | Usually left blank, to date with the signature. |

In the app a blank document opens on the steward's group, and one with the steward filled in opens on the contributor's, so each person meets their own part.

## Decisions

- **The signature comes last**, after the terms, where the source has it. In the kit's other two members it closes the cover page.
- **The terms run on from the form**, as in the source, so "the license terms below" is literally true. Everything a contributor fills in is still on page 1, the signature and date aside. The agreement is three pages either way; a break after the form left page 1 almost half empty. The definitions may split across two pages.
- **The title breaks after "Contributor"**, so it takes the kit's title size on both papers, and ("Agreement") finishes its second line, small and muted. In the left column it read as the label of the opening paragraph.
- **The blanks are form fields**, as they are in the ASF's PDF. See below.
- **An unfinished form warns.** Once anything but the paper size is filled in, a blank project, steward's name or address for signed forms warns, since the agreement would name no project, license to nobody or be sent nowhere. The project's rule is no form field, so a contributor could not fill it on screen. The untouched blank stays silent. An address for signed forms that is no email address warns, and so does a privacy policy without `https://`, since each prints with no link.
- **The header names the contributor** on pages 2 and 3, or the project while there is none, so a loose page finds its way back.
- **Straight quotation marks** are the source's and are kept.
- **The line-end hyphen in "NON-INFRINGEMENT"** is the word's own, so the two halves are joined without a space.

The blank is a **paper form** at two stages. With the steward filled in it is the page a project posts (`fixtures/posted.md`). With nothing filled in, the opening paragraph has rules for the project, the steward and the email address, set with room to write; the nonprofit promise and the privacy sentence are absent, since nobody has made either statement.

## Filling it in on screen

Each value the contributor leaves blank has a PDF text field over its printed rule: the two names, two lines of address, country, email, account ids and the date. A filled value has none, and the field draws nothing, so the printed form is the same for a pen. The maintainer's own blanks in the opening paragraph are rules only: they are filled in before posting.

What it lacks, which the `contributor` help tells the maintainer where it matters:

- **No tick box.** The engine's fields are text and signature only, so the family-name box is marked by hand or with a reader's drawing tools. The ASF's PDF has the box as a mark to draw too.
- **No signature field.** The signature is drawn or written over its rule, as in the source.
- **Not in Word.** Word export leaves fields out, and LibreOffice shows some rules in the wrong place.
- **Not PDF/UA-1.** A PDF with fields is a plain tagged PDF. Each field is tagged and carries a spoken name. A form with every contributor value filled in has no fields and is not affected. The example leaves the date blank, so it has one.
- **The reader's own typeface.** Typed answers print in Helvetica and black, and some readers may not draw letters outside Western European alphabets.

## Design

- **The idea: a form, then a text to read, on one grid.** The source is a monospaced text file with underscores for blanks. Here the labels stand in the kit's left column, the answers in the right, and the clause names in the same left column over the terms, so the eye finds a clause by its number.
- **Two hands, one pen.** What the maintainer filled in prints in the parties' blue inside the opening sentence, so a contributor sees at once who is asking and where the form goes.
- Clauses 4 to 8 have no names in the source, so they have only their numbers. Inventing names would add wording.
- Everything else is the kit's.

## What Word cannot hold

- The form fields, which Word export leaves out.
- `docx::font_weight_flattened`: the small notes, set in Schibsted Grotesk's regular weight, become medium. The filled-in words keep theirs.
- Word joins the hairlines across the gutter, since a Word table has none. On the blank form the first rule of a row sits close to the hairline above it, and the one for the full name falls under its checkbox. A rule inside the opening paragraph that begins a line, as those for the steward and the email address do, is missing in LibreOffice. Print the blank from the PDF.

## Fields no click reaches

In the example, `paper`, which sets the page, and `steward.nonprofit_promise`, which is answered `left_out` and so prints nothing. `contributor.signed` is blank there, for dating by hand.

## Scripts

As for `mutual_nda`: Latin in full; Greek and Cyrillic values print in Literata; Chinese, Japanese and Korean draw a `typst::missing_glyph` warning.
