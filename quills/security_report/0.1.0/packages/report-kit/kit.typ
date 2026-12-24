// The parts of the report kit. `lib.typ` names the ones a plate may use; the rest serve them.
// The document's title is the level-1 heading, and sections start at level 2.

#import "@local/quillmark-helper:0.2.0" as qm

// Palette. `accent` is the default a quill replaces through `sheet(accent: ..)`.

#let ink = rgb("#16191d")
#let accent = rgb("#1d4f91")
#let muted = rgb("#59616d")
#let hairline = rgb("#d3d7de")
#let wash = rgb("#f4f5f7")
#let tones = (neutral: muted, good: rgb("#1a7447"), warn: rgb("#96580a"), bad: rgb("#b3261e"))

// Typefaces and the type scale

#let serif = "Source Serif 4"
#let sans = ("Public Sans", serif)
#let mono = ("JetBrains Mono", serif)

#let size = (
  label: 7pt,
  running: 7.5pt,
  small: 8.5pt,
  table: 8.5pt,
  fact: 9pt,
  body: 11pt,
  subsection: 12.5pt,
  section: 16pt,
  lead: 12.5pt,
  title: 26pt,
  covers: (46pt, 38pt, 30pt, 23pt),
)

// Measures. Space between parts is a multiple of `unit`; the text block is `text-width` wide on
// every paper, about 72 characters of the body face.

#let unit = 6pt
#let text-width = 5.2in
#let rule = (strong: 0.8pt + ink, medium: 0.5pt + ink, light: 0.5pt + hairline)
#let papers = (us_letter: (name: "us-letter", width: 8.5in, height: 11in), a4: (name: "a4", width: 210mm, height: 297mm))
#let margins = (top: 1.2in, bottom: 1.25in)

/// Date patterns for `qm.ink` and `datetime.display`: `long` in a fact, `short` beside other
/// facts, `row` in a table column, `day` in a sentence that needs no year, `iso` where a standard
/// asks for it, `weekday` for the day of a meeting. A document whose `paper` is `a4` writes the day
/// first.
#let day-first = qm.data.at("paper", default: "us_letter") == "a4"
#let dates = if day-first {
  (
    weekday: "[weekday] [day padding:none] [month repr:long] [year]",
    long: "[day padding:none] [month repr:long] [year]",
    short: "[day padding:none] [month repr:short] [year]",
    row: "[day padding:none] [month repr:short]",
    day: "[day padding:none] [month repr:long]",
  )
} else {
  (
    weekday: "[weekday], [month repr:long] [day padding:none], [year]",
    long: "[month repr:long] [day padding:none], [year]",
    short: "[month repr:short] [day padding:none], [year]",
    row: "[month repr:short] [day padding:none]",
    day: "[month repr:long] [day padding:none]",
  )
} + (iso: "[year]-[month]-[day]")

/// The two dates of a period as one range: "December 7–11, 2026", "November 30 – December 11,
/// 2026", "7–11 December 2026". `from` and `to` are the keys of `record` that hold them, and a click
/// on either end opens its own. With one of them blank the other prints alone, and two in the wrong order print in the
/// right one; warn of those in the plate.
#let date-span(record, from, to) = {
  if record.at(from) != none and record.at(to) != none and record.at(to) < record.at(from) { (from, to) = (to, from) }
  let (a, b) = (record.at(from), record.at(to))
  let claim(key, pattern) = qm.region(record.at("$path", default: "") + key, record.at(key).display(pattern))
  if a == none and b == none { return }
  if a == none or b == none or a == b { return claim(if b == none { from } else { to }, dates.long) }
  let same-year = a.year() == b.year()
  let same-month = same-year and a.month() == b.month()
  let day-alone = "[day padding:none]"
  claim(from, if same-month and day-first { day-alone } else if same-year { dates.day } else { dates.long })
  if same-month [–] else [ – ]
  claim(to, if same-month and not day-first { "[day padding:none], [year]" } else { dates.long })
}

// Times of day

/// A time of day as a writer types it, "9:30 AM", "2 pm", "14:30", "14.30", "0930", "noon" or
/// "midnight", as `(minutes: .., halved: .., clock: .., certain: ..)`: the minutes after midnight;
/// whether it says which half of the day it is in; the clock it was written on, 12 with AM or PM, 24
/// where only that one has it, `none` where either might; and whether it can only mean one time of
/// day. A time from "1:00" to "6:59" with neither AM or PM nor a leading zero is not certain, since
/// people type it for the afternoon. `none` where it does not read as a time. "24:00" is 1440.
#let read-time(value) = {
  let typed = lower(qm.str(value)).replace(regex("\\s"), "").replace("：", ":")
  if typed.match(regex("^(12(:00)?)?(noon|midday)$")) != none { return (minutes: 720, halved: true, clock: none, certain: true) }
  if typed.match(regex("^(12(:00)?)?midnight$")) != none { return (minutes: 0, halved: true, clock: none, certain: true) }
  if typed.match(regex("^24([:.h]?00|h)$")) != none { return (minutes: 1440, halved: false, clock: 24, certain: true) }
  let found = typed.match(regex("^(\\d{1,2})(?:[:.h]?(\\d{2})|[:.h])?(?:([ap])\\.?m\\.?)?$"))
  if found == none { return }
  let (digits, minute, half) = found.captures
  let (hour, minute) = (int(digits), int(if minute == none { "0" } else { minute }))
  if minute > 59 or hour > 23 or half != none and hour not in range(1, 13) { return }
  if half != none { return (minutes: (calc.rem(hour, 12) + if half == "p" { 12 } else { 0 }) * 60 + minute, halved: true, clock: 12, certain: true) }
  (
    minutes: hour * 60 + minute,
    halved: false,
    clock: if digits.starts-with("0") or hour > 12 { 24 },
    certain: digits.starts-with("0") or hour > 6,
  )
}

/// The start and the end of a meeting from two times as typed, as `(start: .., end: ..,
/// twelve-hour: ..)`. Beside a time with AM or PM, or noon, one without is read as the time nearest
/// it, and an end before the start is on the next day, past 1440. `start` and `end` are `none` for a
/// time that is blank, does not read or is not certain, and `end` for one that is the same as the
/// start.
#let read-span(from, to) = {
  let typed = (read-time(from), read-time(to))
  let nearest = false
  if none not in typed {
    let (a, b) = typed
    // "0:30" and "13:00" are on no 12-hour clock, so nothing beside them moves them.
    let movable(time) = time.halved or time.minutes in range(60, 780)
    nearest = a.halved != b.halved and typed.all(movable)
  }
  let (start, end) = typed.map(time => if time != none and (nearest or time.certain) { time.minutes })
  if start != none and end != none {
    let length = calc.rem-euclid(end - start, if nearest { 720 } else { 1440 })
    if nearest and typed.last().halved { start = calc.rem-euclid(end - length, 1440) }
    end = if length > 0 { start + length }
  }
  let clocks = typed.filter(time => time != none).map(time => time.clock)
  (start: start, end: end, twelve-hour: 12 in clocks or 24 not in clocks and typed.any(time => time != none and time.halved))
}

#let clock-parts(minutes, twelve-hour) = {
  let (hour, minute) = (calc.quo(calc.rem(minutes, 1440), 60), calc.rem(minutes, 60))
  let two = if minute < 10 { "0" } + str(minute)
  if twelve-hour {
    (str(if calc.rem(hour, 12) == 0 { 12 } else { calc.rem(hour, 12) }) + ":" + two, if hour < 12 { "AM" } else { "PM" })
  } else { (if hour < 10 { "0" } + str(hour) + ":" + two, none) }
}

/// Minutes after midnight as a clock shows them, "2:30 PM" or "14:30". A day is 1440 minutes, so a
/// later one shows its own time.
#let clock(minutes, twelve-hour: true) = clock-parts(minutes, twelve-hour).filter(part => part != none).join(sym.space.nobreak)

/// Two times as one range: "2:00–3:30 PM", "11:00 AM – 12:30 PM", "14:00–15:30". It
/// names no day, so a plate says so where the second is on a later one.
#let clock-span(from, to, twelve-hour: true) = {
  let (a, b) = (clock-parts(from, twelve-hour), clock-parts(to, twelve-hour))
  if a.last() == b.last() and (not twelve-hour or to - from < 720) { a.first() + "–" + clock(to, twelve-hour: twelve-hour) } else { clock(from, twelve-hour: twelve-hour) + " – " + clock(to, twelve-hour: twelve-hour) }
}

// Theme

#let theme = state("report-kit-theme", (accent: accent, margin: 0pt, top: 0pt))

// A tone is a colour, `accent` (the quill's own) or a key of `tones`.
#let tone-colour(tone) = if type(tone) == color { tone } else if tone == "accent" { theme.get().accent } else { tones.at(tone, default: tones.neutral) }

// Nothing to print: an empty value, or one that holds only spaces and the marks `qm.region`
// leaves around nothing.
#let blank(body) = {
  if body in (none, "", []) { return true }
  if type(body) != content { return false }
  if body.func() in (metadata, [ ].func()) { return true }
  body.has("children") and body.children.all(blank)
}

