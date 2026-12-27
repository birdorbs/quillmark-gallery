// The cards kit: a page or a card for each row of a list. It draws no type and no colour
// of its own but the hairline ticks that show where a sheet is cut.

#import "@local/quillmark-helper:0.2.0" as qm
#import "qrypst/qrypst.typ" as _qrypst

/// The width and height of each paper, upright.
#let papers = (
  us_letter: (width: 8.5in, height: 11in),
  a4: (width: 210mm, height: 297mm),
)

// Rows

#let _blank(value) = value == none or value == "" or value == [] or value == ()

/// What a row prints under `key`, tied to its field, with a date's pattern where it takes one.
/// `none` where the value is blank, and on a blank page or card, whose row is `none`.
#let cell(row, key, ..pattern) = if row != none and not _blank(row.at(key)) { qm.ink(row, key, ..pattern) }

/// The address of a row's field, for `qm.region`, `qm.warn` and a component's `field`.
/// `none` where the row is.
#let cell-path(row, key) = if row != none { row.at("$path") + key }

// Typed text

#let _opening = "(^|[\\s(\\[{“‘])"
#let _opening-double = regex(_opening + "\"")
#let _opening-single = regex(_opening + "'")

/// A string with its straight quotes and apostrophes curled as markup curls them, for a plate
/// that breaks, joins or cuts typed text itself: a string on the page keeps its quotes straight.
#let curled(value) = (
  value
    .replace(_opening-double, it => it.captures.first() + "“")
    .replace("\"", "”")
    .replace(_opening-single, it => it.captures.first() + "‘")
    .replace("'", "’")
)

// One page to a row

/// One page for each row: `draw(row)` fills the page inside its margins. An empty list draws
/// one blank page, from `draw(none)`.
#let each-page(rows, draw) = {
  for (i, row) in (if rows.len() == 0 { (none,) } else { rows }).enumerate() {
    if i > 0 { pagebreak() }
    block(width: 100%, height: 100%, breakable: false, draw(row))
  }
}

// One card to a row

// Two sizes that differ by less than this are one: 2 x 105 mm is the width of A4.
#let _slack = 0.01mm

/// How cards of `width` by `height` lie on `paper`: as many as it holds, edge to edge, in the
/// middle. A dictionary of `columns`, `lines` and `count`, the cards on one sheet; `left` and
/// `top`, the margins; and `paper`, the sheet's own `width` and `height`. With `paper: none`
/// the sheet is the card.
#let card-grid(width, height, paper: "us_letter", landscape: false) = {
  let sheet = if paper == none { (width: width, height: height) } else { papers.at(paper, default: papers.us_letter) }
  if paper != none and landscape { sheet = (width: sheet.height, height: sheet.width) }
  let columns = calc.floor((sheet.width + _slack) / width)
  let lines = calc.floor((sheet.height + _slack) / height)
  assert(columns > 0 and lines > 0, message: "The card is larger than the paper. Turn the paper with `landscape`, or make the card smaller.")
  (
    columns: columns,
    lines: lines,
    count: columns * lines,
    left: (sheet.width - columns * width) / 2,
    top: (sheet.height - lines * height) / 2,
    paper: sheet,
  )
}

// Hairlines on every line the sheet is cut along, in each margin of 6 mm or more. They end
// 1 mm short of the cards.
#let _ticks(plan, width, height) = {
  let (left, top, paper) = plan
  let stroke = 0.3pt + luma(40%)
  let tick(margin) = calc.min(5mm, margin - 1mm)
  if top >= 6mm {
    let length = tick(top)
    for i in range(plan.columns + 1) {
      let x = left + i * width
      if x < _slack or x > paper.width - _slack { continue }
      for y in (top - 1mm - length, paper.height - top + 1mm) {
        place(std.top + std.left, dx: x, dy: y, line(angle: 90deg, length: length, stroke: stroke))
      }
    }
  }
  if left >= 6mm {
    let length = tick(left)
    for i in range(plan.lines + 1) {
      let y = top + i * height
      if y < _slack or y > paper.height - _slack { continue }
      for x in (left - 1mm - length, paper.width - left + 1mm) {
        place(std.top + std.left, dx: x, dy: y, line(length: length, stroke: stroke))
      }
    }
  }
}

// The same lines, `length` long, from the edge of the block of cards in over the cards' own clear
// margin, for a sheet whose margin is too narrow to print in.
#let _inner-ticks(plan, width, height, length) = {
  let (left, top, columns, lines) = plan
  let stroke = 0.3pt + luma(40%)
  let mark(x, y, angle) = place(std.top + std.left, dx: x, dy: y, line(angle: angle, length: length, stroke: stroke))
  for i in range(columns + 1) {
    let x = left + i * width
    mark(x, top, 90deg)
    mark(x, top + lines * height - length, 90deg)
  }
  for i in range(lines + 1) {
    let y = top + i * height
    mark(left, y, 0deg)
    mark(left + columns * width - length, y, 0deg)
  }
}

