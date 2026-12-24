// The kit's ornament: sine waves woven round a line, computed here and drawn as one picture.
// A route is a line through the plane, as its `length` and a function `at` from the distance
// along it to a point and the unit normal there. Every number is in points.

#let _turn = 2 * calc.pi
#let _quarter = calc.pi / 2

// A route drawn as a turtle walks it, from a point and a heading. A move is `(length: ..)`
// straight on, or `(radius: .., angle: ..)` along an arc, clockwise where the angle is
// positive. The normal is on the left hand, which is the outside of a clockwise route.
#let _walk(x, y, heading, ..moves) = {
  let parts = ()
  for move in moves.pos() {
    let (x0, y0, from) = (x, y, heading)
    if "radius" in move {
      let bend = if move.angle < 0 { -move.radius } else { move.radius }
      let (cx, cy) = (x0 - bend * calc.sin(from), y0 + bend * calc.cos(from))
      parts.push((bend * move.angle, s => {
        let angle = from + s / bend
        let (across, down) = (calc.sin(angle), -calc.cos(angle))
        (cx + bend * across, cy + bend * down, across, down)
      }))
      heading += move.angle
    } else {
      parts.push((move.length, s => (
        x0 + s * calc.cos(from), y0 + s * calc.sin(from), calc.sin(from), -calc.cos(from),
      )))
    }
    let (length, at) = parts.last()
    (x, y) = at(length).slice(0, 2)
  }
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

#let _circle(radius, x, y) = _walk(x, y - radius, 0, (radius: radius, angle: _turn))

// Clockwise round a rectangle with round corners, from the head of its left side.
#let _around(width, height, corner) = {
  let bend = (radius: corner, angle: _quarter)
  let (across, down) = ((length: width - 2 * corner), (length: height - 2 * corner))
  _walk(corner, 0, 0, across, bend, down, bend, across, bend, down, bend)
}

// How far the line leans in from the loop's tangent where it crosses itself: two passes meet at
// twice this angle, wide enough to read as one cord lying over another.
#let _lean = calc.pi / 4.8

// A cord looped at the lower right of a rectangle. The line leaves the side, crosses into a
// loop of `radius`, runs all but round it and crosses its own beginning on the way to the
// foot. `apart` is from the loop's middle to the middle of the side and of the foot.
#let _looped(width, height, corner, radius, apart) = {
  let bow = _quarter / 2 + _lean
  let knot = radius / calc.cos(_lean) / calc.sqrt(2)
  let entry = (apart - knot) / (1 - calc.cos(bow))
  let tail = apart - knot + entry * calc.sin(bow)
  let straight = radius * calc.tan(_lean)
  let bend = (radius: corner, angle: _quarter)
  let turn-in = (radius: entry, angle: bow)
  let before = width + height - 3 * corner - tail + _quarter * corner
  let loop = (_turn - 2 * _lean) * radius + 2 * straight
  (
    .._walk(
      corner, 0, 0,
      (length: width - 2 * corner), bend, (length: height - corner - tail), turn-in,
      (length: straight), (radius: radius, angle: _turn - 2 * _lean), (length: straight),
      turn-in, (length: width - corner - tail), bend, (length: height - 2 * corner), bend,
    ),
    // Where the line crosses itself, for the first time and the second.
    below: before + entry * bow,
    over: before + entry * bow + loop,
  )
}

// From the middle of the head of a rectangle with cut corners, clockwise, and back.
#let _cut-corners(width, height, cut) = {
  let radius = 0.75 * cut
  let bend = (radius: radius, angle: _quarter / 2)
  // The arc takes this much off each of the lines it joins.
  let lost = radius * calc.tan(_quarter / 4)
  let slant = (length: calc.sqrt(2) * cut - 2 * lost)
  let half = (length: width / 2 - cut - lost)
  let (across, down) = ((length: width - 2 * cut - 2 * lost), (length: height - 2 * cut - 2 * lost))
  _walk(width / 2, 0, 0, half, bend, slant, bend, down, bend, slant, bend, across, bend, slant, bend, down, bend, slant, bend, half)
}

// SVG reads only the ASCII minus sign, and Typst writes the typographic one.
#let _number(value) = str(calc.round(value, digits: 2)).replace("−", "-")

