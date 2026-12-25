#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/cards-kit:0.1.0" as cards
#import "@local/money-kit:0.1.0" as money-kit

#let d = qm.data

#let red = rgb("#A6192E")
#let hairline = 0.3pt + luma(40%)
#let tear = (thickness: 0.3pt, paint: luma(40%), dash: (1.5pt, 1.5pt))
#let faces = (text: "Barlow", number: "IBM Plex Mono")
#let size = (event: 40pt, event-one-line: 22pt, event-full: 18pt, event-least: 15pt, seat: 16pt, number: 13pt, date: 11pt, fact: 9pt, small: 7.5pt, small-least: 7pt)
#let leading = (event: 0.35em, text: 0.5em)
#let tracking = 0.08em
#let least-gap = 8pt
// The logo is as tall as the capitals of a name at its largest size.
#let logo-size = (width: 56pt, height: 28pt, gap: 10pt)
#let good-gap = 12pt

// Each output's ticket, its stub at the right-hand end, and how far ink keeps from a cut.
#let formats = (
  letter_sheet: (paper: "us_letter", width: 5.5in, height: 2.125in, stub: 2in, clear: 5mm),
  a4_sheet: (paper: "a4", width: 148.5mm, height: 52.5mm, stub: 52.5mm, clear: 5mm),
  print_shop: (paper: none, width: 5.5in, height: 2in, stub: 2in, clear: 0.125in),
)
#let format = formats.at(d.print_on, default: formats.letter_sheet)
#let fold = 0.125in
#let tick = 2mm
#let code-side = (least: 0.75in, most: 1in)
#let bleed = 0.125in

#let body-width = format.width - format.stub - format.clear - fold
#let stub-width = format.stub - fold - format.clear
#let body-height = format.height - 2 * format.clear
#let plan = if format.paper != none {
  cards.card-grid(format.width, format.height, paper: format.paper, landscape: true)
}

// A shop's stub is a solid of the ticket's red, which runs into the bleed and ends at the
// perforation. The sheets, which a home printer inks, leave it white.
#let solid = format.paper == none

#let currency = if d.currency != "" { d.currency } else { "USD" }
#let money = money-kit.money.with(currency: currency, whole: true)

#set document(
  title: if d.event != "" { "Tickets: " + qm.str(d.event) } else { "Event tickets" },
  author: if d.organizer.name != "" { qm.str(d.organizer.name) } else { () },
)
// Ligatures off: Barlow's `liga` draws a typed `--` as one long dash, so that `xn--bcher-kva.example`
// would print an address no one can type back. Its fi and fl are the two letters as they are.
#set text(font: faces.text, size: size.fact, lang: "en", ligatures: false, top-edge: "cap-height", bottom-edge: "baseline")
#set par(leading: leading.text, spacing: 0pt, justify: false)
#set block(spacing: 0pt)
#show heading: set block(above: 0pt, below: 0pt)

