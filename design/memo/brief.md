# Memo

## The document's job

A memorandum carries a decision, an instruction or a record to people inside one organization. Anyone in the office fills it in. Its readers want to know at a glance whether it is for them, who is speaking, how old it is and what it is about; then what they have to do. Later somebody looks for it in a file by its subject and date. Nobody posts it, so it has no address block, no greeting, no signature and no envelope to fit.

## Convention

There is no standard for a general office memo; armed forces and agencies have their own. What every one carries is the word "Memorandum" and a heading of labelled lines, To, From, Cc, Date and Subject, set off from the text by a rule. The quill keeps those five in that order. The sender approves a printed memo by initialling it beside From, and that line has clear paper to its right for it.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `to` | rows of `name`, `title`, max 40 | A memo often goes to several people. Each row is the gallery's party shape, `name` first. `letter` has one recipient with an address, so its `to` is an object; here it is a list, and `from` too. A team is a row with a name and no title. |
| `from` | rows of `name`, `title`, max 6 | Partners and committees write together. |
| `cc` | rows of `name`, `title`, max 40 | The same shape as the two lists above it, so a colleague moves from To to Cc as one row. The letter's `cc` is an array of text; one shape within the form counts for more than one across the two quills. |
| `date` | date, default `today` | The letter's field. The paper picks how it prints. |
| `subject` | text, max 120 | The heading's last line, a level-1 heading, the PDF's title and the running head. |
| `attachments` | array of text, max 12 | Numbered by the page, so the text can cite one. |
| `marking` | text, max 60, titled Classification | The report kit's key for the same thing. Free words, since every organization has its own ladder. |
| `organization`, `logo` | text, image | A memo needs little identity, so there is no letterhead group. |
| `paper` | enum | |
| body | richtext | Its headings print one level below the subject: `#` semibold, `##` and anything deeper italic. |

Left out on purpose: a priority or action-required switch (the first line of the text says it better), a memo number (an office that numbers its memos can put the number in the subject), initials or a signature image.

## What the plate computes

Two columns for a list of seven or more names, read across, so that rank and alphabet keep their order when the list breaks between two pages; the attachments' numbers; the running head and the page count; the date's form.

## Design

- **One idea: the letter's narrow column moves to the left.** It becomes the column the labels hang in, and the names, the date, the subject, the text and the attachments all start on one edge beside it. Down a page of several headings that edge holds everything together, and it tells the memo from the practice's letters before a word is read.
- **The heading block is a ledger**: a tracked small-cap label and a value on one baseline in each row. Who it is between and when is one group with no rules inside it. The subject stands alone between two full-width hairlines at 17 pt in the display face, since it is what a reader decides on. The attachments close the memo in the same device.
- "Memorandum" takes the letterhead's place and size, since what it is matters more inside the house than whose it is; the organization stands opposite in the same display face at 13 pt, on the same baseline. The classification takes the tagline's place, in the accent.
- The classification prints again, in ink, at the head of every later page. A marking that only the first page carries is lost when pages part.
- A list of seven or more names may break between two pages, always between two rows of names. Every other row of the heading stays whole.
- Names in two columns stand a little further apart than the lines of one name, so that long titles do not run together.
- The text keeps the kit's 354 pt measure on both papers.
- Attachments never open a page alone: the last lines of the text go with them.

The blank is a **document**: it prints the word "Memorandum" and the date its default determines.

## What Word cannot hold

The heading block, the running heads, lists, tables and the numbering all arrive as Word's own.

- `docx::font_weight_flattened`: Hanken Grotesk's regular and medium become one weight.
- An auto-width table column can wrap its longest entry.
- The exporter reads a ragged paragraph whose lines happen to end level as justified. The example's paragraphs are written to end unevenly; a writer's may not.
- The rule under the running head and the ledger's top edge land up to 5 pt from where the PDF has them.

## Fields no click reaches

`paper`, which sets the page and prints nothing.

## Limits

A name or address wider than its column (about 40 characters in two columns, 80 in one) breaks, after its `@` first. A name in Greek prints in Hanken Grotesk, since Newsreader has only Latin; one in Cyrillic draws the engine's missing-glyph warning. Forty recipients with names and titles near their bounds take a page and a third.

## Showcase

`showcase.md` is the example with its organisation's logo, which an example document cannot hold.

## Fixtures

`minimal`; `maximal` (eleven recipients in two columns, one of them a long email address, two senders, a wrapped organization and subject, three pages); `distribution` (forty recipients with long titles, so the heading breaks between pages); `a4` (a logo, two senders, British dates).