// The words of a body, without its formatting.
#let plain(body) = {
  if type(body) == str { return body }
  if type(body) != content { return "" }
  if body.func() == [ ].func() { " " } else if body.func() == smartquote { if body.double { "\"" } else { "’" } } else if body.has("text") and type(body.text) == str { body.text } else if body.has("children") { body.children.map(plain).join("", default: "") } else if body.has("body") { plain(body.body) } else if body.has("child") { plain(body.child) } else { "" }
}

// The pieces of a body that no line break divides, each still in its own style, so that the
// widest of them is the least width the body can take.
#let pieces(body) = {
  let words(text) = text.replace(regex("[-/\u{2013}\u{2014}]\\p{L}"), at => at.text.clusters().join(" ")).split().filter(word => word != "")
  if type(body) == str { return words(body) }
  if type(body) != content or body.func() in (metadata, linebreak, parbreak, [ ].func()) { return () }
  if body.func() == raw { return words(body.text).map(word => raw(word)) }
  if body.has("text") and type(body.text) == str { return words(body.text) }
  if body.has("children") {
    // One word may arrive as several pieces, as REQ-2026-0001 does, whose hyphens are symbols.
    let joined = ()
    for child in body.children {
      let part = if child.func() == smartquote { "'" } else if child.func() != raw and child.has("text") and type(child.text) == str { child.text } else { child }
      if type(part) == str and joined.len() > 0 and type(joined.last()) == str { joined.last() += part } else { joined.push(part) }
    }
    return joined.map(pieces).flatten()
  }
  if body.has("child") { return pieces(body.child).map(piece => (body.func())(piece, body.styles)) }
  if body.func() in (strong, emph) { return pieces(body.body).map(piece => (body.func())(piece)) }
  if body.has("body") and type(body.body) == content and body.func() != math.equation { return pieces(body.body) }
  (body,)
}

// The width of the widest piece in the style `dress` gives it. A piece the kit cannot read, such
// as a citation, may wrap; one that grows taller in half its width does.
#let least-width(body, dress) = pieces(body).map(piece => {
  let whole = measure(dress(piece))
  let is-word = type(piece) == str or piece.func() in (raw, strong, emph)
  if not is-word and measure(width: whole.width / 2, dress(piece)).height > whole.height { whole.width / 2 } else { whole.width }
}).fold(0pt, calc.max)

// Where a warning about the content being set is shown: the field `sections` or `data-table`
// is printing, else the document's body.
#let origin = state("report-kit-origin", none)
#let warn(message) = {
  let field = origin.get()
  if field == none { field = if "$body" in qm.data { "$body" } else { qm.data.keys().find(key => not key.starts-with("$")) } }
  if field != none { qm.warn(field, message) }
}
#let from-field(field, body) = if field == none { body } else { context {
  let before = origin.get()
  origin.update(field)
  body
  origin.update(before)
} }

// Text of a few lines set to lines of near equal length, so that none is left with one word.
#let balanced(body) = layout(space => {
  let tall(width) = measure(width: width, body).height
  let height = tall(space.width)
  let (low, high) = (space.width / 2, space.width)
  if height > measure(body).height {
    for _ in range(8) {
      let middle = (low + high) / 2
      if tall(middle) > height { low = middle } else { high = middle }
    }
  }
  // Word sets the same words a little wider.
  block(width: calc.min(space.width, high * 1.04), body)
})

// Text

/// A tracked small-cap label, the kit's recurring device.
#let label(body, fill: muted) = text(
  font: sans,
  size: size.label,
  weight: "semibold",
  tracking: 0.09em,
  fill: fill,
  number-type: "lining",
  number-width: "proportional",
  upper(body),
)

// A `lines` field typed with a closing newline ends in a break, which would open a gap
// before whatever follows it.
#let trimmed(body) = {
  if type(body) != content or not body.has("children") { return body }
  let children = body.children
  while children.len() > 0 and children.last().func() in (linebreak, parbreak, [ ].func()) {
    let _ = children.pop()
  }
  children.join()
}

/// The parts that exist, one to a line. `none` where none does.
#let lines(..parts) = parts.pos().map(trimmed).filter(part => not blank(part)).join(linebreak())

/// A status word on a tinted field. `tone` is `neutral`, `accent`, `good`, `warn`, `bad` or a
/// colour. `solid: true` fills the field with it and sets the word in white, for the one state among
/// several that has to be found first. A blank word prints nothing.
#let pill(word, tone: "neutral", solid: false) = if not blank(word) { context {
  let colour = tone-colour(tone)
  box(
    fill: if solid { colour } else { colour.lighten(90%) },
    radius: 2pt,
    inset: (x: 4.5pt),
    outset: (y: 2.5pt),
    text(
      font: sans,
      size: size.label,
      weight: "semibold",
      tracking: 0.08em,
      fill: if solid { white } else { colour },
      number-type: "lining",
      upper(word),
    ),
  )
} }

/// A label over its value, on its own or as a cell of `facts`. `none` where the value is blank.
#let fact(name, body) = if not blank(body) {
  block(above: 2.5 * unit, below: 2.5 * unit, {
    set text(font: sans, size: size.fact, number-type: "lining")
    set par(justify: false, leading: 0.5em)
    block(above: 0pt, below: unit, label(name))
    block(above: 0pt, below: 0pt, body)
  })
}

/// A strip of labelled facts between two hairlines. Without `columns`, the cells that exist
/// stand in one row from edge to edge, each as wide as it needs, and wrap onto further rows when
/// they do not fit. With `columns`, they fill that grid and a `none` cell leaves its place empty.
/// `ruled: false` drops the lines. With no cell it prints nothing.
#let facts(..cells, columns: auto, ruled: true) = {
  let cells = if columns == auto { cells.pos().filter(cell => cell != none) } else { cells.pos() }
  if cells.all(cell => cell == none) { return }
  let gutter = 4 * unit
  set text(font: sans, size: size.fact, number-type: "lining")
  set par(justify: false, leading: 0.5em)
  block(
    width: 100%,
    above: 3 * unit,
    below: 3 * unit,
    stroke: if ruled { (top: rule.strong, bottom: rule.light) },
    inset: if ruled { (y: 1.5 * unit) } else { 0pt },
    if columns != auto {
      grid(columns: columns, column-gutter: gutter, row-gutter: 2 * unit, ..cells)
    } else {
      layout(space => {
        let rows = ((),)
        let used = 0pt
        for cell in cells {
          let width = calc.min(measure(cell).width, space.width)
          if rows.last().len() > 0 and used + gutter + width > space.width {
            rows.push(())
            used = 0pt
          }
          used += width + if rows.last().len() > 0 { gutter }
          rows.last().push((width, cell))
        }
        let single = rows.len() == 1
        stack(spacing: 2 * unit, ..rows.map(row => grid(
          columns: row.map(cell => cell.first()),
          column-gutter: if single { 1fr } else { gutter },
          ..row.map(cell => cell.last()),
        )))
      })
    },
  )
}

// A run with no space in it, which may break after any character where a line cannot hold it. The
// space between them is too small to see and, unlike a zero-width one, is not copied with the text.
#let unbroken(run) = run.text.clusters().join(h(0.001pt))

// An email address in the straight apostrophes it was typed with, which a reader may copy.
#let as-typed(part) = if plain(part).contains(regex("^\\S+@\\S+$")) { { set smartquote(enabled: false); part } } else { part }

// Several parts run on one line between dots, or stand one to a line where they do not fit.
#let detail(parts) = {
  if type(parts) != array { return parts }
  let parts = parts.filter(part => not blank(part))
  if parts.len() < 2 { return parts.join() }
  let line = parts.join[ #sym.dot.c ]
  layout(space => if measure(line).width <= space.width { line } else { lines(..parts) })
}

/// The people behind a document, one to a line: each `(name: .., detail: ..)`, the detail
/// (a role, a team, an address, or an array of them) beside the name in small type. `none` where
/// there is nobody.
#let byline(..people) = {
  let people = people.pos().filter(person => person != none and not blank(person.name)).map(person => {
    let detail = person.at("detail", default: none)
    (name: person.name, detail: if type(detail) == array { detail.map(as-typed) } else { as-typed(detail) })
  })
  if people.len() == 0 { return }
  set text(font: sans, size: size.fact, number-type: "lining")
  set par(justify: false, leading: 0.5em)
  let gutter = 2.5 * unit
  let named = text.with(weight: "semibold")
  let small = text.with(size: size.small, fill: muted)
  let rows(columns) = grid(
    columns: columns,
    column-gutter: gutter,
    row-gutter: 1.25 * unit,
    ..people.map(person => (
      named(person.name),
      pad(top: (size.fact - size.small) * 0.75, small(detail(person.detail))),
    )).flatten(),
  )
  // The widest name and detail stand side by side, else the names wrap to make room, else each
  // detail goes under its name.
  block(width: 100%, above: 2.5 * unit, below: 2.5 * unit, layout(space => {
    let parts = people.map(person => person.detail).flatten().filter(part => not blank(part))
    let widest = people.map(person => measure(named(person.name)).width).fold(0pt, calc.max)
    let least = people.map(person => least-width(person.name, named)).fold(0pt, calc.max)
    // An address stays whole; any other detail may break between its words.
    let need = parts.map(part => if plain(part).contains(" ") { least-width(part, small) } else { measure(small(part)).width }).fold(0pt, calc.max)
    let room = space.width - gutter - need
    if widest <= room or parts.len() == 0 { rows((auto, 1fr)) } else if least <= room { rows((room, 1fr)) } else {
      show regex("\\S{40,}"): unbroken
      for person in people {
        block(above: 2 * unit, below: 0pt, sticky: not blank(person.detail), named(person.name))
        if not blank(person.detail) { block(above: 0.9 * unit, below: 0pt, small(detail(person.detail))) }
      }
    }
  }))
}