// Every letter and sign Barlow prints, then every one IBM Plex Mono prints, which adds Cyrillic.
// A letter outside them prints too where it comes apart into a letter and accents that are in them.
#let latin = regex("[\u{0020}-\u{007E}\u{00A0}-\u{0113}\u{0116}-\u{012B}\u{012D}-\u{0131}\u{0133}-\u{0137}\u{0139}-\u{013E}\u{0140}-\u{0148}\u{014A}-\u{014D}\u{014F}-\u{017E}\u{018F}\u{0192}\u{01A0}-\u{01A1}\u{01AF}-\u{01B0}\u{01CD}-\u{01CE}\u{01D4}\u{01E5}\u{01E7}\u{01E9}\u{01EF}\u{01FF}\u{0218}-\u{021B}\u{021F}\u{0228}-\u{0229}\u{0237}\u{0259}\u{0292}\u{02BB}-\u{02BC}\u{02C6}-\u{02C7}\u{02C9}\u{02D8}-\u{02DD}\u{0300}-\u{0304}\u{0306}-\u{030C}\u{0312}-\u{0313}\u{031B}\u{0323}\u{0326}-\u{0328}\u{0335}-\u{0338}\u{0394}\u{03A9}\u{03BC}\u{03C0}\u{1E80}-\u{1E85}\u{1EA0}-\u{1EF9}\u{2010}\u{2013}-\u{2014}\u{2018}-\u{201A}\u{201C}-\u{201E}\u{2020}-\u{2022}\u{2026}\u{2030}\u{2032}-\u{2033}\u{2039}-\u{203A}\u{2044}\u{2074}-\u{2079}\u{20A3}\u{20AC}\u{20BA}\u{20BD}\u{2113}\u{2122}\u{2126}\u{212E}\u{215B}-\u{215E}\u{2202}\u{2206}\u{220F}\u{2211}-\u{2212}\u{2215}\u{2219}-\u{221A}\u{221E}\u{222B}\u{2248}\u{2260}\u{2264}-\u{2265}\u{25CA}\u{27E9}\u{FB01}-\u{FB02}]")
#let latin-cyrillic = regex("[\u{0020}-\u{007E}\u{00A0}-\u{017F}\u{018F}\u{0192}\u{01A0}-\u{01A1}\u{01AF}-\u{01B0}\u{01CD}-\u{01DC}\u{01FA}-\u{01FF}\u{0218}-\u{021B}\u{0237}\u{0259}\u{02BB}-\u{02BC}\u{02C6}-\u{02C7}\u{02D8}-\u{02DD}\u{0300}-\u{0304}\u{0306}-\u{030C}\u{0312}\u{0315}\u{031B}\u{0323}\u{0326}-\u{0328}\u{03C0}\u{0400}-\u{045F}\u{0472}-\u{0473}\u{0490}-\u{049D}\u{04A0}-\u{04A5}\u{04AA}-\u{04AB}\u{04AE}-\u{04B3}\u{04B6}-\u{04BB}\u{04C0}-\u{04C2}\u{04CF}-\u{04D9}\u{04DC}-\u{04DF}\u{04E2}-\u{04E9}\u{04EE}-\u{04F5}\u{04F8}-\u{04F9}\u{0E3F}\u{1E80}-\u{1E85}\u{1E9E}\u{1EA0}-\u{1EF9}\u{2013}-\u{2014}\u{2018}-\u{201A}\u{201C}-\u{201E}\u{2020}-\u{2022}\u{2026}\u{2030}\u{2032}-\u{2033}\u{2039}-\u{203A}\u{2044}\u{2070}\u{2074}-\u{2079}\u{2080}-\u{2089}\u{20A1}\u{20A4}\u{20A6}\u{20A8}-\u{20AE}\u{20B1}-\u{20B2}\u{20B4}-\u{20B5}\u{20B8}-\u{20BA}\u{20BD}\u{20BF}\u{2113}\u{2116}\u{2122}\u{2126}\u{212E}\u{2150}-\u{2151}\u{2153}-\u{215E}\u{2190}-\u{2199}\u{21A9}-\u{21AA}\u{21B0}-\u{21B3}\u{21B6}-\u{21B7}\u{21BA}-\u{21BB}\u{21C4}\u{21C6}\u{2202}\u{2206}\u{220F}\u{2211}-\u{2212}\u{2215}\u{221A}\u{221E}\u{222B}\u{2248}\u{2260}\u{2264}-\u{2265}\u{2500}-\u{259F}\u{25CA}\u{2713}\u{274C}\u{2B0E}-\u{2B11}\u{F6D7}-\u{F6D8}\u{FB01}-\u{FB02}]")

// Warns `field` where its face cannot print all of `value`, which another face would fill in.
// `what` names the field in the message, so that two fields with the same letters both warn.
#let check-letters(value, field, what, letters: latin, script: "Latin") = {
  let left-over(it) = it.replace(letters, "").replace(regex("\\s"), "")
  let missing = left-over(qm.str(value).normalize(form: "nfc")).clusters()
  missing = missing.filter(letter => left-over(letter.normalize(form: "nfd")) != "").dedup()
  if missing.len() > 0 {
    let shown = missing.slice(0, calc.min(6, missing.len())).join() + if missing.len() > 6 { "…" } else { "" }
    qm.warn(field, "The ticket's typefaces have only " + script + " letters and cannot print “" + shown + "” in " + what + ". Write it in Latin letters.")
  }
}

