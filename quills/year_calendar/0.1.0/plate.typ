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

#let year-size = 40pt
#let name-size = 12pt
#let date-size = 9.5pt
#let small-size = 7.5pt
#let cap = 0.7275

#let header-h = 58pt
#let key-h = 22pt
#let column-gap = 18pt
#let row-gap = 15pt
#let block-w = (measure-w - 2 * column-gap) / 3
#let room = calc.floor((measure-h - header-h - key-h - 3 * row-gap) / 4 / 0.01pt) * 0.01pt
#let name-h = 12pt
#let weekday-h = 12pt
#let date-h = if a4 { 14pt } else { 13pt }
#let list-gap = 6pt
#let list-lead = 9.5pt
#let list-lines = int(calc.floor((room - name-h - 6pt - weekday-h - 6 * date-h - list-gap) / list-lead))

#let week-numbers = d.week_starts.value == "monday" and d.week_starts.at("week_numbers", default: false)
#let cell-w = if not week-numbers { block-w / 7 } else if a4 { 21pt } else { 22pt }
#let week-w = block-w - 7 * cell-w
#let pill-w = 17pt
#let pill-h = 11pt
#let end-inset = (cell-w - pill-w) / 2
#let bar-w = 11pt
#let bar-h = 1.2pt
#let rule-h = 1.5pt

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
  fr: (holiday: "Jour férié", birthday: "Anniversaire", anniversary: "Commémoration", event: "Événement"),
  de: (holiday: "Feiertag", birthday: "Geburtstag", anniversary: "Jahrestag", event: "Termin"),
  it: (holiday: "Festività", birthday: "Compleanno", anniversary: "Anniversario", event: "Evento"),
  pt: (holiday: "Feriado", birthday: "Aniversário", anniversary: "Comemoração", event: "Evento"),
  nl: (holiday: "Feestdag", birthday: "Verjaardag", anniversary: "Jubileum", event: "Evenement"),
)
#let kind-order = ("holiday", "birthday", "anniversary", "event")
#let strength = (holiday: 3, birthday: 2, anniversary: 2, event: 1)
#let recurring = ("birthday", "anniversary")

#let lang = if d.language == "" { "en" } else { d.language }
#let weekday-tracking = if weekday-names.at(lang).first().len() > 2 and cell-w < 23pt { 0.01em } else { 0.06em }
#let start = (sunday: 7, monday: 1, saturday: 6).at(d.week_starts.value, default: 7)
#let rest = if start == 6 { 5 } else { 7 }
#let column(weekday) = calc.rem(weekday - start + 7, 7)
#let year = if d.year == none { datetime.today().year() } else { d.year }
#let first = (
  "january", "february", "march", "april", "may", "june",
  "july", "august", "september", "october", "november", "december",
).position(m => m == d.first_month)
#let first = if first == none { 1 } else { first + 1 }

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
    if name == "" { notices.push(qm.warn(path + "label", "A marked day has no label, so the list under its month shows only its date.")) }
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
#let band-kind(x) = { let b = band-at(x); if b == none { none } else { b.kind } }

#let figures(size, ..args) = text(
  size: size,
  top-edge: "cap-height",
  bottom-edge: "baseline",
  number-width: "tabular",
  ..args,
)

