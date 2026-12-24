# Contributor Agreement

## The document's job

Someone who wants to give code to an Apache project signs the Individual Contributor License Agreement once, before being given commit rights. They fill in who they are and what they want to be called, read eight clauses, sign, and email the file to the ASF's secretary. The reader at the other end checks the name, the address and the signature.

It is the third member of the agreements kit.

## The source, and the permission to use it

The text is the ASF's ICLA, V2.2, from the PDF its website serves. The form states no licence. The ASF's CLA FAQ does answer the question, at [www.apache.org/licenses/cla-faq.html#CLA-Usage](https://www.apache.org/licenses/cla-faq.html#CLA-Usage), read in the website's own repository on 2026-12-24:

> ### May I re-use (and modify) the ASF Contributor License Agreements (CLAs) for my own purposes?
>
> Yes, you may re-use and modify them. You just can't hold the ASF legally responsible if these documents are not exactly what you intend them to be. We recommend that you obtain your own legal advice so you know exactly what you are getting yourself into.
>
> And if you do adapt these agreements for your purposes, make sure that the phrase 'Apache Software Foundation' and any confusingly similar references or parts that specifically refer to the Apache organisation do not appear in your version of the agreements (except to note that your version is derived and differs from the original provided by the ASF).

The licensing FAQ repeats the question and points there. The website's repository also carries the Apache License 2.0 in its `LICENSE` file, though its README does not say what that covers, so the quill rests on the FAQ alone.

**How we read it.** The first paragraph lets anyone re-use the agreement. The second is a condition on adapted versions. This quill changes no word: it is the same agreement between the same two parties, so the ASF's name has to stay, and taking it out would make it a different contract. Setting the page in other type is a change of layout, which we do not take to be an adaptation. The FAQ does not address that in so many words; the ASF could be asked. For the same reason the quill has no field for another organisation's name. A project that wants terms like these for itself must adapt them, and then the second paragraph applies.

`node design/contributor_agreement/verify.mjs` compares the ASF's PDF with the rendered blank form from the first word to the last, and checks that the FAQ still says what is quoted.

## No implied endorsement

- The ASF's logo at the head of its form is a trademark and is left out. Nothing stands in its place.
- No word of ours is on the page, apart from the running header, which repeats the title and the signer's name, and the page number. A disclaimer there would add words to someone else's contract, so it is in the quill's description and the form's.
- Both descriptions say that the project, not this gallery, decides which agreement applies, and that the ASF offers its own PDF and may ask for that one. Its instructions tell people to fill in that PDF. Whether it accepts these words in another setting has not been asked.

## Fields

In the form's order, named in its words, with `address` and `email` under the gallery's shared keys.

| Field | Type | Why |
| --- | --- | --- |
| `full_name`, `public_name` | text | Two names, since the ASF publishes one of them. |
| `family_name_first` | boolean | The form's one checkbox. |
| `address`, `country`, `email` | text | The help says which are published: the email is, the address and country are not. |
| `apache_ids` | array of text, up to 4 | The ASF invites several, in order. The plate warns at one that breaks the ASF's rule of a letter and two more letters or digits. |
| `notify_project` | text | The project that invited the signer. |
| `signed` | date | Usually left blank, to date with the signature. |
| `paper` | enum | The gallery's shared field. |

The help draws on the ASF's instructions beside the form: use a personal email address, send the form from it, and a typed name is not a signature.

## Decisions

- **The signature comes last**, after the terms, where the form has it. In the kit's other two members it closes the cover page.
- **The form has the first page to itself**, and the terms start on the second. Everything the contributor fills in is on page 1, the signature and date aside.
- **An optional field left empty prints its rule**, as on the ASF's form. The labels say "(optional)", so an open rule there promises nothing.
- **Straight quotation marks** are the source's and are kept.
- **The line-end hyphen in "NON-INFRINGEMENT"** is the word's own, so the two halves are joined without a space.

The blank is a **paper form**.

## Design

- **The idea: a form page, then a reading page.** The source is a monospaced text file with underscores for blanks. Here the labels stand in the kit's left column, the answers in the right, and the clause names in the same left column over the terms, so the eye finds a clause by its number.
- Clauses 4 to 8 have no names in the source, so they have only their numbers. Inventing names would add wording.
- Everything else is the kit's.

## What Word cannot hold

- `docx::font_weight_flattened`: the medium weight of the filled-in words becomes regular.
- Word joins the hairlines across the gutter, since a Word table has none. On the blank form the first rule of a row sits close to the hairline above it, and the one for the full name falls under its checkbox. Print the blank from the PDF.

## Fields no click reaches

In the example, `paper`, which sets the page. `signed` is blank there, for dating by hand.

## Scripts

As for `mutual_nda`: Latin in full; Greek and Cyrillic values print in Literata; Chinese, Japanese and Korean draw a `typst::missing_glyph` warning. A contributor whose legal name is in one of those scripts needs the ASF's own form.
