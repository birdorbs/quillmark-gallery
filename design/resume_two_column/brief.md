# Resume, two columns

## The document's job

The same document as `resume`, for the same two readers: software that extracts its text, then a recruiter with less than a minute. What the second column buys is the recruiter's second question. The wide column answers "what has she done"; the narrow one answers "does she have Kafka, a degree, the right to be called" without reading. It suits someone whose skills or credentials are looked up as often as their history is read. A long history with few of either leaves the narrow column white and reads better in `resume`; the quill's description says so.

## One schema, two looks

`schema.main.fields` is `resume`'s unchanged, so a stored document changes look when its `$quill` line changes. `node design/resume_two_column/verify.mjs` proves it: it compares the two schemas, and checks that `fixtures/resume_example.md` is `resume`'s example with that line alone changed. `minimal`, `maximal`, `a4` and `short_bullets` are `resume`'s fixtures moved the same way, and `maximal_a4` differs in its paper. A change to the shared fields is made in both quills. The descriptions are compared too, so each says what a field is and nothing that only one of the pages does.

No field says which column a section stands in, because the schema has no room for one and the writer no need: the split follows what each section is.

| Wide column, read | Narrow column, looked up |
| --- | --- |
| work, projects, publications, volunteer, references | contact, education, skills, certificates, awards, languages, interests |

`section_order` sorts within each column, and its own help says so. A document with no work (a student with a degree and a project) moves education, certificates and awards into the wide column, where the first thing its reader looks for belongs.

## No photo, no bars, no stars

- A photograph is unwelcome on a North American application, since it invites a decision on looks, and extraction cannot read it. JSON Resume's `image` is left out of the shared schema.
- A skill bar or a row of stars measures nothing: no reader knows what four of five in Python is out of, and to a parser it is a shape. A level is a word (`expert`), printed as one, in `skills.level`.

## Design

In two sentences: a Swiss page in a slab, where every section hangs from a pine rule and the rules of both columns start level. The name is the one loud thing on it.

- **Faces**: Zilla Slab for the name, headings and titles; Fira Sans for the text. Both are open faces drawn for one house, the slab's plain curves answering the sans. Fira's large x-height reads at 9.5 pt in a narrow column, where the classic look's Garamond needs 11.
- **Not the classic page with a sidebar**: the classic is a serif with italic roles, small capitals over hairlines, and dates flush right. Here rules stand above headings, hierarchy comes from weight and grey, nothing is italic but a publisher, and dates follow the role on its line. The employer is set in the slab's medium and the role in the sans semibold, so that they do not compete, and dates are in full ink, being what a recruiter hunts for; places are grey.
- **Grid**: 0.7 in margins, a 142 pt narrow column and a 30 pt gutter, so the wide column is 339 pt on US Letter and 322 on A4, about 75 characters. The narrow column has no tint: it would cost ink and say nothing.
- **One left edge**: bullets hang in the margin, as in the classic look, and every line of the wide column starts under its rule.
- **Two volumes**: headings are 12.5 pt in the wide column and 9.9 in the narrow, where all type is one size and weight does the rest. A skills group runs in, "Languages: Rust, Go", so that each group opens on a bold word. The eye takes the work first.
- **The head**: name 36 pt, down to 26 where it is long, headline 14 in pine, summary 10.6 as a lead paragraph. Contact stands in the narrow column, its first line on the name's baseline, and shrinks from 8.6 pt to 8 where that keeps a long address whole. A longer one takes room beside the name instead: the block steps out to the left by a gutter or more, and the name wraps before an address breaks. In `maximal`, a 50-character email prints whole at 7 pt.
- **Breaks**: both columns run on to the next page independently, under a line with the name and "Page 2 of 3" set on the same grid. A heading keeps its first entry, an entry's title keeps its first line, an entry in the narrow column stays whole, and a role that opens a page names its employer again, "(continued)". When one column ends first, its side of the page is left white.

The blank is a **document**: with nothing typed the page is empty.

## Text extraction

A resume in two columns is only as good as its reading order, so this was checked with four extractors on the example and by `verify.mjs` on every one-page fixture.

| Tool | Reads |
| --- | --- |
| `pdftotext -raw`, `pypdf` | Name, headline, summary, contact, the wide column whole, the narrow column whole. This is the file's own order and holds for every document |
| `pdftotext`, no flags | Name, headline, summary, the wide column, then contact and the narrow column |
| `pdfminer` | The narrow column, then the wide one, each whole, with the name after the contact |
| `pdftotext -layout` | The page as it looks, the columns side by side on each line. That is what the flag is for; no two-column page reads otherwise |

What earns this: the wide column is first in the file; dates follow the role instead of standing flush right, where the classic look loses them; and the narrow column is set so that `pdftotext` cannot take the two for a table (`kits/columns/README.md` says how). Email and web addresses stay whole, and `verify.mjs` checks the email and the name in every fixture. One that does not fit at 6 pt breaks after its punctuation with no character added, and never at a hyphen, which extractors drop. A name does break at its hyphens, and inside a word only where a part between them is wider than its column. The name's word spaces are set at 125%, since beside a V, W or Y kerning closes them until `pdftotext -raw` runs the words together.

What it does not promise: with no flags, `pdftotext` guesses. In ten cut-down versions of the example it kept each section whole every time, heading before entries, but in three, where the wide column ran out before the narrow one, a section or two of the wide column came after the narrow one. A short page whose two columns hold many small sections is the likeliest to go wrong, since a heading level with a heading reads as a table row; `graduate` is such a page and reads whole. It works a page at a time, so a longer resume reads page one's two columns, then page two's.

## Word

A resume in Word is two tables of one row, which Word breaks over pages by itself, and its header is Word's. No warning is raised. Word breaks its own pages, so a "(continued)" line stays where the PDF needed it, and a section that opened a page in the PDF has its rule tight under the text above where Word sets it lower down. The export takes a space from the PDF's page, where a page's top has none; carrying the space as the last block's `below`, as a `v` and as an inset were each tried, and none survives (feedback filed). One-page resumes are not affected.

## What it carries unused

The classic look's EB Garamond, about 2.5 MB, travels in `resume-kit` and is never named. The data half and the classic half are one package, and this is the price of one source for both looks.

## Fields no click reaches

As in `resume`: `paper`; `basics.location.country_code`, `postal_code` and `address`; each profile's `network` and `username` where it has an address.

## Showcase

The example is `resume`'s, and its narrow column stops a little over half way down. `showcase.md` is the same resume with a certificate, an award, two spoken languages and interests, so that both columns end together at the foot of one page. `verify.mjs` checks its extraction too.

## Fixtures

`resume_example` is the switch; `minimal` has two sections; `maximal` is four pages with every field, and `maximal_a4` the same on A4, also in four; `graduate` has no work, so its degree stands in the wide column, and an email too long for the narrow one; `a4` is the A4 page with sections reordered; `short_bullets` has short lines, blank rows, a phone extension and a port, the case the classic look's extraction loses; `long_name` has a hyphenated surname wider than the room beside a 63-character email, which breaks at its hyphen, and a V that kerns against the space before it.