#let glyph(kind, span: false) = {
  let h = small-size * cap
  let body = if span {
    box(width: 12pt, height: 5.5pt, radius: 2.75pt, clip: true, fill: band-fill,
      if kind == "holiday" { place(bottom, rect(width: 100%, height: 1pt, fill: red, stroke: none)) })
  } else if kind == "holiday" {
    box(width: 8.5pt, height: 5.5pt, radius: 2.75pt, fill: red)
  } else if kind in recurring {
    box(width: 7.9pt, height: 4.9pt, radius: 2.45pt, stroke: 0.6pt + ink)
  } else {
    box(width: 7pt, height: h, place(bottom + center, dy: 1pt, rect(width: 7pt, height: 1pt, fill: ink, stroke: none)))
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
    if band != none and (col == 0 or x.day() == 1 or band-kind(shift(x, -1)) != band.kind) {
      let run = 1
      while col + run < 7 and x.day() + run <= last and band-kind(shift(x, run)) == band.kind { run += 1 }
      let round-l = band-kind(shift(x, -1)) != band.kind
      let round-r = band-kind(shift(x, run)) != band.kind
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
        let s = 0.75pt
        place(center + horizon, qm.region(path, box(
          width: pill-w - s, height: pill-h - s, radius: (pill-h - s) / 2, stroke: s + ink,
        )))
      } else {
        place(top + center, dy: date-h / 2 + date-size * cap / 2 + 0.85pt, qm.region(path, rect(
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
  box[#qm.region(path + "day", days)#h(2.5pt)#qm.region(path + "kind", glyph(e.kind, span: e.span))#h(2.5pt)#qm.ink(e.row, "label")#if e.count != none { qm.region(path + "show_years", [ (#e.count)]) }]
}

#let month-list(entries, month-word) = context {
  let sep = [#h(3.5pt)·#h(3.5pt)]
  let sep-w = measure(sep).width
  let lines = ()
  let current = ()
  let used = 0pt
  let left = list-lines
  let dropped = ()
  for e in entries {
    let body = entry(e)
    let w = measure(body).width
    if dropped.len() > 0 { dropped.push(e); continue }
    if current.len() > 0 and used + sep-w + w <= block-w {
      current.push(body)
      used += sep-w + w
      continue
    }
    if current.len() > 0 {
      lines.push((body: current.join(sep), count: 1))
      left -= 1
      current = ()
      used = 0pt
    }
    let need = if w <= block-w { 1 } else {
      let h = measure(block(width: block-w, body)).height
      int(calc.round((h - small-size * cap) / list-lead)) + 1
    }
    if need > left { dropped.push(e); continue }
    if w <= block-w {
      current = (body,)
      used = w
    } else {
      lines.push((body: body, count: need))
      left -= need
    }
  }
  if current.len() > 0 { lines.push((body: current.join(sep), count: 1)) }
  for line in lines {
    block(width: block-w, height: line.count * list-lead, line.body)
  }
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
  for mark in marks {
    let from = if mark.start < first-day { first-day } else { mark.start }
    let to = if mark.end > date(y, m, last-day) { date(y, m, last-day) } else { mark.end }
    if from <= to and from.month() == m and from.year() == y {
      entries.push((from: from.day(), to: to.day(), kind: mark.kind, span: mark.span, count: mark.count, n: mark.n, row: mark.row))
    }
  }
  entries = entries.sorted(key: e => e.from * 1000 + e.n)

  let heading-cells = range(7).map(c => {
    let weekday = calc.rem(start - 1 + c, 7) + 1
    figures(small-size, tracking: weekday-tracking, fill: if weekday == rest { red } else { ink },
      upper(weekday-names.at(lang).at(weekday - 1)))
  })
  let rows = ()
  for r in range(6) {
    let row-start = shift(first-day, r * 7 - offset)
    let in-month = range(7).map(c => r * 7 + c - offset + 1).filter(day => 1 <= day and day <= last-day)
    if week-numbers {
      rows.push(if in-month.len() > 0 {
        figures(small-size, fill: quiet, qm.region("week_starts.week_numbers", row-start.display("[week_number repr:iso padding:none]")))
      } else { [] })
    }
    for c in range(7) {
      let day = r * 7 + c - offset + 1
      rows.push(if 1 <= day and day <= last-day {
        let x = date(y, m, day)
        day-cell(x, x.weekday() == rest, last-day)
      } else { [] })
    }
  }

  box(width: block-w, height: room, {
    set block(spacing: 0pt)
    block(height: name-h, qm.region("first_month", heading(level: 2, {
      name
      if m == 1 and first != 1 { text(weight: "regular")[ #y] }
    })))
    v(6pt)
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

#let key = {
  let items = ()
  for kind in kind-order {
    let used = marks.filter(m => m.kind == kind)
    if used.len() == 0 { continue }
    let shapes = ()
    if used.any(m => not m.span) { shapes.push(glyph(kind)) }
    if used.any(m => m.span) { shapes.push(glyph(kind, span: true)) }
    items.push(box[#shapes.join(h(2.5pt))#h(3.5pt)#kind-words.at(lang).at(kind)])
  }
  if items.len() > 0 { qm.region("language", items.join(h(12pt))) }
}

#set document(
  title: if d.title != "" { qm.str(d.title) + " " + span-label } else { span-label },
  author: if d.title != "" { qm.str(d.title) } else { () },
)
#set page(paper: if a4 { "a4" } else { "us-letter" }, margin: margin)
#set text(font: sans, size: small-size, weight: "medium", fill: ink, lang: lang, hyphenate: false)
#set par(leading: list-lead - small-size * cap, spacing: 0pt)
#set text(top-edge: "cap-height", bottom-edge: "baseline")
#show heading: set block(spacing: 0pt, above: 0pt, below: 0pt)
#show heading.where(level: 1): set text(font: display, size: year-size, weight: "semibold")
#show heading.where(level: 2): set text(size: name-size, weight: "semibold")

#notices.join()

#context {
  let year-label = heading(level: 1, span-label)
  let year-w = measure(year-label).width * 1.1
  let title = text(size: name-size, weight: "semibold", qm.ink(d, "title"))
  if d.title != "" and measure(title).width > measure-w - year-w - column-gap {
    qm.warn("title", "The title is too long to sit on one line beside the year. Shorten it.")
  }
  block(width: 100%, height: header-h, grid(
    columns: (year-w, 1fr),
    align: (left + bottom, right + bottom),
    column-gutter: column-gap,
    qm.region("year", year-label),
    if d.title != "" { pad(bottom: -3pt, block(width: 100%, clip: true, inset: (bottom: 3pt), title)) },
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
