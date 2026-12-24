# The agreements kit

One design for agreements people read before they sign: a cover page of key terms over the full standard terms, set in Literata at a readable size. Two voices run through it. The agreement's fixed wording is in the serif, in near-black ink; whatever the parties fill in is in Schibsted Grotesk, in the dark blue of a pen, so what was agreed stands out from what everyone signs. The blue is as dark in greyscale as the printed ink, so on a black-and-white printer the filled-in words are never the weaker ones. One grid holds every page: names in a narrow left column, wording in a wide right one.

The kit is a Typst package, `agreements-kit`, under `package/`. `npm run kits` copies it into each member quill at `packages/agreements-kit/`; a quill joins by writing `kit: agreements` in its `provenance.yaml`. Edit the kit here, never the copy. The fonts travel inside the package (`package/fonts/`), so a member quill carries no `assets/fonts/` of its own.

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/agreements-kit:0.1.0" as kit
```

Import it under a name, never with `*`. A name that opens with an underscore is the kit's own; everything else is listed on this page. The kit prints no licensed wording and no English of its own except the footer's "Page 1 of 3", which `page-label` replaces.

The cast for every example is Birdorbs Paper Company, of Serifton, Pennsylvania, and Birdorbs Systems, of Port Calloway, Washington, held in full in `kit.yaml`.

<p>
<img src="https://raw.githubusercontent.com/birdorbs/quillmark/main/crates/fixtures/resources/birdorbs/paper-company.svg" height="64" alt="Birdorbs Paper Company">
<img src="https://raw.githubusercontent.com/birdorbs/quillmark/main/crates/fixtures/resources/birdorbs/systems.svg" height="64" alt="Birdorbs Systems">
</p>

## Carrying someone else's wording

1. Keep the published text as a file in the quill's `assets/`, byte for byte, and record its URL, version and sha256 in `provenance.yaml`. `standard-terms` lays that file out, so the words are never retyped.
2. Copy the cover page's labels and explanatory sentences into the plate exactly, and turn only its blanks into fields. Print a bracketed suggestion as the `hint` under a blank, never as a silent default.
3. Print the licence line where the source prints it, with `attribution`. A source that keeps its licence outside the file, as the Common Paper PSA does in its repository's README, has no line for `standard-terms` to find: write one in the plate, naming the publisher, the agreement, its version and the licence, after the terms. Either way, say nothing that suggests its publisher made or endorses the quill.
4. Prove it: start from `design/mutual_nda/verify.mjs`, which compares the source with the rendered PDF character for character. It also runs the published terms of the kit's other two members through the kit; `design/mutual_nda/siblings/` holds the plates, with every anchor listed, and `sources.yaml` where each text comes from. Run it after any change to the kit.

Do not store an agreement's own defaults as schema defaults. A term nobody chose must print as a blank, not as an answer.

## A complete sibling

A two-page agreement with fields `services` (text), `start` (date), `renewal` (enum `ends`, `renews`), `paper`, and `customer` and `provider` (objects of `name` and `company`). It passes `quillmark check --strict` as written, and its blank is a form to complete by hand.

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/agreements-kit:0.1.0" as kit

#let d = qm.data
#let choice(id, body) = kit.option(d.renewal == id, qm.region("renewal", body))

#show: kit.sheet.with(
  paper: d.paper,
  title: "Services Agreement",
  author: ("customer", "provider").map(party => qm.str(d.at(party).company)),
  running-title: [Services Agreement],
  running-note: qm.ink(d, "customer.company"),
)

#kit.title(parties: ("customer", "provider").map(party => qm.ink(d.at(party), "company")))[Services Agreement]

#kit.key-terms(
  kit.term([Services], note: [What the Provider will do], anchor: <services>,
    kit.value(qm.ink(d, "services"), lines: 2)),
  kit.term([Start Date], anchor: <start-date>,
    kit.value(qm.ink(d, "start", kit.date), lines: 1, hint: [The day work begins])),
  kit.term([Renewal], kit.options(
    choice("ends")[Ends one year after the Start Date.],
    choice("renews")[Renews each year until a party ends it.],
  )),
)

#kit.signatures(
  ([CUSTOMER], [PROVIDER]),
  lead: [Each party agrees to the key terms above and the standard terms that follow.],
  kit.signature-row([Signature], height: 30pt),
  kit.signature-row([Name], qm.ink(d, "customer.name"), qm.ink(d, "provider.name")),
  kit.signature-row([Company], qm.ink(d, "customer.company"), qm.ink(d, "provider.company")),
  kit.signature-row([Date]),
)

#pagebreak()

#kit.standard-terms(
  read("assets/standard-terms.md"),
  anchors: ("Services": <services>, "Start Date": <start-date>),
)
```

