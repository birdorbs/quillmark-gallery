# Press release

## The document's job

It carries one piece of news from an organization to people who decide in seconds whether to use it. A press officer, or whoever in a small body does that job, fills it in. A reporter asks four things of the page: may I use this yet, what is the news, where and when is it from, and whom do I ring. The page answers them in that order before the text is a line old.

## Convention

There is no published standard for a release; the form is the custom of newsrooms and wire services, taken here from general knowledge and from the template the Institute of Museum and Library Services gives its grantees, which puts the release line first, then the contact, a one-line headline, a one-sentence second line, the dateline, the boilerplate and ###. It carries a release line, a headline, a second line under it, a dateline that runs into the first paragraph, the news with its quotations, a paragraph on the organization, a contact, "more" at the foot of each page that runs on, and ### at the end.

AP style governs most American releases. Where it asks something of the writer, the help text says so (a headline in sentence case, how a state is abbreviated, when a city stands alone) and the page prints what was typed. The page's own part of the dateline spells the month out, where AP abbreviates some of them; that is the common form in releases and it matches the dates in the embargo.

## The kit's page, with its own nameplate

The quill takes the letter kit's page, faces and margins, and not its letterhead: on a release the news must be the largest thing. The organization's name stands at 16 pt, beside the logo where there is one, with "News release" across from it over the kit's hairline, and the headline is 19 pt.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `headline` | text, max 120 | The page's level-1 heading, the PDF's title and the running head |
| `subhead` | text, max 200 | |
| `release` | enum `immediate`, `embargoed`, default `immediate` | The variant of `embargoed` holds `until`, a datetime, so an embargo cannot have a day without a time, and `time_zone`, the key the postmortem and the agenda use |
| `city`, `region` | text | The dateline. Separate, since the page sets the city in capitals and the state as typed |
| `date` | date, default `today` | The dateline's day |
| `contacts` | rows of `name`, `title`, `phone`, `email`, max 3 | A second number for the weekend is common |
| `pictures` | text, lines | What a picture desk asks next |
| `paper` | enum | Also picks 9 a.m. or 09:00 and the order of the date |
| `from` | `name`, `logo`, `logo_has_name`, `about`, `website` | What stays the same from release to release. Few marks explain themselves, so the name stands beside the logo unless the writer says that the logo spells it out |
| body | richtext | The news and its quotations |

Quotations are written in the text and are not a field: a release places each where the story needs it and words its own attribution, so the help shows the form ("said Thea Calder, principal of Birdorbs Architects"). Also left out: a stock ticker, a word count, a choice of end mark (### is understood wherever a release is read; a British writer may miss "Ends"), a "to" list, and a line for "kill date".

## What the plate computes

The dateline from its parts, and only over text; the embargo sentence with its day of the week and its clock; the running head; "more", the page count and ###; "Media contact" or "Media contacts"; the PDF's title, which opens with "EMBARGOED until" its hour and day, since the title is what a browser tab, a mail preview and a file list show.

Telephone numbers, emails, the website and any address in `pictures` are links that look like the text around them. A number field holding two numbers is left as text, since a link could only ring one.

It warns of an embargo with no time, or no time zone; of an embargo at midnight, which can be read as either end of the day; of a dateline whose day is not the one the embargo lifts, as a question, and in silence where the two are a day apart and the hour is close enough to midnight for a time zone to explain it; and of a release with nobody to ring or write to.

## Design

- **The order a newsroom reads in**: who sends it, when it may be used, whom to ring, the headline, the news. All of it runs between the same two edges, 1 in at both sides.
- **The release line** is in bold capitals, the one place the real document has them. Under an embargo the line says until when, in the kit's oxblood, with "Not for publication, broadcast or posting before then" under it, and prints again at the head of every later page, because pages part. It is the only colour on the page besides the logo, and in black and white it is still the only bold line of capitals.
- **The contacts** stand under the release line at 10 pt, two to a row, with the pictures as the last of them, so that a number and an address are never broken to fit a narrow column and the row is filled.
- **Even lines.** The headline and the second line are set to the narrowest width that takes no more lines, so neither ends on a single word.
- The About paragraph is 10 pt under its own bold heading. "— more —" and ### are centered on the page.

The blank is a **document**. It prints "News release", as the memo prints "Memorandum", and the line its default determines, For immediate release.

## Check notes

- No click reaches `paper`, which sets the page, or `logo_has_name`, which only leaves the name out. Neither prints anything.
- `docx::font_weight_flattened`: see below.

## What Word cannot hold

Everything arrives as Word's own text, and nothing is placed by position but the nameplate. Hanken Grotesk's regular becomes medium; the headline runs to the full width rather than in even lines; an auto-width table column can wrap its amounts, as in `maximal`, and Word breaks pages its own way.

## Limits

A text that opens with a heading or a list leaves the dateline on a line of its own, and the help says to start with a sentence. A headline, second line or name whose longest word is wider than its line is set smaller until it fits; an address wider than half the page breaks after its `@`, slashes and hyphens, and inside a word only where a part is still too wide.

## Showcase

`showcase.md` is the example with its organisation's logo, which an example document cannot hold.

## Fixtures

`minimal`; `embargoed` (a logo beside the name); `logo_has_name` (the logo alone); `a4` (24-hour clock, two contacts, no state); `maximal` (two pages under embargo, three contacts, headings, a table and a block quotation).
