# The resume kit

What the gallery's job-search quills share: one schema, JSON Resume's, the logic that reads it, and the classic header. The quills in `kit.yaml` take the same data, so one person's resume fills both looks and heads their cover letter.

The kit is a Typst package, `resume-kit`, under `package/`. `npm run kits` copies it into each member quill at `packages/resume-kit/`; a quill joins by writing `kit: resume` in its `provenance.yaml`, or `kits: [letter, resume]` where it belongs to two. Edit the kit here, never the copy.

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/resume-kit:0.1.0" as kit
```

The package has two halves. The data half (`data.typ`) reads JSON Resume data and sets no type: what it returns has no face, size, weight or colour. The classic half (`classic.typ`) is the one-column look of `resume`. `lib.typ` exports the names this page documents and nothing else. EB Garamond travels inside the package (`package/fonts/`), so a member quill that uses it carries no `assets/fonts/` of its own.

The cast for every example is Naomi Halvorsen, a staff software engineer in Minneapolis.

## The shared schema

In `quills/resume/0.1.0/Quill.yaml`, the shared schema is the whole of `schema.main.fields`: the eleven section arrays (`work`, `education`, `skills`, `projects`, `certificates`, `awards`, `publications`, `volunteer`, `languages`, `interests`, `references`), then `section_order`, `paper` and `basics`. `resume_two_column` copies that block unchanged, examples included, so a document moves between the two by changing its `$quill` line. `cover_letter` copies the `basics` object alone.

Keys are JSON Resume's in `snake_case`: `startDate` is `start_date`, `studyType` is `study_type`, `countryCode` is `country_code`, `postalCode` is `postal_code`, `releaseDate` is `release_date`. Dates are `text` in JSON Resume's own form, `2023`, `2023-06` or `2023-06-14`. `section_order` and `paper` are the gallery's additions.

Four things need care when JSON Resume data is brought in:

- Remove `$schema`. The engine reads a key that starts with `$` as its own and refuses a document that has one it does not know.
- `basics.image`, `projects.type` and `meta` are not in the schema. Left in, each draws a warning and prints nothing.
- Prose fields (`summary`, `highlights`, `description` of a project, `reference`) are read as Markdown. Escape what would be taken for markup: `\_\_init\_\_`, `\~$2M\~`, `\<b>`. A single `*`, an underscore inside a word and a leading `#`, `-` or `1.` need no escape.
- A highlight is one paragraph. One that holds a blank line or a list is refused.

## The resume, top to bottom

`quills/resume/0.1.0/plate.typ`, whole:

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/resume-kit:0.1.0" as kit

#let d = qm.data

#show: kit.sheet.with(
  paper: d.paper,
  title: kit.document-title(d.basics),
  author: qm.str(d.basics.name),
  name: qm.ink(d, "basics.name"),
)

#kit.header(d.basics)
#kit.summary(qm.ink(d, "basics.summary"))

#for id in kit.sections(d) {
  kit.section(kit.section-title(d, id))
  qm.region(id, if id in kit.term-sections {
    kit.term-list(kit.terms(id, d.at(id)))
  } else {
    kit.entry-list(kit.entries(id, d.at(id)))
  })
}
```

## A sibling with another look

A second look keeps the data half and draws its own page. This plate compiles over the shared schema; it takes the section order, the titles, the contact items, the date ranges and the grouping of successive roles from the kit, and decides only where each part goes:

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/resume-kit:0.1.0" as kit

#let d = qm.data
#let words = kit.words + (present: "today")

#set document(title: kit.document-title(d.basics), author: qm.str(d.basics.name))
#set page(paper: kit.papers.at(d.paper, default: "us-letter"), margin: 2cm)
#set text(font: kit.serif, size: 10pt, lang: "en")

#heading(level: 1, qm.ink(d, "basics.name"))
#kit.contact(d.basics).join([ | ])

#for id in kit.sections(d) {
  heading(level: 2, kit.section-title(d, id, words: words))
  if id in kit.term-sections {
    for term in kit.terms(id, d.at(id)) {
      block[#term.label #term.qualifier #term.detail]
    }
  } else {
    for entry in kit.entries(id, d.at(id), words: words) {
      grid(
        columns: (9em, 1fr),
        entry.dates,
        [#if not entry.continues [*#entry.title* #entry.note #entry.place #entry.site \ ] #emph(entry.role) #entry.detail],
      )
      entry.summary
      for point in entry.points [- #point]
      entry.tail
    }
  }
}
```

## A cover letter

A cover letter stands on two kits: the letter kit sets the page, the envelope window, the greeting and the sign-off, and this kit's `header` takes the place of the letterhead. The quill writes `kits: [letter, resume]` in its `provenance.yaml`, copies the `basics` object from the shared schema, and declares the letter's own fields (here `date`, `to.name`, `to.address`, `closing` and `paper`):

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/letter-kit:0.1.0" as letter
#import "@local/resume-kit:0.1.0" as resume

