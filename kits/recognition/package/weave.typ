// The kit's ornament: sine waves woven round a line, computed here and drawn as one picture.
// A route is a line through the plane, as its `length` and a function `at` from the distance
// along it to a point and the unit normal there. Every number is in points.

#let _turn = 2 * calc.pi
#let _quarter = calc.pi / 2

#let _straight(length, x, y, angle) = (
  length,
  s => (x + s * calc.cos(angle), y + s * calc.sin(angle), calc.sin(angle), -calc.cos(angle)),
)

#let _arc(radius, sweep, x, y, from) = (
  radius * sweep,
  s => {
    let angle = from + s / radius
    let (across, down) = (calc.cos(angle), calc.sin(angle))
    (x + radius * across, y + radius * down, across, down)
  },
)

#let _route(..parts) = {
  let parts = parts.pos()
  (
    length: parts.map(part => part.first()).sum(),
    at: s => {
      let (s, k) = (s, 0)
      while k < parts.len() - 1 and s > parts.at(k).first() {
        s -= parts.at(k).first()
        k += 1
      }
      (parts.at(k).last())(s)
    },
  )
}

// Clockwise round a rectangle, from the foot of the lower right corner to where that corner
// begins. A `loop` radius carries the line past the corner through a whole turn, so that it
// closes on itself as a ring.
#let _around(width, height, corner, loop) = {
  let last = if loop == none { corner } else { loop }
  _route(
    _straight(width - last - corner, width - last, height, 2 * _quarter),
    _arc(corner, _quarter, corner, height - corner, _quarter),
    _straight(height - 2 * corner, 0, height - corner, -_quarter),
    _arc(corner, _quarter, corner, corner, 2 * _quarter),
    _straight(width - 2 * corner, corner, 0, 0),
    _arc(corner, _quarter, width - corner, corner, -_quarter),
    _straight(height - corner - last, width, corner, _quarter),
    _arc(last, if loop == none { _quarter } else { _turn }, width - last, height - last, 0),
  )
}

#let _circle(radius, x, y) = _route(_arc(radius, _turn, x, y, 0))

// SVG reads only the ASCII minus sign, and Typst writes the typographic one.
#let _number(value) = str(calc.round(value, digits: 2)).replace("−", "-")

// One thread: a smooth curve through `steps` even steps of the route, `offset` off it.
// `span` is the first and last step drawn, the whole route by default.
#let _thread(route, steps, offset, span: auto) = {
  let (first, last) = if span == auto { (0, steps) } else { span }
  let point(i) = {
    let share = i / steps
    let (x, y, across, down) = (route.at)(share * route.length)
    let away = offset(share)
    (x + across * away, y + down * away)
  }
  // A step's cubic leaves and arrives along the curve's own direction, a third of a step out.
  let knots = range(first, last + 1).map(i => {
    let ((x, y), (left, above), (right, below)) = (point(i), point(i - 0.01), point(i + 0.01))
    let (dx, dy) = ((right - left) / 0.06, (below - above) / 0.06)
    ((x - dx, y - dy), (x, y), (x + dx, y + dy))
  })
  let write(points) = points.flatten().map(_number).join(" ")
  "M" + write(knots.first().at(1))
  for (from, to) in knots.windows(2) { "C" + write((from.at(2), to.at(0), to.at(1))) }
}

// `threads` sine waves of one amplitude along a route, each a step out of phase with the last.
#let _weave(route, waves, threads, amplitude, stroke, color, detail: 4, span: auto) = range(threads).map(k => {
  let path = _thread(route, int(waves * detail), share => (
    amplitude * calc.sin(_turn * (waves * share + k / threads))
  ), span: span)
  "<path stroke='" + color.to-hex() + "' stroke-width='" + _number(stroke) + "' d='" + path + "'/>"
}).join()

// A band of the paper's white along a stretch of the route, to part what lies over it from
// what lies under.
#let _clearing(route, steps, width, span) = (
  "<path stroke='#ffffff' stroke-width='" + _number(width) + "' d='" + _thread(route, steps, _ => 0, span: span) + "'/>"
)

#let _picture(width, height, bleed, drawing) = pdf.artifact(image(
  bytes(
    "<svg xmlns='http://www.w3.org/2000/svg' fill='none' stroke-linejoin='round' viewBox='"
      + (-bleed, -bleed, width + 2 * bleed, height + 2 * bleed).map(_number).join(" ")
      + "'>" + drawing + "</svg>",
  ),
  format: "svg",
  width: (width + 2 * bleed) * 1pt,
  height: (height + 2 * bleed) * 1pt,
))
