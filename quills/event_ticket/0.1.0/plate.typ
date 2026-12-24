#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/cards-kit:0.1.0" as cards
#import "@local/money-kit:0.1.0" as money-kit

#let d = qm.data

#let red = rgb("#A6192E")
#let hairline = 0.3pt + luma(40%)
#let faces = (text: "Barlow", number: "IBM Plex Mono")
#let size = (event: 18pt, event-least: 15pt, number: 13pt, fact: 9pt, small: 7pt)
#let leading = (event: 0.35em, text: 0.5em)
#let tracking = 0.08em

// Each output's ticket, its stub at the right-hand end, and how far ink keeps from a cut.
#let formats = (
  letter_sheet: (paper: "us_letter", width: 5.5in, height: 2.125in, stub: 2in, clear: 5mm),
  a4_sheet: (paper: "a4", width: 148.5mm, height: 52.5mm, stub: 52.5mm, clear: 5mm),
  print_shop: (paper: none, width: 5.5in, height: 2in, stub: 2in, clear: 0.125in),
)
#let format = formats.at(d.print_on, default: formats.letter_sheet)
#let fold = 0.125in
#let tick = 2mm
#let code-side = 0.75in
#let bleed = 0.125in

#let body-width = format.width - format.stub - format.clear - fold
#let stub-width = format.stub - fold - format.clear
#let plan = if format.paper != none {
  cards.card-grid(format.width, format.height, paper: format.paper, landscape: true)
}

#let currency = if d.currency != "" { d.currency } else { "USD" }
#let money = money-kit.money.with(currency: currency, whole: true)

#set document(
  title: if d.event != "" { "Tickets: " + qm.str(d.event) } else { "Event tickets" },
  author: if d.organizer.name != "" { qm.str(d.organizer.name) } else { () },
)
#set text(font: faces.text, size: size.fact, lang: "en", top-edge: "cap-height", bottom-edge: "baseline")
#set par(leading: leading.text, spacing: 0pt, justify: false)
#set block(spacing: 0pt)
#show heading: set block(above: 0pt, below: 0pt)

// Every letter and sign Barlow prints. A letter outside it prints too where it comes apart into
// a letter and accents that are in it.
#let latin = regex("[\u{0020}-\u{007E}\u{00A0}-\u{0113}\u{0116}-\u{012B}\u{012D}-\u{0131}\u{0133}-\u{0137}\u{0139}-\u{013E}\u{0140}-\u{0148}\u{014A}-\u{014D}\u{014F}-\u{017E}\u{018F}\u{0192}\u{01A0}-\u{01A1}\u{01AF}-\u{01B0}\u{01CD}-\u{01CE}\u{01D4}\u{01E5}\u{01E7}\u{01E9}\u{01EF}\u{01FF}\u{0218}-\u{021B}\u{021F}\u{0228}-\u{0229}\u{0237}\u{0259}\u{0292}\u{02BB}-\u{02BC}\u{02C6}-\u{02C7}\u{02C9}\u{02D8}-\u{02DD}\u{0300}-\u{0304}\u{0306}-\u{030C}\u{0312}-\u{0313}\u{031B}\u{0323}\u{0326}-\u{0328}\u{0335}-\u{0338}\u{0394}\u{03A9}\u{03BC}\u{03C0}\u{1E80}-\u{1E85}\u{1EA0}-\u{1EF9}\u{2010}\u{2013}-\u{2014}\u{2018}-\u{201A}\u{201C}-\u{201E}\u{2020}-\u{2022}\u{2026}\u{2030}\u{2032}-\u{2033}\u{2039}-\u{203A}\u{2044}\u{2074}-\u{2079}\u{20A3}\u{20AC}\u{20BA}\u{20BD}\u{2113}\u{2122}\u{2126}\u{212E}\u{215B}-\u{215E}\u{2202}\u{2206}\u{220F}\u{2211}-\u{2212}\u{2215}\u{2219}-\u{221A}\u{221E}\u{222B}\u{2248}\u{2260}\u{2264}-\u{2265}\u{25CA}\u{27E9}\u{FB01}-\u{FB02}]")