/// One card for each row, each exactly `width` by `height`: `draw(row)` fills one.
///
/// On `paper` the cards lie edge to edge in the middle of the sheet, left to right and down in
/// the order of the rows, with ticks to cut by in the margins. With `paper: none` each card is
/// a page of its own, for a print shop, and `bleed` is how far the page runs past the card.
///
/// `back(row)` draws a back for each card, or `none` prints none. A sheet of backs follows its
/// sheet of fronts, each back behind its front when the printer turns the sheet over its long
/// edge. `copies` is how many cards each row prints; `auto` fills a sheet with each row.
///
/// `inner-ticks` is the length of a second set of ticks, on the same lines, that run from the
/// edge of the block of cards in over their clear margin. A margin under 6 mm holds no others.
///
/// An empty list draws one whole sheet of blanks, from `draw(none)` and `back(none)`.
#let each-card(rows, draw, back: none, width: 3.5in, height: 2in, paper: "us_letter", landscape: false, bleed: 0pt, copies: 1, inner-ticks: 0pt) = {
  let plan = card-grid(width, height, paper: paper, landscape: landscape)
  let (columns, count) = plan
  let turned = plan.paper.width > plan.paper.height and paper != none
  let card(drawn) = block(width: width, height: height, clip: paper != none, drawn)
  let sheet(cards, ticks: false) = page(
    ..plan.paper,
    flipped: false,
    margin: (left: plan.left, top: plan.top, right: 0pt, bottom: 0pt),
    bleed: if paper == none { bleed } else { 0pt },
    columns: 1,
    header: none,
    footer: none,
    background: none,
    {
      if ticks { place(top + left, dx: -plan.left, dy: -plan.top, _ticks(plan, width, height)) }
      if ticks and inner-ticks > 0pt { place(top + left, dx: -plan.left, dy: -plan.top, _inner-ticks(plan, width, height, inner-ticks)) }
      grid(
        columns: (width,) * columns,
        rows: height,
        gutter: 0pt,
        inset: 0pt,
        stroke: none,
        align: top + left,
        ..cards,
      )
    },
  )
  let sheets = if rows.len() == 0 { ((none,) * count,) } else if copies == auto {
    rows.map(row => (row,) * count)
  } else {
    rows.map(row => (row,) * copies).join().chunks(count)
  }
  for cards in sheets {
    sheet(cards.map(row => card(draw(row))), ticks: paper != none)
    if back != none {
      let backs = cards.map(row => card(back(row)))
      backs += ([],) * (count - backs.len())
      // Seen from behind, the left column is on the right. A sheet wider than it is tall turns
      // over its long edge from top to bottom, so there the bottom line is at the top, and each
      // back stands on its head to be upright when the card is turned like a page.
      let lines = backs.chunks(columns)
      let behind = if turned { lines.rev().map(line => line.map(it => rotate(180deg, it))) } else {
        lines.map(line => line.rev())
      }
      sheet(behind.join())
    }
  }
}

// QR codes

// The bytes the largest code holds at error correction M.
#let _capacity = 2331

/// How many modules a QR code of `payload` is wide, its quiet zone of four on each side
/// included. Its side divided by this is the size of a module. `none` where no code holds it.
#let qr-modules(payload) = {
  let payload = bytes(qm.str(payload))
  if payload.len() <= _capacity { _qrypst.encode(payload).first() + 8 }
}

/// A QR code of `payload` in a square of `side`, black on white, at error correction M, with
/// the four modules of white around it that a reader needs inside `side`. Nothing where the
/// payload is blank. Where a module would print smaller than `least`, or no code holds the
/// payload, the schema field `field` is warned with `warning`. `ground` fills the square behind
/// the code, as "white" does for one that stands on a color.
#let qr(
  payload,
  side: 72pt,
  alt: "QR code",
  least: 0.4mm,
  field: none,
  ground: none,
  warning: "This is too long for its QR code to scan reliably. Shorten it.",
) = if not _blank(payload) {
  let across = qr-modules(payload)
  if field != none and (across == none or side / across < least) { qm.warn(field, warning) }
  if across == none { return }
  // The quiet zone is drawn as part of the picture, so that Word places the picture whole.
  let drawing = str(_qrypst.encode(bytes(qm.str(payload))).last()).replace(
    regex("viewBox=\"0 0 \\d+ \\d+\""),
    "viewBox=\"-4 -4 " + str(across) + " " + str(across) + "\"",
  )
  if ground != none {
    let square = "<rect x=\"-4\" y=\"-4\" width=\"" + str(across) + "\" height=\"" + str(across) + "\" fill=\"" + ground + "\"/>"
    drawing = drawing.replace(regex("<svg[^>]*>"), it => it.text + square, count: 1)
  }
  image(bytes(drawing), format: "svg", width: side, height: side, alt: alt)
}
