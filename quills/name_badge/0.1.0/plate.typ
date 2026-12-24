#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/cards-kit:0.1.0" as cards

#let d = qm.data

// Palette: Okabe and Ito's colours, which stay apart for colour-blind readers, one to each
// function of a role. Each pairs a ground with the ink the bar's word takes on it.

#let ink = rgb("#1a1a1a")
#let muted = rgb("#595959")
#let rule = 0.5pt + muted
#let bars = (
  speaker: (ground: rgb("#0072b2"), word: white),
  staff: (ground: rgb("#e69f00"), word: ink),
  organizer: (ground: rgb("#e69f00"), word: ink),
  volunteer: (ground: rgb("#e69f00"), word: ink),
  sponsor: (ground: rgb("#009e73"), word: ink),
  exhibitor: (ground: rgb("#009e73"), word: ink),
  press: (ground: ink, word: white),
  guest: (ground: ink, word: white),
  attendee: (ground: none, word: ink),
)
#let roles = (
  attendee: "Attendee",
  speaker: "Speaker",
  staff: "Staff",
  volunteer: "Volunteer",
  organizer: "Organizer",
  sponsor: "Sponsor",
  exhibitor: "Exhibitor",
  press: "Press",
  guest: "Guest",
)

// Typefaces. `face` sets everything it can. A value with a letter it lacks, such as Greek,
// Cyrillic, Vietnamese's dot below or the macron of Ō, is set whole in `wide`, so no word
// mixes two faces. What neither has, such as Japanese, prints as empty boxes and warns.

#let face = "Atkinson Hyperlegible Next"
#let cap = 0.668 // The face's cap height, in ems.
#let accents = 0.27 // The room an accent needs above a capital, the wide face's É included, in ems.
#let wide = "Noto Sans"
#let span-class(spans) = spans.map(s => s.split("-").map(h => "\\x{" + h + "}").join("-")).join()
// The characters the face draws, from its cmap.
#let face-has = span-class((
  "20-7e", "a0-ac", "ae-b4", "b6-107", "10a-113", "116-11b",
  "11e-123", "126-127", "12a-12b", "12e-133", "136-137", "139-13e",
  "141-148", "150-155", "158-15b", "15e-165", "16a-16b", "16e-17e",
  "192", "218-21b", "237", "2c6-2c7", "2c9", "2d8-2dd", "300-304",
  "306-308", "30a-30c", "312", "326-328", "394", "3a9", "3bc", "3c0",
  "1e80-1e85", "1e9e", "1ef2-1ef3", "2009", "2013-2014", "2018-201a",
  "201c-201e", "2020-2022", "2026", "2030", "2039-203a", "2044", "20ac",
  "20b9", "2113", "2122", "212e", "2202", "220f", "2211-2212", "2215",
  "2219-221a", "221e", "222b", "2248", "2260", "2264-2265", "25ca", "266a"
))
#let beyond-face = regex("[^\\s" + face-has + "]")
// Latin, Greek and Cyrillic with their accents, and punctuation: what the two faces draw.
#let beyond-both = regex("[^\\s" + span-class(("0-52f", "1c80-2bff", "2c60-2c7f", "2de0-2e7f", "a640-a7ff", "fb00-fb06", "fe00-fe2f")) + "]")
#let event-size = 9pt
#let word-size = 12pt

// A typed value as it should print: trimmed, each run of spaces one space, and its quotes and
// apostrophes curled as the page's own markup would curl them.
#let spaces = regex("\\s+")
#let opening = "(^|[\\s(\\[{“‘])"
#let opening-double = regex(opening + "\"")
#let opening-single = regex(opening + "'")
#let clean(s) = {
  s.trim().replace(spaces, m => if m.text == "\u{a0}" { m.text } else { " " })
    .replace(opening-double, m => m.captures.first() + "“").replace("\"", "”")
    .replace(opening-single, m => m.captures.first() + "‘").replace("'", "’")
}
// A string set in the face that has all its letters.
#let in-face(s) = if s.contains(beyond-face) { text(font: wide, s) } else { s }
// What a row prints under `key`, cleaned and tied to its field; `none` where it is blank.
#let say(row, key) = if row != none {
  let s = clean(qm.str(row.at(key)))
  if s != "" {
    let path = cards.cell-path(row, key)
    qm.region(path, in-face(s))
    if s.contains(beyond-both) {
      qm.warn(path, "The badge's typefaces have no letters for part of this, such as Japanese, Chinese or Arabic, which print as empty boxes. Write it in Latin letters.")
    }
  }
}

