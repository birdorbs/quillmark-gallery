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
#let logo-gap = 6pt // Between the logo and the event's name.
#let bar-room = 8pt // The least room at each end of the bar's word.
#let back-gap = 12pt // Between the back's event line and its message.
#let caption-drop = 14pt // The blank badge's "Name" caption, its baseline below the rule.

// A typed value as it should print: trimmed, each run of spaces one space (a no-break space
// too), and its quotes and apostrophes curled as the page's own markup would curl them.
#let spaces = regex("\\s+")
#let clean(s) = cards.curled(s.trim().replace(spaces, " "))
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
// large name, the full name and the lines under it; the full name's least size is a step above
// the details' first, so it keeps its rank. The first line under the name has its baseline
// `first` below the name's, or more where a run's ink needs it (see `lift`), and each line
// after it `step` below the last, plus half of what the full name above it is larger than the
// details. A line that wraps keeps `step` to its second line (the full name, `full-pitch`) and
// adds `group`, a quarter step, after it, so a wrapped line reads as one item. `raise` is the
// share of the spare height that goes below the name block rather than above it. A large name
// with a hyphen that would print under `two-lines` breaks after it.

#let clear = 5mm
#let low = (
  names: (54pt, 48pt, 42pt, 36pt, 33pt, 30pt),
  full: (16pt, 15pt, 14pt, 13pt),
  details: (12pt, 11pt, 10pt),
  first: 28pt,
  step: 16pt,
  bar: 0.3in,
  two-lines: 0pt,
  raise: 1 / 2,
)
#let tall = (
  names: (72pt, 64pt, 54pt, 48pt, 42pt, 36pt, 33pt, 30pt),
  full: (20pt, 18pt, 16pt),
  details: (14pt, 13pt, 12pt, 11pt, 10pt),
  first: 36pt,
  step: 19pt,
  bar: 0.4in,
  two-lines: 54pt,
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
#let air = 3pt // The least gap between the large name's ink and the ink of the line under it.
#let group = badge.step / 4 // After a line that wraps.

#let paper = (letter_sheet: "us_letter", a4_sheet: "a4", one_per_page: none).at(d.print_on, default: "us_letter")

#let event-name = clean(qm.str(d.event))
#set document(title: if event-name != "" { "Name badges: " + event-name } else { "Name badges" })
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
  move(dx: -share * size, block(width: measure(line).width, line))
}

// The badge's parts

#let event-line = context {
  let logo = {
    let upright = qm.image(d, "logo", decorative: true, height: logo-box.height)
    if upright == none { none } else if measure(upright).width <= logo-box.width { upright } else {
      box(height: logo-box.height, align(horizon, qm.image(d, "logo", decorative: true, width: logo-box.width)))
    }
  }
  let room = measure-width - if logo != none { measure(logo).width + logo-gap } else { 0pt }
  let words = if event-name != "" {
    let body = qm.region("event", in-face(upper(event-name)))
    let set-in(tracking, size: event-size) = text(size: size, fill: muted, tracking: tracking, body)
    let tracked = (0.08em, 0.04em, 0em).find(t => measure(set-in(t)).width <= room)
    if tracked != none { set-in(tracked) } else {
      qm.warn("event", "The event's name is too long for the top line of the badge. Shorten it.")
      set-in(0em, size: event-size * (room / measure(set-in(0em)).width))
    }
  }
  // Each part is placed on the line's middle, not boxed, so its words reach Word as typed.
  block(height: event-height, width: measure-width, {
    if logo != none { place(left + horizon, logo) }
    if words != none { place(left + horizon, dx: measure-width - room, words) }
  })
}

// The name the badge prints large: `known_as`, else the full name's first word after any
// titles and initials, less a comma after it ("J. R. R. Tolkien" prints Tolkien).
#let titles = ("dr", "mr", "mrs", "ms", "mx", "miss", "prof", "rev", "sir", "dame")
#let leads(word) = word.ends-with(".") or lower(word) in titles
#let called(row) = {
  let known = say(row, "known_as")
  if known != none { return (body: known, word: clean(qm.str(row.known_as)), field: cards.cell-path(row, "known_as")) }
  if row == none { return none }
  let words = clean(qm.str(row.name)).split(" ")
  if words == ("",) { return none }
  let at = range(words.len() - 1).find(i => not leads(words.at(i)))
  let first = words.at(if at == none { words.len() - 1 } else { at }).trim(",", at: end)
  (body: qm.region(cards.cell-path(row, "name"), in-face(first)), word: first, field: cards.cell-path(row, "name"))
}