/// Those at a meeting, in `columns` columns that fill downwards, each `(name: .., detail: ..)`
/// with the detail beside the name in small type, and further details, given as an array, each on
/// a line under it. A person with a blank name is left out.
#let people(..people, columns: 2) = {
  let shown = people.pos().filter(person => person != none and not blank(person.name))
  if shown.len() == 0 { return }
  set text(font: sans, size: size.fact, number-type: "lining")
  set par(justify: false, leading: 0.5em, hanging-indent: 1em)
  let deep = calc.ceil(shown.len() / columns)
  let lines(part) = for person in part {
    let parts = (person.at("detail", default: none),).flatten().filter(part => not blank(part)).map(as-typed)
    block(above: 1.1 * unit, below: 0pt, {
      text(weight: "semibold", person.name)
      if parts.len() > 0 { [ ] + h(0.25em) + text(size: size.small, fill: muted, parts.join(linebreak())) }
    })
  }
  block(above: 1.25 * unit, below: 3 * unit, width: 100%, if columns == 1 { lines(shown) } else {
    grid(columns: (1fr,) * columns, column-gutter: 4 * unit, ..shown.chunks(deep).map(lines))
  })
}

/// A passage set apart by a rule in its tone down the left: a note, a decision, a risk. A blank
/// body prints nothing.
#let callout(body, title: none, tone: "accent") = if not blank(body) { context {
  let colour = tone-colour(tone)
  block(
    width: 100%,
    above: 2.5 * unit,
    below: 2.5 * unit,
    stroke: (left: 2pt + colour),
    inset: (left: 2 * unit, y: 0.5 * unit),
    {
      if not blank(title) { block(above: 0pt, below: 1.25 * unit, sticky: true, label(fill: colour, title)) }
      body
    },
  )
} }

// Page

// The size of a heading and the space around it, by level.
#let heading-spec(level) = if level <= 2 {
  (size: size.section, above: 5 * unit, below: 2.25 * unit)
} else if level == 3 {
  (size: size.subsection, above: 4 * unit, below: 1.75 * unit)
} else {
  (size: size.body, above: 3 * unit, below: 1.5 * unit)
}

// A section number without the title's level: `2`, `2.1`; in an appendix `A`, `A.1`.
#let section-numbering(pattern) = (..numbers) => {
  let levels = numbers.pos().slice(1)
  if levels.len() in (1, 2, 3) { numbering(pattern, ..levels) }
}

// Tables. `fitted` restyles every table under `sheet`, the body's and `data-table`'s alike.

// The text sizes a table may take. One too wide for the measure at every size of `readable`
// runs on into the right margin, as far as `table-edge` from the paper's edge. One too wide for
// that too warns, and shrinks further so that its words stay apart.
#let table-sizes = (readable: (8.5pt, 8pt, 7.5pt, 7pt), small: (6.5pt, 6pt, 5.5pt))
#let table-edge = 0.6in

// A table's single-column cells, each with the column it stands in, and the depth of its header.
#let placed(it) = {
  let count = it.columns.len()
  let taken = (:)
  let cells = ()
  let (x, y, head) = (0, 0, 0)
  for part in it.children {
    let is-header = part.func() == table.header
    if part.func() not in (table.header, table.footer, table.cell) { continue }
    if part.func() != table.cell and x > 0 { (x, y) = (0, y + 1) }
    for cell in if part.func() == table.cell { (part,) } else { part.children } {
      if cell.func() != table.cell { continue }
      while x >= count or str(x) + "," + str(y) in taken {
        x += 1
        if x >= count { (x, y) = (0, y + 1) }
      }
      let (across, down) = (cell.at("colspan", default: 1), cell.at("rowspan", default: 1))
      for i in range(across) { for j in range(down) { taken.insert(str(x + i) + "," + str(y + j), true) } }
      if is-header { head = calc.max(head, y + down) }
      if across == 1 { cells.push((x: x, header: is-header, body: cell.body)) }
      x += across
    }
  }
  (cells: cells, head: head)
}

// Whether a figure's table is plainly under half a page, which saves measuring it.
#let is-short(body) = {
  let found = if body.func() == table { body } else if body.has("children") { body.children.find(child => child.func() == table) }
  found != none and {
    let cells = placed(found).cells
    cells.len() <= 12 * found.columns.len() and cells.all(cell => (0 < plain(cell.body).len() and plain(cell.body).len() <= 60) or blank(cell.body))
  }
}

// Column widths that fill at most `space` and give no column less than its longest word, or
// `none` where there are none. A column marked `auto` takes what its text needs, and the widest
// give way first; those in `fr` share what is left by weight, once each has what it needs up to
// `modest`, about the room of a name, and what one of them does not need goes to the others.
// `strict` holds an `fr` column to its exact share.
#let shares(tracks, least, natural, space, strict: false) = {
  let weight = tracks.map(track => if type(track) == fraction { track / 1fr } else { 1 })
  // Each column takes its floor and grows by weight, up to what it wants, until the room is gone.
  let settle(columns, floor, want, room) = {
    let grown(cap) = columns.map(i => calc.max(floor.at(i), calc.min(want.at(i), cap * weight.at(i))))
    let (low, high) = (0pt, room / calc.min(1, ..columns.map(i => weight.at(i))))
    for _ in range(32) {
      let cap = (low + high) / 2
      if grown(cap).sum(default: 0pt) <= room { low = cap } else { high = cap }
    }
    grown(low)
  }
  if least.sum() > space { return none }
  let flexible = range(tracks.len()).filter(i => type(tracks.at(i)) == fraction)
  let autos = range(tracks.len()).filter(i => i not in flexible)
  let modest = if strict { 0pt } else { space / tracks.len() * 5 / 6 }
  let roomy = range(tracks.len()).map(i => if i in flexible { calc.max(least.at(i), calc.min(natural.at(i), modest)) } else { least.at(i) })
  let floor = if roomy.sum() <= space { roomy } else { least }
  let settled = settle(autos, least, natural, space - flexible.map(i => floor.at(i)).sum(default: 0pt))
  let rest = space - settled.sum(default: 0pt)
  let shared = if strict {
    let total = flexible.map(i => weight.at(i)).sum(default: 1)
    flexible.map(i => rest * weight.at(i) / total)
  } else if flexible.map(i => natural.at(i)).sum(default: 0pt) <= rest {
    settle(flexible, natural, tracks.map(_ => space), rest)
  } else { settle(flexible, floor, natural, rest) }
  if flexible.zip(shared).any(((i, width)) => width < least.at(i) - 0.01pt) { return none }
  let widths = least
  for (i, width) in autos.zip(settled) + flexible.zip(shared) { widths.at(i) = width }
  widths
}

#let table-stroke(_, y) = (top: if y == 0 { rule.strong } else if y == 1 { rule.medium } else { rule.light }, bottom: if y == 0 { rule.medium } else { rule.light })

// The gap between columns stands wholly on the left of a cell, so the first and the last column
// meet the ends of the rules.
#let table-gap = (x: 2 * unit / size.table * 1em, y: 0.9 * unit / size.table * 1em)
#let table-inset(x, _) = (left: if x == 0 { 0pt } else { table-gap.x }, right: 0pt, y: table-gap.y)

// The column widths `data-table` asks for. Typst holds an `fr` column to its share whatever its
// cells need, so its columns are all `auto` and take their widths from here.
#let table-tracks = state("report-kit-tracks", none)

// A run of `length` characters or more with no space in it, such as a web address. A name whose
// parts between hyphens are shorter is not one, since it breaks at them.
#let is-long(run, length) = run.clusters().len() >= length and (run.contains(regex("[^\\p{L}\\p{M}'’-]")) or run.split("-").any(part => part.clusters().len() >= length))

// Such runs made breakable after every third character. The empty box between the parts is not
// copied with the text, as a zero-width space would be.
#let breakable(length, body) = {
  show regex("\\S{" + str(length) + ",}"): run => if is-long(run.text, length) { run.text.clusters().chunks(3).map(chunk => chunk.join()).join(box()) } else { run }
  body
}

/// Text in which a run of 30 characters or more with no space in it, such as a web address, breaks
/// where a line cannot hold it. It copies as it was typed.
#let breaking(body) = breakable(30, body)

// Which columns of `data-table` break their long runs, and the most such a run may claim of the width.
#let table-breaks = state("report-kit-breaks", none)
#let break-floor = 1.25in

