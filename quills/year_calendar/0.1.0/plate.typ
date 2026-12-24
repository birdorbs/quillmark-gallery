#import "@local/quillmark-helper:0.2.0" as qm

#let d = qm.data

#let red = rgb("#C23B22")
#let ink = rgb("#161616")
#let band-fill = luma(217)
#let quiet = rgb("#767676")
#let sans = "Inter"
#let display = "Inter Display"

#let a4 = d.paper == "a4"
#let page-w = if a4 { 210mm } else { 8.5in }
#let page-h = if a4 { 297mm } else { 11in }
#let margin = 0.5in
#let measure-w = page-w - 2 * margin
#let measure-h = page-h - 2 * margin

#let year-size = 54pt
#let name-size = 13pt
#let date-size = 9.5pt
#let list-size = 8.5pt
#let weekday-size = 7.5pt
#let cap-ratio = 0.7275 // Inter's cap height, in em

#let header-h = 68pt
#let key-h = 22pt
#let rule-rise = 8pt // from a month's rule to its name
#let column-gap = 18pt
#let row-gap = 15pt
#let block-w = (measure-w - 2 * column-gap) / 3
#let room = calc.floor((measure-h - header-h - key-h - 3 * row-gap) / 4 / 0.01pt) * 0.01pt
#let name-h = 12pt
#let name-gap = 5.5pt
#let weekday-h = 12pt
#let date-h = if a4 { 13.5pt } else { 13pt }
#let list-gap = 5.5pt
#let list-lead = 10.5pt
#let list-lines = int(calc.floor((room - name-h - name-gap - weekday-h - 6 * date-h - list-gap) / list-lead))

#let week-numbers = d.week_starts.value == "monday" and d.week_starts.at("week_numbers", default: false)
#let cell-w = if not week-numbers { block-w / 7 } else if a4 { 21pt } else { 22pt }
#let week-w = block-w - 7 * cell-w
#let pill-w = 17pt
#let pill-h = 11pt
#let end-inset = (cell-w - pill-w) / 2
#let bar-w = 11pt
#let bar-h = 1.2pt
#let rule-h = 1.5pt
#let month-rule = 0.5pt + ink
#let outline-w = 0.75pt
#let bar-drop = 0.85pt // from the numeral's baseline to the bar's top
#let year-room = 1.1 // the year's cell, as a share of its width
#let descent-room = 3pt // under the title's baseline, kept from the clip

// The list and key draw each mark at half the grid's size, its hairlines held at a printable floor.
#let glyph-scale = 0.5
#let glyph-pill-w = pill-w * glyph-scale
#let glyph-pill-h = pill-h * glyph-scale
#let glyph-stroke = 0.6pt
#let glyph-band-w = 12pt
#let glyph-line = 1pt
#let glyph-gap = 2.5pt
#let dot-gap = 3.5pt
#let key-gap = 12pt

// CLDR 49 stand-alone wide month names, capitalised, and stand-alone short weekday names from Monday, without their periods.
#let month-names = (
  en: ("January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"),
  es: ("Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio", "Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre"),
  fr: ("Janvier", "Février", "Mars", "Avril", "Mai", "Juin", "Juillet", "Août", "Septembre", "Octobre", "Novembre", "Décembre"),
  de: ("Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August", "September", "Oktober", "November", "Dezember"),
  it: ("Gennaio", "Febbraio", "Marzo", "Aprile", "Maggio", "Giugno", "Luglio", "Agosto", "Settembre", "Ottobre", "Novembre", "Dicembre"),
  pt: ("Janeiro", "Fevereiro", "Março", "Abril", "Maio", "Junho", "Julho", "Agosto", "Setembro", "Outubro", "Novembro", "Dezembro"),
  nl: ("Januari", "Februari", "Maart", "April", "Mei", "Juni", "Juli", "Augustus", "September", "Oktober", "November", "December"),
)
#let weekday-names = (
  en: ("Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"),
  es: ("LU", "MA", "MI", "JU", "VI", "SA", "DO"),
  fr: ("lu", "ma", "me", "je", "ve", "sa", "di"),
  de: ("Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"),
  it: ("lun", "mar", "mer", "gio", "ven", "sab", "dom"),
  pt: ("seg", "ter", "qua", "qui", "sex", "sáb", "dom"),
  nl: ("ma", "di", "wo", "do", "vr", "za", "zo"),
)
#let kind-words = (
  en: (holiday: "Holiday", birthday: "Birthday", anniversary: "Anniversary", event: "Event"),
  es: (holiday: "Festivo", birthday: "Cumpleaños", anniversary: "Aniversario", event: "Evento"),
  fr: (holiday: "Jour férié", birthday: "Anniversaire", anniversary: "Anniversaire", event: "Événement"),
  de: (holiday: "Feiertag", birthday: "Geburtstag", anniversary: "Jahrestag", event: "Termin"),
  it: (holiday: "Festività", birthday: "Compleanno", anniversary: "Anniversario", event: "Evento"),
  pt: (holiday: "Feriado", birthday: "Aniversário", anniversary: "Aniversário", event: "Evento"),
  nl: (holiday: "Feestdag", birthday: "Verjaardag", anniversary: "Verjaardag", event: "Evenement"),
)
#let strength = (holiday: 3, birthday: 2, anniversary: 2, event: 1)
#let recurring = ("birthday", "anniversary")

