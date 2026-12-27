# Certificate

## The document's job

A certificate says that a named person finished a named thing, and that somebody answers for the claim. A training provider, a school or an employer issues it, usually to a whole class on one day; the graduate frames it, and an employer may one day check it. So it is designed for the graduate, filled in by an office, and verified by a stranger.

The quill teaches one pattern: **one form, one page per row**. `recipients` is a table; everything else is shared.

## Convention

No standard governs it. A real one carries the issuer, the word "certificate", the recipient's name as the largest thing on the page, what was completed, the date, and one to three signatures. Larger providers add a number and a way to check it, and professional training adds hours. It is landscape, has a border and usually a seal.

It must not pass for a government or accredited credential, so there is no crest, no state seal, no "official", and the schema has no accreditation field. The border is ornament and carries no words.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `recipients` | rows of `name`, `number`, `result`, `completed` | First, since it is what each document is for. The row holds only what honestly varies: the certificate's own number, a grade or distinction, and a date for whoever finished late, which overrides the shared one. There is no `max`: length costs only time. |
| `course` | text | The programme's full name. |
| `citation` | richtext, max 260 | A sentence or two. Three lines at the page's measure. |
| `completed` | date, no default | The day the course ended, which is not the day the form is filled in, so it does not default to today. Blank prints a rule to date by hand. |
| `location` | text | Prints under the date. |
| `credit` | text | "12 hours of instruction", "6 CPD points", "0.6 CEU". Units are set by each profession and are not a closed set, and the page computes nothing from the number, so number and unit are one phrase. |
| `signatories` | rows of `name`, `title`, `image`, max 3 | An entry with a title and no name prints a rule captioned "Signature" over the title, for whoever signs that day. |
| `verify_at` | text | An address with `{number}` where each certificate's number goes, so one field serves the class. It prints as words and as a QR code. A row without the number it asks for warns, and so does a number used twice. |
| `$title` | the document's title, max 48 | Free text: attendance, training and achievement are all real. The example gives "Certificate of Completion"; a blank one prints none. |
| `accent` | enum `indigo`, `forest`, `oxblood`, `bronze`, `graphite` | Issuers have a colour. The kit's five dark inks, rather than a colour the writer types. |
| `paper` | enum `us_letter`, `a4` | Also decides how the date is written. |
| `wording` | object: `before_name`, `after_name` | The fixed phrases, so that "attended" can replace "has completed". The rest of the page (No., Verify at, Date, Signature, the months) is English, so this does not translate a certificate. |
| `from` | object: `name`, `logo` | The gallery's shared party, titled "Issued by". No address: a certificate prints none. |

Left out: an expiry date (the citation can say it, and few have one), a stored count of recipients, a seal image (an uploaded seal is where false credentials begin), and a body, since the page has no prose beyond the citation.

## What the plate computes

A page per row; the date each prints; the name's size and whether it takes one line or two; the verification address and its QR code; and the PDF's title and bookmarks, which list the recipients.

It warns at the address for a placeholder other than `{number}`, which would print on every page, and at the row for a missing name, a missing or repeated number, and a name with letters the typefaces lack. A row without a name still prints, since the writer may want the blank.

## The blank

A **paper form**. With no recipients it prints one page with a rule wherever something is written by hand: the issuer, the name, the course, the date and a signature. A school that fills in everything but the names (`fixtures/stack.md`) gets a sheet to photocopy. Optional things (the number, the citation, the hours, the address) print nothing. Every part stands where it does on the filled page.

## Design

**Looked at.** New York State's sample certificate of completion (acces.nysed.gov): title, school, place, "This is to certify that … has completed the 600 Hour curriculum of study in …", the date, the director's signature; and the University of Pittsburgh's rules for its certificates (provost.pitt.edu), which fix the same order and a place for one to four signatures. The order of this page is theirs.

A framed certificate is centred, carries one border and one ink besides black, and says its sentence down the middle of the page: who issues it, what it is, that this person has completed this course, when, and who signs. The page keeps to that convention.