#for (field, what) in (
  "event": "the event's name",
  "terms": "the terms",
  "venue.name": "the venue's name",
  "venue.address": "the venue's address",
  "organizer.name": "the organizer's name",
  "organizer.website": "the website",
  "organizer.phone": "the phone number",
) {
  check-letters(field.split(".").fold(d, (it, key) => it.at(key)), field, what)
}
#check-letters(d.number_prefix, "number_prefix", "the number's prefix", letters: latin-cyrillic, script: "Latin and Cyrillic")
#if d.tickets.value == "numbered_run" { check-letters(d.tickets.tier, "tickets.tier", "the tier") }
#for (k, seat) in d.seats.enumerate() {
  for key in ("section", "row", "seat") {
    check-letters(seat.at(key), cards.cell-path(seat, key), "the " + key + " on line " + str(k + 1) + " of Seats")
  }
}

// The run

#let listed = d.tickets.value == "seat_list" and d.seats.len() > 0
#let numbered = d.tickets.value == "numbered_run"
#let run = (
  count: if listed { d.seats.len() } else if numbered { d.tickets.count } else { 8 },
  tier: if numbered and d.tickets.tier != "" { qm.ink(d, "tickets.tier") },
)
#let tickets = if listed { d.seats.enumerate() } else { range(run.count).map(i => (i, none)) }

#if d.tickets.value == "seat_list" and d.seats.len() == 0 {
  qm.warn("seats", "A seat list prints one ticket for each row here, and there are none. Add the seats, or choose a numbered run.")
}
#if d.tickets.value != "seat_list" and d.seats.len() > 0 {
  qm.warn("seats", "These seats print only when Tickets is a seat list. Choose seat list, or clear the rows.")
}

// A line of Seats with nothing in it still prints and numbers a ticket; a seat listed twice sells twice.
#if listed {
  let seen = (:)
  for (k, seat) in d.seats.enumerate() {
    let says = ("section", "row", "seat").map(key => lower(qm.str(seat.at(key)).trim()))
    if says.all(it => it == "") {
      qm.warn(cards.cell-path(seat, "seat"), "Line " + str(k + 1) + " of Seats has no section, row or seat, so it prints a ticket with no seat. Fill it in or delete the line.")
    } else {
      let key = says.join("\u{1F}")
      if key in seen {
        qm.warn(cards.cell-path(seat, "seat"), "Line " + str(k + 1) + " of Seats is the same seat as line " + str(seen.at(key) + 1) + ", so the seat would be sold twice. Correct one of them.")
      } else { seen.insert(key, k) }
    }
  }
}

#let first = if d.first_number > 0 { d.first_number } else { 1 }
#let places = calc.max(3, str(first + run.count - 1).len())
#let digits-of(i) = {
  let n = str(first + i)
  "0" * (places - n.len()) + n
}
#let number-of(i) = qm.str(d.number_prefix) + digits-of(i)
#let number(i, fill: red) = text(
  font: faces.number,
  size: size.number,
  weight: "medium",
  fill: fill,
  [#qm.ink(d, "number_prefix")#qm.region("first_number", digits-of(i))],
)

// Measures

// One line that fits `width` as it is; one that does not, and has warned, is cut off there. Only
// the cut line is a `box`, whose spaces and hyphens Word would make non-breaking; Word draws a
// cut box as a picture.
#let held(width, body) = context if measure(body).width <= width { body } else {
  box(width: width, clip: true, outset: (y: 0.3em), box(width: 4 * width, body))
}

// Whether a word of `value`, set by `style`, is wider than `width`, where no line can break it.
#let unbroken(value, style, width) = qm.str(value).split(" ").any(word => measure(style(word)).width > width)

// How many lines `body`, set at `size` with `leading` in ems, takes in `width`.
#let lines-of(body, width, size, leading) = {
  let one = measure(text(size: size, [X])).height
  let tall = measure(block(width: width, { set par(leading: leading); body })).height
  calc.round((tall + leading.em * size) / (one + leading.em * size))
}

// The narrowest width at which `body` takes no more lines than in `width`, so that its lines
// come out near equal and none is left with one word; a little over, since Word sets wider.
#let balanced(body, width, size, leading) = {
  let count = lines-of(body, width, size, leading)
  if count < 2 { return width }
  let (low, high) = (width / count, width)
  for _ in range(8) {
    let middle = (low + high) / 2
    if lines-of(body, middle, size, leading) > count { low = middle } else { high = middle }
  }
  calc.min(width, high * 1.04)
}

// What every ticket of the run shares