#let d = qm.data
#let name = qm.ink(d, "basics.name")

#show: letter.sheet.with(
  paper: d.paper,
  title: resume.document-title(d.basics, kind: "Cover letter"),
  author: qm.str(d.basics.name),
  running: name,
  text-font: resume.serif,
  label-font: resume.serif,
)

#letter.opening(
  letterhead: resume.header(d.basics),
  address: letter.address(field: "to.address", qm.ink(d, "to.name"), qm.ink(d, "to.address")),
  aside: letter.aside(qm.ink(d, "date", letter.date-pattern(d.paper))),
)

#letter.salutation("dear", name: qm.ink(d, "to.name"))

#letter.body(
  d.at("$body", default: ""),
  qm.region("closing", letter.sign-off(closing: d.closing, name: name)),
)
```

The pair match in typeface and header. They differ in measure: the letter keeps the letter kit's margins, 1 in at the left where the resume has 0.8, because the address must show through an envelope's window. The contact line gives the city and region; no quill of this kit prints `location.address` or `postal_code`.

## Data

Every function here takes rows as `qm.data` holds them and returns content or plain values. What they return is already tied to its field, so a click on it in the editor opens the field.

**`words`** holds every fixed English string the kit prints. Pass a changed copy to any function that takes `words:` to print another language or another wording.

| Key | Default | Printed |
| --- | --- | --- |
| `present` | `"Present"` | As the end of a range with a start and no end |
| `months` | `("Jan", … "Dec")` | In dates |
| `titles` | `(work: "Experience", education: "Education", skills: "Skills", projects: "Projects", certificates: "Certifications", awards: "Awards", publications: "Publications", volunteer: "Volunteering", languages: "Languages", interests: "Interests", references: "References")` | Over each section; its keys are the section ids |
| `degree` | `(kind, area) => [#kind in #area]` | As an education row's degree line |
| `grade` | `score => [GPA #score]` | Round an education score that is a number alone, up to 10, or a fraction such as `3.67/4.0` |
| `coursework` | `"Coursework"` | Before an education row's courses |
| `continued` | `title => [#title (continued)]` | Over a role whose employer was last named on an earlier page |
| `resume` | `"Resume"` | In the PDF's title |
| `page`, `page-count` | `"Page"`, `"1 of 1"` | In the footer of a document longer than a page; `page-count` is a Typst numbering pattern |

```typst
#let words = kit.words + (present: "heute", titles: kit.words.titles + (work: "Berufserfahrung"))
```

**`section-ids`** is the eleven section ids in the standard order. **`term-sections`** is the three whose rows are terms (`skills`, `languages`, `interests`); the rows of every other section are entries.

**`sections(d)`** gives the ids of the sections to print, in order: those `d.section_order` names, then the rest in the standard order. A section whose rows hold nothing to print is left out.

**`section-title(d, id, words: words)`** is a section's title, tied to the entry of `section_order` that places it, or to the section where the order does not name it. A plate that prints `words.titles.at(id)` itself leaves `section_order` out of a click's reach.

**`document-title(basics, kind: words.resume)`** is the PDF's title as a string: `Naomi Halvorsen, Resume`, or `Resume` where no name is typed.

**`papers`** maps each `paper` id to Typst's name for it. The empty document holds no id, so read it as `kit.papers.at(d.paper, default: "us-letter")`.

**`date(value, words: words)`** reads a JSON Resume date as a string: `2023` stays `2023`, and `2023-06` and `2023-06-14` read `Jun 2023`. Text in any other form comes back as typed, and a blank gives `none`.

**`date-range(row, start: "start_date", end: "end_date", words: words)`** gives a row's span: `Jun 2019 – Mar 2022`. A start with no end runs to `words.present`; an end alone, or two equal dates, print as one date; a row with neither gives `none`. Name one key twice for a row with a single date: `date-range(row, start: "date", end: "date")`. The field draws a warning where a month is impossible (`2023-13`) or a range ends before it starts, and prints as typed.

**`place(location)`** is `basics.location` on one line: the city with its region, or with its country code where no region is given.

**`contact(basics)`** gives the contact items as an array, in the order they print: email, phone, place, website, then each profile. Each is linked to its target, and a phone number to its digits up to any extension. Blank ones are left out, and a profile prints its address, or its network and username where it has none.

**`display-url(value)`** is a web address as it prints: without its scheme, a leading `www.` or a closing slash. An address with no scheme links as `https`.

**`entries(id, rows, words: words)`** reads the rows of an entry section into dictionaries of what a layout prints. A part the row leaves blank is `none`, `points` is an array, blank items are dropped, and a row with nothing to print is left out.

| Key | Holds |
| --- | --- |
| `section` | The section's id, for a look that sets one section apart, such as a publisher in italic |
| `title` | Who or what: the employer, school, project, certificate, award, publication or referee, linked to its `url` |
| `note` | A few words beside the title: what the employer does, a project's organization, an issuer, an awarder, a publisher |
| `place` | A job's location |
| `site` | A project's web address as it prints, linked |
| `role` | The position, the degree with its field, or a project's roles |
| `detail` | A few words beside the role: an education row's grade |
| `dates` | The `date-range` of the row |
| `summary` | The row's prose: a summary, a project's description, a reference |
| `points` | The highlights |
| `tail` | A closing line: coursework, or a project's keywords |
| `continues` | `true` on a `work` or `volunteer` row that is one more role at the organization of the row before it, where a layout prints the role without repeating the title |

Rows are roles at one organization where the names match, letter case aside, and the places match or one is blank. The rows of such a run share one `title`, `note` and `place`: the link is the first `url` any of them gives, the note the first `description`, the place the first `location`. A later row that gives a different `description` or `url` draws a warning on that field.

**`terms(id, rows)`** reads the rows of a term section into dictionaries of `label` (the name or the language), `qualifier` (a level or a fluency) and `detail` (the keywords, joined with commas). A term with nothing to print is left out. The brackets round a qualifier and the colon before a detail are the look's to add.

## The classic look

| Name | Holds |
| --- | --- |
| `ink`, `accent`, `muted`, `hairline` | The palette: near-black, brick, grey and the rule's grey |
| `serif` | `"EB Garamond"` |
| `size` | The type scale: `small` 9.5 pt, `body` 10.5, `heading` 12.5, `label` 13.5, `name` 32 and `name-least` 26 |
| `gap` | The vertical spaces: `section`, `heading`, `entry`, `role`, `part`, `item` |

**`sheet(paper: "us_letter", title: none, author: none, name: none, lang: "en", words: words, body)`** sets the page, the text face and the PDF's title and author. `author` is a string. `name` is content printed in the footer beside the page count, and the footer prints only where the document runs past one page. Inline code in a field prints in the text face, since the kit carries no monospace. Use it as `#show: kit.sheet.with(..)`.

**`header(basics, separator: ..)`** is the head of the page: the name as the level-1 heading with the label beside it, over the `contact` items on one line. A name too long for one line shrinks from 32 pt to 26 and then wraps. The label drops under the name where the two do not fit side by side, and the contact items wrap whole, never inside an item. `separator` stands between items; the default is a small dot in the accent. An item longer than the line breaks after its punctuation.

**`summary(body)`** is the paragraph under the header. A blank body prints nothing.

**`section(title)`** is a level-2 heading in small capitals over a hairline. It stays on one page with what follows it.

**`entry-list(entries, words: words)`** prints the array `entries` returns. The first line of an entry holds the title in semibold with its note, and the dates flush right; the second holds the role in italic with its detail, and the place or the site flush right in italic. A further role at one organization is a line of its own, the role with its dates. The dates never leave the first line. Where there is no role, the place or the site starts the second line. The summary, the points as a list and the tail follow. The bullets hang in the margin `sheet` leaves for them, outside the text's left edge. A section where every entry is one line prints as a close list.

The lines that name an entry never split and stay on one page with what first follows them. A role that opens after a page break prints its employer again over it, as `words.continued` has it.

**`term-list(terms)`** prints the dictionaries of `terms`. Where any term has a detail, each stands on its own line, its label in semibold before a colon. Where none has, they run together on one line, each qualifier in brackets.

None of these sets a show rule that outlives it, except `sheet`, whose job is the page: it sets the text face, the paragraph spacing, the weight of bold and the face of inline code for the whole document.

## Text extraction

The classic look is real text in one column under real headings, and the order of the file is the order of the page: each entry's title and dates, its role and place, then its bullets. A tool that follows that order (`pdftotext -raw`, `pypdf`) or keeps the layout (`pdftotext -layout`) reads every line in place. A tool that works out columns from the gaps on the page (`pdftotext` with no flags, `pdfminer`) can take the flush-right dates for a second column where the bullets are short, and gathers them after the entry or at the end of the section. No choice in the kit prevents that short of running the dates in after the title.

Two choices keep the rest whole. The term list is run-in text, since an extractor reads a two-column table column by column. The contact separator stands on the baseline, since a raised glyph splits the line into fragments.

A look with two columns makes no promise this section does not make.

## Fonts

| Family | Files | Licence |
| --- | --- | --- |
| EB Garamond 1.002 | Regular, Italic, SemiBold, SemiBoldItalic | OFL 1.1, `package/fonts/OFL-EBGaramond.txt` |

It covers Latin, Greek and Cyrillic. Bold in a field prints in the semibold.
