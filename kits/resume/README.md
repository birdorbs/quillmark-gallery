# The resume kit

What the gallery's job-search quills share: one schema, JSON Resume's, the logic that reads it, and the classic header. The quills in `kit.yaml` take the same data, so one person's resume fills both looks and heads their cover letter.

The kit is a Typst package, `resume-kit`, under `package/`. `npm run kits` copies it into each member quill at `packages/resume-kit/`; a quill joins by writing `kit: resume` in its `provenance.yaml`, or `kits: [letter, resume]` where it belongs to two. Edit the kit here, never the copy.

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/resume-kit:0.1.0" as kit
```

The package has two halves. The data half (`data.typ`) reads JSON Resume data and sets no type. The classic half (`classic.typ`) is the one-column look of `resume`. `lib.typ` exports the names this page documents and nothing else. EB Garamond travels inside the package (`package/fonts/`), so a member quill that uses it carries no `assets/fonts/` of its own.

The cast for every example is Naomi Halvorsen, a staff software engineer in Minneapolis.

## The shared schema

In `quills/resume/0.1.0/Quill.yaml`, the shared schema is the whole of `schema.main.fields`: the eleven section arrays (`work`, `education`, `skills`, `projects`, `certificates`, `awards`, `publications`, `volunteer`, `languages`, `interests`, `references`), then `section_order`, `paper` and `basics`. `resume_two_column` copies that block unchanged, examples included, so a document moves between the two by changing its `$quill` line. `cover_letter` copies the `basics` object alone.

Keys are JSON Resume's in `snake_case`: `startDate` is `start_date`, `studyType` is `study_type`, `countryCode` is `country_code`, `postalCode` is `postal_code`, `releaseDate` is `release_date`. Dates are `text` in JSON Resume's own form, `2023`, `2023-06` or `2023-06-14`. `section_order` and `paper` are the gallery's additions; `basics.image`, `projects.type` and `meta` are left out.

## The resume, top to bottom

`quills/resume/0.1.0/plate.typ` in outline, without the claims that tie each section to its field:

```typst
#let d = qm.data
#let name = qm.str(d.basics.name)

#show: kit.sheet.with(paper: d.paper, title: name + ", Resume", author: name, name: qm.ink(d, "basics.name"))

#kit.header(d.basics)
#kit.summary(qm.ink(d, "basics.summary"))

#for id in kit.sections(d) {
  kit.section(kit.words.titles.at(id))
  if id in kit.term-sections {
    kit.term-list(kit.terms(id, d.at(id)))
  } else {
    kit.entries(id, d.at(id)).map(kit.entry).join()
  }
}
```

## A sibling with another look

A second look keeps the data half and draws its own page. This plate compiles over the shared schema; it takes the section order, the titles, the contact items, the date ranges and the grouping of successive roles from the kit, and decides only where each part goes:

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/resume-kit:0.1.0" as kit

#let d = qm.data
#let words = kit.words + (present: "today")

#set document(title: qm.str(d.basics.name))
#set page(paper: "a4", margin: 2cm)
#set text(font: kit.serif, size: 10pt, lang: "en")

#heading(level: 1, qm.ink(d, "basics.name"))
#kit.contact(d.basics).join([ | ])

#for id in kit.sections(d) {
  heading(level: 2, words.titles.at(id))
  if id in kit.term-sections {
    for term in kit.terms(id, d.at(id)) {
      block[#term.label #term.qualifier #term.detail]
    }
  } else {
    for entry in kit.entries(id, d.at(id), words: words) {
      grid(
        columns: (9em, 1fr),
        entry.dates,
        [#if not entry.continues [*#entry.title* #entry.note #entry.place \ ] #emph(entry.role) #entry.detail],
      )
      entry.summary
      for point in entry.points [- #point]
      entry.tail
    }
  }
}
```

A cover letter takes the page and the header, so the pair match:

```typst
#show: kit.sheet.with(paper: d.paper, title: "Cover letter", author: qm.str(d.basics.name), name: qm.ink(d, "basics.name"))
#kit.header(d.basics)
#d.at("$body", default: "")
```

## Data

Every function here takes rows as `qm.data` holds them and returns content or plain values. What they return is already tied to its field, so a click on it in the editor opens the field.

**`words`** holds every fixed English string the kit prints. Pass a changed copy to any function that takes `words:` to print another language or another wording.

| Key | Default | Printed |
| --- | --- | --- |
| `present` | `"Present"` | As the end of a range with a start and no end |
| `months` | `("Jan", … "Dec")` | In dates |
| `titles` | `(work: "Experience", education: "Education", skills: "Skills", projects: "Projects", certificates: "Certifications", awards: "Awards", publications: "Publications", volunteer: "Volunteering", languages: "Languages", interests: "Interests", references: "References")` | Over each section; its keys are the section ids |
| `degree` | `(kind, area) => [#kind in #area]` | As an education row's degree line |
| `coursework` | `"Coursework"` | Before an education row's courses |
| `resume` | `"Resume"` | In the PDF's title |
| `page`, `page-count` | `"Page"`, `"1 of 1"` | In the footer of a document longer than a page; `page-count` is a Typst numbering pattern |