#let name-warning = "This name is too long to print large enough to read across a room. Write a shorter name in Known as."
#let large-pitch = 0.95 // From one line of a large name to the next, in ems.

// A hyphenated name in two lines, `halves` at `size`, where one line would print it smaller
// than `two-lines` and two print it larger; else `none`.
#let two-lines(large) = {
  if badge.two-lines == 0pt { return none }
  let width(s, size) = measure(text(size: size, weight: "bold", in-face(s))).width - bearing(s) * size
  let size-of(parts) = badge.names.find(size => parts.all(s => width(s, size) <= measure-width))
  let one = size-of((large.word,))
  if one != none and one >= badge.two-lines { return none }
  let pieces = large.word.split("-")
  let ways = range(1, pieces.len()).map(i => (pieces.slice(0, i).join("-") + "-", pieces.slice(i).join("-")))
  let ways = ways.filter(((_, tail)) => tail != "").map(halves => (halves: halves, size: size-of(halves))).filter(way => way.size != none)
  if ways.len() == 0 { return none }
  let best = ways.sorted(key: way => -way.size.pt()).first()
  if one == none or best.size > one { best }
}

#let large-name(large, body: auto, warn: false) = context {
  let two = two-lines(large)
  if two == none {
    fit(if body == auto { large.body } else { body }, badge.names,
      lead: large.word, weight: "bold", field: if warn { large.field }, warning: name-warning)
  } else {
    let (halves: (head, tail), size) = two
    set par(leading: (large-pitch - cap) * size, justify: false)
    let hung = h((bearing(head) - bearing(tail)) * size)
    move(dx: -bearing(head) * size, block(width: measure-width + size, text(size: size, weight: "bold",
      qm.region(large.field, [#in-face(head)#linebreak()#hung#in-face(tail)]))))
  }
}

// The lines under the large name. Each is an item: `single`, the line as one run; `count`, its
// words, the prefix's included; `part(a, b)`, its words from the `a`th up to the `b`th, to
// measure; `split(n)`, the line with a `linebreak()` after its `n`th word, so that it breaks
// only between words, never at a hyphen or inside an address, and nothing is boxed or added;
// `lead`, the text whose first letter sets its bearing; and `field`, where a warning goes.
#let item(row, key, prefix: none) = {
  let said = say(row, key)
  if said == none { return none }
  let s = clean(qm.str(row.at(key)))
  let font = if s.contains(beyond-face) { wide } else { face }
  let path = cards.cell-path(row, key)
  let words = s.split(" ")
  let led = if prefix == none { () } else { prefix.split(" ") }
  let fonts = led.map(_ => face) + words.map(_ => font)
  let all = led + words
  // `ws` joined by spaces, the space after the `at`th word a line break.
  let broken(ws, at) = if at <= 0 or at >= ws.len() { ws.join(" ") } else {
    [#ws.slice(0, at).join(" ")#linebreak()#ws.slice(at).join(" ")]
  }
  let value(at) = qm.region(path, text(font: font, broken(words, at)))
  let split(n) = if led == () { value(n) } else if n == led.len() {
    [#text(fill: muted, prefix)#linebreak()#value(0)]
  } else {
    [#text(fill: muted, broken(led, n)) #value(n - led.len())]
  }
  (
    single: if prefix == none { said } else { [#text(fill: muted, prefix) #said] },
    count: all.len(),
    part: (a, b) => range(a, b).map(i => text(font: fonts.at(i), all.at(i))).join(" "),
    split: split,
    lead: if prefix == none { s } else { prefix },
    field: path,
  )
}

// An item set at `size`: one line where it fits the measure, else, with `wrap`, two lines
// broken between words; `none` where it takes more. Returns the content and its lines.
#let set-at(it, size, wrap: false, pitch: badge.step) = {
  let share = bearing(it.lead)
  let room = measure-width + share * size
  let one = text(size: size, it.single)
  let width = measure(one).width
  if width <= room { return (body: move(dx: -share * size, block(width: width, one)), lines: 1) }
  if not wrap { return none }
  // The first line takes as many words as fit, and the rest must fit the second.
  let wide(a, b) = measure(text(size: size, (it.part)(a, b))).width
  let n = range(1, it.count).rev().find(n => wide(0, n) <= room)
  if n == none or wide(n, it.count) > room { return none }
  let height = measure(one).height
  // A hair wider than the measure, so that no rounding re-breaks a line at a hyphen.
  let wrapped = block(width: room + 1pt, {
    set par(leading: pitch - height, justify: false)
    text(size: size, (it.split)(n))
  })
  (body: move(dx: -share * size, wrapped), lines: 2)
}

// An item at `size` on one line, shrunk to fit with `warning` where it is wider.
#let shrunk(it, size, warning) = (body: fit(it.single, (size,), lead: it.lead, field: it.field, warning: warning), lines: 1)

// The full name: one line at the largest of its sizes that fits, else two at the least, else
// one line shrunk to fit, with a warning. `none` where the large name already says it all.
#let full-pitch = badge.step + (badge.full.last() - badge.details.first()) / 2
#let full-name(row) = {
  let it = item(row, "name")
  if it == none or clean(qm.str(row.name)) == called(row).word { return none }
  let size = badge.full.find(size => set-at(it, size) != none)
  let laid = if size != none { set-at(it, size) } else {
    size = badge.full.last()
    let two = set-at(it, size, wrap: true, pitch: full-pitch)
    if two != none { two } else {
      shrunk(it, size, "This name is too long for two lines at a readable size. Shorten it, such as by leaving out a middle name.")
    }
  }
  (..laid, size: size, it: it)
}

#let detail-items(row) = (item(row, "pronouns"), item(row, "organization"), item(row, "ask_me_about", prefix: "Ask me about")).filter(it => it != none)

// How far a run's first line under the name moves down so that, on every badge, the large
// name's deepest descender keeps `air` above the highest accent of the line under it. Noto
// Sans descends further than Atkinson, and its Vietnamese accents stack higher.
#let lift(row) = {
  let large = called(row)
  if large == none { return 0pt }
  let full = full-name(row)
  let items = detail-items(row)
  let under = if full != none { text(size: full.size, full.it.single) } else if items.len() > 0 {
    text(size: badge.details.first(), items.first().single)
  }
  if under == none { return 0pt }
  let two = two-lines(large)
  let name = if two == none { large-name(large) } else {
    text(size: two.size, weight: "bold", in-face(two.halves.last()))
  }
  let descent = measure({ set text(top-edge: "baseline", bottom-edge: "bounds"); name }).height
  let ascent = measure({ set text(top-edge: "bounds", bottom-edge: "baseline"); under }).height
  calc.max(0pt, descent + ascent + air - badge.first)
}

#let role-of(row) = if row.role in bars { row.role } else { "attendee" }
#let barred(row) = role-of(row) != "attendee" or say(row, "role_label") != none
#let space = badge.height - badge.top - event-height - clear - if d.attendees.any(barred) { badge.bar } else { 0pt }

// The lines under the large name, each with its baseline below the name's. They try, in turn:
// every detail line at the details' first size, a long one taking a second line; every detail
// line on one line at the largest size all of them fit; the same without the space after a
// wrapped full name. The first that keeps within the run's `limit` is used, else the last.
#let details(row, run) = {
  let first = run.first
  let limit = run.limit
  let full = full-name(row)
  let items = detail-items(row)
  // Lines set smaller than the details' first size come closer by as much.
  let stack(sets, size) = {
    let step = badge.step * (size / badge.details.first())
    let head = if full == none { () } else {
      ((body: full.body, lines: full.lines, pitch: full-pitch, next: step + calc.max(0pt, full.size - badge.details.first()) / 2),)
    }
    head + sets.map(one => (..one, pitch: step, next: step))
  }
  let lay(entries, gap) = {
    let y = first
    let out = ()
    for e in entries {
      y += (e.lines - 1) * e.pitch
      out.push((e.body, y))
      y += e.next + if e.lines > 1 { gap } else { 0pt }
    }
    out
  }
  let deepest(lines) = lines.map(((_, y)) => y).fold(0pt, calc.max)
  let wrapped = items.map(it => set-at(it, badge.details.first(), wrap: true))
  if wrapped.all(one => one != none) {
    let lines = lay(stack(wrapped, badge.details.first()), group)
    if deepest(lines) <= limit { return lines }
  }
  let size = badge.details.find(size => items.all(it => set-at(it, size) != none))
  let sets = if size != none { items.map(it => set-at(it, size)) } else {
    size = badge.details.last()
    items.map(it => shrunk(it, size, "This is too long for one line on the badge. Shorten it."))
  }
  let lines = lay(stack(sets, size), group)
  if deepest(lines) <= limit { lines } else { lay(stack(sets, size), 0pt) }
}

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
      width: measure-width - 2 * bar-room,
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

// What a run shares, which needs context: `rise`, the cap height of its largest name (a blank
// run's that of the largest size); `first`; and `limit`, the deepest a badge's last baseline
// may sit below the name's, where, with the name at its floor under the event line, the last
// line's descender keeps `air` above the bar.
#let run-of() = {
  let rise = calc.max(0pt, ..d.attendees.map(row => {
    let large = called(row)
    if large == none { 0pt } else { measure(large-name(large)).height }
  }))
  if rise == 0pt { rise = cap * badge.names.first() }
  // Two lines reach higher; an accent over the first still needs only its own size's room.
  let floor = accents * calc.min(rise / cap, badge.names.first())
  let first = badge.first + calc.max(0pt, ..d.attendees.map(lift))
  (rise: rise, floor: floor, first: first, limit: space - floor - rise - 0.25 * badge.details.first() - air)
}

// A long line's second line deepens its badge.
#let name-line(run) = {
  let deepest = calc.max(run.first, ..d.attendees.map(row => if called(row) == none { 0pt } else {
    details(row, run).map(((_, y)) => y).fold(0pt, calc.max)
  }))
  let below-event = calc.max((space - run.rise - deepest) * (1 - badge.raise), run.floor)
  badge.top + event-height + below-event + run.rise
}

#let write-on(at) = {
  on-baseline(at, line(length: measure-width, stroke: rule))
  on-baseline(at + caption-drop, text(size: event-size, fill: muted, tracking: 0.08em, upper[Name]))
}

#let front(row, at, run, heading: true) = block(width: 100%, height: 100%, inset: (x: clear), {
  place(top + left, dy: badge.top, event-line)
  let large = called(row)
  if large == none {
    write-on(at)
    if row != none { qm.warn(cards.cell-path(row, "name"), "This row has no name, so it prints a blank badge to write on.") }
  } else {
    let from-name = large.field == cards.cell-path(row, "name")
    if from-name and qm.str(row.name).contains(",") {
      qm.warn(large.field, "With a comma in it, this name does not say which word is the given name, so the badge prints “" + large.word + "” large. Write the name to print large in Known as.")
    }
    let fitted(body) = large-name(large, body: body, warn: true)
    show std.heading: it => fitted(it.body)
    on-baseline(at, if heading { std.heading(level: 1, large.body) } else { fitted(large.body) })
    for (line, y) in details(row, run) { on-baseline(at + y, line) }
    place(top + left, dy: badge.height - clear - badge.bar, bar(row))
  }
})