// Tracked capitals set unkerned: Barlow kerns R before A open, which with the tracking a PDF
// reader takes for a space ("DR AMA").
#let caps(body, spacing: tracking, at: size.small) = text(size: at, weight: "medium", tracking: spacing, kerning: false, upper(body))

// The organiser on the number's line, its tracking let out only where the line has room. Where
// the name is too long for one line, it takes two beside the number, the first on its baseline.
#let head-line(n) = context {
  let room = body-width - measure(n).width - 1em.to-absolute()
  let name = qm.ink(d, "organizer.name")
  let spacing = if name != none { (tracking, 0.02em).find(s => measure(caps(name, spacing: s)).width <= room) }
  if name == none {
    block(width: body-width, { h(1fr); n })
  } else if spacing != none {
    block(width: body-width, { held(room, caps(name, spacing: spacing)); h(1fr); n })
  } else {
    let two-line = caps.with(at: size.small-least)
    if lines-of(two-line(name), room, size.small-least, leading.text) > 2 or unbroken(d.organizer.name, word => two-line(word), room) {
      qm.warn("organizer.name", "The organizer's name is too long for two lines beside the ticket number. Shorten it.")
    }
    let width = balanced(two-line(name), room, size.small-least, leading.text)
    let two = 2 * measure(two-line[X]).height + leading.text.em * size.small-least
    let drop = measure(n).height - measure(two-line[X]).height
    grid(
      columns: (room, 1fr, auto),
      block(inset: (top: drop), block(width: room, height: two, clip: true, outset: (bottom: 0.3em), {
        set par(linebreaks: "optimized")
        block(width: width, two-line(name))
      })),
      [],
      n,
    )
  }
}

#let patterns = (
  long: "[weekday], [month repr:long] [day padding:none], [year]",
  short: "[weekday repr:short], [month repr:short] [day padding:none], [year]",
  time: "[hour repr:12 padding:none]:[minute] [period case:lower]",
)
#let dot = [ · ]

#let day-of(moment) = datetime(year: moment.year(), month: moment.month(), day: moment.day())
#let clock(moment) = if moment.minute() == 0 and moment.hour() == 0 { "midnight" } else if (
  moment.minute() == 0 and moment.hour() == 12
) { "noon" } else { moment.display(patterns.time) }

// Midnight closes the day before, as a Midnight Mass closes Christmas Eve: so a start or a door
// time at midnight is dated the day before.
#let day-named(moment) = if clock(moment) == "midnight" { day-of(moment - duration(days: 1)) } else { day-of(moment) }
#let start-day = if d.starts != none { day-named(d.starts) }
#let doors-at = if d.starts != none and d.doors_open != none { d.starts - duration(minutes: d.doors_open) }

// The door time takes its weekday where the doors open on an earlier day than the ticket's.
#let when(day, doors: true) = if d.starts != none {
  qm.region("starts", start-day.display(patterns.at(day)) + " · " + clock(d.starts))
  if doors and doors-at != none {
    let time = clock(doors-at)
    let weekday = if day-named(doors-at) != start-day { day-named(doors-at).display("[weekday repr:short] ") } else { "" }
    let said = if d.doors_open == 0 { "doors at the start" } else if time in ("midnight", "noon") {
      "doors " + weekday + "at " + time
    } else { "doors " + weekday + time }
    qm.region("doors_open", [#dot;#said])
  }
}

// The day at the largest size at which it fits the line in full, else with the weekday and month
// cut to three letters.
#let date-line = if d.starts != none {
  context {
    let at(size, day) = text(size: size, weight: "medium", when(day))
    let ways = ((size.date, "long"), (10pt, "long"), (size.fact, "long"), (size.fact, "short"))
    let way = ways.find(way => measure(at(..way)).width <= body-width)
    at(..if way == none { ways.last() } else { way })
  }
}

#let venue-parts = {
  let address = qm.str(d.venue.address).split("\n").map(part => part.trim()).filter(part => part != "")
  (
    if d.venue.name != "" { qm.ink(d, "venue.name") },
    if address.len() > 0 { qm.region("venue.address", cards.curled(address.join(", "))) },
  ).filter(part => part != none)
}

