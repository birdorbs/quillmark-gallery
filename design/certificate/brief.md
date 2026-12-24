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
| `place` | text | Prints under the date. |
| `credit` | text | "120 hours of instruction", "6 CPD points", "0.6 CEU". Units are set by each profession and are not a closed set, and the page computes nothing from the number, so number and unit are one phrase. |
| `signatories` | rows of `name`, `title`, `image`, max 3 | An entry with a title and no name prints a rule captioned "Signature" over the title, for whoever signs that day. |
| `verify_at` | text | An address with `{number}` where each certificate's number goes, so one field serves the class. It prints as words and as a QR code. A row without the number it asks for warns. |
| `title` | text, default "Certificate of Completion" | Free text: attendance, training and achievement are all real. |
| `accent` | enum `indigo`, `forest`, `oxblood`, `graphite` | Issuers have a colour. Four pairs of inks chosen to work together, rather than a colour the writer types. |
| `paper` | enum `us_letter`, `a4` | Also decides how the date is written. |
| `wording` | object: `before_name`, `after_name` | The fixed phrases, so that "attended" can replace "has completed", and a certificate can be set in another language. |
| `from` | object: `name`, `logo` | The gallery's shared party, titled "Issued by". No address: a certificate prints none. |

Left out: an expiry date (the citation can say it, and few have one), a stored count of recipients, a seal image (an uploaded seal is where false credentials begin), and a body, since the page has no prose beyond the citation.

## What the plate computes

A page per row; the date each prints; the name's size, so it keeps to one line; the verification address and its QR code; and the PDF's title.

## The blank

A **paper form**. With no recipients it prints one page with a rule wherever something is written by hand: the issuer, the name, the course, the date and a signature. A school that fills in everything but the names (`fixtures/stack.md`) gets a sheet to photocopy. Optional things (the number, the citation, the hours, the address) print nothing. Every part stands where it does on the filled page, and the ring holds a rosette where the QR code would be.

## Design

**One idea: a single line.** Eight hairline threads weave round the page and, at the lower right, run on through a whole turn and close on themselves as a ring. The border *is* the seal. In the ring sits the thing that makes the certificate worth believing, the code that verifies it, or a rosette of the same threads.

- Where the line runs into the ring it lies over itself, and a narrow clearing of white parts the two passes, so the crossing reads as a cord tucked under itself and not as a dark patch. The clearing holds on a black and white printer.
- The ornament is computed (`kits/recognition/package/weave.typ`): six sine waves in the first ink and two in the second, 60° and 180° apart. The ring's radius is solved so that the ring holds a whole number of waves and so does the way round the page, which is what lets the line pass over itself without a break.
- **The page hangs from one line**, 128 pt in from the margin: the title, the name and its rule, the course, the citation and the first signature all start there. The margin column holds what leads to them, "This certifies that" beside the name and "has completed" beside the course, each on the line it introduces, and the date at its foot. So the page reads across as a sentence and down as a list, the contents stand near the middle of the page whatever their length, and the ring stays the one counterweight.
- **Fraunces**, light, in its 144 pt optical cut, whose hairlines are of a weight with the ornament; its 9 pt cut for the text. **Archivo Expanded**, for the look of an engraver's gothic, in the small type.
- Scale: 6.5 label, 8 small, 11.5 text, 21 issuer, 25 course, 30 title, 60 name. The name is twice anything else.
- The name stands on its rule in the filled page too, since a certificate is a form that has been answered. Everything is placed from the title down and never from the name's size, so all pages of a class register exactly.
- Two inks and no solid colour. Converted to grey it loses nothing; `graphite` is for a printer with only black. It has not been through a real laser printer.
- A long name shrinks to its line. Twenty characters print at full size and eighty, the cap, at about 16 pt. The title and the course shrink the same way.
- A long `before_name` or `after_name` wraps in the margin column and rises from its line, into the space over it.

The QR code is black in every accent, because a tinted module prints as a dot screen on a laser printer. Codes in the example, the wordmark and the maximal fixture, and in the Word file, were decoded from their renders with jsQR or ZXing; none has been scanned from paper.

## Fonts and scripts

Fraunces and Archivo cover Latin with the accents of the European languages, Turkish and Vietnamese: Zoë, Łukasz, Şebnem, Nguyễn, Świętosławski and Róisín are in the examples. The ʻokina (Kahaʻi) is in neither, and the kit draws it as a left single quotation mark. Names in Greek, Cyrillic, Arabic or CJK draw `typst::missing_glyph`.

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

## Check notes

`npm run check -- certificate` prints the two Word notes and the click note above and nothing else.
