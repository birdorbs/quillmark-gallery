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

// Typeface and the type scale. Each line is set at the largest of its sizes that fits the
// measure; the last is the least that reads at its distance.

#let face = "Atkinson Hyperlegible Next"
#let event-size = 9pt
#let word-size = 12pt

// The badges. `top` is the strip a holder's opening or a pouch's seal covers; the other edges
// keep 5 mm clear for a printer's drift. `names`, `full` and `details` are the sizes of the
// large name, the full name and the lines under it; `lines` are the baselines of those lines
// below the large name's. The landscape badge is low, the upright ones tall.

#let clear = 5mm
#let low = (
  names: (54pt, 48pt, 42pt, 36pt, 33pt, 30pt),
  full: (16pt, 15pt, 14pt, 13pt, 12pt),
  details: (12pt, 11pt, 10pt),
  lines: (28pt, 46pt, 62pt, 78pt),
  bar: 0.3in,
)
#let tall = (
  names: (72pt, 64pt, 54pt, 48pt, 42pt, 36pt, 33pt, 30pt),
  full: (20pt, 18pt, 16pt, 14pt, 13pt, 12pt),
  details: (14pt, 13pt, 12pt, 11pt, 10pt),
  lines: (36pt, 58pt, 77pt, 96pt),
  bar: 0.4in,
)
#let badges = (
  insert_4x3: (width: 4in, height: 3in, top: 0.25in, ..low),
  insert_4x6: (width: 4in, height: 6in, top: 0.5in, ..tall),
  a6: (width: 105mm, height: 148mm, top: 12mm, ..tall),
)
#let badge = badges.at(d.size, default: badges.insert_4x3)
#let measure-width = badge.width - 2 * clear
#let logo-box = (height: 14pt, width: 0.5in)
#let event-height = logo-box.height

#let paper = (letter_sheet: "us_letter", a4_sheet: "a4", one_per_page: none).at(d.print_on, default: "us_letter")

#let event-name = qm.str(d.event)
#set document(
  title: if event-name != "" { "Name badges: " + event-name } else { "Name badges" },
  author: event-name,
)
#set text(font: face, lang: "en", fill: ink, top-edge: "cap-height", bottom-edge: "baseline")

// Letters with a vertical stem stand a little in from where they are set, and diagonals and
// rounds less, so each line moves left by its first letter's bearing to share one edge.

#let bearings = (
  diagonal: (chars: "AÀÁÂÃÄÅĄJTVWXYÝZŹŻŽ", share: 0.012),
  round: (chars: "CÇĆČGOÒÓÔÕÖØŌQSŚŠŞ", share: 0.035),
)
#let bearing(word) = {
  let first = word.clusters().at(0, default: "")
  for (_, kind) in bearings { if kind.chars.contains(first) { return kind.share } }
  0.06
}

// One line at the largest of `sizes` that fits `width`, or smaller with a warning to `field`.
#let fit(body, sizes, width: measure-width, hang: true, weight: "regular", tracking: 0em, fill: ink, field: none, warning: none) = context {
  let share = if hang { bearing(qm.str(body)) } else { 0 }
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

#let event-line = {
  let logo = context {
    let upright = qm.image(d, "logo", decorative: true, height: logo-box.height)
    if upright == none { } else if measure(upright).width <= logo-box.width { upright } else {
      box(height: logo-box.height, align(horizon, qm.image(d, "logo", decorative: true, width: logo-box.width)))
    }
  }
  let words = if event-name != "" {
    let set-in(tracking, size: event-size) = text(size: size, fill: muted, tracking: tracking, upper(qm.ink(d, "event")))
    layout(room => {
      let tracked = (0.08em, 0.04em, 0em).find(t => measure(set-in(t)).width <= room.width)
      if tracked != none { set-in(tracked) } else {
        qm.warn("event", "The event's name is too long for the top line of the badge. Shorten it.")
        set-in(0em, size: event-size * (room.width / measure(set-in(0em)).width))
      }
    })
  }
  let slot(body) = box(height: event-height, align(horizon, body))
  block(height: event-height, width: measure-width, {
    if d.logo != none { slot(logo); h(6pt) }
    slot(words)
  })
}