// The venue as `form` says: on one line, or with the address on a second, at `form.size`.
#let venue-in(form) = {
  set text(size: form.size)
  if form.lines == 1 { held(body-width, venue-parts.join[, ]) } else {
    held(body-width, venue-parts.first())
    linebreak()
    held(body-width, venue-parts.last())
  }
}
// Each way to set the venue, in order: it takes a second line before it shrinks below the date.
#let venue-forms = if venue-parts.len() == 0 { () } else {
  (
    (size: size.fact, lines: 1),
    ..if venue-parts.len() > 1 { ((size: size.fact, lines: 2),) } else { () },
    (size: size.small-least, lines: 1),
    ..if venue-parts.len() > 1 { ((size: size.small-least, lines: 2),) } else { () },
  )
}
#let venue-fits(form) = {
  let pieces = if form.lines == 1 { (venue-parts.join[, ],) } else { venue-parts }
  pieces.all(piece => measure(text(size: form.size, piece)).width <= body-width)
}

#let logo = if d.organizer.logo != none {
  let draw = qm.image.with(d.organizer, "logo", decorative: d.organizer.name != "")
  context {
    let tall = draw(height: logo-size.height)
    if measure(tall).width <= logo-size.width { tall } else { draw(width: logo-size.width) }
  }
}
// What the logo leaves the event's name of the line.
#let event-room() = body-width - if logo != none { measure(logo).width + logo-size.gap } else { 0pt }

#let event-face(s, body) = text(stretch: 75%, size: s, weight: "semibold", body)
#let stub-face(body) = text(size: size.small, weight: "medium", body)

// A name of a title and a subtitle has its two lines break between them, after its first ": ",
// " – " or " — ", where each fits a line; the typed space stays at the line's end.
#let event-halves = {
  let found = cards.curled(qm.str(d.event)).match(regex("^(.+?)(: | [–—] )(.+)$"))
  if found != none {
    let (head, between, tail) = found.captures
    if between == ": " { (head + ":", tail) } else { (head + " " + between.trim(), tail) }
  }
}
#let halves-fit(face, width) = (
  event-halves != none
    and measure(face(qm.str(d.event))).width > width
    and event-halves.all(half => measure(face(half)).width <= width)
)
#let event-text(halves) = if halves {
  let (head, tail) = event-halves
  qm.region("event", [#(head + " ")#linebreak()#tail])
} else { qm.ink(d, "event") }

#let event-at(s, halves: false) = {
  set par(linebreaks: "optimized")
  event-face(s, event-text(halves))
}
#let stub-event(halves: false) = {
  set par(linebreaks: "optimized")
  stub-face(event-text(halves))
}
#let event-name(first, layout) = if d.event != "" {
  show heading: it => {
    set par(leading: leading.event)
    block(width: layout.event.width, clip: layout.event.cut, outset: (y: 0.3em), event-at(layout.event.size, halves: layout.event.halves))
  }
  heading(level: 1, outlined: false, bookmarked: first, qm.str(d.event))
}

// The website and phone print with straight quotes, since they are typed back in as they read.
#let contact = {
  let parts = (
    if d.organizer.website != "" { qm.ink(d, "organizer.website") },
    if d.organizer.phone != "" { qm.ink(d, "organizer.phone") },
  ).filter(part => part != none)
  if parts.len() > 0 {
    set smartquote(enabled: false)
    parts.join(dot)
  }
}

// The small print: the terms, then how to reach the organiser, on one line where they share one.
// Terms with a word too long for any line, which has warned, are cut off on one line, so that
// only that line is clipped and Word draws only it as a picture.
#let foot = {
  let terms = if d.terms != "" {
    context if unbroken(d.terms, text, body-width) { held(body-width, qm.ink(d, "terms")) } else { qm.ink(d, "terms") }
  }
  let parts = (terms, contact).filter(part => part != none)
  if parts.len() > 0 {
    context {
      let print-at(at) = {
        set text(size: at)
        let together = parts.join(dot)
        if measure(together).width <= body-width { together } else { parts.join(linebreak()) }
      }
      let holds(at) = lines-of(print-at(at), body-width, at, leading.text) <= 2 and measure(text(size: at, contact)).width <= body-width
      let at = if holds(size.small) { size.small } else { size.small-least }
      if not holds(at) {
        if lines-of(print-at(at), body-width, at, leading.text) > 2 or unbroken(d.terms, text.with(size: at), body-width) {
          qm.warn("terms", "The terms and the contacts take more than two lines on the ticket. Shorten the terms.")
        }
        if contact != none and measure(text(size: at, contact)).width > body-width {
          qm.warn("organizer.website", "The website and phone are too long for one line of the ticket, so the line breaks between them. Shorten the website.")
        }
      }
      block(width: body-width, print-at(at))
    }
  }
}