// The badges. `top` is the strip a holder's opening or a pouch's seal covers; the other edges
// keep 5 mm clear for a printer's drift. `names`, `full` and `details` are the sizes of the
// large name, the full name and the lines under it. The first line under the name has its
// baseline `first` below the name's, and each line after it `step` below the last, plus half
// of what the full name above it is larger than the details. The full name never sets smaller
// than the details: at its least size it takes a second line. `raise` is the share of the
// spare height that goes below the name block rather than above it.

#let clear = 5mm
#let low = (
  names: (54pt, 48pt, 42pt, 36pt, 33pt, 30pt),
  full: (16pt, 15pt, 14pt, 13pt, 12pt),
  details: (12pt, 11pt, 10pt),
  first: 28pt,
  step: 16pt,
  bar: 0.3in,
  raise: 1 / 2,
)
#let tall = (
  names: (72pt, 64pt, 54pt, 48pt, 42pt, 36pt, 33pt, 30pt),
  full: (20pt, 18pt, 16pt, 14pt),
  details: (14pt, 13pt, 12pt, 11pt, 10pt),
  first: 36pt,
  step: 19pt,
  bar: 0.4in,
  raise: 2 / 3,
)
#let badges = (
  insert_4x3: (width: 4in, height: 3in, top: 0.25in, ..low),
  insert_4x6: (width: 4in, height: 6in, top: 0.5in, ..tall),
  a6: (width: 105mm, height: 148mm, top: 12mm, ..tall),
)
#let badge = badges.at(d.size, default: badges.insert_4x3)
#let measure-width = badge.width - 2 * clear
#let logo-box = (height: 14pt, width: measure-width / 3)
#let event-height = logo-box.height

#let paper = (letter_sheet: "us_letter", a4_sheet: "a4", one_per_page: none).at(d.print_on, default: "us_letter")

#let event-name = clean(qm.str(d.event))
#set document(
  title: if event-name != "" { "Name badges: " + event-name } else { "Name badges" },
  author: event-name,
)
#set text(font: (face, wide), fallback: false, lang: "en", fill: ink, top-edge: "cap-height", bottom-edge: "baseline", hyphenate: false)

// Letters with a vertical stem stand a little in from where they are set, and diagonals and
// rounds less, so each line moves left by its first letter's bearing to share one edge. The
// shares are measured in each face's Bold; the Regulars' are a little wider, which at the
// details' sizes is 0.2 pt. Digits and other letters take the stem's.

#let bearings = (
  diagonal: (
    chars: "AÀÁÂÃÄÅĄÆJTVWXYÝZŹŻŽŁĐÐfjtvwxyýÿΑΆΔΛΧΥΨАДЖЛТУХ",
    share: (face: 0.012, wide: 0.005),
  ),
  round: (
    chars: "CÇĆČGOÒÓÔÕÖØŌŒQSŚŠŞacçćčdeèéêëęěgoòóôõöøqsśšşzźżžiłΟΌΘΩΏαάδεέθοόσςωώСОЭЄсоеэєё",
    share: (face: 0.03, wide: 0.05),
  ),
  stem: (chars: "", share: (face: 0.06, wide: 0.09)),
)
#let bearing(word) = {
  let first = word.clusters().at(0, default: "")
  let kind = bearings.values().find(kind => kind.chars.contains(first))
  let share = if kind == none { bearings.stem.share } else { kind.share }
  if word.contains(beyond-face) { share.wide } else { share.face }
}

// One line at the largest of `sizes` that fits `width`, or smaller with a warning to `field`.
// `lead` is the line's text, for its first letter's bearing.
#let fit(body, sizes, lead: "", width: measure-width, hang: true, weight: "regular", tracking: 0em, fill: ink, field: none, warning: none) = context {
  let share = if hang { bearing(lead) } else { 0 }
  let set-in(size) = text(size: size, weight: weight, tracking: tracking, fill: fill, body)
  let room(size) = width + share * size
  let size = sizes.find(size => measure(set-in(size)).width <= room(size))
  if size == none {
    let least = sizes.last()
    size = least * (room(least) / measure(set-in(least)).width)
    if field != none { qm.warn(field, warning) }
  }
  let line = set-in(size)
  move(dx: -share * size, box(width: measure(line).width, line))
}