// Where a thread that passes under the line goes in and comes out, as shares of the route.
// The line lies over it round `over` and it beneath round `below`, both distances along the
// route. `edge` is how far the line over it reaches at a distance along the route, on the side
// `1` or `-1` of its normal, so each end lies on the outline. The thread goes in once and
// comes out once: no scrap of it is left standing between.
#let _tuck(route, offset, over, below, edge, span) = {
  let roof = range(-20, 21).map(i => {
    let s = over + i / 20 * span
    (s, ..(route.at)(s))
  })
  let hidden(s) = {
    let share = s / route.length
    let (x, y, across, down) = (route.at)(s)
    let away = offset(share)
    let (x, y) = (x + across * away, y + down * away)
    let (at, a, b, across, down) = roof.sorted(key: ((_, a, b, ..)) => calc.pow(a - x, 2) + calc.pow(b - y, 2)).first()
    let height = (x - a) * across + (y - b) * down
    let along = (y - b) * across - (x - a) * down
    calc.abs(along) < span / 10 and calc.abs(height) < edge(at + along, if height < 0 { -1 } else { 1 })
  }
  let meet(open, shut) = {
    for _ in range(7) {
      let middle = (open + shut) / 2
      if hidden(middle) { shut = middle } else { open = middle }
    }
    open / route.length
  }
  let stops = range(-24, 25).map(i => below + i / 24 * span)
  let shut = stops.filter(hidden)
  (meet(shut.first() - span / 24, shut.first()), meet(shut.last() + span / 24, shut.last()))
}

// One thread: a smooth curve through `steps` even steps of the route, `offset` off it. `span`
// is the first and last step drawn, which need not be whole.
#let _thread(route, steps, offset, span) = {
  let (first, last) = span
  let point(i) = {
    let share = i / steps
    let (x, y, across, down) = (route.at)(share * route.length)
    let away = offset(share)
    (x + across * away, y + down * away)
  }
  let stops = (first, ..range(int(calc.floor(first)) + 1, int(calc.ceil(last))), last)
  let knots = stops.map(i => {
    let ((x, y), (left, above), (right, below)) = (point(i), point(i - 0.01), point(i + 0.01))
    (at: i, x: x, y: y, dx: (right - left) / 0.02, dy: (below - above) / 0.02)
  })
  "M" + _number(knots.first().x) + " " + _number(knots.first().y)
  for (from, to) in knots.windows(2) {
    // The cubic leaves and arrives along the curve's own direction, a third of the way out.
    let third = (to.at - from.at) / 3
    "C" + (
      from.x + from.dx * third, from.y + from.dy * third,
      to.x - to.dx * third, to.y - to.dy * third,
      to.x, to.y,
    ).map(_number).join(" ")
  }
}

// `threads` sine waves along a route, each a step out of phase with the last. `amplitude` is
// their reach, or a function of the share of the route behind. `under` is where the line passes
// beneath itself, as `_tuck` takes it, and there each thread stops short of what lies over it.
#let _weave(route, waves, threads, amplitude, stroke, color, detail: 4, under: none) = {
  let reach = if type(amplitude) == function { amplitude } else { _ => amplitude }
  let steps = int(waves * detail)
  let draw(offset, span) = _thread(route, steps, offset, span)
  let paths = range(threads).map(k => {
    let offset(share) = reach(share) * calc.sin(_turn * (waves * share + k / threads))
    if under == none { return draw(offset, (0, steps)) }
    let (into, out) = _tuck(route, offset, ..under)
    draw(offset, (0, into * steps)) + draw(offset, (out * steps, steps))
  })
  "<path stroke='" + color.to-hex() + "' stroke-width='" + _number(stroke) + "' d='" + paths.join() + "'/>"
}

#let _picture(width, height, bleed, drawing) = pdf.artifact(image(
  bytes(
    "<svg xmlns='http://www.w3.org/2000/svg' fill='none' stroke-linejoin='round' stroke-linecap='butt' viewBox='"
      + (-bleed, -bleed, width + 2 * bleed, height + 2 * bleed).map(_number).join(" ")
      + "'>" + drawing + "</svg>",
  ),
  format: "svg",
  width: (width + 2 * bleed) * 1pt,
  height: (height + 2 * bleed) * 1pt,
))