- **The border.** Eight hairline threads woven round the page as one cord with four like corners, the kind of line engravers put round a share or a diploma. It is computed (`kits/recognition/package/weave.typ`): six sine waves in the accent and two in a paler strength of it, a whole number of them to the way round.
- **The centre line.** Issuer, title, "This certifies that", the name on a 500 pt rule, "has completed", the course, the citation, the distinction and the hours, each centred under the last. Part of the height left over goes above the title, up to 28 pt, and the rest above the foot, so a short certificate does not hang from the top.
- **The foot.** Date and place, then one to three signatures over their rules, and the QR code at the right end of the row, at 62 pt. Under them one centred line: the certificate's number and the address that checks it.
- **One ink.** The title and the border take the accent; every other word is black or grey. Converted to grey it loses nothing; `graphite` is for a printer with only black. It has not been through a real laser printer.
- **Fraunces**, light. The 144 pt optical cut sets a name of 40 pt or more, the 72 pt cut display type from 20 pt, and the 9 pt cut the rest, so no hairline is under a quarter of a point. **Archivo Expanded**, for the look of an engraver's gothic, in the small type, in sentence case: 9.5 pt for the hours, the signers' positions, the number and its address, with the signers' names at 11 pt, so that everything a reader needs is read at arm's length. Three signatures leave columns of about 110 pt, where the small type is 8 pt and the names 10.
- Scale: 9.5 small (8 with three signers), 11.5 text, 21 issuer, 25 course, 30 title, 50 name.
- The name stands on its rule in the filled page too, since a certificate is a form that has been answered.
- The head has one height whatever it holds, so all pages of a class register.
- A name prints at full size while it fits its rule and shrinks from there. A long one goes on two lines of about one length, broken between words, and at a hyphen only where the name would otherwise be small, so that most double surnames stay whole. The course folds the same way, and the title shrinks.
- An issuer's name longer than the head goes on two lines of about one length, so the title below always has its clear space.
- A signer's position stands straight under the name, and a double surname breaks at its hyphen only where that saves a line.
- A certificate's number is an identifier and prints as typed, never in capitals. The printed address breaks at a slash or between the parts of its query, so no hyphen at a line's end can be misread, and it copies out of the PDF and of Word letter for letter.

The QR code is black in every accent, because a tinted module prints as a dot screen on a laser printer. None has been scanned from paper.

## Fonts and scripts

Fraunces and Archivo cover Latin with the accents of the European languages, Turkish and Vietnamese: Zoë, Łukasz, Şebnem, Nguyễn, Świętosławski and Róisín are in the examples. The ʻokina (Kahaʻi) is in neither, and the kit draws it as a left single quotation mark. Any other letter, such as Greek, Cyrillic, Arabic or CJK, prints as a box and warns at the row that holds it; the engine's fallback faces are off, since a Greek name would otherwise print in a mathematical face with no warning. The name's description says so to the writer.

## Speed

Sixty certificates render in 4 to 8 seconds to a 3 MB PDF. The border is drawn once and reused in memory, but the PDF writes it out on every page.

## What Word cannot hold

- `docx::rasterized`: the border and the QR codes arrive as pictures.
- `docx::font_weight_flattened`: Archivo's two weights, regular and medium, become one.

Through LibreOffice the file is otherwise the same page, text live, one certificate to a page. The line with the number and the address, last in its frame, is cut through its lower half there. Word itself has not been tried.

## Fields no click reaches

`accent` and `paper` set the page and print nothing.

## Fixtures

`minimal`; `maximal` and `maximal-a4` (every field at its cap, three signatories); `a4` (attendance, one signatory, `forest`); `stack` (no names, two titles to sign over, `graphite`); `signed` (signature scans and a square logo); `wordmark` (a wide logo, reworded phrases, an address without a number).

## Showcase

The example is unsigned, and a certificate is finished when it is signed. `showcase.md` is the same class with scanned signatures, and it opens with a distinction and a name that fills its line, so the first page shows every part. The two signatures in `images/` are drawn for the gallery: lettering set in Herr Von Muellerhoff and Mr De Haviland (both OFL) and turned a few degrees. They are pictures only, and the fonts are not carried.

## Check notes

`npm run check -- certificate` prints the two Word notes and the click note above and nothing else.