// The badge's parts

#let event-line = context {
  let logo = {
    let upright = qm.image(d, "logo", decorative: true, height: logo-box.height)
    if upright == none { none } else if measure(upright).width <= logo-box.width { upright } else {
      box(height: logo-box.height, align(horizon, qm.image(d, "logo", decorative: true, width: logo-box.width)))
    }
  }
  let room = measure-width - if logo != none { measure(logo).width + 6pt } else { 0pt }
  let words = if event-name != "" {
    let body = qm.region("event", in-face(upper(event-name)))
    let set-in(tracking, size: event-size) = text(size: size, fill: muted, tracking: tracking, body)
    let tracked = (0.08em, 0.04em, 0em).find(t => measure(set-in(t)).width <= room)
    if tracked != none { set-in(tracked) } else {
      qm.warn("event", "The event's name is too long for the top line of the badge. Shorten it.")
      set-in(0em, size: event-size * (room / measure(set-in(0em)).width))
    }
  }
  let slot(body) = box(height: event-height, align(horizon, body))
  block(height: event-height, width: measure-width, {
    if logo != none { slot(logo); h(6pt) }
    slot(words)
  })
}

// The name the badge prints large: `known_as`, else the full name's first word after any title.
#let called(row) = {
  let known = say(row, "known_as")
  if known != none { return (body: known, word: clean(qm.str(row.known_as)), field: cards.cell-path(row, "known_as")) }
  if row == none { return none }
  let words = clean(qm.str(row.name)).split(" ")
  if words == ("",) { return none }
  let first = if words.len() > 1 and words.first().ends-with(".") { words.at(1) } else { words.first() }
  (body: qm.region(cards.cell-path(row, "name"), in-face(first)), word: first, field: cards.cell-path(row, "name"))
}

// The full name: one line at the largest of its sizes that fits, else two at the least, else
// one line shrunk to fit, with a warning. Returns the content, its size and its lines.
#let full-name(row) = {
  let field = cards.cell-path(row, "name")
  let body = say(row, "name")
  let words = clean(qm.str(row.name))
  let share = bearing(words)
  let room(size) = measure-width + share * size
  let set-in(size) = text(size: size, body)
  let size = badge.full.find(size => measure(set-in(size)).width <= room(size))
  if size != none { return (body: fit(body, (size,), lead: words), size: size, lines: 1) }
  let least = badge.full.last()
  let widest = calc.max(..words.split(" ").map(w => measure(text(size: least, in-face(w))).width))
  if widest <= room(least) {
    // Broken only between words, never at a name's own hyphen.
    let unbroken = qm.region(field, text(font: if words.contains(beyond-face) { wide } else { face },
      words.split(" ").map(box).join(" ")))
    let wrapped = block(width: room(least), {
      set par(leading: badge.step - measure(set-in(least)).height, justify: false)
      text(size: least, unbroken)
    })
    if measure(wrapped).height <= measure(set-in(least)).height + badge.step + 0.5pt {
      return (body: move(dx: -share * least, wrapped), size: least, lines: 2)
    }
  }
  let warning = "This name is too long for two lines at a readable size. Shorten it, such as by leaving out a middle name."
  (body: fit(body, (least,), lead: words, field: field, warning: warning), size: least, lines: 1)
}

// The lines under the large name, each with its baseline below the name's.
#let details(row) = {
  let large = called(row)
  let lines = ()
  let y = badge.first
  if say(row, "name") != none and clean(qm.str(row.name)) != large.word {
    let full = full-name(row)
    y += (full.lines - 1) * badge.step
    lines.push((full.body, y))
    y += badge.step + calc.max(0pt, full.size - badge.details.first()) / 2
  }
  let shown = (
    pronouns: said => said,
    organization: said => said,
    ask_me_about: said => [#text(fill: muted)[Ask me about] #said],
  )
  for (key, show-it) in shown {
    let said = say(row, key)
    if said != none {
      let lead = if key == "ask_me_about" { "Ask" } else { clean(qm.str(row.at(key))) }
      let warning = "This is too long for one line on the badge. Shorten it."
      lines.push((fit(show-it(said), badge.details, lead: lead, field: cards.cell-path(row, key), warning: warning), y))
      y += badge.step
    }
  }
  lines
}