#let lang = if d.language == "" { "en" } else { d.language }
#let weekday-tracking = if weekday-names.at(lang).first().len() > 2 and cell-w < 23pt { 0.01em } else { 0.06em }
#let start = (sunday: 7, monday: 1, saturday: 6).at(d.week_starts.value, default: 7)
#let rest = if start == 6 { 5 } else { 7 }
#let column(weekday) = calc.rem(weekday - start + 7, 7)
#let first = (
  "january", "february", "march", "april", "may", "june",
  "july", "august", "september", "october", "november", "december",
).position(m => m == d.first_month)
#let first = if first == none { 1 } else { first + 1 }
// Left blank, the year is that of the calendar in use two months after the day it is printed,
// so one printed in November or December shows the coming year.
#let year = if d.year != none { d.year } else {
  let today = datetime.today()
  let ahead = today.year() * 12 + today.month() - 1 + 2
  calc.floor((ahead - (first - 1)) / 12)
}

#let date(y, m, day) = datetime(year: y, month: m, day: day)
#let days-in(y, m) = if m == 12 { 31 } else { int((date(y, m + 1, 1) - date(y, m, 1)).days()) }
#let shift(x, n) = x + duration(days: n)
#let months = range(12).map(i => {
  let n = first - 1 + i
  (year: year + calc.floor(n / 12), month: calc.rem(n, 12) + 1)
})
#let window-start = date(year, first, 1)
#let window-end = date(months.last().year, months.last().month, days-in(months.last().year, months.last().month))
#let span-label = if first == 1 {
  str(year)
} else if calc.rem(year + 1, 100) == 0 {
  str(year) + "–" + str(year + 1)
} else {
  str(year) + "–" + str(year + 1).slice(-2)
}
#let window-words = (
  month-names.en.at(first - 1) + " " + str(year) + " to "
    + month-names.en.at(months.last().month - 1) + " " + str(months.last().year)
)

#let (marks, notices) = {
  let marks = ()
  let notices = ()
  for (n, row) in d.marked_days.enumerate() {
    let path = row.at("$path")
    let kind = if row.kind == "" { "event" } else { row.kind }
    let name = qm.str(row.label)
    if row.day == none {
      if name != "" { notices.push(qm.warn(path + "day", name + " has no day, so it does not print.")) }
      continue
    }
    if name == "" { notices.push(qm.warn(path + "label", "A marked day has no label, so only the grid marks it.")) }
    if kind in recurring {
      if row.through != none {
        notices.push(qm.warn(path + "through", (if kind == "birthday" { "A birthday" } else { "An anniversary" }) + " comes round on one day each year, so the last day is ignored."))
      }
      let (m, day) = (row.day.month(), row.day.day())
      let y = if m >= first { year } else { year + 1 }
      if m == 2 and day == 29 and days-in(y, 2) == 28 { day = 28 }
      let at = date(y, m, day)
      if at < row.day {
        notices.push(qm.warn(path + "day", name + " begins after this calendar's months, so it does not print."))
        continue
      }
      let years = y - row.day.year()
      let count = if row.show_years and years >= 1 { years } else { none }
      marks.push((n: n, kind: kind, start: at, end: at, span: false, count: count, row: row))
    } else {
      let end = row.day
      if row.through != none and row.through < row.day {
        notices.push(qm.warn(path + "through", "The last day is before the first, so only the first day prints."))
      } else if row.through != none {
        end = row.through
      }
      if end < window-start or row.day > window-end {
        let words = if end > row.day { "runs wholly outside" } else { "falls outside" }
        notices.push(qm.warn(path + "day", name + " " + words + " this calendar's months (" + window-words + "), so it does not print."))
        continue
      }
      marks.push((n: n, kind: kind, start: row.day, end: end, span: end > row.day, count: none, row: row))
    }
  }
  (marks, notices)
}
#let spans = marks.filter(m => m.span)
#let band-at(x) = {
  let found = none
  for m in spans {
    if m.start <= x and x <= m.end {
      if m.kind == "holiday" { return (kind: "holiday", n: m.n) }
      if found == none { found = (kind: "event", n: m.n) }
    }
  }
  found
}
// A band is one row's: where one span gives way to the next, even of the same kind, each gets its own round end.
#let band-row(x) = { let b = band-at(x); if b == none { none } else { b.n } }