// The name the badge prints large: `known_as`, else the full name's first word after any title.
#let called(row) = {
  let known = cards.cell(row, "known_as")
  if known != none { return (body: known, word: qm.str(row.known_as).trim(), field: cards.cell-path(row, "known_as")) }
  let words = qm.str(row.name).split(" ").filter(w => w != "")
  if words.len() == 0 { return none }
  let first = if words.len() > 1 and words.first().ends-with(".") { words.at(1) } else { words.first() }
  (body: qm.region(cards.cell-path(row, "name"), first), word: first, field: cards.cell-path(row, "name"))
}

#let details(row) = {
  let large = called(row)
  let name = cards.cell(row, "name")
  let full = if name != none and qm.str(row.name).trim() != large.word {
    fit(name, badge.full, field: cards.cell-path(row, "name"), warning: "This name is too long for one line at a readable size. Shorten it, such as by leaving out a middle name.")
  }
  let pronouns = cards.cell(row, "pronouns")
  let organization = cards.cell(row, "organization")
  let topic = cards.cell(row, "ask_me_about")
  let detail(body, key) = if body != none {
    fit(body, badge.details, field: cards.cell-path(row, key), warning: "This is too long for one line on the badge. Shorten it.")
  }
  (
    full,
    detail(pronouns, "pronouns"),
    detail(organization, "organization"),
    if topic != none { detail([#text(fill: muted)[Ask me about] #topic], "ask_me_about") },
  ).filter(line => line != none)
}

// The most lines of detail any badge on the run prints, so every name sits on one baseline.
#let depth = calc.max(0, ..d.attendees.map(row => if called(row) == none { 0 } else { details(row).len() }))

#let role-of(row) = if row.role in bars { row.role } else { "attendee" }
#let barred(row) = role-of(row) != "attendee" or cards.cell(row, "role_label") != none

#let bar(row) = {
  let role = role-of(row)
  let words = cards.cell(row, "role_label")
  if not barred(row) { return }
  let (ground, word) = bars.at(role)
  let say = if words != none { words } else { roles.at(role) }
  let field = if words != none { cards.cell-path(row, "role_label") } else { cards.cell-path(row, "role") }
  qm.region(cards.cell-path(row, "role"), block(
    width: measure-width,
    height: badge.bar,
    fill: ground,
    stroke: if ground == none { 0.75pt + ink },
    align(center + horizon, fit(
      upper(say),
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

// Every line is placed by its baseline. The name's sits where the deepest badge on the run is
// centred between the event line and the bars, or the foot where no badge has a bar, so every
// name on the run shares it. A blank badge's rule takes the place of a name with one line under it.

// The face's cap height, in ems.
#let cap = 0.668
#let on-baseline(y, body) = place(top + left, dy: y, context move(dy: -measure(body).height, body))
#let space = badge.height - badge.top - event-height - clear - if d.attendees.any(barred) { badge.bar } else { 0pt }
#let reach(lines) = cap * badge.names.first() + if lines > 0 { badge.lines.at(lines - 1) } else { 0pt }
#let name-line = badge.top + event-height + (space - reach(calc.max(depth, 1))) / 2 + cap * badge.names.first()

#let write-on = {
  on-baseline(name-line, line(length: measure-width, stroke: rule))
  on-baseline(name-line + 14pt, text(size: event-size, fill: muted, tracking: 0.08em, upper[Name]))
}

#let front(row, heading: true) = block(width: 100%, height: 100%, inset: (x: clear), {
  place(top + left, dy: badge.top, event-line)
  let large = if row != none { called(row) }
  if large == none { write-on } else {
    let fitted(body) = fit(body, badge.names, weight: "bold", field: large.field, warning: "This name is too long to print large enough to read across a room. Write a shorter name in Known as.")
    show std.heading: it => fitted(it.body)
    on-baseline(name-line, if heading { std.heading(level: 1, large.body) } else { fitted(large.body) })
    for (line, y) in details(row).zip(badge.lines) { on-baseline(name-line + y, line) }
    place(top + left, dy: badge.height - clear - badge.bar, bar(row))
  }
})

#let message = if d.back.value == "message" { qm.ink(d, "back.message") }

#let message-back(_) = block(width: 100%, height: 100%, inset: (top: badge.top, x: clear, bottom: clear), {
  set block(above: 0pt, below: 0pt)
  event-line
  v(12pt)
  if message != none { layout(room => {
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

#let back = if d.attendees.len() == 0 { none } else if d.back.value == "repeat_front" {
  row => front(row, heading: false)
} else if d.back.value == "message" { message-back }

#cards.each-card(
  d.attendees,
  front,
  back: back,
  width: badge.width,
  height: badge.height,
  paper: paper,
)
