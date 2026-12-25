# Cover letter

## The document's job

It goes with a resume and does what a resume cannot: say why this job, and tell one thing the writer did at the length that makes it believable. The applicant fills it in; a hiring manager or a recruiter reads it, usually on a screen, in the minute before or after the resume. One page is the convention, and shorter is better.

## Both kits, and why

The quill takes the letter kit and the resume kit, because it is a letter in every rule and a resume's companion in its header.

- **From the letter kit**: the page and its 1 in margins, the date's form, the greeting and its punctuation by paper (a colon on US Letter, a comma on A4), the closings, the room to sign, the enclosures, and the rule that a sign-off never opens a page alone.
- **From the resume kit**: the header and EB Garamond, so that the letter and `resume` read as one application.
- **What it costs**: the quill ships the faces of both kits, and Newsreader and Hanken Grotesk, which travel with the letter kit, are never named.

It promises no window envelope. Nearly every cover letter is uploaded or emailed, and the position a window needs leaves a hole over the address that serves nobody. `letter` keeps that promise.

## Fields

| Field | Why |
| --- | --- |
| body | The letter. The help asks for 200 to 300 words and one thing told well |
| `date`, `salutation`, `closing`, `enclosures`, `subject` | As in `letter`, same names, ids and meanings. `subject` is the job applied for |
| `paper` | `us_letter` or `a4` |
| `to` | As in `letter`: `name`, `greeted_as`, `title`, `organization`, `address`. Every part may be blank |
| `basics` | The resume's object, same keys and types, so the block is copied across whole. `label`, `profiles`, `summary`, the street address, the postal code and, beside a region, the country are kept and not printed, and their help says so. The headline and the profiles are on the resume that goes with it |

Left out of `letter`: the copies line, reference numbers, the postscript, the delivery notation and fold marks, which an application does not use, and the scanned signature, since a typed name is what employers expect on a file and there is room to sign on paper.

### The reader without a name

Many postings name nobody. With no name and no greeting name the letter opens "Dear Hiring Manager", once it has text. An online application often names the employer alone, and the page closes up round whatever is known of the reader.

## Design

A plain, well-set letter. The page is even about its middle, everything on it is the writer's, and nothing is there to be admired.

- **The header is the resume's**: the name centered at 24 pt, one line of contacts under it at 10 pt, a hairline across the text's width. The letter leaves out the headline, which would sit as a stray phrase between the name and the contacts, and the profiles, so that the contacts stay on one short line.
- **One width.** The header's rule and the text run between the same two edges, 1 in from each side. The text is 11.5 pt, about 100 characters of EB Garamond, a narrow face.
- **Down the left edge**: the date, the reader, the greeting, the job in bold, the text, the closing, the name, the enclosure. One empty line stands between each of the first three, and the date starts two lines under the rule.
- **Three sizes**: 24, 11.5 and 10 pt, all black.
- The rest of the page is left empty at the foot, as a letter is.

The order of the parts was checked against the sample in Harvard's undergraduate guide to resumes and cover letters: the sender, the date, the reader's name, title, company and address, "Dear" with a colon, three or four paragraphs, "Sincerely" and a signature, on one page.

The blank is a **document**: it prints the date, whose default is today, and nothing else.

## Length

A letter that runs past one page draws a warning at the body and prints whole, with the name, the date and "Page 2 of 2" over the second page.

## The sample letter

Naomi Halvorsen, of the resume example, applies to Birdorbs Transit. It tells one story, the rewritten load-matching software of her resume's second bullet, and leaves the resume's figures there. What is new is what a resume has no room for: a month of running the plan beside the dispatchers' own, and that they were sometimes right. The posting names the same trouble, so the story is the reason for this job, and carrying people the reason for this employer. She took over routing in 2022, as the resume has it.

## Word

No warning is raised, and in LibreOffice the letter is the same one page. All but the header is Word's own flowing text.

## Fields no click reaches

`paper` sets the page. `basics.label`, `basics.profiles`, and `country_code`, `postal_code` and `address` under `basics.location` are kept for data that holds them.

## Fixtures

`minimal` is a letter to nobody in particular; `online` has an employer and no address, a Vietnamese name and a Vietnamese city in its subject; `a4` has the paper's date and comma; `long_name` has a name of two lines; `maximal` runs to two pages with every field long, contacts on two lines among them, so it draws the length warning. That warning is the only note `npm run check` prints besides the regions above.