#let figures(size, ..args) = text(
  size: size,
  top-edge: "cap-height",
  bottom-edge: "baseline",
  number-width: "tabular",
  ..args,
)

#let glyph(kind, span: false) = {
  let h = list-size * cap-ratio
  let body = if span {
    box(width: glyph-band-w, height: glyph-pill-h, radius: glyph-pill-h / 2, clip: true, fill: band-fill,
      if kind == "holiday" { place(bottom, rect(width: 100%, height: glyph-line, fill: red, stroke: none)) })
  } else if kind == "holiday" {
    box(width: glyph-pill-w, height: glyph-pill-h, radius: glyph-pill-h / 2, fill: red)
  } else if kind in recurring {
    let (w, ht) = (glyph-pill-w - glyph-stroke, glyph-pill-h - glyph-stroke)
    box(width: w, height: ht, radius: ht / 2, stroke: glyph-stroke + ink)
  } else {
    // The bar stands on the baseline, as a glyph would, not under it like a rule to write on.
    box(width: glyph-pill-w, height: h, place(bottom + center, rect(width: glyph-pill-w, height: bar-h, fill: ink, stroke: none)))
  }
  box(height: h, align(horizon, body))
}

#let day-cell(x, on-rest, last) = {
  let band = band-at(x)
  let shape = none
  for m in marks.filter(m => not m.span and m.start == x) {
    if shape == none or strength.at(m.kind) > strength.at(shape.kind) { shape = m }
  }
  if shape != none and shape.kind == "event" and band != none and band.kind == "holiday" { shape = none }
  let colour = if shape != none and shape.kind == "holiday" { white } else if band != none or not on-rest { ink } else { red }
  let weight = if shape != none and shape.kind == "holiday" { "semibold" } else { "regular" }
  let col = column(x.weekday())
  box(width: cell-w, height: date-h, {
    if band != none and (col == 0 or x.day() == 1 or band-row(shift(x, -1)) != band.n) {
      let run = 1
      while col + run < 7 and x.day() + run <= last and band-row(shift(x, run)) == band.n { run += 1 }
      let round-l = band-row(shift(x, -1)) != band.n
      let round-r = band-row(shift(x, run)) != band.n
      let l = if round-l { end-inset } else { 0pt }
      let r = if round-r { end-inset } else { 0pt }
      place(left + horizon, dx: l, qm.region("marked_days." + str(band.n) + ".through", box(
        width: run * cell-w - l - r,
        height: pill-h,
        radius: (left: if round-l { pill-h / 2 } else { 0pt }, right: if round-r { pill-h / 2 } else { 0pt }),
        clip: true,
        fill: band-fill,
        if band.kind == "holiday" { place(bottom, rect(width: 100%, height: rule-h, fill: red, stroke: none)) },
      )))
    }
    if shape != none {
      let path = "marked_days." + str(shape.n) + ".day"
      if shape.kind == "holiday" {
        place(center + horizon, qm.region(path, box(width: pill-w, height: pill-h, radius: pill-h / 2, fill: red)))
      } else if shape.kind in recurring {
        let s = outline-w
        place(center + horizon, qm.region(path, box(
          width: pill-w - s, height: pill-h - s, radius: (pill-h - s) / 2, stroke: s + ink,
        )))
      } else {
        place(top + center, dy: date-h / 2 + date-size * cap-ratio / 2 + bar-drop, qm.region(path, rect(
          width: bar-w, height: bar-h, fill: ink, stroke: none,
        )))
      }
    }
    place(center + horizon, figures(date-size, fill: colour, weight: weight, str(x.day())))
  })
}

#let entry(e) = {
  let days = if e.from == e.to { str(e.from) } else { str(e.from) + "–" + str(e.to) }
  let path = e.row.at("$path")
  box[#qm.region(path + "day", days)#h(glyph-gap)#qm.region(path + "kind", glyph(e.kind, span: e.span))#h(glyph-gap)#qm.ink(e.row, "label")#if e.count != none { qm.region(path + "show_years", [ (#e.count)]) }]
}

