# Memo

## The document's job

A memorandum carries a decision, an instruction or a record to people inside one organization. Anyone in the office fills it in. Its readers want to know at a glance whether it is for them, who is speaking, how old it is and what it is about; then what they have to do. Later somebody looks for it in a file by its subject and date. Nobody posts it, so it has no address block, no greeting, no signature and no envelope to fit.

## Convention

There is no standard for a general office memo; armed forces and agencies have their own. What every one carries is the word "Memorandum" and a heading of labelled lines, To, From, Cc, Date and Subject, set off from the text by a rule. The quill keeps those five in that order. The City of Dallas's council memoranda were read for their order: "Memorandum" first, then labelled lines, with the date and the subject repeated beside the page number on every later page, as here. The sender approves a printed memo by initialling it beside From, and that line has clear paper to its right for it.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `to` | rows of `name`, `title`, max 40 | A memo often goes to several people. Each row is the gallery's party shape, `name` first. `letter` has one recipient with an address, so its `to` is an object; here it is a list, and `from` too. A team is a row with a name and no title. |
| `from` | rows of `name`, `title`, max 6 | Partners and committees write together. |
| `cc` | rows of `name`, `title`, max 40 | The same shape as the two lists above it, so a colleague moves from To to Cc as one row. The letter's `cc` is an array of text; one shape within the form counts for more than one across the two quills. |
| `date` | date, default `today` | The letter's field. The paper picks how it prints. |
| `subject` | text, max 120 | The heading's last line, in bold, a level-1 heading, the PDF's title and the running head. |
| `attachments` | array of text, max 12 | Numbered by the page, so the text can cite one. |
| `marking` | text, max 60, titled Classification | The report kit's key for the same thing. Free words, since every organization has its own ladder. |
| `organization`, `logo` | text, image | A memo needs little identity, so there is no letterhead group. |
| `paper` | enum | |
| body | richtext | Its headings print one level below the subject: `#` semibold, `##` and anything deeper italic. |

Left out on purpose: a priority or action-required switch (the first line of the text says it better), a memo number (an office that numbers its memos can put the number in the subject), initials or a signature image.

## What the plate computes

Two columns for a list of seven or more names, read across, so that rank and alphabet keep their order when the list breaks between two pages; the attachments' numbers; the running head and the page count; the date's form.

## Design

- **A plain office memo.** "Memorandum" at 20 pt at the top left; the organization opposite, beside its logo, or under a wide one; five labelled lines; one black rule; the text. A reader who has worked in any office knows where to look.
- **One width.** The heading, the rule, the text and its tables share the letter's two edges, 1 in at both sides. The labels stand in bold in a 64 pt column with the values beside them.
- The subject is bold and in the size of the text. It is the last line over the rule, which is where the eye lands, and needs no display size.
- The classification stands in bold at 10 pt under the title and prints again at the head of every later page. A marking that only the first page carries is lost when pages part.
- A list of seven or more names may break between two pages, always between two rows of names. Every other row of the heading stays whole. Names in two columns stand a little further apart than the lines of one name, so that long titles do not run together.
- Black and one grey; the logo is the only colour.
- The attachments are a numbered list at 10 pt under the text, set as a letter's enclosures are, and never open a page alone.

The blank is a **document**: it prints the word "Memorandum" and the date its default determines.

## What Word cannot hold

The heading block, the running heads, lists, tables and the numbering all arrive as Word's own.

- `docx::font_weight_flattened`: Hanken Grotesk's regular and medium become one weight.
- An auto-width table column can wrap its longest entry.
- The exporter reads a ragged paragraph whose lines happen to end level as justified. The example's paragraphs are written to end unevenly; a writer's may not.
- A table is a little narrower than the text.

## Fields no click reaches

`paper`, which sets the page and prints nothing.

## Limits

A name or address wider than its column (about 40 characters in two columns, 80 in one) breaks, after its `@` first. A name in Greek prints in Hanken Grotesk, since Newsreader has only Latin; one in Cyrillic draws the engine's missing-glyph warning. Forty recipients with names and titles near their bounds take most of two pages.

## Showcase

`showcase.md` is the example with its organisation's logo, which an example document cannot hold.

## Fixtures

`minimal`; `maximal` (eleven recipients in two columns, one of them a long email address, two senders, a wrapped organization and subject, three pages); `distribution` (forty recipients with long titles, so the heading breaks between pages); `a4` (a logo, two senders, British dates).