// What each ticket prints of its own

#let price-of(seat) = {
  let (value, field) = if seat != none and seat.price != none {
    (seat.price, cards.cell-path(seat, "price"))
  } else { (d.price, "price") }
  if value != none { qm.region(field, if value == 0 [Free] else { money(value) }) }
}
#let cost(seat) = text(size: size.number, weight: "medium", price-of(seat))
#let room-beside(seat) = body-width - if price-of(seat) != none { measure(cost(seat)).width + 1em.to-absolute() } else { 0pt }

#let seat-parts(seat) = if seat == none { (run.tier,).filter(part => part != none) } else {
  (
    cards.cell(seat, "section"),
    if cards.cell(seat, "row") != none [Row #cards.cell(seat, "row")],
    if cards.cell(seat, "seat") != none [Seat #cards.cell(seat, "seat")],
  ).filter(part => part != none)
}

// A ticket's seat as `form` says: what goes on lines above, and what shares the price's line.
#let seat-lines(seat, form) = {
  let parts = seat-parts(seat)
  if parts.len() == 0 { ((), []) } else if form.stacked and parts.len() > 1 and cards.cell(seat, "section") != none {
    let set-at(body) = text(size: form.size, weight: "medium", body)
    ((set-at(parts.first()),), set-at(parts.slice(1).join(dot)))
  } else { ((), text(size: form.size, weight: "medium", parts.join(dot))) }
}
#let seat-fits(seat, form) = {
  let (above, beside) = seat-lines(seat, form)
  above.all(it => measure(it).width <= body-width) and measure(beside).width <= room-beside(seat)
}

// A tier prints at the facts' size. A seat prints at the first of these sizes that every
// seat of the run fits, else with its section on a line above: so every ticket of
// a run sets its seat alike, and they register.
#let seat-forms = if listed {
  ((size: size.seat, stacked: false), (size: size.number, stacked: false), (size: size.fact, stacked: false), (size: size.fact, stacked: true))
} else { ((size: size.fact, stacked: false),) }

// The seat or tier on the line above the small print, and the price at the number's size at its right.
#let admits(seat, form) = {
  let price = price-of(seat)
  if seat-parts(seat).len() > 0 or price != none {
    let (above, beside) = seat-lines(seat, form)
    context {
      for it in above { held(body-width, it); linebreak() }
      block(width: body-width, { held(room-beside(seat), beside); h(1fr); cost(seat) })
    }
  }
}

// On the stub, the seat on one line where every seat of the run fits one, else the section above
// the row and seat.
#let stub-fits(seat) = measure(text(weight: "medium", seat-parts(seat).join(dot))).width <= stub-width
#let stub-admits(seat, stacked) = {
  let parts = seat-parts(seat)
  if parts.len() > 0 {
    set text(weight: "medium")
    if not stacked or parts.len() < 2 or cards.cell(seat, "section") == none {
      block(width: stub-width, parts.join(dot))
    } else {
      block(width: stub-width, [#parts.first() \ #parts.slice(1).join(dot)])
    }
  }
}

// Every code of a run is as wide, since every number is. On white its black squares meet the
// stub's left edge and the small print's baseline, and its white margin runs into the clear space
// around them; on the solid stub that margin is a white panel, which meets them itself.
#let payload-of(i) = qm.str(d.qr_text).replace("{number}", number-of(i))
#let across = if d.qr_text != "" { cards.qr-modules(payload-of(0)) }
#let code(i, side) = if d.qr_text != "" {
  let quiet = if across != none and not solid { 4 * side / across } else { 0pt }
  move(dx: -quiet, dy: quiet, qm.region("qr_text", cards.qr(
    payload-of(i),
    side: side,
    alt: "QR code for ticket " + number-of(i),
    field: if i == 0 { "qr_text" },
    ground: if solid { "white" },
  )))
}