// Warns `field` where Barlow cannot print all of `value`, which another face would fill in.
#let check-letters(value, field) = {
  let left-over(it) = it.replace(latin, "").replace(regex("\\s"), "")
  let missing = left-over(qm.str(value).normalize(form: "nfc")).clusters()
  missing = missing.filter(letter => left-over(letter.normalize(form: "nfd")) != "").dedup()
  if missing.len() > 0 {
    let shown = missing.slice(0, calc.min(6, missing.len())).join() + if missing.len() > 6 { "…" }
    qm.warn(field, "The ticket's typefaces have only Latin letters and cannot print “" + shown + "”. Write it in Latin letters.")
  }
}

#for field in (
  "event",
  "number_prefix",
  "terms",
  "venue.name",
  "venue.address",
  "organizer.name",
  "organizer.website",
  "organizer.phone",
) {
  check-letters(field.split(".").fold(d, (it, key) => it.at(key)), field)
}
#if d.tickets.value == "numbered_run" { check-letters(d.tickets.tier, "tickets.tier") }
#for seat in d.seats {
  for key in ("section", "row", "seat") { check-letters(seat.at(key), cards.cell-path(seat, key)) }
}

// The run

#let listed = d.tickets.value == "seat_list" and d.seats.len() > 0
#let numbered = d.tickets.value == "numbered_run"
#let run = (
  count: if listed { d.seats.len() } else if numbered { d.tickets.count } else { 8 },
  tier: if numbered and d.tickets.tier != "" { qm.ink(d, "tickets.tier") },
)

#if d.tickets.value == "seat_list" and d.seats.len() == 0 {
  qm.warn("seats", "A seat list prints one ticket for each row here, and there are none. Add the seats, or choose a numbered run.")
}
#if d.tickets.value != "seat_list" and d.seats.len() > 0 {
  qm.warn("seats", "These seats print only when Tickets is a seat list. Choose seat list, or clear the rows.")
}

#let first = if d.first_number > 0 { d.first_number } else { 1 }
#let places = calc.max(3, str(first + run.count - 1).len())
#let digits-of(i) = {
  let n = str(first + i)
  "0" * (places - n.len()) + n
}
#let number-of(i) = qm.str(d.number_prefix) + digits-of(i)
#let number(i) = text(
  font: faces.number,
  size: size.number,
  weight: "medium",
  fill: red,
  [#qm.ink(d, "number_prefix")#qm.region("first_number", digits-of(i))],
)

// What every ticket of the run shares

#let caps(body, spacing: tracking) = text(size: size.small, weight: "medium", tracking: spacing, upper(body))

// One line cut off at `width`, whatever it holds, with room for its ascenders and descenders.
#let held(width, body) = box(width: width, clip: true, outset: (y: 0.3em), box(width: 4 * width, body))

// Whether a word of `value`, set by `style`, is wider than `width`, where no line can break it.
#let unbroken(value, style, width) = qm.str(value).split(" ").any(word => measure(style(word)).width > width)

// The organiser on the number's line, its tracking let out only where the line has room.
#let organizer(beside) = if d.organizer.name != "" {
  context {
    let room = body-width - measure(beside).width - 1em.to-absolute()
    let name = qm.ink(d, "organizer.name")
    let spacing = (tracking, 0.02em).find(s => measure(caps(name, spacing: s)).width <= room)
    if spacing == none {
      qm.warn("organizer.name", "The organiser's name is too long to share its line with the ticket number. Shorten it.")
    }
    held(room, caps(name, spacing: if spacing == none { 0.02em } else { spacing }))
  }
}

#let patterns = (
  long: "[weekday], [month repr:long] [day padding:none], [year]",
  short: "[weekday repr:short], [month repr:short] [day padding:none], [year]",
  time: "[hour repr:12 padding:none]:[minute] [period case:lower]",
)
#let dot = [ · ]

#let when(day, doors: true) = if d.starts != none {
  qm.ink(d, "starts", patterns.at(day) + " · " + patterns.time)
  if doors and d.doors_open != none {
    qm.region("doors_open", [#dot;doors #(d.starts - duration(minutes: d.doors_open)).display(patterns.time)])
  }
}

// The day in full where it fits the line, else with the weekday and month cut to three letters.
#let date-line = if d.starts != none {
  context {
    let full = when("long")
    if measure(full).width <= body-width { full } else { when("short") }
  }
}