// Fits a table to the width it stands in: smaller type and narrower gaps where its words need
// them. A cell's own width is what sets an `auto` column's, since a show rule that drew a new
// table would nest it in this one, which neither a tagged PDF nor Word can hold.
#let fitted(it) = {
  if it.stroke != table-stroke { return it }
  let (cells, head) = placed(it)
  let count = it.columns.len()
  let draw(widths, type-size, loose) = {
    let gap = 2 * unit * (type-size / size.table)
    set text(size: type-size, hyphenate: if loose { true } else { auto })
    // Rows move to the next page whole, unless one is about a third of a page tall.
    // Only a cell of some length, or one the kit cannot read, is worth measuring.
    let whole = widths == none or cells.all(cell => {
      let length = plain(cell.body).len()
      0 < length and length < 100 or blank(cell.body) or measure(width: calc.max(widths.at(cell.x) - gap, 20pt), cell.body).height < 200pt
    })
    show table.cell: cell => {
      set text(weight: "semibold") if cell.y < head
      set text(number-width: "tabular") if cell.y >= head and cell.align != auto and cell.align.x == right
      if widths == none or cell.colspan > 1 { cell } else {
        // A cell drawn as Typst draws one, with a width on its text, so Word reads it as such.
        let gap = if cell.x > 0 { gap } else { 0pt }
        let width = if it.columns.at(cell.x) == auto { widths.at(cell.x) - gap } else { 100% }
        set align(cell.align) if cell.align != auto
        // The rule under a header of several rows. A header of one has its rule from the table.
        if head > 1 and cell.y == head { place(top + left, line(length: 100%, stroke: rule.medium)) }
        pad(left: gap, y: table-gap.y, block(width: width, breakable: not whole, cell.body))
      }
    }
    if loose { breakable(8, it) } else { it }
  }
  block(width: 100%, layout(space => {
    let asked = table-tracks.get()
    // Word measures the same words a little wider, hence the slack, and has only bold for the
    // semibold of a heading, which a column of the writer's own width has no room to allow for.
    let widest(of) = range(count).map(x => cells.filter(cell => cell.x == x).map(cell => {
      let weight = if asked == none and type(it.columns.at(x)) == fraction { "semibold" } else { "bold" }
      // Tabular figures, which a right-aligned column prints, are the wider.
      of(cell.body, if cell.header { text.with(weight: weight) } else { text.with(number-width: "tabular") })
    }).fold(0pt, calc.max) * 1.02)
    let natural = widest((body, dress) => measure(dress(body)).width)
    let with-gaps(widths) = widths.enumerate().map(((x, width)) => width + if x > 0 { 2 * unit } else { 0pt })
    let tracks = if asked != none { asked } else { it.columns }.map(track => if type(track) in (relative, ratio, length) { (track + 0pt + 0%).length.to-absolute() + (track + 0pt + 0%).ratio * space.width } else { track })
    if tracks.all(track => track == auto) and with-gaps(natural).sum() <= space.width {
      return draw(if head > 1 { with-gaps(natural) }, size.table, false)
    }
    let least = widest(least-width)
    if asked != none {
      // A long run that may break asks for no more than `break-floor`.
      let broken = widest((body, dress) => {
        let width = least-width(body, dress)
        if plain(body).split().any(run => is-long(run, 30)) { calc.min(width, break-floor) } else { width }
      })
      least = least.zip(broken, table-breaks.get()).map(((width, broken, breaks)) => if breaks { broken } else { width })
    }
    // A column of a set width takes it, or its longest word where that is wider and `breaks` is on.
    for x in range(count) { if type(tracks.at(x)) == length {
      if asked == none or not table-breaks.get().at(x) { least.at(x) = 0pt }
      natural.at(x) = calc.max(tracks.at(x), least.at(x))
    } }
    let reach = space.width + if space.width > text-width - 1pt { calc.max(0pt, theme.get().margin.to-absolute() - table-edge) } else { 0pt }
    let tries = table-sizes.readable.map(type-size => (type-size, space.width))
    tries += (table-sizes.readable + table-sizes.small).map(type-size => (type-size, reach))
    let set-in(room, body) = if room > space.width { block(width: room, body) } else { body }
    let name = "The table that starts \"" + plain(cells.first().body) + "\" has " + str(count) + " columns"
    let advice = " Drop or merge columns, shorten the longest words, or split it into two tables."
    for (type-size, room) in tries {
      let scale = type-size / size.table
      let scaled(widths) = with-gaps(widths).map(width => width * scale)
      let widths = shares(tracks, scaled(least), scaled(natural), room, strict: asked == none)
      if widths != none {
        let caution = if type-size in table-sizes.small {
          warn(name + ", too many to print at a readable size. Its text shrinks to " + str(type-size.pt()) + " pt." + advice)
        }
        return caution + set-in(room, draw(widths, type-size, false))
      }
    }
    let type-size = table-sizes.small.last()
    let floor = with-gaps(least)
    let widths = floor.map(width => width / floor.sum() * reach)
    warn(name + " and does not fit the page at any size, so its longest words are cut to fit." + advice)
    set-in(reach, draw(widths, type-size, true))
  }))
}

// The text sizes code may take, and those a drawing may take after them.
#let code-sizes = (readable: (8.5pt, 8pt, 7.5pt, 7pt), small: (6.5pt, 6pt, 5.5pt))

// How far a wrapped line of code hangs under its own indentation, in characters: deeper than a
// level of indentation, so that it does not read as one.
#let code-hang = 6

// Whether a code block is laid out in two dimensions, as a diagram, a tree or a console's table
// is, so that wrapping a line would destroy it.
#let is-drawing(it) = {
  let marks = if it.lang in (none, "text", "txt", "plain", "plaintext", "ascii", "console", "diagram") {
    regex("[\u{2500}-\u{257f}]|\\+-{2,}|-{2,}\\+|-{2,}>|<-{2,}")
  } else { regex("[\u{2500}-\u{257f}]") }
  it.lines.filter(line => line.text.contains(marks)).len() > 1
}

// Fits a code block to the width it stands in: smaller type while its longest line needs it, then
// each long line wrapped under its own indentation, with a warning. A drawing runs on into the
// right margin as a table does, and shrinks further, with a warning, before it wraps.
#let fitted-code(it) = block(width: 100%, above: 2.5 * unit, below: 2.5 * unit, layout(space => {
  let inset = 1.5 * unit
  let frame(width, body) = block(width: width, fill: wash, radius: 2pt, inset: inset, {
    set par(justify: false, leading: 0.62em)
    body
  })
  let width-at(type-size) = measure(text(size: type-size, it)).width + 2 * inset
  let longest = it.lines.map(line => line.text.clusters().len()).fold(0, calc.max)
  let count = "A code block has a line of " + str(longest) + " characters"
  let fits = code-sizes.readable.find(type-size => width-at(type-size) <= space.width)
  if fits != none { return frame(100%, text(size: fits, it)) }
  let least = code-sizes.readable.last()
  if is-drawing(it) {
    let reach = space.width + if space.width > text-width - 1pt { calc.max(0pt, theme.get().margin.to-absolute() - table-edge) } else { 0pt }
    if width-at(least) <= reach { return frame(width-at(least), text(size: least, it)) }
    let small = code-sizes.small.find(type-size => width-at(type-size) <= reach)
    if small != none {
      let caution = warn(count + ", so it shrinks to " + str(small.pt()) + " pt, too small to read with ease. Draw it narrower, or use an image.")
      return caution + frame(width-at(small), text(size: small, it))
    }
  }
  let step = measure(text(font: mono, size: least, "0")).width
  let room = calc.floor((space.width - 2 * inset) / step)
  warn(count + ", and " + str(room) + " fit, so its long lines wrap. Break them where they read best.")
  frame(100%, {
    set text(size: least)
    set par(spacing: 0.62em)
    for line in it.lines {
      let indent = line.text.clusters().position(char => char != " ")
      let hang = calc.min((if indent == none { 0 } else { indent }) + code-hang, calc.quo(room, 2))
      show regex("\\S{" + str(room - hang) + ",}"): unbroken
      par(hanging-indent: hang * step, if line.text == "" { hide(sym.zws) } else { line.body })
    }
  })
}))

// A display equation wider than its line is set smaller, down to `least-equation` of its size
// before it warns and half its size at the last.
#let least-equation = 0.75
#let fitted-equation(it) = block(width: 100%, layout(space => {
  let number = if it.numbering != none { 2 * (measure(numbering(it.numbering, ..counter(math.equation).get())).width + 0.5em.to-absolute()) } else { 0pt }
  let width = measure(math.equation(block: false, math.display(it.body))).width + number
  if width <= space.width { return it }
  let scale = space.width / width
  if scale < least-equation {
    warn("A display equation is too wide for the page and prints at " + str(calc.round(calc.max(scale, 0.5) * 100)) + "% of its size. Break it over two lines with \\\\ inside an aligned environment.")
  }
  set text(size: calc.max(scale, 0.5) * 1em)
  it
}))

