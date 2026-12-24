# Certificate

## The document's job

A certificate says that a named person finished a named thing, and that somebody answers for the claim. A training provider, a school or an employer issues it, usually to a whole class on one day; the graduate frames it, and an employer may one day check it. So it is designed for the graduate, filled in by an office, and verified by a stranger.

The quill teaches one pattern: **one form, one page per row**. `recipients` is a table; everything else is shared.

## Convention

No standard governs it. A real one carries the issuer, the word "certificate", the recipient's name as the largest thing on the page, what was completed, the date, and one to three signatures. Larger providers add a number and a way to check it, and professional training adds hours. It is landscape, has a border and usually a seal.

It must not pass for a government or accredited credential, so there is no crest, no state seal, no "official", and the schema has no accreditation field. The ring at the corner is ornament and carries no words.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `recipients` | rows of `name`, `number`, `result`, `completed` | First, since it is what each document is for. The row holds only what honestly varies: the certificate's own number, a grade or distinction, and a date for whoever finished late, which overrides the shared one. There is no `max`: length costs only time. |
| `course` | text | The programme's full name. |
| `citation` | richtext, max 260 | A sentence or two. Three lines at the page's measure. |
| `completed` | date, no default | The day the course ended, which is not the day the form is filled in, so it does not default to today. Blank prints a rule to date by hand. |
| `location` | text | Prints under the date. |
| `credit` | text | "120 hours of instruction", "6 CPD points", "0.6 CEU". Units are set by each profession and are not a closed set, and the page computes nothing from the number, so number and unit are one phrase. |
| `signatories` | rows of `name`, `title`, `image`, max 3 | An entry with a title and no name prints a rule captioned "Signature" over the title, for whoever signs that day. |
| `verify_at` | text | An address with `{number}` where each certificate's number goes, so one field serves the class. It prints as words and as a QR code. A row without the number it asks for warns, and so does a number used twice. |
| `title` | text, default "Certificate of Completion" | Free text: attendance, training and achievement are all real. |
| `accent` | enum `indigo`, `forest`, `oxblood`, `bronze`, `graphite` | Issuers have a colour. The kit's five pairs of inks chosen to work together, rather than a colour the writer types. |
| `paper` | enum `us_letter`, `a4` | Also decides how the date is written. |
| `wording` | object: `before_name`, `after_name` | The fixed phrases, so that "attended" can replace "has completed". The rest of the page (No., Verify at, Date, Signature, the months) is English, so this does not translate a certificate. |
| `from` | object: `name`, `logo` | The gallery's shared party, titled "Issued by". No address: a certificate prints none. |

Left out: an expiry date (the citation can say it, and few have one), a stored count of recipients, a seal image (an uploaded seal is where false credentials begin), and a body, since the page has no prose beyond the citation.

## What the plate computes

A page per row; the date each prints; the name's size and whether it takes one line or two; the verification address and its QR code; and the PDF's title and bookmarks, which list the recipients.

It warns at the address for a placeholder other than `{number}`, which would print on every page, and at the row for a missing name, a missing or repeated number, and a name with letters the typefaces lack. A row without a name still prints, since the writer may want the blank.

## The blank

A **paper form**. With no recipients it prints one page with a rule wherever something is written by hand: the issuer, the name, the course, the date and a signature. A school that fills in everything but the names (`fixtures/stack.md`) gets a sheet to photocopy. Optional things (the number, the citation, the hours, the address) print nothing. Every part stands where it does on the filled page, and the ring holds a rosette where the QR code would be.

## Design

**One idea: a single line.** Eight hairline threads weave round the page as a cord and, at the lower right, loop once over themselves. The border *is* the seal. In the loop sits the thing that makes the certificate worth believing, the code that verifies it, or a rosette of the same threads.