// The body's two groups, set top down and bottom up; the space left falls between them.
#let top-group(i, layout) = {
  head-line(number(i))
  if d.event != "" or logo != none {
    v(10pt)
    let name = event-name(i == 0, layout)
    if logo == none { name } else {
      grid(columns: (1fr, auto), align: (left + horizon, right + horizon), name, logo)
    }
  }
  if date-line != none { v(calc.max(8pt, if layout.event != none { 4pt + 0.2 * layout.event.size } else { 0pt })); date-line }
  if layout.venue != none { v(5pt); venue-in(layout.venue) }
}
#let bottom-group(seat, layout) = {
  admits(seat, layout.seat)
  if foot != none { v(6pt); foot }
}

// The stub above its code.
#let stub-top(i, seat, layout) = {
  set text(fill: white) if solid
  block(width: stub-width, { number(i, fill: if solid { white } else { red }); h(1fr); qm.region("tickets.value", caps[Admit one]) })
  if d.event != "" {
    v(7pt)
    block(width: layout.stub.width, clip: layout.stub.cut, outset: (y: 0.3em), stub-event(halves: layout.stub.halves))
  }
  if d.starts != none { v(4.5pt); text(size: size.small, when("short", doors: false)) }
  let seat-block = stub-admits(seat, layout.stacked)
  if seat-block != none { v(6.5pt); seat-block }
}

// What a run shares is settled once, the first way of each that fits. The event prints on one
// line where it fits one at 22 pt or more, else on two, each as large as leaves the halves their
// gap; a ticket too full for either takes 18 pt or less, and its venue gives way instead.
#let layout = state("layout", none)
#context {
  let rows = tickets.map(((i, seat)) => seat)
  let seat = seat-forms.find(form => rows.all(row => seat-fits(row, form)))
  if seat == none {
    seat = seat-forms.last()
    for row in rows.filter(row => not seat-fits(row, seat)) {
      let field = if row == none { "tickets.tier" } else { cards.cell-path(row, "section") }
      qm.warn(field, "The seat and price are too long for the ticket. Shorten the section.")
    }
  }

  // Whether the two halves keep their gap between them. Only a section set above its seat makes
  // one ticket's lower half taller than another's.
  let shared = (event: none, venue: none, seat: seat)
  let tallest = rows.find(row => seat-lines(row, seat).first().len() > 0)
  let bottom = measure(block(width: body-width, bottom-group(if tallest != none { tallest } else { rows.first() }, shared))).height
  let holds(event, venue, gap: least-gap) = {
    let tall = measure(block(width: body-width, top-group(0, (..shared, event: event, venue: venue)))).height
    tall + bottom + gap <= body-height
  }

  let event-width = event-room()
  let event = (size: size.event-least, width: event-width, halves: false, cut: false)
  let stub = (width: stub-width, halves: false, cut: false)
  if d.event != "" {
    let points(from, to) = range(int(from.pt()), int(to.pt()) - 1, step: -1).map(n => n * 1pt)
    let lines-at(s) = lines-of(event-at(s), event-width, s, leading.event)
    let set-at(s) = if halves-fit(body => event-face(s, body), event-width) {
      (size: s, width: event-width, halves: true, cut: false)
    } else { (size: s, width: balanced(event-at(s), event-width, s, leading.event), halves: false, cut: false) }
    let facts = venue-forms.find(form => form.size == size.fact and venue-fits(form))
    let roomy(s) = holds(set-at(s), facts, gap: good-gap)
    let one = points(size.event, size.event-one-line).find(s => lines-at(s) == 1 and roomy(s))
    let two = points(size.event, size.event-full).find(s => lines-at(s) <= 2 and roomy(s))
    let full = points(size.event-full, size.event-least).find(s => lines-at(s) <= 2)
    let too-wide = unbroken(d.event, word => event-face(size.event-least, word), event-width)
    if full == none or too-wide or lines-of(stub-event(), stub-width, size.small, leading.text) > 2 {
      qm.warn("event", "This name is too long for two lines on the ticket. Shorten it.")
    }
    event = set-at((one, two, full, size.event-least).find(s => s != none))
    stub = if halves-fit(stub-face, stub-width) { (width: stub-width, halves: true) } else {
      (width: balanced(stub-event(), stub-width, size.small, leading.text), halves: false)
    }
    // A word too long for any line, which has warned, is cut off at the measure, so that only
    // the name is clipped and Word draws only it as a picture, not the whole half.
    event.cut = unbroken(d.event, word => event-face(event.size, word), event-width)
    stub.cut = unbroken(d.event, stub-face, stub-width)
  }

  // The venue takes a second line only where the halves keep their gap.
  let venue = venue-forms.find(form => venue-fits(form) and (form.lines == 1 or holds(event, form)))
  if venue == none and venue-forms.len() > 0 {
    venue = venue-forms.last()
    let name-fits = d.venue.name != "" and measure(text(size: size.small-least, venue-parts.first())).width <= body-width
    if d.venue.name == "" or name-fits {
      qm.warn("venue.address", "The venue's address is too long for the ticket. Shorten the address.")
    } else {
      qm.warn("venue.name", "The venue's name and address are too long for the ticket. Shorten them.")
    }
  }

  // The code takes the room the tallest stub leaves it.
  let stacked = not rows.all(stub-fits)
  let above = calc.max(..rows.map(row => measure(block(width: stub-width, stub-top(0, row, (stub: stub, stacked: stacked)))).height))
  let code = calc.max(code-side.least, calc.min(code-side.most, body-height - above - least-gap))
  layout.update((event: event, stub: stub, venue: venue, seat: seat, stacked: stacked, code: code))
}