#let venue = {
  let address = qm.str(d.venue.address).split("\n").map(part => part.trim()).filter(part => part != "")
  let parts = (
    if d.venue.name != "" { qm.ink(d, "venue.name") },
    if address.len() > 0 { qm.region("venue.address", address.join(", ")) },
  ).filter(part => part != none)
  if parts.len() > 0 { parts.join[, ] }
}

// The venue on one line, at the facts' size or, where it is too long for that, the small size.
#let venue-line = if venue != none {
  context {
    let fits = (size.fact, size.small).find(s => measure(text(size: s, venue)).width <= body-width)
    if fits == none {
      qm.warn("venue.name", "The venue's name and address are too long for one line on the ticket. Shorten them.")
    }
    held(body-width, text(size: if fits == none { size.small } else { fits }, venue))
  }
}

// How many lines `body`, set at `size` with `leading` in ems, takes in `width`.
#let lines-of(body, width, size, leading) = {
  let one = measure(text(size: size, [X])).height
  let tall = measure(block(width: width, { set par(leading: leading); body })).height
  calc.round((tall + leading.em * size) / (one + leading.em * size))
}

// The event at the largest size, a point at a time from 18 down to 15 pt, at which it takes two
// lines at most, on the body and on the stub.
#let event-at(s) = {
  set par(linebreaks: "optimized")
  text(stretch: 75%, size: s, weight: "semibold", qm.ink(d, "event"))
}
#let stub-event = text(size: size.small, weight: "medium", qm.ink(d, "event"))
#let event-size = state("event-size", size.event-least)
#if d.event != "" {
  context {
    let sizes = range(int(size.event.pt()), int(size.event-least.pt()) - 1, step: -1).map(n => n * 1pt)
    let fits = sizes.find(s => {
      lines-of(event-at(s), body-width, s, leading.event) <= 2
    })
    let too-wide = unbroken(d.event, word => text(stretch: 75%, size: size.event-least, weight: "semibold", word), body-width)
    if fits == none or too-wide or lines-of(stub-event, stub-width, size.small, leading.text) > 2 {
      qm.warn("event", "This name is too long for two lines on the ticket. Shorten it.")
    }
    event-size.update(if fits == none { size.event-least } else { fits })
  }
}
#let event-name(first) = if d.event != "" {
  show heading: it => context {
    set par(leading: leading.event)
    block(width: body-width, event-at(event-size.get()))
  }
  heading(level: 1, outlined: false, bookmarked: first, qm.str(d.event))
}

#let contact = {
  let parts = (
    if d.organizer.website != "" { qm.ink(d, "organizer.website") },
    if d.organizer.phone != "" { qm.ink(d, "organizer.phone") },
  ).filter(part => part != none)
  if parts.len() > 0 { box(parts.join(dot)) }
}

