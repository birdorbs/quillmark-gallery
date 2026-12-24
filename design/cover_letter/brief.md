# Cover letter

## The document's job

It goes with a resume and does what a resume cannot: say why this job, and tell one thing the writer did at the length that makes it believable. The applicant fills it in; a hiring manager or a recruiter reads it, usually on a screen, in the minute before or after the resume. One page is the convention, and shorter is better.

## Both kits, and why

The quill takes the letter kit and the resume's kits, because it is a letter in every rule and a resume in every feature.

- **From the letter kit**: the page and its measures, the address in the envelope's window, the date's form and place, the greeting and its punctuation by paper (a colon on US Letter, a comma on A4), the closings, the room to sign, the enclosures, and the rule that a sign-off never opens a page alone. Writing these again would be a second copy of the hardest part of that kit, free to drift.
- **From the resume kit and the two-column kit**: the header and the faces. The pair must look like a pair in the reader's hands.
- **What it costs**: the letter keeps the letter kit's margins, 1 in at the left, where the resumes have 0.8 and 0.7, since the address must show through a window. Type and header match; measure does not. The quill also ships three kits, about 5.9 MB of which most is fonts, and prints from one or two of them: Newsreader and Hanken Grotesk travel with the letter kit and are never named, and each look leaves the other's faces unused.

## Fields

| Field | Why |
| --- | --- |
| body | The letter. The help asks for 200 to 300 words and one thing told well |
| `date`, `salutation`, `closing`, `enclosures`, `subject` | As in `letter`, same names, ids and meanings. `subject` is the job applied for |
| `look` | `classic` or `two_column`, named for the resume it goes with |
| `paper` | `us_letter` or `a4` |
| `to` | As in `letter`: `name`, `greeted_as`, `title`, `organization`, `address`. Every part may be blank |
| `basics` | The resume's object, same keys and types, so the block is copied across whole. `summary`, the street address, the postal code and, beside a region, the country are kept and not printed, and their help says so |

Left out of `letter`: the copies line, reference numbers, the postscript, the delivery notation and fold marks, which an application does not use, and the scanned signature, since a typed name is what employers expect on a file and there is room to sign on paper.

### The reader without a name

Many postings name nobody. With no name and no greeting name the letter opens "Dear Hiring Manager", once it has text. Without a postal address there is nothing to post to, so the page closes up: the date, then whatever is known of the reader, stand over the greeting right under the header, as in an emailed letter. An online application often names the employer alone.

## Design

In two sentences: the page is the letter kit's, and the head and the type are the resume's. Nothing is added that the resume lacks, so that the two sheets side by side read as one application.

- **Classic**: EB Garamond at 11 pt, the name over one contact line with brick dots. One of the resume's hairlines runs across the page over the address, and gives the white the window asks for an end. The date stands flush right under it, as the resume's dates do.
- **Two columns**: Fira Sans at 10 pt, its large x-height needing less, the subject in Zilla Slab. The address and the date are 9.5 pt, the resume's text size. The resume's pine rules run once, one to each column, under the head and 9 pt over the address and the date, since the rules are what the eye knows that resume by. They stand where the classic letter's hairline does, and a rule there clears the address by the same 1/8 in that the envelope's window does, so on a sheet that slips it can show at the window's edge, which hides nothing. The contact items stand in the letter's own narrow column, over the date. That column is 30 pt narrower than the resume's, so a longer address widens it to the left, and the date moves with it to keep one edge; no address splits.
- The foot of the page is left empty under a short letter, as a letter is.

The blank is a **document**: it prints the date, whose default is today, and nothing else.

## Length

A letter that runs past one page draws a warning at the body and prints whole, with the name, the date and "Page 2 of 2" over the second page. An address too tall for the window, or a header that pushes it out, warns too.

## The sample letter

Naomi Halvorsen, of the resume example, applies to an invented cold-storage carrier in Duluth. It tells one story, the rewritten load-matching software of her resume's second bullet, and leaves the resume's figures there. What is new is what a resume has no room for: a month of running the plan beside the dispatchers' own, and that they were sometimes right. The posting names the same trouble, so the story is the reason for this job, and the cargo, food and medicine, the reason for this company. She took over the team in 2022, as the resume has it.

## Word

No warning is raised, and in LibreOffice both looks are the same one page.

## Fields no click reaches

`look` and `paper` set the page. `basics.location.country_code`, `postal_code` and `address`, and each profile's `network` and `username`, are kept for data that holds them, as in `resume`.

## Fixtures

`minimal` is a letter to nobody in particular; `online` has an employer and no address, a Vietnamese name and a Vietnamese city in its subject, which Zilla Slab cannot spell, so that Fira Sans sets each whole, and an email too wide for its column; `a4` and `two_column_a4` are one letter in both looks; `two_column` is the example in the other look; `maximal` and `maximal_two_column` run to two pages with every field long, so they draw the length warning, and the second a warning that the head pushes the address out of the window as well. `long_name` is the classic look with a name of two lines. Those warnings are the only notes `npm run check` prints besides the regions above.