#let body(i, seat, layout) = block(
  width: 100%,
  height: 100%,
  inset: (left: format.clear, right: fold, y: format.clear),
  clip: true,
  grid(rows: (auto, 1fr, auto), top-group(i, layout), [], bottom-group(seat, layout)),
)

#let stub(i, seat, layout) = block(
  width: 100%,
  height: 100%,
  inset: (left: fold, right: format.clear, y: format.clear),
  clip: not solid,
  {
    if solid { place(top + left, dx: -fold, dy: -format.clear - bleed, rect(width: format.stub + bleed, height: format.height + 2 * bleed, fill: red)) }
    grid(rows: (auto, 1fr, auto), stub-top(i, seat, layout), [], code(i, layout.code))
  },
)

// The marks of a sheet, which nothing perforates: the division as a fine dashed rule to tear
// along, with a tick at each end that meets a cut inside the sheet; and where four tickets meet,
// each ticket's corner of a small cross along the two cuts, drawn inside its own edges.
#let marks(i) = if plan != none {
  let at = calc.rem(i, plan.count)
  let (column, line-of) = (calc.rem(at, plan.columns), calc.quo(at, plan.columns))
  let (inner-top, inner-bottom) = (line-of > 0, line-of < plan.lines - 1)
  let x = format.width - format.stub
  place(top + left, dx: x, line(angle: 90deg, length: format.height, stroke: tear))
  if inner-top { place(top + left, dx: x, line(angle: 90deg, length: tick, stroke: hairline)) }
  if inner-bottom { place(top + left, dx: x, dy: format.height - tick, line(angle: 90deg, length: tick, stroke: hairline)) }
  let inset = hairline.thickness / 2
  for (side, inner) in ((left, column > 0), (right, column < plan.columns - 1)) {
    for (end, crossed) in ((top, inner-top), (bottom, inner-bottom)) {
      if inner and crossed {
        let edge = if side == left { inset } else { format.width - inset }
        let along = if side == left { 0pt } else { format.width - tick }
        let y = if end == top { inset } else { format.height - inset }
        place(top + left, dx: along, dy: y, line(length: tick, stroke: hairline))
        place(top + left, dx: edge, dy: if end == top { 0pt } else { format.height - tick }, line(angle: 90deg, length: tick, stroke: hairline))
      }
    }
  }
}

// A click on a ticket's empty paper opens what made it: its seat's row, or the run's count.
#let ticket((i, seat)) = {
  marks(i)
  qm.region(
    if seat != none { cards.cell-path(seat, "seat") } else if numbered { "tickets.count" } else { "tickets.value" },
    context {
      let shared = layout.get()
      grid(
        columns: (format.width - format.stub, format.stub),
        rows: format.height,
        body(i, seat, shared),
        // The cell's own fill is what Word keeps; the rectangle under it reaches the bleed.
        grid.cell(fill: if solid { red }, stub(i, seat, shared)),
      )
    },
  )
}

#cards.each-card(
  tickets,
  ticket,
  width: format.width,
  height: format.height,
  paper: format.paper,
  landscape: true,
  bleed: if format.paper == none { bleed } else { 0pt },
)