// A quotation's last paragraph, where it opens with a dash, names who said it.
#let attributed(it) = {
  let source = it.attribution
  let body = it.body
  if source == none and body.has("children") {
    let children = body.children
    while children.len() > 0 and children.last().func() in (parbreak, [ ].func()) { let _ = children.pop() }
    let at = children.rev().position(child => child.func() == parbreak)
    if at != none {
      let tail = children.slice(children.len() - at)
      let words = tail.map(plain).join("", default: "").trim(at: start)
      if words.starts-with("\u{2014}") or words.starts-with("\u{2013} ") {
        source = tail.join()
        body = children.slice(0, children.len() - at - 1).join()
      }
    }
  } else if source != none { source = [\u{2014} #source] }
  (body: body, source: source)
}

#let running(body) = {
  set par(justify: false, leading: 0.45em)
  text(font: sans, size: size.running, fill: muted, number-type: "lining", body)
}

// Two runs of small type at the two edges of a line. Each keeps one line while both fit; the
// longer one wraps when they do not. The shorter one's column is `slack` wider than its text,
// since Word measures the same words a little wider.
#let spread(left-part, right-part, valign) = layout(space => {
  let gutter = 4 * unit
  let (a, b) = (measure(running(left-part)).width, measure(running(right-part)).width)
  let half = (space.width - gutter) / 2
  let slack = 3 * unit
  let columns = if a + b + gutter + slack <= space.width or b + slack <= half { (1fr, b + slack) } else if a + slack <= half { (a + slack, 1fr) } else { (1fr, 1fr) }
  grid(
    columns: columns,
    column-gutter: gutter,
    align: (left + valign, right + valign),
    running(left-part), running(right-part),
  )
})

// As many words of `body` as one line of the running header holds in `room`.
#let one-line(body, room) = {
  let fits(body) = measure(running(body)).width <= room
  if blank(body) or fits(body) { return body }
  let words = plain(body).split()
  let count = range(1, words.len()).rev().find(count => fits(words.slice(0, count).join(" ") + "…"))
  if count == none { body } else { words.slice(0, count).join(" ").trim(regex("[,;: ]"), at: end) + "…" }
}

/// Sets the page, the body's typography and the document's title. Use it as
/// `#show: kit.sheet.with(..)`. `accent` is the quill's colour. `numbered` numbers the sections.
/// `running-title` and `running-note` print left and right in the header from the second page
/// on; `marking` prints in every footer, across from the page number, which `folio` words from
/// the page and the page count (`none` prints no number) when there is more than one page. `margin` overrides any side of the
/// page's margins. `math-font` names a math face the quill carries, in place of the engine's own.
#let sheet(
  paper: "us_letter",
  title: none,
  author: (),
  lang: "en",
  accent: accent,
  numbered: true,
  running-title: none,
  running-note: none,
  marking: none,
  folio: (page, total) => [Page #page of #total],
  math-font: none,
  margin: (:),
  body,
) = {
  let paper = papers.at(paper, default: papers.us_letter)
  let margin = (left: (paper.width - text-width) / 2, right: (paper.width - text-width) / 2, ..margins) + margin
  set document(title: title, author: author)
  theme.update((accent: accent, margin: margin.right, top: margin.top))
  set page(
    paper: paper.name,
    margin: margin,
    header-ascent: calc.min(4 * unit, 0.3 * margin.top),
    footer-descent: 5 * unit,
    header: context {
      let covered = query(<report-kit-cover>).any(mark => mark.location().page() == here().page())
      if here().page() > 1 and not covered {
        layout(space => {
          let note = one-line(running-note, space.width / 2 - 5 * unit)
          spread(one-line(running-title, space.width - measure(running(note)).width - 7.5 * unit), note, bottom)
        })
        v(-unit / 2)
        line(length: 100%, stroke: rule.light)
      }
    },
    footer: context {
      let covered = query(<report-kit-cover>).any(mark => mark.location().page() == here().page())
      let total = counter(page).final().first()
      spread(marking, if folio != none and total > 1 and not covered { folio(counter(page).display("1"), total) }, top)
    },
  )

  set text(font: serif, size: size.body, fill: ink, lang: lang, number-type: "old-style")
  set text(costs: (runt: 300%))
  set par(
    justify: true,
    justification-limits: (tracking: (min: -0.01em, max: 0.015em)),
    leading: 0.68em,
    spacing: 1.05em,
    linebreaks: "optimized",
  )
  set strong(delta: 200)

  // Headings

  set heading(numbering: if numbered { section-numbering("1.1") })
  show heading: set text(font: sans, weight: "semibold", number-type: "lining", hyphenate: false)
  show heading: set par(justify: false, leading: 0.45em)
  show heading: it => {
    if it.level == 1 { return it }
    let spec = heading-spec(it.level)
    let number = if it.numbering != none and it.level <= 4 { counter(heading).display(it.numbering) }
    // A `return` here would drop the size set before it.
    set text(size: spec.size)
    if number == none { block(above: spec.above, below: spec.below, sticky: true, it.body) } else { context {
      let number = text(fill: accent, number) + h(0.6em)
      let hang = measure(number).width
      block(above: spec.above, below: spec.below, sticky: true, inset: (left: hang), h(-hang) + number + it.body)
    } }
  }
  show heading.where(level: 1): set text(size: size.title, tracking: -0.012em)
  show heading.where(level: 1): set block(above: 0pt, below: 0pt)

  // Running text

  show link: set text(fill: accent)
  show ref: set text(fill: accent)
  show cite: set text(fill: accent)
  set list(marker: (text(fill: muted)[–], text(fill: muted)[·]), indent: 0pt, body-indent: 0.75em, spacing: 0.95em)
  set enum(indent: 0pt, spacing: 0.95em, body-indent: 0.75em, numbering: n => text(font: sans, size: size.fact, number-type: "lining", fill: muted, numbering("1.", n)))
  set terms(hanging-indent: 1.5em)
  show quote.where(block: true): it => {
    let (body, source) = attributed(it)
    block(
      width: 100%,
      above: 2.5 * unit,
      below: 2.5 * unit,
      inset: (left: 2 * unit),
      stroke: (left: 1pt + hairline),
      {
        body
        if source != none {
          block(above: 1.25 * unit, below: 0pt, text(font: sans, size: size.small, style: "normal", number-type: "lining", fill: muted, source))
        }
      },
    )
  }
  set line(stroke: rule.light)
  set footnote.entry(separator: line(length: 3 * unit * 2, stroke: rule.light), gap: 0.6em, indent: 0pt)
  show footnote.entry: set text(size: size.small)
  show footnote.entry: set par(leading: 0.55em)

  // Code

  set raw(theme: "code.tmTheme")
  show raw: set text(font: mono, number-type: "lining", features: (calt: 0))
  show raw.where(block: true): set text(size: 8.5pt)
  // On top of the 0.8em Typst gives code: 0.86 of the text around it.
  show raw.where(block: false): set text(size: 1.075em)
  show raw.where(block: false): it => {
    show regex("\\S{50,}"): unbroken
    it
  }
  show raw.where(block: true): fitted-code

  // Tables and figures

  set table(
    stroke: table-stroke,
    inset: table-inset,
  )
  show table: set block(above: 3 * unit, below: 3 * unit)
  show table: set text(font: sans, size: size.table, number-type: "lining")
  show table: set par(justify: false, leading: 0.5em, linebreaks: "simple")
  show table: fitted
  show figure: set align(left)
  show figure: set block(above: 3.5 * unit, below: 3.5 * unit)
  set figure(gap: 1.5 * unit)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: raw): set figure.caption(position: top)
  show figure.where(kind: raw): set block(breakable: true)
  // A captioned table keeps to one page until it is half a page tall; a taller one breaks
  // between rows and repeats its headings.
  show figure.where(kind: table): it => context {
    show table: set block(above: 0pt, below: 0pt)
    let room = paper.height - margin.top - margin.bottom
    if is-short(it.body) or measure(width: text-width, it.body).height <= room / 2 { return it }
    // An empty block moves the table to the next page unless its caption, its headings and a few
    // rows have room on this one.
    let start = 20 * unit
    block(above: 3.5 * unit, below: 0pt, breakable: false, height: start)
    v(-start)
    set block(above: 0pt, breakable: true)
    it
  }
  show figure.caption: it => {
    set text(font: sans, size: size.small, number-type: "lining")
    set par(justify: false, leading: 0.5em)
    set align(left)
    block(sticky: it.position == top, balanced({
      text(weight: "semibold", it.supplement + [ ] + context it.counter.display(it.numbering))
      h(0.75em)
      it.body
    }))
  }
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): fitted-equation
  show math.equation: set text(font: if math-font != none { math-font } else { "Noto Sans Math" }, number-type: "lining")

  // References and contents

  set bibliography(title: none)
  show bibliography: set text(size: 9.5pt)
  show bibliography: set par(justify: false, leading: 0.58em, spacing: 0.9em)
  show outline.entry: it => {
    let top = it.level == 2
    set text(font: sans, size: if top { size.fact } else { size.small }, fill: ink, number-type: "lining", weight: if top { "semibold" } else { "regular" })
    show link: set text(fill: ink)
    block(above: if top { 2 * unit } else { 1.1 * unit }, below: 0pt, link(it.element.location(), it.indented(
      if it.prefix() != none { text(fill: accent, it.prefix()) },
      it.body() + box(width: 1fr, inset: (x: unit), if not top { repeat(gap: 3pt, text(fill: hairline)[.]) }) + text(weight: "regular", fill: muted, number-width: "tabular", it.page()),
    )))
  }

  body
}