```typst
#let words = kit.words + (present: "heute", titles: kit.words.titles + (work: "Berufserfahrung"))
```

**`section-ids`** is the eleven section ids in the standard order. **`term-sections`** is the three whose rows are terms (`skills`, `languages`, `interests`); the rows of every other section are entries.

**`sections(d)`** gives the ids of the sections to print, in order: those `d.section_order` names, then the rest in the standard order, without any section that has no rows.

**`date(value, words: words)`** reads a JSON Resume date as a string: `2023` stays `2023`, and `2023-06` and `2023-06-14` read `Jun 2023`. Text in any other form comes back as typed, and a blank gives `none`.

**`date-range(row, start: "start_date", end: "end_date", words: words)`** gives a row's span: `Jun 2019 – Mar 2022`. A start with no end runs to `words.present`; an end alone, or two equal dates, print as one date; a row with neither gives `none`. Name one key twice for a row with a single date: `date-range(row, start: "date", end: "date")`.

**`place(location)`** is `basics.location` on one line: the city with its region, or with its country code where no region is given.

**`contact(basics)`** gives the contact items as an array, in the order they print: email, phone, place, website, then each profile. Each is linked to its target, blank ones are left out, and a profile prints its address, or its network and username where it has none.

**`display-url(value)`** is a web address as it prints: without its scheme, a leading `www.` or a closing slash.

**`entries(id, rows, words: words)`** reads the rows of an entry section into dictionaries of what a layout prints. A part the row leaves blank is `none`, and `points` is an array.

| Key | Holds |
| --- | --- |
| `title` | Who or what: the employer, school, project, certificate, award, publication or referee, linked to its `url` |
| `note` | A few words beside the title: what the employer does, a project's organization, an issuer, an awarder, a publisher |
| `place` | Where: a job's location, or a project's address as it prints |
| `role` | The position, the degree with its field, or a project's roles |
| `detail` | A few words beside the role: an education row's grade |
| `dates` | The `date-range` of the row |
| `summary` | The row's prose: a summary, a project's description, a reference |
| `points` | The highlights |
| `tail` | A closing line: coursework, or a project's keywords |
| `continues` | `true` on a `work` or `volunteer` row at the same organization as the row before it, where a layout prints the role without repeating the title |
| `grouped` | `true` on every row of such a run, the first included |

**`terms(id, rows)`** reads the rows of a term section into dictionaries of `label` (the name or the language), `qualifier` (a level or a fluency) and `detail` (the keywords, joined with commas).

## The classic look

| Name | Holds |
| --- | --- |
| `ink`, `accent`, `muted`, `hairline` | The palette: near-black, brick, grey and the rule's grey |
| `serif` | `"EB Garamond"` |
| `size` | The type scale: `small` 9.5 pt, `body` 11, `heading` 12, `label` 12.5, `name` 26 |
| `gap` | The vertical spaces: `section`, `heading`, `entry`, `role`, `part`, `item` |

**`sheet(paper: "us_letter", title: none, author: none, name: none, lang: "en", words: words, body)`** sets the page, the text face and the PDF's title and author. `author` is a string. `name` is content printed in the footer beside the page count, and the footer prints only where the document runs past one page. Inline code in a field prints in the text face, since the kit carries no monospace. Use it as `#show: kit.sheet.with(..)`.

**`header(basics, separator: ..)`** is the head of the page: the name as the level-1 heading with the label beside it, over the `contact` items on one line. The label drops under the name where the two do not fit side by side, and the contact items wrap whole, never inside an item. `separator` stands between items; the default is a small diamond in the accent.

**`summary(body)`** is the paragraph under the header. A blank body prints nothing.

**`section(title)`** is a level-2 heading in small capitals over a hairline. It stays on one page with what follows it.

**`entry(entry)`** prints one dictionary of `entries`. The title stands in semibold with its note, and the role beneath in italic with its detail; the place and the dates are flush right, the dates beside the role where the entry has a place or is one of several roles. The summary, the points as a hanging list and the tail follow. The lines that name the entry never split and stay on one page with what first follows them. An entry with nothing in it prints nothing.

**`term-list(terms)`** prints the dictionaries of `terms`. Where any term has a detail, each stands on its own line, its label in semibold before a colon. Where none has, they run together on one line, each qualifier in brackets.

None of these sets a show rule that outlives it, except `sheet`, whose job is the page: it sets the text face, the paragraph spacing, the weight of bold and the face of inline code for the whole document.

## Reading order

The classic look is built to extract cleanly: one column, real headings, text only, and every glyph on its line's baseline. The term list is run-in text and not a table because a text extractor reads a two-column grid column by column. The contact separator has no baseline shift for the same reason: a raised glyph splits the line into fragments in `pdftotext`.

## Fonts

| Family | Files | Licence |
| --- | --- | --- |
| EB Garamond 1.002 | Regular, Italic, SemiBold, SemiBoldItalic | OFL 1.1, `package/fonts/OFL-EBGaramond.txt` |

It covers Latin, Greek and Cyrillic. Bold in a field prints in the semibold.