`assets/standard-terms.md`:

```markdown
# Standard Terms

1. **Services**. Provider will perform the <span class="keyterms_link">Services</span> (the “**Work**”) from the <span class="keyterms_link">Start Date</span>.

2. **Payment**.
    1. **Fees**. Customer will pay each undisputed invoice within thirty days of receiving it.
    2. **Late payment**. If an invoice is late, Provider may:
        a. send a reminder; and
        b. pause the Work until it is paid.

Example terms written for the Quillmark Gallery, not for use.
```

## Constants

| Name | Holds |
| --- | --- |
| `ink`, `pen`, `muted`, `hairline` | The palette: fixed wording, the parties' words, small type, hairlines |
| `serif`, `display`, `sans` | Literata for text, its 36 pt cut for titles, Schibsted Grotesk for values and small type |
| `size` | The type scale: `label` 6.8 pt, `small` 8, `terms` 9.7, `body` 9.8, `parties` 12.5, `section` 18, `title` 29 |
| `margins`, `aside`, `gutter` | The page margins, the left column (124 pt) and the space beside it (20 pt) |
| `rule` | The strokes: `strong` over a table of terms, `light` between its rows, `write` for a rule to write on |
| `papers` | The `paper` enum's ids mapped to Typst's names |
| `date` | The pattern a date prints in, `January 11, 2027`. Pass it to `qm.ink` |

## Page

**`sheet(paper: "us_letter", title: none, author: none, lang: "en", running-title: none, running-note: none, page-label: (page, pages) => [Page #page of #pages], body)`** sets the page, the text and the PDF's title and author. Use it once, as `#show: kit.sheet.with(..)`. `title` is a `str`; `author` is one, or an array of one for each party, blank ones left out (`qm.str` turns a field into a `str`). From the second page the header prints `running-title` and `running-note` (the parties); long notes wrap. It sets no show rule, and neither does any other part of the kit outside its own content.

**`title(body, parties: ())`** is the agreement's title, the level-1 heading a PDF needs first. `parties`, an array of their names through `qm.ink`, prints beneath in the parties' voice, so a reader knows whose agreement it is before its first row; blank names are left out, and a blank form prints none.

## The cover page

**`key-terms(..terms)`** is the table of terms, a dark rule over hairlines, made of **`term(name, note: none, anchor: none, whole: false, body)`** rows: the term's name, a level-2 heading; `note`, the sentence that explains it; and what was agreed. `anchor` is a label that `standard-terms` links back to. A long row continues on the next page, which repeats the term's name in the left column; `whole: true` moves a row to the next page rather than split it, unless what it holds is taller than a third of the page.

**`section(body, note: none)`** titles a part of a cover page that has more than one, such as a statement of work before the key terms: a level-1 heading the size of the standard terms' own title, with `note` in small type under it. A `key-terms` follows it.

**`value(body, width: 60pt, unit: none, lines: none, hint: none, over: none)`** prints what a party filled in. Everything a field holds on the cover page goes through it, except in `signatures`, which does so itself. A blank value prints a rule to write on: inline, `width` wide, inside a sentence, with `unit` (`[year(s)]`) after it; with `lines`, that many rules across the column, with `hint` in small type beneath. A filled value never prints its hint. With `lines`, and in `signatures`, an address or a name too long for its column is set a little smaller or broken after its marks; no character is ever added to it, so it copies out as typed. Inline code keeps the typeface of the words around it. Mark a value the plate composes with `qm.region`, as anywhere. `over`, used with `lines`, lays something on each rule of a blank, such as a PDF form field, and moves nothing: `over: (i, width, height) => qm.form-field("country", width: width, height: height, field: "country")`. It is called once for each rule, `i` counting from 0, so number the field names where there is more than one.

**`entries(..pairs)`** holds a term of several values: `kit.entries(([Governing Law:], kit.value(..)), ([Jurisdiction:], kit.value(..)))`.

**`options(..choices)`** prints every choice of **`option(checked, body)`**, each beside a drawn checkbox. Once one is checked the others print muted; with none checked, all print in full for a reader to mark. An option may hold an inline `value`. In a choice not taken, a blank `value` prints no rule, since nothing on a signed page may be left open: it prints its `hint` in place of the rule and its unit, or a dash. Give the hint as the source words the blank: `kit.value(none, unit: [year(s)], hint: [[1 year(s)]])`.