// Openings

// The type of a title.
#let title-type(title-size) = text.with(font: sans, weight: "semibold", size: title-size, tracking: -0.012em)
#let title-tries = (
  two-lines: ((34pt, 2), (28pt, 2), (24pt, 4)),
  one-line: ((28pt, 1), (26pt, 1), (28pt, 2), (24pt, 4)),
)

// The head shared by `title-block` and `cover`: a label, the title as the level-1 heading, a
// subtitle. A title holding a word wider than the page may break it.
// `tries` are the settings a title may take, each a size and the most lines it may run to there. The
// first it fits is the one, else the last.
#let masthead(title, kicker, subtitle, tries, subtitle-size) = layout(space => {
  let fits(title-size, lines) = {
    let dress = title-type(title-size)
    measure(width: space.width, dress(title)).height <= (lines + 0.6) * title-size and least-width(title, dress) <= space.width
  }
  let title-size = tries.find(((title-size, lines)) => fits(title-size, lines))
  title-size = if title-size == none { tries.last().first() } else { title-size.first() }
  if not blank(kicker) {
    block(above: 0pt, below: 2.25 * unit, context label(fill: theme.get().accent, kicker))
  }
  if not blank(title) {
    show heading.where(level: 1): set text(size: title-size, hyphenate: least-width(title, title-type(title-size)) > space.width)
    show heading.where(level: 1): set par(leading: 0.36em, linebreaks: "simple")
    show heading.where(level: 1): it => balanced(it)
    heading(level: 1, numbering: none, title)
  }
  if not blank(subtitle) {
    set par(justify: false, leading: 0.5em)
    block(above: calc.max(2.25 * unit, 0.46 * title-size), below: 0pt, balanced(text(size: subtitle-size(title-size), style: "italic", fill: muted, subtitle)))
  }
})

/// The head of a first page: `kicker` (a label: the organisation, the kind of document), the
/// title as the level-1 heading, a subtitle, the `byline`, and a strip of `facts`.
/// The title is set large, on two lines where it needs them; `one-line: true` sets it at
/// 28 pt or 26 where that keeps it to one, which suits a page that is used more than read.
#let title-block(title, kicker: none, subtitle: none, byline: none, facts: none, one-line: false) = {
  masthead(title, kicker, subtitle, if one-line { title-tries.one-line } else { title-tries.two-lines }, _ => 13.5pt)
  if byline != none { block(above: 3 * unit, below: 0pt, byline) }
  if facts != none { facts } else { v(4 * unit) }
}

/// A cover page: the same parts as `title-block`, set large on a page of their own, with the
/// byline and the facts at its foot. A long title is set smaller. The page carries the marking and
/// no running header or page number.
#let cover(title, kicker: none, subtitle: none, byline: none, facts: none) = {
  [#metadata(none) <report-kit-cover>]
  v(1fr)
  context line(length: 6 * unit, stroke: 2pt + theme.get().accent)
  v(3 * unit)
  masthead(title, kicker, subtitle, size.covers.map(title-size => (title-size, 3)), title-size => calc.max(13.5pt, 0.42 * title-size))
  v(4fr)
  // Word drops the flexible space and keeps a cell's inset.
  let foot = (byline, facts).filter(part => part != none)
  if foot.len() > 0 {
    grid(inset: (top: 4 * unit), foot.first())
    foot.slice(1).join()
  }
  pagebreak(weak: true)
}

// Parts of a report

// An item of a task list. The helper draws its box in a `context`, which no other item is.
#let is-task(child) = child.func() == list.item and child.body.func() == (context none).func()

// A short paragraph that ends in a colon stays on the page with the list, table or equation it
// introduces.
#let with-leads(children) = {
  let spacing = (parbreak, [ ].func())
  let standing = (heading, list.item, enum.item, terms.item, table, figure, quote)
  let stands(child) = child.func() in standing or child.func() == raw and child.at("block", default: false)
  let runs = ()
  let open = false
  for child in children {
    if child.func() == parbreak { open = false }
    if runs.len() > 0 and is-task(runs.last().children.first()) and (is-task(child) or child.func() == [ ].func()) {
      runs.last().children.push(child)
    } else if child.func() == parbreak or stands(child) {
      runs.push((lead: false, children: (child,)))
      open = false
    } else if open {
      runs.last().children.push(child)
    } else {
      runs.push((lead: true, children: (child,)))
      open = true
    }
  }
  let empty(run) = run.children.all(child => child.func() in spacing)
  // An equation set on a line of its own reaches the plate as a paragraph of one opaque piece.
  let opaque(child) = if child.has("child") { opaque(child.child) } else if child.func() == math.equation { child.block } else { plain(child) == "" and child.func() != metadata }
  let introduced(run) = {
    let child = run.children.first()
    if not run.lead { return child.func() != heading }
    let shown = run.children.filter(child => child.func() not in spacing)
    shown.len() == 1 and opaque(shown.first())
  }
  let set-run(i) = {
    let run = runs.at(i)
    let words = if run.lead { run.children.map(plain).join("", default: "").trim() } else { "" }
    let next = if words.ends-with(":") and words.len() < 600 { runs.slice(i + 1).find(run => not empty(run)) }
    if next != none and introduced(next) {
      block(width: 100%, sticky: true, run.children.join() + parbreak())
    } else {
      // The box of a task is marker enough.
      set list(marker: (none, text(fill: muted)[·], text(fill: muted)[–])) if is-task(run.children.first())
      run.children.join()
    }
  }
  // Typst leaves a heading behind when the notes of the paragraph under it do not fit the page
  // with it, so headings and a noted paragraph of ordinary length are held in one block.
  let is-heading(run) = run.children.first().func() == heading
  let i = 0
  while i < runs.len() {
    let end = i
    if is-heading(runs.at(i)) {
      while end < runs.len() and (empty(runs.at(end)) or is-heading(runs.at(end))) { end += 1 }
      if end < runs.len() {
        let text = runs.at(end)
        if not text.lead or text.children.all(child => child.func() != footnote) or text.children.map(plain).join("").len() > 900 { end = i }
      } else { end = i }
    }
    if end > i {
      let above = heading-spec(runs.at(i).children.first().level).above
      block(width: 100%, breakable: false, above: above, range(i, end + 1).map(set-run).join() + parbreak())
    } else { set-run(i) }
    i = end + 1
  }
}

/// A Markdown body as sections. `source` is a record (`qm.data`, a card), whose body prints, or
/// content. The highest heading in it, `#` or `##` as the writer chose, stands one level beneath
/// `under`: beneath 1, the title, it is a section; beneath 2, a card's own heading, a subsection.
/// `field` names the field that content came from, where a warning about it is shown.
#let sections(source, under: 1, field: none) = {
  let is-record = type(source) == dictionary
  let body = if is-record { source.at("$body", default: "") } else { source }
  if type(body) != content { return body }
  let field = if is-record { source.at("$path", default: "") + "$body" } else { field }
  let children = if body.has("children") { body.children } else { (body,) }
  let depth-of(child) = if child.has("depth") { child.depth } else { child.level }
  let depths = children.filter(child => child.func() == heading).map(depth-of)
  let shift = if depths.len() > 0 { under + 1 - calc.min(..depths) } else { 0 }
  from-field(field, with-leads(children.map(child => if child.func() == heading {
    let moved = if child.has("numbering") { heading(level: depth-of(child) + shift, numbering: child.numbering, child.body) } else { heading(level: depth-of(child) + shift, child.body) }
    if child.has("label") [#moved#child.label] else { moved }
  } else { child })))
}

/// A titled part from fields, such as an agenda item or a finding: its heading, a strip of
/// `facts` kept with it, and its Markdown body, whose own headings stand beneath the title.
/// `source` is what `sections` takes. `under` places the heading itself; `numbered: false` takes
/// the numbers off it and its headings. A blank title prints no heading.
#let section(title, source, facts: none, under: 1, numbered: true, field: none) = {
  set heading(numbering: none) if not numbered
  let titled = not blank(title)
  if titled { heading(level: under + 1, title) }
  if facts != none { block(above: 2 * unit, below: 2.5 * unit, sticky: true, facts) }
  sections(source, under: if titled { under + 1 } else { under }, field: field)
}

/// The width of the column of times `timed-section` stands beside.
#let time-width = 1.1in