#let role-of(row) = if row.role in bars { row.role } else { "attendee" }
#let barred(row) = role-of(row) != "attendee" or say(row, "role_label") != none

#let bar(row) = {
  if not barred(row) { return }
  let role = role-of(row)
  let words = say(row, "role_label")
  let (ground, word) = bars.at(role)
  let shown = if words != none { words } else { roles.at(role) }
  let field = if words != none { cards.cell-path(row, "role_label") } else { cards.cell-path(row, "role") }
  qm.region(cards.cell-path(row, "role"), block(
    width: measure-width,
    height: badge.bar,
    fill: ground,
    stroke: if ground == none { 0.75pt + ink },
    align(center + horizon, fit(
      upper(shown),
      (word-size,),
      width: measure-width - 16pt,
      hang: false,
      weight: "bold",
      tracking: 0.08em,
      fill: word,
      field: field,
      warning: "These words are too long for the bar. Shorten them.",
    )),
  ))
}

// Every line is placed by its baseline. The name's is where the deepest badge on the run has
// `raise` of the spare height below it, between the event line and the bars, or the foot where
// no badge has a bar, so every name on the run shares it, but never so high that an accent on
// a capital meets the event line. A blank badge's rule takes the place of a name with one line
// under it.

#let on-baseline(y, body) = place(top + left, dy: y, context move(dy: -measure(body).height, body))
#let space = badge.height - badge.top - event-height - clear - if d.attendees.any(barred) { badge.bar } else { 0pt }

// Needs context: a long full name's second line deepens its badge.
#let name-line() = {
  let deepest = calc.max(badge.first, ..d.attendees.map(row => if called(row) == none { 0pt } else {
    details(row).map(((_, y)) => y).fold(0pt, calc.max)
  }))
  let reach = cap * badge.names.first() + deepest
  let below-event = calc.max((space - reach) * (1 - badge.raise), accents * badge.names.first())
  badge.top + event-height + below-event + cap * badge.names.first()
}

#let write-on(at) = {
  on-baseline(at, line(length: measure-width, stroke: rule))
  on-baseline(at + 14pt, text(size: event-size, fill: muted, tracking: 0.08em, upper[Name]))
}

#let front(row, at, heading: true) = block(width: 100%, height: 100%, inset: (x: clear), {
  place(top + left, dy: badge.top, event-line)
  let large = called(row)
  if large == none { write-on(at) } else {
    let fitted(body) = fit(body, badge.names, lead: large.word, weight: "bold", field: large.field, warning: "This name is too long to print large enough to read across a room. Write a shorter name in Known as.")
    show std.heading: it => fitted(it.body)
    on-baseline(at, if heading { std.heading(level: 1, large.body) } else { fitted(large.body) })
    for (line, y) in details(row) { on-baseline(at + y, line) }
    place(top + left, dy: badge.height - clear - badge.bar, bar(row))
  }
})

#let message = if d.back.value == "message" { qm.ink(d, "back.message") }

#let message-back(_) = block(width: 100%, height: 100%, inset: (top: badge.top, x: clear, bottom: clear), {
  set block(above: 0pt, below: 0pt)
  event-line
  v(12pt)
  if message == none {
    qm.warn("back.message", "Write the lines to print on the back of every badge, or choose none for no backs.")
  } else { layout(room => {
    let set-in(size) = block(width: measure-width, {
      set text(size: size, top-edge: 0.8em, bottom-edge: -0.25em)
      set par(leading: 0.35em, spacing: 0.9em)
      message
    })
    let size = badge.details.find(size => measure(set-in(size)).height <= room.height)
    if size == none {
      qm.warn("back.message", "This is too long for the back of the badge. Shorten it.")
      size = badge.details.last()
    }
    block(height: room.height, clip: true, align(horizon, set-in(size)))
  }) }
})

#context {
  let at = name-line()
  let back = if d.attendees.len() == 0 { none } else if d.back.value == "repeat_front" {
    row => front(row, at, heading: false)
  } else if d.back.value == "message" { message-back }
  cards.each-card(
    d.attendees,
    row => front(row, at),
    back: back,
    width: badge.width,
    height: badge.height,
    paper: paper,
  )
}