#let message = if d.back.value == "message" { qm.ink(d, "back.message") }

// The message is set in the space under the event line at the largest of the details' sizes
// that fits, each wrapped line hung 1 em in so it reads as part of the line above. Too long
// for the least, it shrinks to fit and warns; past 6 pt it sets from the top of the space
// and is cut at the clear zone.
#let message-room = badge.height - badge.top - event-height - back-gap - clear
#let message-back(_) = block(width: 100%, height: 100%, inset: (top: badge.top, x: clear, bottom: clear), {
  set block(above: 0pt, below: 0pt)
  event-line
  v(back-gap)
  if message == none {
    qm.warn("back.message", "Write the lines to print on the back of every badge, or choose none for no backs.")
  } else {
    let set-in(size) = block(width: measure-width, {
      set text(size: size, top-edge: 0.8em, bottom-edge: -0.25em)
      // Each of its lines is a paragraph of its own, as far from the next as a wrapped line's
      // second, so the indent hangs only the lines that wrap.
      set par(leading: 0.35em, spacing: 0.35em, hanging-indent: 1em, justify: false)
      show linebreak: parbreak()
      message
    })
    let fits(size) = measure(set-in(size)).height <= message-room
    let size = badge.details.find(fits)
    if size == none {
      qm.warn("back.message", "This is too long for the back of the badge. Shorten it.")
      size = range(9, 5, step: -1).map(n => n * 1pt).find(fits)
    }
    block(height: message-room, clip: true, align(if size == none { top } else { horizon }, set-in(if size == none { 6pt } else { size })))
  }
})

#context {
  let run = run-of()
  let at = name-line(run)
  let back = if d.attendees.len() == 0 { none } else if d.back.value == "repeat_front" {
    row => front(row, at, run, heading: false)
  } else if d.back.value == "message" { message-back }
  cards.each-card(
    d.attendees,
    row => front(row, at, run),
    back: back,
    width: badge.width,
    height: badge.height,
    paper: paper,
  )
}
