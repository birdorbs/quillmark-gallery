# Contributor Agreement

## The document's job

A maintainer of an open-source project wants each contributor to say, once and in writing, that the project may use their work. The maintainer fills in the project, who stands behind it and where to send the form, leaves the rest blank and posts the PDF. A contributor completes it, reads eight clauses, signs and emails it back. The reader at the other end checks the name, the address and the signature, and matches the account name to the work.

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
| 2 | `The Apache Software Foundation (the "Foundation")` | `{project}, managed by {steward} (the "Steward")` | 1 | | Names the project a contributor knows and the party the law needs. "Managed" is the source's own word: clause 1 covers what the Foundation "owned or managed". |
| 3 | `secretary@apache.org` | `{email}` | 1 | | |
| 4 | `* if you do not enter a public name your full name will be public` | | 1 | | A claim about what the ASF publishes. |
| 5 | `*Public name:` | `Public name:` | 1 | | The star marks what the ASF publishes. |
| 6 | `* E-Mail:` | `E-Mail:` | 1 | | The same. |
| 7 | `* (optional) preferred Apache id(s):` | `(optional) account id(s):` | 1 | | The ASF hands out ids. Another project needs the one a contributor already has, to match work to the form. |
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
- **What is published** (changes 4, 5, 6 and 9). Projects differ, and a contributor would rely on it, so the form says nothing. "Public name" stays with its own note, which claims nothing.
- **The privacy policy** (changes 12 and 13) is a field, and the sentence prints only with an address in it. The sentence before it, that the form holds personal information, is true of every signed copy and stays.
- **The kind of entity** is not a field. Only the nonprofit sentence depended on it.

These stay as written, since they are true of any project or are the contributor's own statements:

- **"any of the products owned or managed by the Steward"** in clause 1. The licence reaches everything the steward owns or manages and not only the project named above, as it does at the ASF. Narrowing it would change the bargain. The help under the steward's name says so.
- **"your employer has executed a separate Corporate CLA with the Steward"** in clause 4 is one of the ways a contributor may be cleared. It does not say that the project offers one.
- **"Please ... email a pdf copy to ... only"** is an instruction and holds wherever forms go to one mailbox. A project that collects signatures through a service needs another form.
- **"its users", "its representatives"** read a little stiffly where the steward is one person, and mean the same.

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
| `contributor.name`, `.public_name` | text | The form's two names. |
| `contributor.family_name_first` | boolean | The form's one checkbox. |
| `contributor.address`, `.country`, `.email` | text | |
| `contributor.account_ids` | array of text, up to 4 | People commit from more than one account. |
| `contributor.signed` | date | Usually left blank, to date with the signature. |

In the app a blank document opens on the steward's group, and one with the steward filled in opens on the contributor's, so each person meets their own part.

## Decisions

- **The signature comes last**, after the terms, where the source has it. In the kit's other two members it closes the cover page.
- **The form has the first page to itself**, and the terms start on the second. Everything a contributor fills in is on page 1, the signature and date aside. Running the terms on from page 1 would save no page.
- **The header names the contributor** on pages 2 and 3, or the project while there is none, so a loose page finds its way back.
- **Straight quotation marks** are the source's and are kept.
- **The line-end hyphen in "NON-INFRINGEMENT"** is the word's own, so the two halves are joined without a space.

The blank is a **paper form** at two stages. With the steward filled in it is the page a project posts (`fixtures/posted.md`). With nothing filled in, the opening paragraph has rules for the project, the steward and the email address, set with room to write; the nonprofit promise and the privacy sentence are absent, since nobody has made either statement.

## Design

- **The idea: a form page, then a reading page.** The source is a monospaced text file with underscores for blanks. Here the labels stand in the kit's left column, the answers in the right, and the clause names in the same left column over the terms, so the eye finds a clause by its number.
- **Two hands, one pen.** What the maintainer filled in prints in the parties' blue inside the opening sentence, so a contributor sees at once who is asking and where the form goes.
- Clauses 4 to 8 have no names in the source, so they have only their numbers. Inventing names would add wording.
- Everything else is the kit's.

## What Word cannot hold

- `docx::font_weight_flattened`: the medium weight of the filled-in words becomes regular.
- Word joins the hairlines across the gutter, since a Word table has none. On the blank form the first rule of a row sits close to the hairline above it, and the one for the full name falls under its checkbox. A rule inside the opening paragraph that begins a line, as those for the steward and the email address do, is missing in LibreOffice. Print the blank from the PDF.

## Fields no click reaches

In the example, `paper`, which sets the page, and `steward.nonprofit_promise`, which is answered `left_out` and so prints nothing. `contributor.signed` is blank there, for dating by hand.

## Scripts

As for `mutual_nda`: Latin in full; Greek and Cyrillic values print in Literata; Chinese, Japanese and Korean draw a `typst::missing_glyph` warning.