// Lays the chosen entries, in date order, onto lines: run in, a dot between, none broken across a line,
// an entry wider than the block on lines of its own. Returns the lines, or none when they need more than the month has.
#let pack(items, chosen, sep, sep-w) = {
  let lines = ()
  let current = ()
  let used = 0pt
  for i in chosen {
    let it = items.at(i)
    if current.len() > 0 and it.single and used + sep-w + it.w <= block-w {
      current.push(it.body)
      used += sep-w + it.w
      continue
    }
    if current.len() > 0 { lines.push((body: current.join(sep), count: 1, clip: false)) }
    current = ()
    used = 0pt
    if it.single {
      current = (it.body,)
      used = it.w
    } else {
      lines.push((body: it.body, count: it.need, clip: it.clip))
    }
  }
  if current.len() > 0 { lines.push((body: current.join(sep), count: 1, clip: false)) }
  if lines.map(l => l.count).sum(default: 0) > list-lines { none } else { lines }
}

#let month-list(entries, month-word) = context {
  let sep = [#h(dot-gap)·#h(dot-gap)]
  let sep-w = measure(sep).width
  let items = entries.map(e => {
    let body = entry(e)
    let w = measure(body).width
    let need = if w <= block-w { 1 } else {
      let h = measure(block(width: block-w, body)).height
      int(calc.round((h - list-size * cap-ratio) / list-lead)) + 1
    }
    // A word wider than the block cannot wrap. Such an entry keeps one line, its date and shape first,
    // and is cut at the block's edge, as the title is.
    let too-wide = need > 1 and qm.str(e.row.label).split(" ").any(word => measure(word).width > block-w)
    if too-wide { (body: box(width: w, body), w: w, need: 1, single: false, clip: true) }
    else { (body: body, w: w, need: need, single: w <= block-w, clip: false) }
  })
  // When the lines run out, the strongest kinds keep their place first (holiday, then birthday or anniversary,
  // then event), each kind in date order; whatever is kept still prints in date order, and a later entry
  // takes any line an earlier one could not use.
  let order = range(entries.len()).sorted(key: i => (3 - strength.at(entries.at(i).kind)) * 1000 + i)
  let kept = ()
  let lines = ()
  for i in order {
    let trial = (kept + (i,)).sorted()
    let laid = pack(items, trial, sep, sep-w)
    if laid != none {
      kept = trial
      lines = laid
    }
  }
  for line in lines {
    block(width: block-w, height: line.count * list-lead, clip: line.clip, line.body)
  }
  for i in kept.filter(i => items.at(i).clip) {
    let row = entries.at(i).row
    qm.warn(row.at("$path") + "label", qm.str(row.label) + " has a word too long for one line under " + month-word + ", so it is cut off. Shorten it.")
  }
  let dropped = range(entries.len()).filter(i => i not in kept).map(i => entries.at(i))
  if dropped.len() > 0 {
    let first-name = qm.str(dropped.first().row.label)
    let more = if dropped.len() > 1 { " and " + str(dropped.len() - 1) + " more" } else { "" }
    qm.warn(
      dropped.first().row.at("$path") + "label",
      "No room under " + month-word + " for " + first-name + more + "; the grid still marks the day. Shorten the labels or mark fewer days in " + month-word + ".",
    )
  }
}