## Signatures

**`signatures(parties, lead: none, ..rows)`** is the signature table, a column for each name in `parties` (one is enough), never split across pages. `lead` is the sentence the parties sign under and stays with it. **`signature-row(label, note: none, height: 20pt, open: auto, ..values)`** is one row: a value for each party, in the order of `parties`, and a rule under each, a hairline once it is filled, so the rules that still want a pen stand out. `height` is the room to write in, which a row with nothing left to write gives up; give a signature 30 pt or more. Pass `open: true` where a value is a form field, which is content and yet a blank.

**`attribution(body)`** is a licence line in small type.

## Standard terms

**`standard-terms(source, anchors: (:), closing: attribution, part: none)`** lays out a text file. `part`, such as `[Standard Terms]`, joins the running title in the header from the terms' first page on; give it where the source's own title does not say what the cover page calls them. It reads the Markdown Common Paper publishes its agreements in, and refuses what it does not know:

| In the source | On the page |
| --- | --- |
| `# Title` | The section's title, a level-1 heading |
| `1. **Name**. Text` | A clause: its number hanging and its name in the left column, a level-2 heading, its text in the right. The bold must end in a full stop or a colon, inside or after it, or be the whole clause; other leading bold stays in the text |
| `4. Text` | A clause with no name: its number in the left column, and no heading |
| An item indented by four spaces, by eight | A subclause numbered 1.1, then a. |
| `**term**` | A defined term, semibold |
| `<span class="coverpage_link">Term</span>`, or any class ending in `_link` | A term the cover page fills, in the pen's blue, linked to its label in `anchors` |
| `<span class="header_2">Name</span>`, `header_3` | A clause's or a subclause's name |
| `*text*`, `[text](https://…)`, `\*` | Emphasis, a link, the character itself |
| A paragraph before the first clause or between two | In place in the right column, at full size |
| A paragraph after a blank line, indented by four spaces for each level | In place inside its clause, at full size |
| A paragraph after the last clause | Set by `closing`: small, as a licence line. Where the last paragraph is part of the contract, pass `closing: it => it` or a setting of your own |
| A line directly under another | The same paragraph |

Marks nest to any depth. Every word is printed as it stands, with its own punctuation and quotation marks; the space in "Section 2" becomes a no-break space.

`anchors` answers to the source exactly. Each linked term needs an entry, a label or `none` where the cover page has no such row, and each entry must be a term the source links; a missing or unused one stops the render and is named. A possessive finds its term, so "Customer's" needs no entry of its own; a plural does.

**What stops the render**: any other HTML tag or comment, a `span` of another class, an entity such as `&amp;`, an image, a reference link, backticks, `_underscore_` emphasis, a mark never closed or crossing another, a bulleted list, a table, a second heading, a clause indented by other than four spaces a level, a clause number out of sequence, and a list lettered in capitals or in roman numerals. The message quotes the place. A clause of ordinary length stays on one page; a long one, or one with subclauses, may continue on the next. A subclause with no text of its own stays with its first part. The column of numbers is as wide as the widest, so 13.21 fits.

A text kept in another form, such as the PDF of the Apache ICLA, needs its clause names marked in bold and its inner paragraphs indented first, which is a change of markup and not of wording: record it under `changes`. `readIcla` in `design/mutual_nda/verify.mjs` does it in four lines.

A clause's parts named inside its sentence, such as "(a) …; (b) …", stay in the sentence. Breaking them onto lines can change what a closing phrase applies to.

## Blank forms and clicks

Every member's blank is a **paper form**. Pass `qm.ink(..)` straight in and leave the guarding to the kit: a blank value prints its rule. Never read a variant's field outside the branch that selects it.

Content passed through `qm.ink` keeps its field. An option's wording belongs to no field until the plate claims it, as `choice` does above.

## Fonts

| Family | Files | Licence |
| --- | --- | --- |
| Literata 3.103 | Regular, Italic, SemiBold, SemiBold Italic | OFL 1.1, `package/fonts/OFL-Literata.txt` |
| Literata 36pt 3.103 | Medium | OFL 1.1, `package/fonts/OFL-Literata.txt` |
| Schibsted Grotesk 1.100 | Regular, Medium, Medium Italic, Bold, Bold Italic | OFL 1.1, `package/fonts/OFL-SchibstedGrotesk.txt` |

All cover Latin with its accents. Schibsted Grotesk has no Greek or Cyrillic, so a value in either prints in Literata, still in the pen's blue; Chinese, Japanese and Korean draw the engine's `typst::missing_glyph` warning.