- The cord crosses itself once, at 75°. An earlier ring that ran tangent to the border had no place to cross: two bands that nearly coincide cut each other into slivers. The loop lies clear of both sides and the line leans in and out of it, so the crossing is a crossing.
- Each thread beneath ends exactly on the outermost thread of the cord above and starts again on the far side, so nothing hangs free and no white is painted over anything.
- The ornament is computed (`kits/recognition/package/weave.typ`): six sine waves in the first ink and two in the second, 60° and 180° apart, a whole number of them to the way round.
- **The page hangs from one line**, 140 pt in from the margin: the title, the name and its rule, the course, the citation and the first signature all start there. The margin column holds what leads to them, "This certifies that" beside the name and "has completed" beside the course, each on the line it introduces, and the date at its foot. So the page reads across as a sentence and down as a list, the contents stand near the middle of the page whatever their length, and the ring stays the one counterweight.
- **Fraunces**, light. The 144 pt optical cut sets a name of 40 pt or more, where its hairlines are of a weight with the ornament; the 72 pt cut sets display type from 20 pt, and the 9 pt cut the rest. The hairline of the 144 pt cut is 0.0065 em, a single dot of a 600 dpi printer at 20 pt; with the three cuts none is under a quarter of a point. **Archivo Expanded**, for the look of an engraver's gothic, in the small type.
- Scale: 6.5 label, 8 small, 11.5 text, 14 distinction, 21 issuer, 25 course, 30 title, 60 name. The name is twice anything else until it takes two lines, and then larger than the title up to some seventy characters.
- The name stands on its rule in the filled page too, since a certificate is a form that has been answered. On the blank the phrase beside it drops to the rule, where the pen will write.
- The head has one height whatever the address, and everything is placed from the title down and never from the name's size, so all pages of a class register. Only the line of hours moves, down by one line on the page of someone with a distinction.
- The distinction has a line of its own in the accent's italic, since it is what sets one graduate apart.
- Two inks and no solid colour. Converted to grey it loses nothing; `graphite` is for a printer with only black. It has not been through a real laser printer.
- A name of up to about 22 characters prints at full size and shrinks from there. Past about 40 it goes on two lines of about one length, at up to 34 pt, broken between words, and at a hyphen only where the name would otherwise fall under 27 pt, so that most double surnames stay whole; eighty characters print at about 27 pt. The course folds the same way, and the title shrinks.
- An issuer's name longer than the head goes on two lines of about one length, so the title below always has its clear space.
- A signer's position stands straight under the name, as on the award, and a double surname breaks at its hyphen only where that saves a line.
- A certificate's number is an identifier and prints as typed, never in capitals. The printed address breaks at a slash or between the parts of its query, so no hyphen at a line's end can be misread, and it copies out of the PDF and of Word letter for letter.
- A long `before_name` or `after_name` wraps in the margin column and rises from its line, into the space over it.

The QR code is black in every accent, because a tinted module prints as a dot screen on a laser printer. Codes in the example, the wordmark and the maximal fixture, and in the Word file, were decoded from their renders with jsQR or ZXing; none has been scanned from paper.

## Fonts and scripts

Fraunces and Archivo cover Latin with the accents of the European languages, Turkish and Vietnamese: Zoë, Łukasz, Şebnem, Nguyễn, Świętosławski and Róisín are in the examples. The ʻokina (Kahaʻi) is in neither, and the kit draws it as a left single quotation mark. Any other letter, such as Greek, Cyrillic, Arabic or CJK, prints as a box and warns at the row that holds it; the engine's fallback faces are off, since a Greek name would otherwise print in a mathematical face with no warning. The name's description says so to the writer.

## Speed

Sixty certificates render in 4 to 8 seconds to a 3 MB PDF. The border is drawn once and reused in memory, but the PDF writes it out on every page.

## What Word cannot hold

- `docx::rasterized`: the border and the QR codes arrive as pictures.
- `docx::font_weight_flattened`: Archivo's two weights, regular and medium, become one.

Through LibreOffice the file is otherwise the same page, text live, one certificate to a page. Word itself has not been tried.

## Fields no click reaches

`accent` and `paper` set the page and print nothing.

## Fixtures

`minimal`; `maximal` and `maximal-a4` (every field at its cap, three signatories); `a4` (attendance, one signatory, `forest`); `stack` (no names, two titles to sign over, `graphite`); `signed` (signature scans and a square logo); `wordmark` (a wide logo, reworded phrases, an address without a number).

## Showcase

The example is unsigned, and a certificate is finished when it is signed. `showcase.md` is the same class with scanned signatures, and it opens with a distinction and a name that fills its line, so the first page shows every part. The two signatures in `images/` are drawn for the gallery: lettering set in Herr Von Muellerhoff and Mr De Haviland (both OFL) and turned a few degrees. They are pictures only, and the fonts are not carried.

## Check notes

`npm run check -- certificate` prints the two Word notes and the click note above and nothing else.
