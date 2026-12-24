# Press release

## The document's job

It carries one piece of news from an organization to people who decide in seconds whether to use it. A press officer, or whoever in a small body does that job, fills it in. A reporter asks four things of the page: may I use this yet, what is the news, where and when is it from, and whom do I ring. The page answers them in that order before the text is a line old.

## Convention

There is no published standard for a release; the form is the custom of newsrooms and wire services, taken here from general knowledge. It carries a release line, a headline, a second line under it, a dateline that runs into the first paragraph, the news with its quotations, a paragraph on the organization, a contact, "more" at the foot of each page that runs on, and ### at the end.

AP style governs most American releases. Where it asks something of the writer, the help text says so (a headline in sentence case, how a state is abbreviated, when a city stands alone) and the page prints what was typed. The page's own part of the dateline spells the month out, where AP abbreviates some of them; that is the common form in releases and it matches the dates in the embargo.

## The kit's page, with its own nameplate

The quill takes the letter kit's page, faces, colour and narrow column, and not its letterhead.

- **The page fits.** The kit puts what a reader needs in practice beside the text. In a letter that is the date and the references; here it is the person to call. The text keeps a newspaper-like measure beside it, and the kit already keeps a document's last lines with what ends it, so ### and the About paragraph never open a page alone.
- **The letterhead does not.** Its wordmark is 22 pt, the largest thing on a letter, and says who is writing. On a release the news must be the largest thing. The organization's name stands at 15 pt with "News release" across from it, and the headline is 26 pt over the whole width.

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
| `from` | `name`, `logo`, `about`, `website` | What stays the same from release to release |
| body | richtext | The news and its quotations |

Quotations are written in the text and are not a field: a release places each where the story needs it and words its own attribution, so the help shows the form ("said Thea Calder, principal of Calder & Wynn"). Also left out: a stock ticker, a word count, a choice of end mark (### is understood wherever a release is read; a British writer may miss "Ends"), a "to" list, and a line for "kill date".

## What the plate computes

The dateline from its parts, and only over text; the embargo sentence with its day of the week and its clock; the running head; "more", the page count and ###; "Media contact" or "Media contacts".

It warns of an embargo with no time, or no time zone; of an embargo at midnight, which can be read as either end of the day; and of a dateline whose day is not the one the embargo lifts, since the "Tuesday" in the text would then be wrong.

## Design

- **One idea: the release line changes state.** For immediate release it is a quiet line between two hairlines. Under an embargo the same line turns into a solid oxblood band with the time in white, the only filled shape on the page, and the embargo prints again in oxblood over the headline at the head of every later page, because pages part. In black and white the band prints near black. It is a strip about half an inch tall and costs little ink.
- **Scale does the rest**: 26 pt display for the news, 13 pt grey for the second line, 11 pt for the text, small sans for the practical column. No size falls between.
- The first label in the narrow column sits on the baseline of the dateline.
- "— more —" and ### are centred under the text and not under the page, so the eye finds them where the reading stops. "More" is a new option of the kit's `sheet`, `continued`.

The blank is a **document**. It prints "News release", as the memo prints "Memorandum", and the line its default determines, For immediate release.

## Check notes

- No click reaches `paper`, which sets the page and prints nothing.
- `docx::font_weight_flattened`: see below.

## What Word cannot hold

Everything arrives as Word's own text, with the band as a filled cell and the contacts in a placed frame beside the text. Hanken Grotesk's regular becomes medium; a web address in the contacts can break inside a word; an auto-width table column can wrap its amounts, as in `maximal`, and Word breaks pages its own way.

## Limits

A text that opens with a heading or a list leaves the dateline on a line of its own; open with a paragraph. A single word of more than about 35 letters in the headline runs past the margin.

## Fixtures

`minimal`; `embargoed` (a logo); `a4` (24-hour clock, two contacts, no state); `maximal` (two pages under embargo, three contacts, headings, a table and a block quotation). The logo is the letter's, drawn for this gallery.