/// A section on a clock, such as an item of a meeting: `time` and a `note` under it (its length)
/// in a column of their own on the left, `width` wide; beside them the title in the numbering of
/// the page, a line of `detail`, an `aside` at the right edge (a pill), and the body of `source`,
/// whose own headings stand beneath the title. `after` follows the body in the same column: a
/// decision, a table of actions. A hairline opens it, but not at the top of a page, under the
/// header's, nor where `ruled` is `false`. It keeps to one page until it is a third of a page tall,
/// and with the next one where it is `sticky`; one that runs on repeats its number over the word
/// `continued`. `numbered: false` takes the number off, as for a break. `outcomes` are further rows,
/// each `(name: .., body: ..)` with the name as a label in the column on the left, level with the
/// first line of a body set at `size`, in the colour `fill`. `continued-line` gives the number and the
/// word `continued` a line of their own, over what runs on. `time-size` is the type size of the time.
#let timed-section(title, source, time: none, note: none, detail: none, aside: none, after: none, outcomes: (), field: none, sticky: false, ruled: true, numbered: true, width: time-width, continued: [continued], continued-line: false, time-size: size.fact) = {
  set heading(numbering: none) if not numbered
  let small(body) = text(font: sans, size: size.small, fill: muted, number-type: "lining", body)
  show heading.where(level: 2): it => {
    set text(size: size.subsection)
    context {
      // A word wider than the column may break in it.
      set text(hyphenate: least-width(it.body, text.with(size: size.subsection)) > 0.8 * text-width)
      let number = if it.numbering != none { text(fill: theme.get().accent, counter(heading).display(it.numbering)) + h(0.6em) }
      let hang = measure(number).width
      block(above: 0pt, below: 0pt, sticky: true, inset: (left: hang), h(-hang) + number + it.body)
    }
  }
  // Drops the first line of the small type to the baseline of the title.
  let level = if blank(title) { 0pt } else { (size.subsection - size.fact) * 0.73 }
  let words = if type(source) == dictionary { source.at("$body", default: none) } else { source }
  let below = if blank(words) { after } else { { sections(source, under: 2, field: field); after } }
  let outcomes = outcomes.filter(outcome => outcome != none and not blank(outcome.body))
  let headed = if below == none { 1 } else { 2 }
  let rows = headed + outcomes.len()
  let cells = (
    grid.cell(rowspan: headed, inset: (bottom: if outcomes == () { 2 * unit } else { 0pt }), pad(top: if blank(time) { level } else { level - (time-size - size.fact) * 0.73 }, {
      set par(justify: false, leading: 0.5em)
      if not blank(time) { block(above: 0pt, below: 0.75 * unit, text(font: sans, size: time-size, weight: "semibold", number-type: "lining", time)) }
      if not blank(note) { block(above: 0pt, below: 0pt, small(note)) }
    })),
    {
      [#metadata(none) <report-kit-timed>]
      if not blank(title) { heading(level: 2, title) }
      if not blank(detail) { block(above: 0.9 * unit, below: 0pt, sticky: true, small(detail)) }
    },
    if not blank(aside) { pad(left: 2 * unit, top: level, aside) },
    ..if below != none { (grid.cell(colspan: 2, below),) },
    ..outcomes.map(outcome => (
      pad(top: (outcome.at("size", default: size.body) - size.label) * 0.62, context {
        // At the head of a page the item runs on to, the word drops below the number and `continued`,
        // with no change to the height of its row, which would move what it is measured from.
        let opening = query(selector(<report-kit-timed>).before(here())).last()
        let word = label(fill: outcome.at("fill", default: muted), outcome.name)
        if not continued-line and here().page() > opening.location().page() and here().position().y < theme.get().top + 3.5 * unit { move(dy: 2.25 * unit, word) } else { word }
      }),
      grid.cell(colspan: 2, outcome.body),
    )).flatten(),
  )
  // The rule and the space around an item belong to its cells, which Word keeps across a page.
  let whole(rule-above, head: ()) = grid(
    columns: (width, 1fr, auto),
    stroke: (_, y) => if y == 0 and rule-above and head == () { (top: rule.light) },
    inset: (_, y) => if y < head.len() { 0pt } else { (top: 2 * unit, bottom: if y == head.len() + rows - 1 { 2 * unit } else { 0pt }) },
    ..head,
    ..cells,
  )
  block(width: 100%, above: 0pt, below: 0pt, sticky: sticky, layout(space => {
    let opening = query(selector(<report-kit-timed>).after(here())).at(0, default: none)
    let opens-page = opening != none and opening.location().position().y - 2 * unit < theme.get().top + 1pt
    let ruled = ruled and not opens-page
    let tall = measure(width: space.width, whole(false)).height > (papers.a4.height - margins.top - margins.bottom) / 3
    // An item that may run on carries its rule and the word in a header, which every page repeats:
    // Typst would draw a cell's own rule again over the rest of it.
    let head = if tall {
      grid.header(grid.cell(colspan: 3, context if opening != none and here().page() > opening.location().page() {
        let word = small({
          if numbered and not blank(title) { counter(heading).display((..numbers) => str(numbers.pos().at(1, default: 0))) + [, ] }
          continued
        })
        if continued-line { pad(top: 2 * unit, word) } else { place(top + left, dy: 2 * unit + 0.75pt, word) }
      } else if ruled { line(length: 100%, stroke: rule.light) }))
    }
    block(width: 100%, breakable: tall, whole(ruled, head: if tall { (head,) } else { () }))
  }))
}

// A heading set as a label, for a part that is not a numbered section.
#let part-heading(title) = {
  show heading: it => block(above: 0pt, below: 1.75 * unit, sticky: true, label(it.body))
  heading(level: 2, numbering: none, outlined: false, title)
}

// A part closed by a hairline, which a border would draw again at the foot of every page it runs over.
#let closed(body) = block(width: 100%, above: 0pt, below: 4 * unit, body + block(above: 3 * unit, below: 0pt, line(length: 100%, stroke: rule.light)))

/// The summary that opens a report, under its own label and closed by a hairline.
#let summary(body, title: [Summary]) = if not blank(body) {
  let lead = plain(body).clusters().len() <= 700
  block(width: 100%, above: 0pt, below: 5 * unit, part-heading(title) + {
    set text(size: size.lead) if lead
    set par(justify: false, leading: 0.6em) if lead
    body
  })
}

/// The table of contents: the sections after it, to `depth` levels below the title.
#let contents(title: [Contents], depth: 2) = context closed(part-heading(title) + outline(
  title: none,
  target: selector(heading).after(here()),
  depth: depth + 1,
  indent: n => if n > 1 { (n - 1) * 1.5em } else { 0em },
))

/// An unnumbered section heading that still appears in the contents, such as References.
#let plain-heading(title) = heading(level: 2, numbering: none, title)

/// A part under a label for its heading, close over its content: a table of rows, a list, a few
/// lines. For a page of short parts, where numbered sections would shout. `fill` is the label's
/// colour. A blank body prints nothing.
#let labelled(title, body, fill: muted) = if not blank(body) {
  {
    show heading: it => block(above: 3.25 * unit, below: 1.25 * unit, sticky: true, label(fill: fill, it.body))
    heading(level: 2, numbering: none, title)
  }
  show table: set block(above: 1.25 * unit, below: 3 * unit)
  body
}

/// Everything in `body` is appendix matter: its level-2 headings are lettered A, B, C under
/// `word`, and the headings beneath them are numbered A.1 where `numbered`. A blank body prints
/// nothing.
#let appendices(body, numbered: true, word: [Appendix]) = if not blank(body) {
  counter(heading).update((..numbers) => (numbers.pos().first(),))
  set heading(numbering: section-numbering("A.1"), supplement: word)
  show heading.where(level: 2): it => block(above: heading-spec(2).above, below: heading-spec(2).below, sticky: true, {
    block(above: 0pt, below: 1.25 * unit, sticky: true, label[#word #counter(heading).display(it.numbering)])
    text(size: size.section, it.body)
  })
  show heading: it => if it.level > 2 and not numbered {
    let spec = heading-spec(it.level)
    block(above: spec.above, below: spec.below, sticky: true, text(size: spec.size, it.body))
  } else { it }
  body
}

// Tables from fields

/// One column of `data-table`: its heading, and the function that prints a cell from
/// `(row, index)`. `width` is any table column width; `align` is `left`, `right` or `center`. `breaks`
/// lets a long run with no space in it, such as a web address, break instead of widening the column.
#let column(heading, cell, width: auto, align: left, breaks: false) = (
  heading: heading,
  cell: if breaks { (row, i) => breaking(cell(row, i)) } else { cell },
  width: width,
  align: align,
  breaks: breaks,
)

/// A column printing the field at `key` with `qm.ink`, so a click on a cell opens it.
#let field-column(heading, key, width: auto, align: left, format: none, breaks: false) = column(
  heading,
  width: width,
  align: align,
  breaks: breaks,
  (row, i) => {
    let value = if format == none { qm.ink(row, key) } else { qm.ink(row, key, format) }
    // A run that breaks no longer carries the field it came from, so its cell claims it.
    if breaks and not blank(value) { qm.region(row.at("$path", default: "") + key, value) } else { value }
  },
)