// The small print: the terms, then how to reach the organiser, on one line where they share one.
#let foot = {
  let parts = (if d.terms != "" { qm.ink(d, "terms") }, contact).filter(part => part != none)
  if parts.len() > 0 {
    set text(size: size.small)
    context {
      let together = parts.join(dot)
      let print = if measure(together).width <= body-width { together } else { parts.join(linebreak()) }
      if lines-of(print, body-width, size.small, leading.text) > 2 or unbroken(d.terms, text, body-width) {
        qm.warn("terms", "The terms and the contacts take more than two lines on the ticket. Shorten the terms.")
      }
      block(width: body-width, print)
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

#let seat-parts(seat) = if seat == none { (run.tier,).filter(part => part != none) } else {
  (
    cards.cell(seat, "section"),
    if cards.cell(seat, "row") != none [Row #cards.cell(seat, "row")],
    if cards.cell(seat, "seat") != none [Seat #cards.cell(seat, "seat")],
  ).filter(part => part != none)
}

// The seat or tier and the price, on the line above the small print: at the number's size where
// both fit, else at the facts' size.
#let admits(seat) = {
  let parts = seat-parts(seat)
  let price = price-of(seat)
  if parts.len() > 0 or price != none {
    set text(weight: "medium")
    context {
      let place-at(s) = text(size: s, parts.join(dot))
      let cost-at(s) = text(size: s, price)
      let fits = (size.number, size.fact).find(s => {
        measure(place-at(s)).width + measure(cost-at(s)).width + 1em.to-absolute() <= body-width
      })
      if fits == none {
        let field = if seat == none { "tickets.tier" } else { cards.cell-path(seat, "section") }
        qm.warn(field, "The seat and price are too long for one line on the ticket. Shorten the section.")
      }
      let at = if fits == none { size.fact } else { fits }
      block(width: body-width, {
        held(body-width - measure(cost-at(at)).width - 1em.to-absolute(), place-at(at))
        h(1fr)
        cost-at(at)
      })
    }
  }
}

// On the stub, the seat on one line where it fits, else the section above the row and seat.
#let stub-admits(seat) = {
  let parts = seat-parts(seat)
  if parts.len() > 0 {
    set text(weight: "medium")
    context {
      let joined = parts.join(dot)
      if measure(joined).width <= stub-width or seat == none or cards.cell(seat, "section") == none {
        block(width: stub-width, joined)
      } else {
        block(width: stub-width, [#parts.first() \ #parts.slice(1).join(dot)])
      }
    }
  }
}

// Every code of a run is as wide, since every number is. Its black squares meet the stub's left
// edge and the small print's baseline; its white margin runs into the clear space around them.
#let payload-of(i) = qm.str(d.qr_text).replace("{number}", number-of(i))
#let across = if d.qr_text != "" { cards.qr-modules(payload-of(0)) }
#let white = if across != none { 4 * code-side / across } else { 0pt }
#let code(i) = if d.qr_text != "" {
  move(dx: -white, dy: white, qm.region("qr_text", cards.qr(
    payload-of(i),
    side: code-side,
    alt: "QR code for ticket " + number-of(i),
    field: if i == 0 { "qr_text" },
  )))
}

// The division is left undrawn; a tick marks each of its ends that meets a cut inside the sheet.
#let division-ticks(i) = if plan != none {
  let line-of = calc.quo(calc.rem(i, plan.count), plan.columns)
  let x = format.width - format.stub
  if line-of > 0 { place(top + left, dx: x, line(angle: 90deg, length: tick, stroke: hairline)) }
  if line-of < plan.lines - 1 {
    place(top + left, dx: x, dy: format.height - tick, line(angle: 90deg, length: tick, stroke: hairline))
  }
}

#let body(i, seat) = block(
  width: 100%,
  height: 100%,
  inset: (left: format.clear, right: fold, y: format.clear),
  clip: true,
  grid(
    rows: (auto, 1fr, auto),
    {
      let n = number(i)
      block(width: body-width, { organizer(n); h(1fr); n })
      if d.event != "" { v(10pt); event-name(i == 0) }
      if date-line != none { v(8pt); date-line }
      if venue-line != none { v(5pt); venue-line }
    },
    [],
    {
      admits(seat)
      if foot != none { v(6pt); foot }
    },
  ),
)

#let stub(i, seat) = block(
  width: 100%,
  height: 100%,
  inset: (left: fold, right: format.clear, y: format.clear),
  clip: true,
  grid(
    rows: (auto, 1fr, auto),
    {
      block(width: stub-width, { number(i); h(1fr); qm.region("tickets.value", caps[Admit one]) })
      if d.event != "" { v(7pt); block(width: stub-width, stub-event) }
      if d.starts != none { v(4pt); text(size: size.small, when("short", doors: false)) }
      let seat-block = stub-admits(seat)
      if seat-block != none { v(6pt); seat-block }
    },
    [],
    code(i),
  ),
)

// A click on a ticket's empty paper opens what made it: its seat's row, or the run's count.
#let ticket((i, seat)) = {
  division-ticks(i)
  qm.region(
    if seat != none { cards.cell-path(seat, "seat") } else if numbered { "tickets.count" } else { "tickets.value" },
    grid(columns: (format.width - format.stub, format.stub), rows: format.height, body(i, seat), stub(i, seat)),
  )
}

#cards.each-card(
  if listed { d.seats.enumerate() } else { range(run.count).map(i => (i, none)) },
  ticket,
  width: format.width,
  height: format.height,
  paper: format.paper,
  landscape: true,
  bleed: if format.paper == none { bleed } else { 0pt },
)