#let month-block(spec) = {
  let (y, m) = (spec.year, spec.month)
  let first-day = date(y, m, 1)
  let last-day = days-in(y, m)
  let offset = column(first-day.weekday())
  let name = month-names.at(lang).at(m - 1)
  let entries = ()
  for mark in marks.filter(mark => qm.str(mark.row.label) != "") {
    let from = if mark.start < first-day { first-day } else { mark.start }
    let to = if mark.end > date(y, m, last-day) { date(y, m, last-day) } else { mark.end }
    if from <= to and from.month() == m and from.year() == y {
      entries.push((from: from.day(), to: to.day(), kind: mark.kind, span: mark.span, count: mark.count, n: mark.n, row: mark.row))
    }
  }
  // On a shared first day, single days list before spans, so the red-letter day leads.
  entries = entries.sorted(key: e => e.from * 1000 + (if e.span { 500 } else { 0 }) + e.n)

  let heading-cells = range(7).map(c => {
    let weekday = calc.rem(start - 1 + c, 7) + 1
    figures(weekday-size, tracking: weekday-tracking, fill: if weekday == rest { red } else { quiet },
      upper(weekday-names.at(lang).at(weekday - 1)))
  })
  let rows = ()
  for r in range(6) {
    let row-start = shift(first-day, r * 7 - offset)
    let in-month = range(7).map(c => r * 7 + c - offset + 1).filter(day => 1 <= day and day <= last-day)
    if week-numbers {
      rows.push(if in-month.len() > 0 {
        figures(weekday-size, fill: quiet, qm.region("week_starts.week_numbers", row-start.display("[week_number repr:iso padding:none]")))
      } else { [] })
    }
    for c in range(7) {
      let day = r * 7 + c - offset + 1
      rows.push(if 1 <= day and day <= last-day {
        let x = date(y, m, day)
        day-cell(x, x.weekday() == rest, last-day)
      } else if in-month.len() == 0 {
        // A row with no day still holds a space at the date's size: Word otherwise counts an empty row's
        // height twice, once in the row and once above the list, and drops that list a line below its neighbours'.
        text(size: date-size, sym.space.nobreak)
      } else { [] })
    }
  }

  box(width: block-w, height: room, {
    set block(spacing: 0pt)
    place(dy: -rule-rise, line(length: 100%, stroke: month-rule))
    block(height: name-h, qm.region(if m == first and y == year { "first_month" } else { "language" }, heading(level: 2, {
      name
      if m == 1 and first != 1 { text(weight: "regular")[ #y] }
    })))
    v(name-gap)
    table(
      columns: if week-numbers { (week-w,) + (cell-w,) * 7 } else { (cell-w,) * 7 },
      rows: (weekday-h,) + (date-h,) * 6,
      inset: 0pt,
      stroke: none,
      align: center + horizon,
      table.header(..(if week-numbers { ([],) } else { () }), ..heading-cells.map(c => qm.region("week_starts.value", c))),
      ..rows,
    )
    v(list-gap)
    month-list(entries, month-names.en.at(m - 1) + if first != 1 { " " + str(y) } else { "" })
  })
}

// Birthdays and anniversaries share one shape, so they share one entry in the key, under both words
// where the language has two (French, Portuguese and Dutch use one word for both).
#let key = {
  let words = kind-words.at(lang)
  let items = ()
  for group in (("holiday",), recurring, ("event",)) {
    let used = marks.filter(m => m.kind in group)
    if used.len() == 0 { continue }
    let kind = used.first().kind
    let shapes = ()
    if used.any(m => not m.span) { shapes.push(glyph(kind)) }
    if used.any(m => m.span) { shapes.push(glyph(kind, span: true)) }
    let names = group.filter(k => used.any(m => m.kind == k)).map(k => words.at(k)).dedup()
    let name = names.first() + names.slice(1).map(w => ", " + if lang == "de" { w } else { lower(w) }).join(default: "")
    items.push(box[#shapes.join(h(glyph-gap))#h(dot-gap)#name])
  }
  if items.len() > 0 { qm.region("marked_days", items.join(h(key-gap))) }
}

#set document(
  title: if d.title != "" { qm.str(d.title) + " " + span-label } else { span-label },
  author: if d.title != "" { qm.str(d.title) } else { () },
)
#set page(paper: if a4 { "a4" } else { "us-letter" }, margin: margin)
#set text(font: sans, size: list-size, weight: "medium", fill: ink, lang: lang, hyphenate: false)
#set par(leading: list-lead - list-size * cap-ratio, spacing: 0pt)
#set text(top-edge: "cap-height", bottom-edge: "baseline")
#show heading: set block(spacing: 0pt, above: 0pt, below: 0pt)
#show heading.where(level: 1): set text(font: display, size: year-size, weight: "semibold")
#show heading.where(level: 2): set text(size: name-size, weight: "semibold")

#notices.join()

#context {
  let year-label = heading(level: 1, span-label)
  let year-w = measure(year-label).width * year-room
  let title = text(size: name-size, weight: "semibold", qm.ink(d, "title"))
  if d.title != "" and measure(title).width > measure-w - year-w - column-gap {
    qm.warn("title", "The title is too long to sit on one line beside the year. Shorten it.")
  }
  block(width: 100%, height: header-h, grid(
    columns: (year-w, 1fr),
    align: (left + bottom, right + bottom),
    column-gutter: column-gap,
    qm.region("year", year-label),
    if d.title != "" { pad(bottom: -descent-room, block(width: 100%, clip: true, inset: (bottom: descent-room), title)) },
  ))
}

#grid(
  columns: (block-w,) * 3,
  rows: (room,) * 4,
  column-gutter: column-gap,
  row-gutter: row-gap,
  ..months.map(month-block),
)

#place(bottom + left, key)