/// A table of rows from a field, in the style of the body's own tables. It repeats its headings
/// on every page and keeps a row on one. `foot` closes it under a rule: one row of cells, or an
/// array of rows, such as a subtotal, a tax and a total, the last of them bold. With no rows it
/// draws nothing.
#let data-table(rows, ..columns, foot: none) = {
  let shown = columns.pos().map(column => column != none)
  let columns = columns.pos().filter(column => column != none)
  if rows.len() == 0 or columns.len() == 0 { return }
  let foot = if foot in (none, ()) { () } else if type(foot.first()) == array { foot } else { (foot,) }
  let foot = foot.map(row => if row.len() == shown.len() { row.zip(shown).filter(((cell, show-it)) => show-it).map(array.first) } else { row })
  let address = if type(rows.first()) == dictionary { rows.first().at("$path", default: "") } else { "" }
  let field = address.match(regex("^([^$].*)\.\d+\.$"))
  let cells = rows.enumerate().map(((i, row)) => columns.map(column => (column.cell)(row, i)))
  table-tracks.update(columns.map(column => column.width))
  table-breaks.update(columns.map(column => column.at("breaks", default: false)))
  from-field(if field != none { field.captures.first() }, table(
    columns: columns.len(),
    align: (x, _) => columns.at(x).align + top,
    table.header(..columns.map(column => column.heading)),
    ..if foot.len() == 0 { cells.flatten() } else { cells.slice(0, -1).flatten() },
    // A footer keeps to one page, and the last row with it, so that a total never stands alone.
    ..if foot.len() > 0 { (table.footer(repeat: false, ..cells.last(), table.hline(stroke: rule.medium), ..foot.enumerate().map(((i, row)) => {
      if i == foot.len() - 1 { row.map(cell => table.cell(stroke: (bottom: rule.strong), text(weight: "semibold", cell))) } else { row }
    }).flatten()),) },
  ))
  table-tracks.update(none)
  table-breaks.update(none)
}

/// Keeps `body`, such as a short table and the callout under it, to one page until it is two fifths of
/// a page tall; past that it breaks as it would on its own. A blank body prints nothing.
#let kept(body) = if not blank(body) { block(width: 100%, above: 3 * unit, below: 3 * unit, layout(space => block(
  width: 100%,
  breakable: measure(width: space.width, body).height > (papers.a4.height - margins.top - margins.bottom) * 2 / 5,
  body,
))) }

/// The people a document is credited to, from rows of `name`, `role` and `email`, as `(opening: ..,
/// closing: ..)`. `opening` is the `byline` of a title. More than `most` are named there in one line,
/// so that they push nothing off the first page, and `closing` lists them in full under `title`, for
/// the end of the document; it is `none` otherwise. One with no name goes by the role, or else by the
/// address, with a warning that calls them by `word`.
#let credits(rows, most: 3, title: [Authors], word: "author") = {
  let people = rows.map(row => {
    let given = ("name", "role", "email").filter(key => row.at(key) != "").map(key => qm.ink(row, key))
    if given.len() > 0 { (name: given.first(), detail: given.slice(1)) }
  }).filter(person => person != none)
  let cautions = rows.filter(row => row.name == "" and row.role + row.email != "").map(row => qm.warn(
    row.at("$path") + "name",
    "This " + word + " has no name, so the role or the address stands in its place.",
  )).join()
  let crowded = people.len() > most
  (
    opening: if people.len() > 0 { cautions + if crowded { byline((name: people.map(person => person.name).join[, ])) } else { byline(..people) } },
    closing: if crowded { kept(labelled(title, byline(..people))) },
  )
}

// Events in order

// The rail leaving the entry above a point of the page, so that a day's label which repeats at the
// head of a page is drawn on the rail that runs into that page.
#let rail-stroke(live) = if live { 2pt + theme.get().accent } else { 1pt + hairline }
#let rail-mark = <report-kit-rail>

/// A timeline: a rail with a stop for each entry, its time to the left of the rail and what happened
/// to the right. An entry is `(time: .., body: ..)` and may take `mark`, a label that makes the stop
/// a turning point; `aside`, a figure at the right edge, such as the time elapsed; `day`, a label
/// that starts a new day and repeats at the head of each page the day runs on to; and `live: true`,
/// which draws the rail that leaves it in the accent, and past the last entry where that one is
/// live. An entry keeps to one page, and the last two to the same one. With no entry it prints
/// nothing.
#let timeline(..entries) = {
  let entries = entries.pos().filter(entry => entry != none)
  if entries.len() == 0 { return }
  set text(font: sans, size: size.fact, number-type: "lining")
  set par(justify: false, leading: 0.55em)
  show: breakable.with(30)
  context {
    let accent = theme.get().accent
    let figures(body) = text(number-width: "tabular", body)
    let widest(key) = entries.map(entry => measure(figures(entry.at(key, default: none))).width).fold(0pt, calc.max)
    let gap = 2.5 * unit
    let asides = widest("aside")
    let columns = (widest("time") + gap, 1fr) + if asides > 0pt { (asides + 3 * unit,) } else { () }
    // An unseen cell over the last two entries, which a page cannot divide, holds them together.
    let paired = entries.len() > 1 and entries.last().at("day", default: none) == none
    if paired { columns.push(0pt) }
    let stop(entry) = {
      let radius = if entry.at("mark", default: none) != none { 4pt } else { 2.75pt }
      place(top + left, dx: -gap - radius, dy: 0.36em - radius, circle(
        radius: radius,
        fill: if radius > 3pt { accent } else { white },
        stroke: if radius > 3pt { none } else { 1.25pt + muted },
      ))
    }
    let day-row(day, height) = grid.header(
      grid.cell(inset: 0pt, none),
      grid.cell(colspan: columns.len() - 1, inset: (left: gap), block(height: height, width: 100%, {
        context {
          let above = query(selector(rail-mark).before(here())).last().value
          if above != none { place(top + left, dx: -gap, line(angle: 90deg, length: height, stroke: rail-stroke(above))) }
        }
        align(bottom, pad(bottom: 1.5 * unit, label(fill: ink, day)))
      })),
    )
    let row(i, entry) = {
      let last = i == entries.len() - 1
      let live = entry.at("live", default: false)
      let below = if last and not live { 0pt } else { 2.25 * unit }
      let mark = entry.at("mark", default: none)
      (
        grid.cell(breakable: false, inset: (bottom: below), text(weight: if mark != none { "semibold" } else { "regular" }, figures(entry.time))),
        grid.cell(
          breakable: false,
          stroke: if not last or live { (left: rail-stroke(live)) },
          inset: (left: gap, bottom: below),
          {
            [#metadata(live)#rail-mark]
            stop(entry)
            if mark != none { block(above: 0pt, below: if blank(entry.body) { 0pt } else { 0.9 * unit }, height: size.fact * 0.72, align(horizon, label(fill: accent, mark))) }
            if not blank(entry.body) { block(above: 0pt, below: 0pt, entry.body) }
          },
        ),
        ..if asides > 0pt { (grid.cell(align: right, breakable: false, inset: (left: 3 * unit, bottom: below), text(fill: muted, figures(entry.at("aside", default: none)))),) },
        ..if paired and i < entries.len() - 2 { (none,) } else if paired and not last { (grid.cell(rowspan: 2, breakable: false, none),) },
      )
    }
    [#metadata(none)#rail-mark]
    block(above: 1.75 * unit, below: 1.75 * unit, grid(
      columns: columns,
      ..entries.enumerate().map(((i, entry)) => {
        let day = entry.at("day", default: none)
        (..if day != none { (day-row(day, if i == 0 { 3.5 * unit } else { 6 * unit }),) }, ..row(i, entry))
      }).flatten(),
    ))
  }
}

// Signing

// The words under the rules of `signatures`.
#let signing-words = (signature: [Signature], name: [Name], title: [Title], date: [Date])

/// Where two parties sign, side by side: for each an `organization` as a label, then a rule for
/// the signature, the `name`, the `title` and the `date`. A blank value leaves its rule to write on
/// by hand, so unlike every other part this one prints when it is given nothing but parties.
/// `lead` is the sentence the parties sign under; it and the rules keep to one page.
#let signatures(..parties, lead: none, words: signing-words) = {
  let words = signing-words + words
  let parties = parties.pos()
  if parties.len() == 0 { return }
  // A row is `height` tall, or as tall as its value and a gap under the caption above it.
  let row(party, height, value, word) = (
    grid.cell(align: bottom, stroke: (bottom: rule.medium), layout(space => {
      let value = pad(bottom: 0.6 * unit, value)
      block(width: 100%, height: calc.max(height, measure(width: space.width, value).height + 1.25 * unit), align(bottom + left, value))
    })),
    pad(top: 0.6 * unit, bottom: 0pt, text(size: size.running, fill: muted, word)),
  )
  let column(party) = (
    label(fill: ink, party.at("organization", default: none)),
    ..row(party, 6 * unit, none, words.signature),
    ..row(party, 4 * unit, party.at("name", default: none), words.name),
    ..row(party, 4 * unit, party.at("title", default: none), words.title),
    ..row(party, 4 * unit, party.at("date", default: none), words.date),
  )
  block(breakable: false, width: 100%, above: 4 * unit, below: 3 * unit, {
    if not blank(lead) { block(above: 0pt, below: 3.5 * unit, lead) }
    set text(font: sans, size: size.fact, number-type: "lining")
    set par(justify: false, leading: 0.5em)
    for pair in parties.chunks(2) {
      let columns = pair.map(column)
      if columns.len() == 1 { columns.push(columns.first().map(_ => none)) }
      block(above: 0pt, below: 4 * unit, grid(
        columns: (1fr, 4 * unit, 1fr),
        ..columns.first().zip(columns.last()).map(((a, b)) => (a, none, b)).flatten(),
      ))
    }
  })
}
