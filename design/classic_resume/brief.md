# Classic resume

## The document's job

A resume for someone whose strengths do not fit a fixed list of sections: certifications first, a section named for a competition or a clearance, a career that has to fit one page. The writer builds it a section at a time and names each one. A recruiter reads it in under a minute.

## Beside `resume`

The two are different starting points, not one page twice.

| | `resume` | `classic_resume` |
| --- | --- | --- |
| Data | JSON Resume's fields | Its own cards, as in the Airmark quiver |
| Sections | Eleven, under standard names | Any number, in any order, under any heading |
| Dates | Read and formatted by the plate | Printed as typed |
| Page | Sans-serif, navy name and headings, no rules | Serif, black, dense, ruled capitals, square bullets |
| Skills | Run-in lines | Labeled groups in columns |
| Text size and margin | Set by the design | The writer's, to fit one page |

## Source

A port of `classic_resume` 0.2.0 from the [Airmark quiver](https://github.com/tonguetoquill/airmark-quiver), over the package `ttq-classic-resume` it vendors. Airmark's own template and its longest fixture, rendered by both quills, place every line they share at the same point: 0 pt apart.

What differs is what this gallery asks:

- The page options are ungrouped, `us-letter` is `us_letter`, and the numbers have bounds. Every other key is Airmark's, so a document moves across by its `$quill` line and its paper.
- A new card starts empty where Airmark seeds it with placeholder text, and a heading prints only over content, since the blank is a **document**.
- Only a summary and "Another section" take text of their own. The other five hold rows, and a row's details take its prose.
- A new section starts with its usual heading, from `seed`, except "Another section", which starts with none. The experience heading starts as Experience and the text to 11.5 pt.
- The fonts are the unmodified upstream files.

## Design

Kept whole from the source. One size of text, with the name at one and a half times it; hierarchy comes from weight, capitals, italic and a full-width rule. Black only. Dates and places end on the right margin. The diamond between contacts and the square bullet are its two ornaments.

EB Garamond is the source's face and no other quill's here.

- **Breaks**: an entry stays whole unless it is taller than a page, and a heading stays with what follows. From the second page on, a running head carries the name and "2 of 3".
- **Long values**: contacts wrap whole and no line starts or ends on a diamond; an employer or role wraps clear of its date or place.
- A place with no role keeps to the second line, at the right.

## Text extraction

Every word is real text and the name and headings are tagged. In the file's order (`pdftotext -raw`) every line reads in place. Tools that guess columns from the page may read a columned section down one column and then the next, and detach the dates at the right. The quill's description makes no claim about applicant tracking systems; `resume` is the one built for them.

## What Word cannot hold

The export raises no warning, and in LibreOffice the example is the same single page. Word draws the bullet as the typeface's own ■, larger than the PDF's square, and sets the contacts closer to their diamonds.

## Fields no click reaches

`font_size`, `margin` and `paper` set the page, and `columns` sets a grid; none prints a value.

## Fixtures

`minimal` is one job, with an empty card and a blank row that print nothing; `maximal` is two pages with every kind of card, long names and wrapped contacts; `a4` is the A4 page with three columns, a section without a heading and entries missing each part; `long_entry` is an entry taller than its page.
